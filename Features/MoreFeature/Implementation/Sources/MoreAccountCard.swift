import AuthenticationCapabilityInterface
import DesignSystem
import SwiftUI

/// Card displaying user account information (name and email).
struct MoreAccountCard: View {
    let user: AuthUser

    var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.small) {
            if let name = user.displayName {
                Text(name)
                    .font(.title)
                    .bold()
                    .foregroundStyle(.primary)
            }
            if let email = user.email {
                Text(email)
                    .font(.body)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(DesignSystem.Spacing.large)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(DesignSystem.SurfaceColor.card)
        .clipShape(.rect(cornerRadius: DesignSystem.CornerRadius.card))
        .shadow(color: .black.opacity(0.05), radius: 10, y: 5)
    }
}

// MARK: - Previews

#Preview("Full Info") {
    MoreAccountCard(
        user: AuthUser(id: "1", email: "joe@example.com", displayName: "Joe Crotchett", isEmailVerified: true),
    )
    .padding()
    .background(DesignSystem.SurfaceColor.screenBackground)
}

#Preview("Email Only") {
    MoreAccountCard(
        user: AuthUser(id: "1", email: "joe@example.com", displayName: nil, isEmailVerified: true),
    )
    .padding()
    .background(DesignSystem.SurfaceColor.screenBackground)
}
