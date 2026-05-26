import DesignSystem
import SwiftUI

/// Reusable toolbar button for the fullscreen player footer pill.
struct PlayerToolbarButton: View {
    let title: String
    let systemImage: String
    var isDisabled: Bool = false
    var isActive: Bool = false
    let action: () -> Void

    var body: some View {
        Button {
            action()
        } label: {
            VStack(spacing: DesignSystem.Spacing.inlineText) {
                Image(systemName: systemImage)
                    .font(.title3)

                Text(title)
                    .font(.caption2)
                    .fontWeight(.medium)
            }
            .foregroundStyle(isDisabled ? AnyShapeStyle(.tertiary) : isActive ? AnyShapeStyle(DesignSystem.BrandColor.kLoveBlue) : AnyShapeStyle(.primary))
            .frame(maxWidth: .infinity)
        }
        .disabled(isDisabled)
    }
}

// MARK: - Previews

#Preview("Enabled") {
    HStack {
        PlayerToolbarButton(title: "Timer", systemImage: "timer") {}
        PlayerToolbarButton(title: "Lyrics", systemImage: "text.quote", isDisabled: true) {}
    }
    .padding()
}
