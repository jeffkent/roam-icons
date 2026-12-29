import SwiftUI
import RoamIcons

/// Add this view to an iOS 17 or macOS 14 app that links RoamIcons.
struct IconDemo: View {
    @State private var saved = false
    @State private var launches = 0
    @State private var phase = 0.0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 24) {
            HStack(spacing: 16) {
                RoamIconButton(.bookmark, label: "Save place", size: 32, isSelected: saved) {
                    saved.toggle()
                }
                .foregroundStyle(saved ? Color.indigo : .primary)

                Button {
                    launches += 1
                } label: {
                    HStack {
                        RoamIcon(.airplane, trigger: launches)
                            .frame(width: 30, height: 30)
                        Text("Take off")
                    }
                    .frame(minHeight: 44)
                }
                .buttonStyle(.bordered)
            }

            RoamIcon(.map, progress: phase)
                .foregroundStyle(.indigo)
                .frame(width: 96, height: 96)

            if reduceMotion {
                Text("Reduce Motion is on. The map stays still.")
                    .foregroundStyle(.secondary)
            } else {
                Slider(value: $phase, in: 0...1)
                    .accessibilityLabel("Map animation progress")
            }
        }
        .frame(maxWidth: 320)
        .padding(24)
    }
}
