import DesignSystem
import SwiftUI

/// Shared social sign-in section used by both sign-in screens.
/// Contains the "OR" divider and Google Sign-In button.
struct SocialSignInSection: View {
    @Bindable var engine: AuthenticationEngine

    var body: some View {
        DividerWithLabel(label: "OR")

        Button {
            Task {
                guard let window = currentWindow() else { return }
                await engine.signInWithGoogle(window: window)
            }
        } label: {
            HStack(spacing: DesignSystem.Spacing.small) {
                Image(systemName: "g.circle.fill")
                    .font(.title2)
                Text("Sign in with Google")
            }
            .font(.headline)
            .bold()
            .foregroundStyle(.primary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, DesignSystem.Spacing.buttonVerticalCompact)
            .background(Color(.systemBackground))
            .clipShape(.rect(cornerRadius: DesignSystem.CornerRadius.small))
            .overlay(
                RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.small)
                    .stroke(Color(.systemGray4), lineWidth: 1),
            )
        }
    }

    private func currentWindow() -> UIWindow? {
        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene else {
            return nil
        }
        return scene.keyWindow
    }
}
