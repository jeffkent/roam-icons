import SwiftUI

// The first thirteen drawings use continuous curves, articulated folds and moving cutouts.
enum OriginalSymbol: String, CaseIterable {
    case map, discover, passport, search, palette, moon, sun, add, camera, layers, recenter, bookmark, pin

    func render(_ phase: Double, selected: Bool) -> [Ink] {
        var result: [Ink] = []
        OriginalInk(append: { result.append($0) }, active: selected, t: phase).draw(self)
        return result
    }
}

private struct OriginalInk {
    let append: (Ink) -> Void
    let active: Bool
    let t: Double

    // A short impulse, a much smaller return and a soft stop. Delays are fractions
    // of the same tap duration, so even staggered details finish on the same frame.
    private func kick(_ delay: Double = 0) -> Double {
        let p = max(0, (t - delay) / (1 - delay))
        func smooth(_ u: Double) -> Double { u * u * (3 - 2 * u) }
        if p < 0.32 { return smooth(p / 0.32) }
        if p < 0.69 { return 1 - 1.16 * smooth((p - 0.32) / 0.37) }
        return -0.16 * (1 - smooth((p - 0.69) / 0.31))
    }

    private func turn(_ path: Path, _ degrees: Double, _ x: Double = 12, _ y: Double = 12) -> Path {
        path.applying(CGAffineTransform(translationX: x, y: y)
            .rotated(by: degrees * .pi / 180)
            .translatedBy(x: -x, y: -y))
    }

    private func fill(_ path: Path, _ opacity: Double = 1, _ cut: Bool = false) {
        append(Ink(path, stroke: 0, fill: 1, opacity: opacity, erases: cut))
    }

    private func line(_ path: Path, _ width: Double = 1.9, _ opacity: Double = 1, _ cut: Bool = false) {
        append(Ink(path, stroke: width, opacity: opacity, erases: cut))
    }

    func draw(_ glyph: OriginalSymbol) {
        switch glyph {
        case .map: map()
        case .discover: discover()
        case .passport: passport()
        case .search: search()
        case .palette: palette()
        case .moon: moon()
        case .sun: sun()
        case .add: add()
        case .camera: camera()
        case .layers: layers()
        case .recenter: recenter()
        case .bookmark: bookmark()
        case .pin: pin()
        }
    }

    // The two outer leaves fold independently. A break in each crease leaves room
    // for one continuous path across all three leaves.
    private func map() {
        let h = kick()
        let k = kick(0.09)
        let a = 2.45 + 1.68 * h
        let b = 8.72 + 0.35 * h
        let c = 15.28 - 0.35 * k
        let d = 21.55 - 1.68 * k
        let v = 0.85 * h
        let w = 0.85 * k
        let paper = plot(
            .m(a, 6.65 + v), .q(a, 5.76 + v, a + 0.84, 5.4 + v),
            .l(b - 0.6, 3.28), .q(b, 3.01, b + 0.6, 3.26),
            .l(c - 0.6, 5.37), .q(c, 5.62, c + 0.6, 5.35),
            .l(d - 1.3, 3.4 - w), .q(d, 2.86 - w, d, 4.3 - w),
            .l(d, 17.35 - w), .q(d, 18.24 - w, d - 0.84, 18.6 - w),
            .l(c + 0.6, 20.72), .q(c, 20.99, c - 0.6, 20.74),
            .l(b + 0.6, 18.63), .q(b, 18.38, b - 0.6, 18.65),
            .l(a + 1.3, 20.6 + v), .q(a, 21.14 + v, a, 19.7 + v), .z)
        let folds = plot(.m(b, 3.9), .l(b, 9.3), .m(b, 14.85), .l(b, 18.3),
                         .m(c, 5.7), .l(c, 9.6), .m(c, 15), .l(c, 20.2))
        let x = d - 2.82 + 0.18 * k
        let route = plot(.m(a + 2.68 - 0.24 * h, 15.02), .c(b + 1, 7.15, c - 2, 17.3, x, 9.42 - w))
        fill(paper, active ? 1 : 0.035)
        fill(plot(.m(b, 3.5), .l(c, 5.75), .l(c, 20.55), .l(b, 18.25), .z),
             active ? 0.22 : 0.14, active)
        line(paper, 1.82)
        line(folds, 1.42, active ? 0.82 : 1, active)
        line(route, 1.54, 1, active)
        fill(oval(x, 9.42 - w, 1.42 + 0.1 * k), 1, active)
    }

