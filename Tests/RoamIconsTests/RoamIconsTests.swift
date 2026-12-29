import XCTest
import SwiftUI
@testable import RoamIcons

final class RoamIconsTests: XCTestCase {
    func testCatalog() throws {
        let symbols = RoamSymbol.allCases
        XCTAssertGreaterThanOrEqual(symbols.count, 213)
        XCTAssertEqual(Set(symbols.map(\.id)).count, symbols.count)
        XCTAssertEqual(Set(symbols.map { $0.id.lowercased() }).count, symbols.count)
        for symbol in symbols {
            XCTAssertFalse(symbol.title.isEmpty)
            XCTAssertFalse(symbol.category.isEmpty)
            XCTAssertEqual(try JSONDecoder().decode(RoamSymbol.self, from: JSONEncoder().encode(symbol)), symbol)
            XCTAssertTrue((0.25...0.5).contains(symbol.duration))
        }
    }

    func testMotionStartsAndEndsAtRest() {
        for icon in RoamSymbol.allCases {
            for selected in [false, true] {
                let rest = icon.layers(phase: 0, selected: selected)
                XCTAssertFalse(rest.isEmpty)
                for phase in [1.0, -1, 8, .nan, .infinity] {
                    let other = icon.layers(phase: phase, selected: selected)
                    XCTAssertEqual(other.count, rest.count)
                    for (a,b) in zip(rest, other) {
                        XCTAssertEqual(a.path, b.path, icon.id)
                        XCTAssertEqual(a.opacity, b.opacity, accuracy: 1e-8, icon.id)
                        XCTAssertEqual(a.width, b.width, accuracy: 1e-8, icon.id)
                        XCTAssertEqual(a.fill, b.fill, accuracy: 1e-8, icon.id)
                    }
                }
            }
        }
    }

    func testAllFramesFitTheTile() {
        for icon in RoamSymbol.allCases {
            XCTAssertTrue((0.75...1).contains(icon.artScale), icon.id)
            for selected in [false, true] {
                for step in 0...32 {
                    let phase = Double(step) / 32
                    var occupied = CGRect.null
                    for part in icon.layers(phase: phase, selected: selected) {
                        guard part.opacity > 0 else { continue }
                        let path = part.path.cgPath
                        if part.fill > 0 { occupied = occupied.union(path.boundingBoxOfPath) }
                        if part.width > 0 {
                            let stroke = path.copy(strokingWithWidth: part.width, lineCap: .round,
                                                   lineJoin: .round, miterLimit: 2)
                            occupied = occupied.union(stroke.boundingBoxOfPath)
                        }
                    }
                    XCTAssertFalse(occupied.isEmpty, icon.id)
                    let radius = max(abs(occupied.minX-12), abs(occupied.maxX-12),
                                     abs(occupied.minY-12), abs(occupied.maxY-12))
                    XCTAssertLessThanOrEqual(radius * icon.artScale, 11.8, "\(icon.id) @ \(phase)")
                }
            }
        }
    }

    func testEveryIconChangesDuringItsTap() {
        for icon in RoamSymbol.allCases {
            let start = icon.layers(phase: 0)
            let moves = [0.14, 0.32, 0.44, 0.53, 0.72].contains { progress in
                let frame = icon.layers(phase: progress)
                return zip(start, frame).contains { a, b in
                    a.path != b.path || a.opacity != b.opacity || a.width != b.width || a.fill != b.fill
                }
            }
            XCTAssertTrue(moves, icon.id)
        }
    }

    func testOriginalsAndDrawingIDsAreDistinct() {
        XCTAssertEqual(OriginalSymbol.allCases.count, 13)
        for symbol in RoamSymbol.allCases {
            XCTAssertEqual(symbol.shapes.isEmpty, OriginalSymbol(rawValue: symbol.id) != nil)
        }
    }
}
