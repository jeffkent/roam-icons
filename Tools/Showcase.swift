import AppKit
import SwiftUI

// Offscreen artwork for the readme and the video. Draws the same public SwiftUI views as an app.
private enum Palette {
    static let ink = Color(red: 0.08, green: 0.105, blue: 0.17)
    static let gray = Color(red: 0.31, green: 0.365, blue: 0.47)
    static let blue = Color(red: 0.18, green: 0.31, blue: 0.91)
    static let lime = Color(red: 0.84, green: 1, blue: 0.54)
    static let paper = Color(red: 0.945, green: 0.953, blue: 0.982)
    static let tint = Color(red: 0.735, green: 0.84, blue: 1)
    static let pale = Color(red: 0.875, green: 0.91, blue: 1)
}

private struct Wordmark: View {
    var body: some View {
        HStack(spacing: 12) {
            RoamIcon(.map, animated: false)
                .frame(width: 31, height: 31)
                .foregroundStyle(.white)
                .frame(width: 52, height: 52)
                .background(Palette.blue, in: RoundedRectangle(cornerRadius: 16))
            Text("Roam Icons").font(.system(size: 32, weight: .bold)).tracking(-0.8)
                .foregroundStyle(Palette.ink)
        }
    }
}

private struct Cover: View {
    let time: Double
    let symbols: [RoamSymbol] = [.map, .discover, .passport, .camera, .coffee, .airplane,
                                 .heart, .campfire, .sailboat, .partlyCloudy, .bicycle, .rocket]
    func tile(_ i: Int) -> some View {
        let delay = Double(i % 4) * 0.125 + Double(i / 4) * 0.17
        let phase = max(0, min(1, (time - 0.25 - delay) / symbols[i].duration))
        let wave = sin(phase * Double.pi)
        let foreground = [0, 6, 11].contains(i) ? Palette.ink : Palette.blue
        let background = [0, 6, 11].contains(i) ? Palette.lime : [2, 5, 8].contains(i) ? Palette.tint : Color.white
        return RoamIcon(symbols[i], progress: phase)
            .frame(width: 53, height: 53)
            .foregroundStyle(foreground)
            .frame(width: 103, height: 103)
            .background(background, in: RoundedRectangle(cornerRadius: 29, style: .continuous))
            .scaleEffect(1 - wave * 0.045)
            .offset(y: -wave * 5)
    }
    var body: some View {
        ZStack {
            Palette.blue
            HStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 0) {
                    HStack(spacing: 10) {
                        Circle().fill(Palette.lime).frame(width: 11, height: 11)
                        Text("SWIFTUI   /   SVG   /   WEB")
                            .font(.system(size: 16, weight: .semibold, design: .monospaced))
                            .tracking(1.2)
                    }.foregroundStyle(.white)
                    Spacer()
                    Text("Roam")
                        .font(.system(size: 103, weight: .bold))
                        .tracking(-2.7)
                        .foregroundStyle(.white)
                    Text("Icons")
                        .font(.system(size: 103, weight: .bold))
                        .tracking(-2.7)
                        .foregroundStyle(Palette.lime)
                        .padding(.top, -30)
                    Spacer()
                    Text("\(RoamSymbol.allCases.count) animated icons")
                        .font(.system(size: 26, weight: .medium))
                        .tracking(-0.4)
                        .foregroundStyle(.white)
                }
                .frame(height: 335)
                .padding(.leading, 57)
                Spacer()
                VStack(spacing: 13) {
                    ForEach(0..<3, id: \.self) { row in
                        HStack(spacing: 13) {
                            ForEach(0..<4, id: \.self) { col in tile(row * 4 + col) }
                        }
                    }
                }
                .rotationEffect(.degrees(-7))
                .padding(.trailing, 61)
            }
        }
        .frame(width: 960, height: 452)
    }
}

