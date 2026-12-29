// Run with Node 18 or later. No installed packages or network access required.
import assert from "node:assert/strict";
import fs from "node:fs";
import path from "node:path";
import { createRequire } from "node:module";
import { fileURLToPath } from "node:url";

const root = fileURLToPath(new URL("../", import.meta.url));
const read = file => fs.readFileSync(path.join(root, file), "utf8");
const require = createRequire(import.meta.url);
const RoamIcons = require("../Web/roam-icons.js");
const { icons, svg } = RoamIcons;
assert.equal(RoamIcons.source(), read("Web/roam-icons.js"));
assert.ok(icons.length >= 213);
assert.equal(new Set(icons.map(icon => icon.id)).size, icons.length);
assert.equal(new Set(icons.map(icon => icon.title)).size, icons.length);
assert.equal(Object.isFrozen(icons), true);
assert.throws(() => svg("notAnIcon"), RangeError);
for (const size of [0, -1, Infinity, "32", NaN]) assert.throws(() => svg("map", { size }), RangeError);
for (const color of ['#zzzzzz', 'blue"', 'url(foo)']) assert.throws(() => svg("map", {color}), RangeError);
assert.match(svg("map", {label:'"<&'}), /aria-label="&quot;&lt;&amp;"/);
assert.doesNotMatch(svg("map", {decorative:true}), /aria-label|<title>/);
assert.notEqual(svg("discover", {instance: "item-1"}), svg("discover", {instance: "item1"}));
assert.notEqual(svg("map", {animated:true, instance:0}), svg("map", {animated:true}));

let animations = 0;
const drawings = new Set();
for (const { id, title, duration } of icons) {
  const still = svg(id);
  const live = svg(id, { animated:true });
  assert.ok(title && Number.isInteger(duration));
  assert.equal(still + "\n", read("SVG/" + id + ".svg"));
  assert.equal(live + "\n", read("Animated/" + id + ".svg"));
  assert.doesNotMatch(still, /<animate|<script|<image|<foreignObject|href=/);
  assert.doesNotMatch(live, /<script|<image|<foreignObject|href=/);
  assert.match(live, /prefers-reduced-motion:reduce/);
  const geometry = Array.from(still.matchAll(/<path d="([^"]+)"/g), match => match[1]).join("|");
  assert.ok(geometry && !drawings.has(geometry), id);
  drawings.add(geometry);
  const reference = live.match(/\bid="([a-zA-Z0-9_]+)"/)[1];
  const timelines = Array.from(live.matchAll(/<animate [^>]*?values="(.*?)"\/>/g));
  assert.ok(timelines.length, id);
  for (const [animation, values] of timelines) {
    assert.ok(animation.includes('begin="' + reference + '.click"'), id);
    assert.ok(animation.includes('dur="' + duration + 'ms"'), id);
    const sequence = values.split(";");
    assert.ok(sequence.length >= 20 && new Set(sequence).size > 1, id);
    assert.equal(sequence[0], sequence.at(-1), id);
    animations++;
  }
}
console.log(icons.length, "distinct icons and", animations, "SVG timelines verified.");
