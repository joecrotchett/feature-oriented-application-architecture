import DesignSystem
import SwiftUI

/// K-LOVE header bar with station branding and "More Stations" button on branded blue background.
struct MusicHeaderBar: View {
    var body: some View {
        HStack {
            DesignSystem.BrandImage.kLoveLogoWhite
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(height: DesignSystem.IconSize.brandLogo / 2)
                .accessibilityLabel("K-LOVE")

            Spacer()

            Button("More Stations", systemImage: "chevron.down") {
                // Placeholder — station selector not yet implemented
            }
            .font(.subheadline.weight(.medium))
            .foregroundStyle(.primary)
            .padding(.horizontal, DesignSystem.Spacing.medium)
            .padding(.vertical, DesignSystem.Spacing.small)
            .background(Color(.systemBackground).opacity(0.9))
            .clipShape(.capsule)
        }
        .padding(.horizontal, DesignSystem.Spacing.medium)
        .padding(.top, 52) // Safe area + breathing room for status bar
        .padding(.bottom, DesignSystem.Spacing.large) // Space for hero card overlap
        .background(DesignSystem.BrandColor.kLoveBlue)
    }
}

#Preview {
    MusicHeaderBar()
}
