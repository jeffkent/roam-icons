import SwiftUI

enum Motion: String, CaseIterable {
    case still, lift, drop, left, right, pulse, press, swing, tilt, turn, counterTurn
    case spin, blink, bounce, wiggle, nod, flash, draw, pop, stretch, squeeze, wave

    /// The stroke starts and ends in its original position. A small reverse impulse softens the landing.
    private static func response(_ t: Double) -> Double {
        if t < 0.34 { return smooth(t / 0.34) }
        if t < 0.70 { return 1 - 1.11 * smooth((t - 0.34) / 0.36) }
        return -0.11 * (1 - smooth((t - 0.70) / 0.30))
    }

    private static func smooth(_ x: Double) -> Double { x * x * (3 - 2 * x) }

    func sampled(_ layer: Ink, at time: Double) -> Ink {
        guard self != .still, time > layer.delay, time < 1 else { return layer }
        let t = (time - layer.delay) / (1 - layer.delay)
        let u = Self.response(t)
        var x = 0.0, y = 0.0, angle = 0.0, sx = 1.0, sy = 1.0
        var result = layer
        switch self {
        case .still: return layer
        case .lift: y = -1.6 * u
        case .drop: y = 1.6 * u
        case .left: x = -1.6 * u
        case .right: x = 1.6 * u
        case .pulse: sx = 1 + 0.11 * u; sy = sx
        case .press: sx = 1 - 0.14 * u; sy = sx
        case .swing: angle = 14 * u
        case .tilt: angle = -14 * u
        case .turn: angle = 36 * u
        case .counterTurn: angle = -36 * u
        case .spin: angle = 360 * Self.smooth(t)
        case .blink: sy = 1 - 0.8 * max(0, u)
        case .bounce:
            let anticipation = t < 0.24 ? pow(sin(.pi * t / 0.24), 2) : 0
            y = 0.46 * anticipation - 1.65 * Self.response(max(0, (t - 0.16) / 0.84))
            sx = 1 + 0.055 * anticipation
            sy = 1 - 0.12 * anticipation
        case .wiggle: angle = 11 * sin(4 * .pi * t) * pow(1 - t, 1.25)
        case .nod: angle = -5 * u; y = 0.95 * u; sy = 1 - 0.10 * u
        case .flash:
            result.opacity *= 1 - 0.78 * max(0, u)
            return result
        case .draw:
            let length = t < 0.24 ? 1 - 0.91 * Self.smooth(t / 0.24)
                : 0.09 + 0.91 * Self.smooth(min(1, (t - 0.24) / 0.66))
            result.path = layer.path.trimmedPath(from: 0, to: length)
            result.fill *= length
            return result
        case .pop:
            sx = 1 + 0.19 * u
            sy = sx
            result.width *= 1 + 0.12 * u
        case .stretch: sx = 1 + 0.15 * u
        case .squeeze: sx = 1 - 0.25 * u
        case .wave: y = -1.25 * sin(3 * .pi * t) * sin(.pi * t)
        }

        let a = layer.pivot
        let transform = CGAffineTransform(translationX: a.x + x, y: a.y + y)
            .rotated(by: angle * .pi / 180)
            .scaledBy(x: sx, y: sy)
            .translatedBy(x: -a.x, y: -a.y)
        result.path = layer.path.applying(transform)
        return result
    }
}

/// Shape geometry is built once for each symbol, then shared by all its views.
struct Ink: Sendable {
    var path: Path
    var width: Double
    var fill: Double
    var opacity: Double
    let motion: Motion
    let delay: Double
    let pivot: CGPoint
    let erases: Bool

    init(_ path: Path, stroke: Double = 1.8, fill: Double = 0, opacity: Double = 1,
         motion: Motion = .still, delay: Double = 0, pivot: CGPoint = .init(x: 12, y: 12),
         erases: Bool = false) {
        self.path = path
        self.width = stroke
        self.fill = fill
        self.opacity = opacity
        self.motion = motion
        self.delay = delay
        self.pivot = pivot
        self.erases = erases
    }

    func draw(in context: GraphicsContext) {
        var c = context
        if erases { c.blendMode = .destinationOut }
        let paint: GraphicsContext.Shading = erases ? .color(.white) : .foreground
        if fill > 0 {
            c.opacity = opacity * fill
            c.fill(path, with: paint)
        }
        if width > 0 {
            c.opacity = opacity
            c.stroke(path, with: paint, style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round))
        }
    }
}

extension RoamSymbol {
    func layers(phase: Double, selected: Bool = false) -> [Ink] {
        let time = phase.isFinite ? min(1, max(0, phase)) : 0
        if let original = OriginalSymbol(rawValue: rawValue) {
            return original.render(time, selected: selected)
        }
        let source = shapes
        if !selected && (time == 0 || time == 1) { return source }
        return source.map { item in
            var ink = item.motion.sampled(item, at: time)
            if selected {
                if ink.fill > 0 { ink.fill = min(1, ink.fill + 0.15) }
                if ink.width > 0 { ink.width += 0.2 }
            }
            return ink
        }
    }
}
