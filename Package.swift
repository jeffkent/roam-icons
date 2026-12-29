// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "RoamIcons",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [.library(name: "RoamIcons", targets: ["RoamIcons"])],
    targets: [
        .target(name: "RoamIcons"),
        .testTarget(name: "RoamIconsTests", dependencies: ["RoamIcons"])
    ]
)
