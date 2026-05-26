import DesignSystem
import SwiftUI

/// Styled action row displayed as a standalone card with icon, label, and chevron.
struct MoreActionRow: View {
    let icon: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button {
            action()
        } label: {
            HStack(spacing: DesignSystem.Spacing.medium) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(DesignSystem.BrandColor.kLoveBlue)
                    .frame(width: DesignSystem.Spacing.large)

                Text(label)
                    .font(.body.weight(.medium))
                    .foregroundStyle(.primary)

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption)
                    .bold()
                    .foregroundStyle(.tertiary)
            }
            .padding(.vertical, DesignSystem.Spacing.medium)
            .padding(.horizontal, 20)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .background(DesignSystem.SurfaceColor.card)
        .clipShape(.rect(cornerRadius: DesignSystem.CornerRadius.card))
        .shadow(color: .black.opacity(0.05), radius: 5, y: 2)
    }
}

#Preview("Sign Out") {
    MoreActionRow(icon: "rectangle.portrait.and.arrow.right.fill", label: "Sign Out", action: {})
        .padding()
        .background(DesignSystem.SurfaceColor.screenBackground)
}

#Preview("Sign In") {
    MoreActionRow(icon: "person.fill", label: "Sign In", action: {})
        .padding()
        .background(DesignSystem.SurfaceColor.screenBackground)
}
