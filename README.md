# Roam Icons

![A map folds, a cup steams, and an airplane banks across a set of twelve animated icons.](Preview/Motion.gif)

**213 original icons in 11 collections.** Tap a camera to snap the shutter, trace a route, or watch the steam lift from a coffee cup. Each animation plays once, then settles back into place.

[Download the interactive gallery](https://github.com/jeffkent/roam-icons/releases/latest/download/RoamIcons.html) · [Watch the 22-second preview](https://github.com/jeffkent/roam-icons/releases/latest/download/RoamIcons.mp4) · [All downloads](https://github.com/jeffkent/roam-icons/releases/latest)

Open the downloaded HTML file in a browser. Search by name, press **/** to jump to search, or pick a collection. Select an icon to replay it. On small screens tap **Use icon** for color, size, code and export options. Save a few with the heart to download a custom set. The gallery works offline and keeps favorites in browser storage when available.

## Choose a format

| Format | Use it for |
| --- | --- |
| [SwiftUI](https://github.com/jeffkent/roam-icons/releases/latest/download/RoamIcons-SwiftUI.zip) | Native buttons, selection states and gesture-driven motion on iOS 17+ and macOS 14+ |
| [Animated SVG](https://github.com/jeffkent/roam-icons/releases/latest/download/RoamIcons-Animated-SVG.zip) | Individual click-to-play vectors in browsers that support SVG animation |
| [Web player](https://github.com/jeffkent/roam-icons/releases/latest/download/RoamIcons-Web.zip) | Buttons you control from JavaScript, with keyboard activation and repeat taps |
| [Static SVG](https://github.com/jeffkent/roam-icons/releases/latest/download/RoamIcons-Static-SVG.zip) | Design tools, image tags, print and static interfaces |

All formats use a 24 × 24 drawing grid. SwiftUI draws each frame directly. The SVGs and web player sample the same curves at about 60 poses per second. The package and player have no third-party runtime dependencies.

## SwiftUI

In Xcode, add `https://github.com/jeffkent/roam-icons.git` as a package dependency and select **RoamIcons**. For a Swift package, add this dependency and reference the product in your target.

```swift
.package(url: "https://github.com/jeffkent/roam-icons.git", from: "1.0.0")
```

```swift
.product(name: "RoamIcons", package: "roam-icons")
```

Use a button for playback on tap. Give it a label that describes the action. Its hit target is at least 44 × 44 points.

```swift
import SwiftUI
import RoamIcons

struct SavePlace: View {
    @State private var saved = false

    var body: some View {
        RoamIconButton(.bookmark, label: "Save place", size: 28, isSelected: saved) {
            saved.toggle()
        }
        .foregroundStyle(saved ? Color.indigo : .primary)
    }
}
```

Use `RoamIcon` inside your own control. Change an integer trigger to play it, or drive the animation with a normalized gesture value.

```swift
RoamIcon(.airplane, trigger: takeoffCount)
    .frame(width: 28, height: 28)

RoamIcon(.map, progress: dragFraction)
    .frame(width: 48, height: 48)
```

Both 0 and 1 are the resting pose. Explicit progress takes precedence over the trigger. Pass `animated: false` for a still drawing. Reduce Motion keeps the icon still, including when you supply progress. A bare icon is decorative, so give its parent an accessible name. See [the working SwiftUI example](Examples/IconDemo.swift).

## Web

Copy [the player](Web/roam-icons.js) next to your page. Mount into an empty element inside a real button. Every click, including a keyboard click, restarts the motion. Set the icon color with CSS.

```html
<button type="button" aria-label="Show map" style="min-width:44px;min-height:44px;color:#3454e8">
  <span id="map"></span>
</button>
<script src="roam-icons.js"></script>
<script>
  const map = RoamIcons.mount(document.querySelector("#map"), "map", {
    size: 28, decorative: true
  });
  map.parentElement.addEventListener("click", () => RoamIcons.play(map));
</script>
```

Call `RoamIcons.stop(map)` to return to rest. Browse `RoamIcons.icons` for IDs, titles, categories and durations in milliseconds. [Open the web example](Examples/index.html) from a local checkout.

### SVG details

Open an [animated file](Animated/airplane.svg) directly in a compatible browser or inline its markup. Click the drawing to start. An `<img>` does not pass clicks to its contents. For keyboard-accessible actions use a labeled button and the web player.

```js
const markup = RoamIcons.svg("airplane", {
  animated: true, size: 32, color: "#3454e8", instance: "departures"
});
```

Give each inline copy its own `instance` to keep event references and masks independent. The default color is `currentColor`. Explicit colors accept three or six hex digits. The web player and animated SVGs respect the browser’s reduced-motion preference.

## Collections

Essentials includes the first 13 drawings. Actions, Food, Media, Navigation, Outdoors, People, Places, Transit, Travel and Weather each add 20. Search all 213 in [the local gallery](Preview/index.html) after cloning the repository.

## Contribute

See [the drawing format and build instructions](CONTRIBUTING.md). Changes to the original curves flow into every export.

The [MIT license](LICENSE) covers the artwork and code. Include the copyright and permission notice when distributing copies or substantial portions.
