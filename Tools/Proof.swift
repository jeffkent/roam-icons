import AppKit
import SwiftUI

// macOS only. Render the public view into memory without displaying windows or using Photos.
@main @MainActor
struct Proof {
    static func raster(_ icon: RoamSymbol, _ phase: Double, size: CGFloat = 24,
                       reduced: Bool = false, selected: Bool = false) -> [UInt8] {
        let glyph = RoamIcon(icon, isSelected: selected, progress: phase, animated: !reduced)
            .foregroundStyle(.black)
            .frame(width: size, height: size)
        let renderer = ImageRenderer(content: glyph)
        renderer.scale = 2
        guard let image = renderer.cgImage else { fatalError(icon.id) }
        let length = Int(size * 2)
        var bytes = [UInt8](repeating: 0, count: length * length * 4)
        bytes.withUnsafeMutableBytes { buffer in
            let context = CGContext(data: buffer.baseAddress, width: length, height: length, bitsPerComponent: 8,
                                    bytesPerRow: length * 4, space: CGColorSpaceCreateDeviceRGB(),
                                    bitmapInfo: CGBitmapInfo.byteOrder32Big.rawValue |
                                        CGImageAlphaInfo.premultipliedLast.rawValue)!
            context.draw(image, in: .init(x: 0, y: 0, width: length, height: length))
        }
        return stride(from: 3, to: bytes.count, by: 4).map { bytes[$0] }
    }

    nonisolated static func delta(_ a: [UInt8], _ b: [UInt8]) -> Int {
        zip(a,b).reduce(0) { $0 + abs(Int($1.0) - Int($1.1)) }
    }

    static func main() throws {
        NSApplication.shared.setActivationPolicy(.prohibited)
        var seen = Set<Data>()
        var failures = [String]()
        let icons = RoamSymbol.allCases
        for icon in icons {
            autoreleasepool {
                let first = raster(icon, 0)
                let ink = first.reduce(0) { $0 + Int($1) }
                let phases = [0.14, 0.28, 0.37, 0.49, 0.63]
                let movement = phases.map { delta(first, raster(icon, $0)) }.max()!
                let fraction = Double(movement) / Double(max(1,ink))
                if !seen.insert(Data(first)).inserted { failures.append("Duplicate raster " + icon.id) }
                func compare(_ a: [UInt8], _ b: [UInt8], _ description: String) {
                    let error = delta(a, b)
                    let peak = zip(a, b).map { abs(Int($0) - Int($1)) }.max() ?? 0
                    // Core Graphics may round a handful of edge pixels by one alpha level.
                    // The XCTest suite also compares unrounded paths, widths and fills.
                    if peak > 1 || error > 8 {
                        failures.append("\(description) \(icon.id) difference \(error), peak \(peak)")
                    }
                }
                compare(first, raster(icon, 1), "End differs from start")
                compare(first, raster(icon, 0.37, reduced: true), "Motion disabled")
                if ink < 2500 || !raster(icon, 0, size: 16).contains(where: { $0 > 50 }) {
                    failures.append("Empty " + icon.id)
                }
                compare(raster(icon, 0.37, reduced: true, selected: true), raster(icon, 0, selected: true),
                        "Reduced selected state")
                if !raster(icon, 0.37, size: 48).contains(where: { $0 > 50 }) {
                    failures.append("Empty large icon " + icon.id)
                }
                if fraction < 0.02 { failures.append("Insufficient motion " + icon.id) }
                print(icon.id, "motion", String(format: "%.5f",fraction), "ink", ink)
            }
        }
        print("Native SwiftUI images",icons.count,"distinct",seen.count,"failures",failures.count)
        for issue in failures { print("FAIL",issue) }
        if !failures.isEmpty { exit(1) }
    }
}
