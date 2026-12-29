# Contributing to Roam Icons

Use original artwork that you can share under the [MIT license](LICENSE). A diagram of the resting shape and a description of what moves make a useful starting point. Check that the catalog does not already cover the same idea.

## Draw an icon

1. Add one record to the appropriate file in [Artwork](Artwork). Keep the ID unique and stable. Use lower camel case for the Swift case and a short title for the gallery.
2. Work inside a 24 × 24 grid. Leave room for the stroke, the movement and a small margin at every edge. Check the silhouette at 16, 24 and 48 points.
3. Give each moving part its own layer. For example, a moving hand can pivot around the center of a clock while the rim stays still.
4. Use a new category only if the existing collections do not fit. Add its navigation symbol to `groups` in [gallery.js](Preview/gallery.js).

```json
{
  "id": "dial",
  "title": "Dial",
  "category": "Actions",
  "layers": [
    { "d": "O 12 12 9", "fill": 0.06 },
    { "d": "M 12 12 L 12 6", "motion": "turn", "pivot": [12, 12] },
    { "d": "O 12 12 1", "fill": 1, "stroke": 0 }
  ]
}
```

Use absolute coordinates and repeat the command letter for each segment.

| Command | Arguments |
| --- | --- |
| `M`, `L` | x, y |
| `H`, `V` | x or y |
| `Q` | control x, control y, end x, end y |
| `C` | two control points and the end point |
| `Z` | Close the contour |
| `O` | center x, center y, radius |
| `E` | center x, center y, horizontal radius, vertical radius |
| `R` | left, top, width, height, corner radius |

Stroke width defaults to 1.8. Fill and opacity use the range 0 to 1. The default pivot is [12, 12]. A delay from 0 to 0.35 offsets a layer by a fraction of the animation. Delayed layers still settle on the same final frame. See [Motion.swift](Sources/RoamIcons/Motion.swift) for the available motion names. The first 13 icons use individually drawn curves in [Originals.swift](Sources/RoamIcons/Originals.swift).

## Build and check

The checked-in Swift package builds directly in Xcode. To regenerate all formats, use macOS 14 or newer with Xcode 15 or newer, Python 3.9+ and Node 18+. Run these commands from the repository root.

```sh
./Tools/build.sh
./Tools/verify.sh
node Tools/standalone.mjs
```

The build validates the paths, regenerates the Swift catalog and samples each timeline for the web. The check compares generated files, tests Swift geometry and renders native images without displaying a window. The last command writes a portable gallery to `reports/RoamIcons.html`. You can also open `Preview/index.html` directly. On systems without SwiftUI, run `node Tools/verify.mjs` to check the exported files.

To recreate the animated cover and full preview video, install FFmpeg with H.264 support and run `./Tools/showcase.sh`. The scripts write transient files to `.build` and `reports`. Commit the drawing sources and updated generated files together. Leave local reports and build output out of the change.

## Check the interaction

- Try a rapid second tap, a selected state and reduced motion. Each timeline should start and finish on the same resting shape.
- Check the gallery in light and dark themes. Try search, keyboard activation, favorites and each export affected by your change.
- Keep app data, personal details and machine-specific paths out of the library. Avoid adding dependencies for individual drawings.
- In the pull request, list the icons you changed, how each moves and what you tested.