private struct Board: View {
    let group: String
    let items: [RoamSymbol]
    let page: Int
    let total: Int
    let time: Double
    func cell(_ i: Int, row: Int, column: Int) -> some View {
        let delay = 0.20 + Double(column) * 0.122 + Double(row) * 0.155
        let phase = max(0, min(1, (time - delay) / items[i].duration))
        let wave = sin(phase * Double.pi)
        return ZStack {
            RoundedRectangle(cornerRadius: 29, style: .continuous).fill(.white)
            RoundedRectangle(cornerRadius: 29, style: .continuous)
                .fill(Palette.pale.opacity(wave))
            VStack(spacing: 17) {
                RoamIcon(items[i], progress: phase)
                    .foregroundStyle(Palette.blue)
                    .frame(width: 56, height: 56)
                Text(items[i].title)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(Palette.ink)
                    .tracking(-0.3)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .padding(.horizontal, 7)
            }
        }
        .frame(width: 183, height: 154)
        .scaleEffect(1 - 0.028 * wave)
    }
    func row(_ r: Int) -> some View {
        let first = r * 5
        let last = min(first + 5, items.count)
        return HStack(spacing: 16) {
            ForEach(first..<last, id: \.self) { i in
                cell(i, row: r, column: i - first)
            }
        }
    }
    var body: some View {
        ZStack {
            Palette.paper
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Wordmark()
                    Spacer()
                    Text(String(format: "%02d  /  %02d", page + 1, total))
                        .font(.system(size: 23, weight: .semibold, design: .monospaced))
                        .foregroundStyle(Palette.gray)
                }
                .padding(.top, 42)
                HStack(alignment: .firstTextBaseline) {
                    Text(group)
                        .font(.system(size: 62, weight: .bold))
                        .tracking(-1.4)
                        .foregroundStyle(Palette.ink)
                    Spacer()
                    Text("\(items.count) icons")
                        .font(.system(size: 24, weight: .medium))
                        .foregroundStyle(Palette.gray)
                }
                .padding(.top, 29)
                Spacer()
                VStack(spacing: 14) {
                    ForEach(0..<((items.count + 4) / 5), id: \.self) { r in row(r) }
                }.frame(maxWidth: .infinity)
                Spacer()
                HStack(spacing: 8) {
                    ForEach(0..<total, id: \.self) { i in
                        Capsule().fill(i == page ? Palette.blue : Palette.gray.opacity(0.19))
                            .frame(height: 6)
                    }
                }
                .padding(.bottom, 39)
            }.frame(width: 979)
        }
        .frame(width: 1080, height: 960)
    }
}

@main @MainActor
private struct Showcase {
    static func render(_ view: some View) -> CGImage {
        let renderer = ImageRenderer(content: view)
        renderer.scale = 1
        renderer.isOpaque = true
        return renderer.cgImage!
    }
    static func save(_ image: CGImage, _ url: URL) throws {
        let data = NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:])!
        try data.write(to: url)
    }
    static func stream(_ image: CGImage) throws {
        let count = image.width * image.height * 4
        var output = Data(count: count)
        output.withUnsafeMutableBytes { buffer in
            let c = CGContext(data: buffer.baseAddress, width: image.width, height: image.height,
                              bitsPerComponent: 8, bytesPerRow: 4 * image.width, space: CGColorSpaceCreateDeviceRGB(),
                              bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue |
                                  CGBitmapInfo.byteOrder32Little.rawValue)!
            c.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        }
        try FileHandle.standardOutput.write(contentsOf: output)
    }
    static func main() throws {
        NSApplication.shared.setActivationPolicy(.prohibited)
        let option = CommandLine.arguments.dropFirst().first
        var groups = [String]()
        for item in RoamSymbol.allCases where !groups.contains(item.category) { groups.append(item.category) }
        func board(_ i: Int, time: Double) -> CGImage {
            let members = RoamSymbol.allCases.filter { $0.category == groups[i] }
            return render(Board(group: groups[i], items: members, page: i, total: groups.count, time: time))
        }
        if option == "cover" {
            for frame in 0..<75 {
                try autoreleasepool { try stream(render(Cover(time: Double(frame) / 30))) }
            }
        } else if option == "reel" {
            for i in groups.indices {
                for frame in 0..<120 {
                    try autoreleasepool { try stream(board(i, time: Double(frame) / 60)) }
                }
            }
        } else {
            let folder = URL(fileURLWithPath: option ?? "reports", isDirectory: true)
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try save(render(Cover(time: 0)), folder.appendingPathComponent("Cover.png"))
            for i in groups.indices {
                let file = folder.appendingPathComponent(groups[i] + ".png")
                try save(board(i, time: 0), file)
            }
        }
    }
}
