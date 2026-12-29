import SwiftUI

enum Segment {
    case m(Double, Double)
    case l(Double, Double)
    case q(Double, Double, Double, Double)
    case c(Double, Double, Double, Double, Double, Double)
    case e(Double, Double, Double, Double)
    case r(Double, Double, Double, Double, Double)
    case z
}

func plot(_ segments: Segment...) -> Path {
    var path = Path()
    for segment in segments {
        switch segment {
        case let .m(x, y): path.move(to: CGPoint(x: x, y: y))
        case let .l(x, y): path.addLine(to: CGPoint(x: x, y: y))
        case let .q(a, b, x, y): path.addQuadCurve(to: CGPoint(x: x, y: y), control: CGPoint(x: a, y: b))
        case let .c(a, b, c, d, x, y):
            path.addCurve(to: CGPoint(x: x, y: y), control1: CGPoint(x: a, y: b), control2: CGPoint(x: c, y: d))
        case let .e(x, y, rx, ry): path.addPath(oval(x, y, rx, ry))
        case let .r(x, y, w, h, radius):
            path.addRoundedRect(in: CGRect(x: x, y: y, width: w, height: h),
                                cornerSize: CGSize(width: radius, height: radius))
        case .z: path.closeSubpath()
        }
    }
    return path
}

func oval(_ x: Double, _ y: Double, _ rx: Double, _ ry: Double? = nil) -> Path {
    let h = ry ?? rx
    return Path(ellipseIn: CGRect(x: x - rx, y: y - h, width: rx * 2, height: h * 2))
}
