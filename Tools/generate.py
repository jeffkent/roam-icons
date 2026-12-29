#!/usr/bin/env python3
"""Validate the vector sources and produce lazy Swift artwork. Requires Python 3.9+."""
import argparse
import json
import math
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "Sources" / "RoamIcons" / "Generated" / "Catalog.swift"
ORIGINALS = {
    "map": "Map", "discover": "Compass", "passport": "Passport", "search": "Search",
    "palette": "Palette", "moon": "Moon", "sun": "Sun", "add": "Add", "camera": "Camera",
    "layers": "Layers", "recenter": "Recenter", "bookmark": "Bookmark", "pin": "Location Pin"
}
MOTIONS = set(("still lift drop left right pulse press swing tilt turn counterTurn spin blink "
               "bounce wiggle nod flash draw pop stretch squeeze wave").split())
ARITY = dict(M=2, L=2, H=1, V=1, Q=4, C=6, Z=0, O=3, E=4, R=5)
NUMBER = r"[-+]?(?:[0-9]+(?:\.[0-9]*)?|\.[0-9]+)"
TOKEN = re.compile(r"[A-Za-z]|" + NUMBER)
KEYWORDS = set(("class deinit enum extension fileprivate func import init inout internal let open "
                "operator private protocol public rethrows static struct subscript typealias var "
                "break case catch continue default defer do else fallthrough for guard if in repeat "
                "return switch where while as Any false is nil self Self super throw throws true try "
                "rawValue allCases id title category shapes duration artScale layers").split())


def require(ok, message):
    if not ok:
        raise ValueError(message)


def number(value):
    require(type(value) in (float, int) and math.isfinite(value), f"invalid number {value}")
    return format(value, ".10g")


def parse_path(text):
    require(isinstance(text, str) and text.strip(), "empty path")
    require(not re.sub(r"[\s,]", "", TOKEN.sub("", text)), f"bad punctuation in {text}")
    seq = TOKEN.findall(text)
    i, pen, start = 0, None, None
    commands = []
    while i < len(seq):
        op = seq[i]
        require(op in ARITY, f"missing or unsupported command {op} in {text}")
        count = ARITY[op]
        vals = [float(v) for v in seq[i+1:i+1+count]]
        require(len(vals) == count and all(-12 <= v <= 36 for v in vals), f"bad points for {op}")
        i += 1 + count
        if op in ("M", "L", "H", "V", "C", "Q", "Z"):
            if op == "M":
                start = vals
            else:
                require(pen is not None, f"{op} without a move in {text}")
            if op == "H":
                op, vals = "L", [vals[0], pen[1]]
            elif op == "V":
                op, vals = "L", [pen[0], vals[0]]
            pen = start if op == "Z" else vals[-2:]
        else:
            if op == "O":
                op, vals = "E", vals + [vals[2]]
            require(vals[2] > 0 and vals[3] > 0, "empty ellipse or rectangle")
            if op == "R":
                require(0 <= vals[4] <= min(vals[2], vals[3])/2 + 0.0001, "invalid radius")
            start = pen = None
        commands.append("." + op.lower() + ("(" + ", ".join(map(number, vals)) + ")" if vals else ""))
    require(commands, "no drawing commands")
    return ", ".join(commands)


def swift_layer(layer):
    extras = set(layer) - {"d", "fill", "stroke", "opacity", "motion", "delay", "pivot"}
    require(not extras, f"extra fields {extras}")
    body = ["plot(" + parse_path(layer["d"]) + ")"]
    for key, default, limit in [("stroke", 1.8, 5), ("fill", 0, 1), ("opacity", 1, 1)]:
        value = layer.get(key, default)
        require(0 <= value <= limit, f"invalid {key}")
        if value != default:
            body.append(key + ": " + number(value))
    require((layer.get("stroke", 1.8) or layer.get("fill", 0)) and layer.get("opacity", 1) > 0, "invisible layer")
    motion = layer.get("motion", "still")
    require(motion in MOTIONS, f"unknown motion {motion}")
    if motion != "still":
        body.append("motion: ." + motion)
    if "delay" in layer:
        require(0 <= layer["delay"] <= 0.35, "invalid delay")
        body.append("delay: " + number(layer["delay"]))
    if "pivot" in layer:
        x, y = layer["pivot"]
        require(0 <= x <= 24 and 0 <= y <= 24, "invalid pivot")
        body.append("pivot: .init(x: " + number(x) + ", y: " + number(y) + ")")
    return "Ink(" + ", ".join(body) + ")"


