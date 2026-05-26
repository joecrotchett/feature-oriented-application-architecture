import DesignSystem
import SwiftUI

/// Account creation screen.
struct SignUpView: View {
    @Bindable var engine: AuthenticationEngine
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(spacing: DesignSystem.Spacing.large) {
                EMFBrandingHeader()

                Text("Create Account")
                    .font(.title)
                    .bold()

                VStack(spacing: DesignSystem.Spacing.medium) {
                    TextField("Email", text: $engine.email)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                        .textFieldStyle(.roundedBorder)

                    SecureField("Password", text: $engine.password)
                        .textContentType(.newPassword)
                        .textFieldStyle(.roundedBorder)

                    SecureField("Confirm Password", text: $engine.confirmPassword)
                        .textContentType(.newPassword)
                        .textFieldStyle(.roundedBorder)
                }

                ErrorBanner(message: engine.errorMessage)

                Button("Sign Up") {
                    Task {
                        await engine.signUp()
                    }
                }
                .buttonStyle(.primary)
                .disabled(engine.isLoading || engine.email.isEmpty || engine.password.isEmpty || engine.confirmPassword.isEmpty)
                .overlay {
                    if engine.isLoading {
                        ProgressView()
                    }
                }

                Button {
                    dismiss()
                } label: {
                    HStack(spacing: DesignSystem.Spacing.inlineText) {
                        Text("Already have an account?")
                            .foregroundStyle(.secondary)
                        Text("Sign In")
                            .foregroundStyle(DesignSystem.BrandColor.kLoveBlue)
                            .underline()
                    }
                    .font(.subheadline)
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
            SignUpView(
                engine: AuthenticationEngine(
                    authClient: FakeAuthenticationClient(),
                    userProfileRepository: FakeUserProfileRepository(),
                ),
            )
        }
    }

    #Preview("Error") {
        NavigationStack {
            let engine = AuthenticationEngine(
                authClient: FakeAuthenticationClient(),
                userProfileRepository: FakeUserProfileRepository(),
            )
            SignUpView(engine: engine)
                .onAppear {
                    engine.errorMessage = "Passwords don't match. Please re-enter."
                }
        }
    }
#endif
