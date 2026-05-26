import DesignSystem
import SwiftUI

/// Password entry screen — second step of the two-screen sign-in flow.
/// Shows the pre-filled email as read-only and a password field with "Submit".
struct SignInPasswordView: View {
    @Bindable var engine: AuthenticationEngine

    var body: some View {
        ScrollView {
            VStack(spacing: DesignSystem.Spacing.extraLarge) {
                EMFBrandingHeader()

                VStack(spacing: DesignSystem.Spacing.small) {
                    Text("Sign In")
                        .font(.largeTitle)
                        .bold()

                    NavigationLink(value: AuthDestination.signUp) {
                        HStack(spacing: DesignSystem.Spacing.inlineText) {
                            Text("Don't have an account?")
                                .foregroundStyle(.secondary)
                            Text("Create an account")
                                .underline()
                        }
                        .font(.subheadline)
                        .foregroundStyle(.primary)
                    }
                }

                // Form
                VStack(alignment: .leading, spacing: DesignSystem.Spacing.medium) {
                    // Read-only email display
                    Text(engine.email)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.small)
                                .stroke(Color(.systemGray4), lineWidth: 1),
                        )
                        .foregroundStyle(.secondary)

                    SecureField("Password", text: $engine.password)
                        .textContentType(.password)
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.small)
                                .stroke(Color(.systemGray4), lineWidth: 1),
                        )

                    NavigationLink(value: AuthDestination.forgotPassword) {
                        Text("Forgot your password?")
                            .font(.subheadline)
                            .bold()
                            .underline()
                            .foregroundStyle(.primary)
                    }
                }

                ErrorBanner(message: engine.errorMessage)

                Button {
                    Task {
                        await engine.signIn()
                    }
                } label: {
                    Text("Submit")
                        .font(.headline)
                        .bold()
                        .foregroundStyle(Color(.systemBackground))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, DesignSystem.Spacing.buttonVertical)
                        .background(Color(.label))
                        .clipShape(.rect(cornerRadius: DesignSystem.CornerRadius.small))
                }
                .disabled(engine.isLoading || engine.password.isEmpty)
                .overlay {
                    if engine.isLoading {
                        ProgressView()
                    }
                }

                SocialSignInSection(engine: engine)
            }
            .padding(.horizontal, DesignSystem.Spacing.extraLarge)
            .padding(.bottom, DesignSystem.Spacing.extraLarge)
        }
        .scrollIndicators(.hidden)
    }
}

// MARK: - Previews

#if canImport(AuthenticationFeatureTestSupport)
    import AuthenticationFeatureTestSupport

    #Preview("Default") {
        NavigationStack {
            let engine = AuthenticationEngine(
                authClient: FakeAuthenticationClient(),
                userProfileRepository: FakeUserProfileRepository(),
            )
            SignInPasswordView(engine: engine)
                .onAppear { engine.email = "joe@greenvine.app" }
        }
    }

    #Preview("Sign In Error") {
        NavigationStack {
            let engine = AuthenticationEngine(
                authClient: FakeAuthenticationClient(shouldSucceed: false),
                userProfileRepository: FakeUserProfileRepository(),
            )
            SignInPasswordView(engine: engine)
                .onAppear {
                    engine.email = "joe@greenvine.app"
                    engine.errorMessage = "Incorrect password. Try again or reset your password."
                }
        }
    }

    #Preview("Loading") {
        NavigationStack {
            let engine = AuthenticationEngine(
                authClient: FakeAuthenticationClient(),
                userProfileRepository: FakeUserProfileRepository(),
            )
            SignInPasswordView(engine: engine)
                .onAppear {
                    engine.email = "joe@greenvine.app"
                    engine.isLoading = true
                }
        }
    }
#endif
