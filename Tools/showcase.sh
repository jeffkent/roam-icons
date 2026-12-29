#!/bin/bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"
mkdir -p .build/roam-tools reports/boards
swiftc -swift-version 5 -parse-as-library -whole-module-optimization -num-threads 1 \
    Sources/RoamIcons/*.swift Sources/RoamIcons/Generated/*.swift Tools/Showcase.swift \
    -o .build/roam-tools/showcase
.build/roam-tools/showcase reports/boards
.build/roam-tools/showcase cover | ffmpeg -v error -y -threads 1 -filter_complex_threads 1 \
    -f rawvideo -pix_fmt bgra -video_size 960x452 -framerate 30 -i pipe:0 -an \
    -filter_complex '[0:v]split[s][p];[p]palettegen=max_colors=128:stats_mode=full[pal];[s][pal]paletteuse=dither=none:diff_mode=rectangle' \
    -loop 1 Preview/Motion.gif
.build/roam-tools/showcase reel | ffmpeg -v error -y -threads 1 -filter_threads 1 \
    -f rawvideo -pix_fmt bgra -video_size 1080x960 -framerate 60 -i pipe:0 \
    -an -c:v libx264 -threads 2 -pix_fmt yuv420p -crf 16 -preset fast -movflags +faststart reports/RoamIcons.mp4