    private func discover() {
        let swing = -62 * kick() + 13 * kick(0.24)
        let dial = oval(12, 12, 9.54)
        fill(dial, active ? 1 : 0.04)
        line(dial, 1.9)
        let pointer = turn(plot(.m(11.49, 5.7), .q(12, 4.49, 12.51, 5.7),
                                .l(15.02, 12), .l(12.51, 18.3), .q(12, 19.51, 11.49, 18.3),
                                .l(8.98, 12), .z), 42 + swing)
        let north = turn(plot(.m(11.49, 5.7), .q(12, 4.49, 12.51, 5.7),
                              .l(15.02, 12), .l(8.98, 12), .z), 42 + swing)
        line(pointer, 1.16, 1, active)
        fill(north, 1, active)
        fill(oval(12, 12, 2.1), 1, active)
        fill(oval(12, 12, 0.98), 1, !active)
    }

    private func passport() {
        let h = kick()
        let right = 19.75 - 4.85 * h
        let center = (4.25 + right) / 2
        let lift = 1.18 * h
        let cover = plot(.m(7.25, 2.55), .l(right - 2.45, 2.55 - lift),
                         .q(right, 2.55 - lift, right, 5 - lift),
                         .l(right, 19 - lift), .q(right, 21.45 - lift, right - 2.45, 21.45 - lift),
                         .l(7.25, 21.45), .q(4.25, 21.45, 4.25, 18.45),
                         .l(4.25, 5.55), .q(4.25, 2.55, 7.25, 2.55), .z)
        let pages = plot(.m(right - 0.65, 4.28), .l(18, 4.28), .q(20.25, 4.28, 20.25, 6.5),
                         .l(20.25, 19), .q(20.25, 21.15, 18.1, 21.15), .l(right - 2.42, 21.15 - lift))
        line(pages, 1.65, max(0, h))
        fill(cover, active ? 1 : 0.045)
        line(cover, 1.88)
        let x = center + 0.12
        let y = 10.29 - 0.52 * lift
        let r = 4.36 - 1.36 * h
        line(oval(x, y, r, 4.36), 1.44, 1, active)
        line(oval(x, y, r * 0.405, 4.24), 1.18, 1, active)
        line(plot(.m(x - r, y), .l(x + r, y)), 1.18, 1, active)
        let stamp = 2.88 - 0.92 * h
        line(plot(.m(x - stamp, y + 7.56), .l(x + stamp, y + 7.56)), 1.68, 1, active)
    }

    private func search() {
        let h = kick()
        let x = 10.4 + 1.64 * h
        let y = 10.28 - 0.74 * h
        let r = 7.39 + 0.46 * h
        let lens = oval(x, y, r)
        fill(lens, active ? 0.2 : 0.035)
        line(lens, 2.07)
        line(plot(.m(x + 0.71 * r, y + 0.71 * r), .l(20.92, 20.95 - 1.3 * h)), 2.85)
        let light = plot(.m(x - 3.89, y - 1.04), .q(x - 3.33, y - 3.41, x - 0.93, y - 3.95))
        line(turn(light, 39 * kick(0.14), x, y), 1.58, 0.71)
    }