def compile_catalog(partial=False):
    records = [(key, title, "Essentials", []) for key, title in ORIGINALS.items()]
    identifiers = {x.lower() for x in ORIGINALS}
    drawings = set()
    for file in sorted((ROOT / "Artwork").glob("*.json")):
        for entry in json.loads(file.read_text()):
            key = entry["id"]
            try:
                require(set(entry) == {"id", "title", "category", "layers"}, "unexpected fields")
                require(re.fullmatch(r"[a-z][a-zA-Z0-9]*", key) and key not in KEYWORDS, "invalid Swift identifier")
                require(key.lower() not in identifiers, "duplicate id")
                identifiers.add(key.lower())
                for value in (entry["title"], entry["category"]):
                    require(re.fullmatch(r"[\w '&()+/\-.,]+", value) and value.strip() == value, "invalid name")
                require(any(layer.get("motion", "still") != "still" for layer in entry["layers"]), "no motion")
                parts = [swift_layer(layer) for layer in entry["layers"]]
                geometry = tuple(parse_path(layer["d"]) for layer in entry["layers"])
                require(geometry not in drawings, "duplicate geometry")
                drawings.add(geometry)
                records.append((key, entry["title"], entry["category"], parts))
            except (ValueError, TypeError, KeyError) as problem:
                raise ValueError(f"{file.name} / {key}: {problem}") from problem
    if not partial:
        require(len(records) >= 213, "expected at least 200 drawings and 13 originals")
    lines = [
        "// Generated by Tools/generate.py. Edit Artwork/*.json or Originals.swift.",
        "import SwiftUI", "",
        "/// A stable public name for each drawing in the collection.",
        "public enum RoamSymbol: String, CaseIterable, Codable, Hashable, Identifiable, Sendable {",
    ]
    current = None
    for name, _, category, _ in records:
        if category != current:
            lines.append("    // " + category)
            current = category
        lines.append("    case " + name)
    lines += ["", "    public var id: String { rawValue }",
              "    public var duration: Double { OriginalSymbol(rawValue: rawValue) == nil ? 0.42 : 0.36 }"]
    for index, prop in [(1, "title"), (2, "category")]:
        lines += ["", "    public var " + prop + ": String {", "        switch self {"]
        values = {}
        for record in records:
            values.setdefault(record[index], []).append("." + record[0])
        for value, cases in values.items():
            lines.append("        case " + ", ".join(cases) + ": " + json.dumps(value, ensure_ascii=False))
        lines += ["        }", "    }"]
    lines += ["", "    var shapes: [Ink] {", "        switch self {"]
    lines.append("        case " + ", ".join("." + s for s in ORIGINALS) + ": []")
    for name, _, _, parts in records:
        if parts:
            lines.append(f"        case .{name}: Artwork.{name}")
    lines += ["        }", "    }", "}", "", "private enum Artwork {"]
    for name, _, _, parts in records:
        if parts:
            lines += ["    static let " + name + ": [Ink] = [",
                      *["        " + line + "," for line in parts], "    ]"]
    lines += ["}", ""]
    return "\n".join(lines), len(records)


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--check", action="store_true", help="fail if generated Swift is stale")
    parser.add_argument("--partial", action="store_true", help="allow an incomplete checkout for sketching")
    args = parser.parse_args()
    source, count = compile_catalog(args.partial)
    if args.check:
        require(OUT.read_text() == source, "run Tools/generate.py again")
    else:
        OUT.parent.mkdir(parents=True, exist_ok=True)
        OUT.write_text(source)
    print(f"{count} symbols with validated paths and motion")
