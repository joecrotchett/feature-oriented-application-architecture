import DesignSystem
import SwiftUI

/// Top bar with dismiss chevron, station name, and share button.
struct PlayerHeader: View {
    let stationName: String

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        HStack {
            Button("Dismiss", systemImage: "chevron.down") {
                dismiss()
            }
            .labelStyle(.iconOnly)
            .bold()

            Spacer()

            Text(stationName)
                .font(.caption)
                .bold()
                .tracking(2)

            Spacer()

            Button("Share", systemImage: "square.and.arrow.up") {}
                .labelStyle(.iconOnly)
                .disabled(true)
        }
        .foregroundStyle(.primary)
        .padding(.horizontal, DesignSystem.Spacing.large)
        .padding(.top, DesignSystem.Spacing.section)
    }
}

// MARK: - Previews

#Preview("K-LOVE") {
    PlayerHeader(stationName: "K-LOVE")
}
