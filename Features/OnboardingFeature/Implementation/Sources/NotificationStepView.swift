import DesignSystem
import SwiftUI

/// Notification permission step — explains why push notifications are useful.
struct NotificationStepView: View {
    var body: some View {
        VStack(spacing: DesignSystem.Spacing.large) {
            ZStack {
                Circle()
                    .fill(Color(.secondarySystemBackground))
                    .frame(width: 192, height: 192) // One-off illustration dimension

                // Stylized phone with notification icon
                ZStack {
                    // Phone body
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color(white: 0.1))
                        .frame(width: 80, height: 128)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color(white: 0.2), lineWidth: 4),
                        )

                    VStack(spacing: 0) {
                        DesignSystem.BrandColor.kLoveBlue
                            .frame(height: 40)
                        Color.white
                    }
                    .frame(width: 72, height: 120)
                    .clipShape(.rect(cornerRadius: 12))

                    // Notification banner
                    RoundedRectangle(cornerRadius: 6)
                        .fill(.white)
                        .frame(width: 56, height: 24)
                        .shadow(radius: 4)
                        .overlay(
                            Capsule()
                                .fill(Color(white: 0.8))
                                .frame(width: 24, height: 4),
                        )
                }
            }
            .padding(.bottom, DesignSystem.Spacing.small)

            Text("Stay Updated!")
                .font(.title)
                .bold()

            Text("We are asking to send notifications for things like daily verses & prayers. You can change these any time in the app under your profile settings.")
                .font(.body)
                .foregroundStyle(.secondary)
                .lineSpacing(4)
        }
    }
}

#Preview {
    NotificationStepView()
        .padding(.horizontal, DesignSystem.Spacing.extraLarge)
        .multilineTextAlignment(.center)
}