    private func palette() {
        let angle = -22 * kick()
        let board = turn(plot(.m(12.16, 2.71), .c(17.97, 2.71, 21.8, 5.97, 21.8, 10.19),
                              .c(21.8, 13.15, 19.14, 14.44, 16.84, 14.16),
                              .c(14.92, 13.91, 14.25, 15.45, 15.29, 16.87),
                              .c(17.17, 19.42, 15.03, 21.3, 12.02, 21.3),
                              .c(6.9, 21.3, 2.2, 17.68, 2.2, 12.13),
                              .c(2.2, 6.83, 6.69, 2.71, 12.16, 2.71), .z), angle)
        fill(board, active ? 1 : 0.045)
        line(board, 1.9)
        fill(turn(oval(7.31, 14.48, 1.49 + 0.26 * kick()), angle), 1, active)
        fill(turn(oval(7.77, 9.15, 1.56 + 0.29 * kick(0.1)), angle), 1, active)
        fill(turn(oval(12.39, 6.94, 1.49 + 0.33 * kick(0.2)), angle), 1, active)
        fill(turn(oval(17.07, 9.05, 1.41 + 0.37 * kick(0.3)), angle), 1, active)
    }

    private func moon() {
        let moon = turn(plot(.m(9.29, 3.22), .c(8.21, 9.73, 13.74, 15.55, 20.63, 14.35),
                             .q(21.19, 14.25, 21.04, 14.86), .c(19.62, 19.64, 14.33, 22.47, 9.38, 20.96),
                             .c(4.48, 19.46, 1.66, 14.6, 2.89, 9.68), .q(3.99, 5.1, 8.72, 2.9),
                             .q(9.42, 2.63, 9.29, 3.22), .z), -14 * kick())
        fill(moon, active ? 1 : 0.13)
        line(moon, 1.88)
        let r = 2.9 + 0.67 * kick(0.18)
        let star = plot(.m(0, -r), .q(0.4, -0.4, r, 0), .q(0.4, 0.4, 0, r),
                        .q(-0.4, 0.4, -r, 0), .q(-0.4, -0.4, 0, -r), .z)
        let glint = turn(star, 35 * kick(0.16), 0, 0).offsetBy(dx: 16.76, dy: 6.67)
        fill(glint)
        line(glint, 0.75)
    }

    private func sun() {
        let h = kick()
        let core = oval(12, 12, 4.69 - 0.78 * h)
        fill(core, active ? 1 : 0.13)
        line(core, 1.88)
        let ray = plot(.m(12, 1.91 - 0.28 * h), .l(12, 3.8 - 0.86 * h))
        for i in 0..<8 {
            line(turn(ray, Double(i) * 45 + 34 * h), 1.88)
        }
    }

    private func add() {
        let h = kick()
        let k = kick(0.09)
        line(turn(plot(.m(4.7 + 0.86 * h, 12), .l(19.3 - 0.86 * h, 12)), -19 * h), 2.5)
        line(turn(plot(.m(12, 4.7 + 1.7 * k), .l(12, 19.3 - 1.7 * k)), -19 * h), 2.5)
    }

    private func camera() {
        let h = kick()
        let body = plot(.m(5.46, 6.33), .l(6.68, 6.33), .q(7.41, 6.33, 7.87, 5.43),
                        .l(8.4, 4.45), .q(8.96, 3.41, 10.2, 3.41), .l(13.8, 3.41),
                        .q(15.04, 3.41, 15.6, 4.45), .l(16.13, 5.43), .q(16.59, 6.33, 17.32, 6.33),
                        .l(18.54, 6.33), .q(21.87, 6.33, 21.87, 9.62),
                        .l(21.87, 17.07), .q(21.87, 20.36, 18.54, 20.36),
                        .l(5.46, 20.36), .q(2.13, 20.36, 2.13, 17.07),
                        .l(2.13, 9.62), .q(2.13, 6.33, 5.46, 6.33), .z)
        fill(body, active ? 1 : 0.04)
        line(body, 1.87)
        let lens = oval(12, 12.99, 4.12 - 1.79 * h)
        line(lens, 1.78 + 0.7 * h, 1, active)
        fill(oval(18.26, 9.55, 1.03 + 0.38 * kick(0.12)), 1, active)
    }

