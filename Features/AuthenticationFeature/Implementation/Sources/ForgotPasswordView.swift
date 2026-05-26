import DesignSystem
import SwiftUI

/// Password reset screen.
struct ForgotPasswordView: View {
    @Bindable var engine: AuthenticationEngine

    var body: some View {
        ScrollView {
            VStack(spacing: DesignSystem.Spacing.large) {
                EMFBrandingHeader()

                Text("Reset Password")
                    .font(.title)
                    .bold()

                Text("Enter your email address and we'll send you a link to reset your password.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                TextField("Email", text: $engine.email)
                    .textContentType(.emailAddress)
                    .keyboardType(.emailAddress)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                    .textFieldStyle(.roundedBorder)

                ErrorBanner(message: engine.errorMessage)

                if engine.passwordResetSent {
                    Text("A password reset link has been sent to your email.")
                        .foregroundStyle(DesignSystem.BrandColor.kLoveBlue)
                        .font(.callout)
                        .multilineTextAlignment(.center)
                }

                Button("Send Reset Link") {
                    Task {
                        await engine.sendPasswordReset()
                    }
                }
                .buttonStyle(.primary)
                .disabled(engine.isLoading || engine.email.isEmpty)
                .overlay {
                    if engine.isLoading {
                        ProgressView()
                    }
                }
            }
            .padding(DesignSystem.Spacing.large)
        }
        .scrollIndicators(.hidden)
    }
}

// MARK: - Previews

#if canImport(AuthenticationFeatureTestSupport)
    import AuthenticationFeatureTestSupport

    #Preview("Default") {
        NavigationStack {
            ForgotPasswordView(
                engine: AuthenticationEngine(
                    authClient: FakeAuthenticationClient(),
                    userProfileRepository: FakeUserProfileRepository(),
                ),
            )
        }
    }

    #Preview("Reset Sent") {
        NavigationStack {
            let engine = AuthenticationEngine(
                authClient: FakeAuthenticationClient(),
                userProfileRepository: FakeUserProfileRepository(),
            )
            ForgotPasswordView(engine: engine)
                .onAppear { engine.passwordResetSent = true }
        }
    }

    #Preview("Error") {
        NavigationStack {
            let engine = AuthenticationEngine(
                authClient: FakeAuthenticationClient(),
                userProfileRepository: FakeUserProfileRepository(),
            )
            ForgotPasswordView(engine: engine)
                .onAppear { engine.errorMessage = "No account found with this email. Check the address or sign up." }
        }
    }
#endif
