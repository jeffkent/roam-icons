import SwiftUI

/// A template icon drawn using the current foreground style. Change the trigger to play it once.
///
/// The icon is decorative. Put the accessible label on the enclosing control or use a RoamIconButton.
public struct RoamIcon: View {
    public let symbol: RoamSymbol
    public let trigger: Int?
    public let isSelected: Bool
    public let progress: Double?
    public let animated: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Pass a progress value from 0 to 1 to drive the drawing from a gesture, instead of a tap counter.
    public init(_ symbol: RoamSymbol, trigger: Int? = nil, isSelected: Bool = false,
                progress: Double? = nil, animated: Bool = true) {
        self.symbol = symbol
        self.trigger = trigger
        self.isSelected = isSelected
        self.progress = progress
        self.animated = animated
    }

    public var body: some View {
        Group {
            if reduceMotion || !animated {
                drawing(0)
            } else if let progress {
                drawing(progress)
            } else if let trigger {
                KeyframeAnimator(initialValue: 0.0, trigger: trigger) { phase in
                    drawing(phase)
                } keyframes: { _ in
                    KeyframeTrack {
                        MoveKeyframe(0.0)
                        LinearKeyframe(1.0, duration: symbol.duration)
                    }
                }
            } else {
                drawing(0)
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }

    private func drawing(_ phase: Double) -> some View {
        Canvas { context, size in
            let scale = min(size.width, size.height) / 24 * symbol.artScale
            guard scale > 0 else { return }
            context.translateBy(x: size.width / 2, y: size.height / 2)
            context.scaleBy(x: scale, y: scale)
            context.translateBy(x: -12, y: -12)
            let parts = symbol.layers(phase: phase, selected: isSelected)
            if parts.contains(where: \.erases) {
                context.drawLayer { isolated in
                    for part in parts { part.draw(in: isolated) }
                }
            } else {
                for part in parts { part.draw(in: context) }
            }
        }
    }
}

/// Plays one motion per activation, including when the selected control is tapped again.
public struct RoamIconButton: View {
    private let symbol: RoamSymbol
    private let label: LocalizedStringKey
    private let size: CGFloat
    private let selected: Bool?
    private let action: () -> Void
    @State private var trigger = 0

    public init(_ symbol: RoamSymbol, label: LocalizedStringKey, size: CGFloat = 24,
                isSelected: Bool? = nil, action: @escaping () -> Void) {
        self.symbol = symbol
        self.label = label
        self.size = max(1, size)
        self.selected = isSelected
        self.action = action
    }

    public var body: some View {
        Button {
            trigger &+= 1
            action()
        } label: {
            RoamIcon(symbol, trigger: trigger, isSelected: selected == true)
                .frame(width: size, height: size)
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(label))
        .accessibilityAddTraits(selected == true ? .isSelected : [])
    }
}
