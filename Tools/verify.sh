#!/bin/bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"
./Tools/build.sh --check
node Tools/verify.mjs
swift test -j 1
swiftc -swift-version 5 -parse-as-library -whole-module-optimization -num-threads 1 \
    Sources/RoamIcons/*.swift Sources/RoamIcons/Generated/*.swift Tools/Proof.swift -o .build/roam-tools/proof
.build/roam-tools/proof