    private func layers() {
        let y = 1.24 * kick()
        let top = plot(.m(2.94, 7.82 - y), .q(1.86, 7.24 - y, 2.94, 6.66 - y),
                       .l(11.12, 2.68 - y), .q(12, 2.25 - y, 12.88, 2.68 - y),
                       .l(21.06, 6.66 - y), .q(22.14, 7.24 - y, 21.06, 7.82 - y),
                       .l(12.88, 11.8 - y), .q(12, 12.23 - y, 11.12, 11.8 - y), .z)
        fill(top, active ? 1 : 0.15)
        line(top, 1.78)
        let fold = plot(.m(2.68, 11.91), .l(11.11, 16.09), .q(12, 16.53, 12.89, 16.09), .l(21.32, 11.91))
        line(fold.offsetBy(dx: 0, dy: -0.55 * kick(0.15)), 1.9, 0.86)
        line(fold.offsetBy(dx: 0, dy: 4.47 + 1.02 * kick(0.15)), 1.9, 0.61)
    }

    private func recenter() {
        let h = kick()
        let d = 2.56 + 0.58 * h
        let bracket = plot(.m(d, d + 4.34), .l(d, d + 2.54),
                           .q(d, d, d + 2.54, d), .l(d + 4.34, d))
        for i in 0..<4 {
            line(turn(bracket, Double(i) * 90), 1.78, 0.67)
        }
        let target = plot(.m(6.49, 11.42), .l(16.85, 6.95), .q(17.58, 6.66, 17.26, 7.4),
                          .l(12.9, 17.74), .q(12.5, 18.66, 12.15, 17.64), .l(11.03, 13.49),
                          .q(10.95, 13.16, 10.63, 13.07), .l(6.53, 12.1), .q(5.62, 11.82, 6.49, 11.42), .z)
        let arrow = turn(target, -16 * kick(0.1))
        fill(arrow, active ? 1 : 0.19 + 0.81 * max(0, h))
        line(arrow, 1.47)
    }

    private func bookmark() {
        let h = kick()
        let notch = 16.83 - 2.28 * kick(0.08)
        let end = 20.81 - 1.54 * h
        let ribbon = plot(.m(5.09, 5.67), .q(5.09, 2.63, 8.17, 2.63), .l(15.83, 2.63),
                          .q(18.91, 2.63, 18.91, 5.67), .l(18.91, end - 0.55),
                          .q(18.91, end + 1.14, 17.52, end + 0.22), .l(12.57, notch + 0.39),
                          .q(12, notch - 0.05, 11.43, notch + 0.39), .l(6.48, end + 0.22),
                          .q(5.09, end + 1.14, 5.09, end - 0.55), .z)
        fill(ribbon, active ? 1 : 0.055)
        line(ribbon, 1.94)
        line(plot(.m(9.66 - h, 7.13), .l(14.34 + h, 7.13)), 1.68, 1, active)
    }

    private func pin() {
        let h = kick()
        let y = 1.02 * h
        let marker = plot(.m(12, 18.52 - y), .c(11.27, 18.52 - y, 5.04, 12.94 - y, 5.04, 9.08 - y),
                          .c(5.04, 5.19 - y, 8.04, 2.27 - y, 12, 2.27 - y),
                          .c(15.96, 2.27 - y, 18.96, 5.19 - y, 18.96, 9.08 - y),
                          .c(18.96, 12.94 - y, 12.73, 18.52 - y, 12, 18.52 - y), .z)
        fill(marker, active ? 1 : 0.055)
        line(marker, 1.8)
        line(oval(12, 8.98 - y, 2.39 + 0.4 * kick(0.09)), 1.64, 1, active)
        fill(oval(12, 21.49, 4.24 - 1.42 * h, 0.96), 0.59 - 0.2 * h)
    }
}
