#!/bin/bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
cache="$root/.build/roam-tools"
mkdir -p "$cache"
cd "$root"
python3 Tools/generate.py "$@"
swiftc -swift-version 5 -parse-as-library -whole-module-optimization -num-threads 1 \
    Sources/RoamIcons/*.swift Sources/RoamIcons/Generated/*.swift Tools/Export.swift -o "$cache/export"
"$cache/export" "$cache"
node Tools/package.mjs "$cache" "$@"
