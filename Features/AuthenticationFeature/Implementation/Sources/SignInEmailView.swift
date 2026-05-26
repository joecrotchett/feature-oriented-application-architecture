import DesignSystem
import SwiftUI

/// Email entry screen — first step of the two-screen sign-in flow.
/// Presented as a fullscreen modal from the welcome screen.
struct SignInEmailView: View {
    @Bindable var engine: AuthenticationEngine
    @State private var showPasswordScreen = false
    @Environment(\.dismiss) private var dismiss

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
                    TextField("Email", text: $engine.email)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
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
                    if engine.validateEmail() {
                        showPasswordScreen = true
                    }
                } label: {
                    Text("Next")
                        .font(.headline)
                        .bold()
                        .foregroundStyle(Color(.systemBackground))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, DesignSystem.Spacing.buttonVertical)
                        .background(Color(.label))
                        .clipShape(.rect(cornerRadius: DesignSystem.CornerRadius.small))
                }
                .disabled(engine.isLoading || engine.email.isEmpty)

                SocialSignInSection(engine: engine)
            }
            .padding(.horizontal, DesignSystem.Spacing.extraLarge)
            .padding(.bottom, DesignSystem.Spacing.extraLarge)
        }
        .scrollIndicators(.hidden)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .fontWeight(.medium)
                        .frame(width: 40, height: 40)
                        .background(Color(.secondarySystemBackground))
                        .clipShape(.circle)
                }
                .foregroundStyle(.primary)
            }
        }
        .navigationDestination(isPresented: $showPasswordScreen) {
            SignInPasswordView(engine: engine)
        }
    }
}

// MARK: - EMF Branding Header

/// Text-based EMF branding header for sign-in/sign-up screens.
struct EMFBrandingHeader: View {
    var body: some View {
        VStack(spacing: DesignSystem.Spacing.small) {
            HStack(spacing: DesignSystem.Spacing.medium) {
                Text("Air1")
                    .font(.headline)
                    .foregroundStyle(.purple)

                Text("K-LOVE")
                    .font(.headline)
                    .bold()
                    .foregroundStyle(DesignSystem.BrandColor.kLoveBlue)

                Text("accessmore")
                    .font(.headline)
                    .foregroundStyle(.orange)
            }

            Rectangle()
                .frame(height: 1)
                .foregroundStyle(.secondary.opacity(0.3))

            Text("EDUCATIONAL MEDIA FOUNDATION")
                .font(.caption2)
                .tracking(2)
                .foregroundStyle(.secondary)
        }
        .padding(.top, DesignSystem.Spacing.large)
    }
}

// MARK: - Divider With Label

struct DividerWithLabel: View {
    let label: String

    var body: some View {
        HStack {
            Rectangle()
                .frame(height: 1)
                .foregroundStyle(.secondary)
            Text(label)
                .font(.caption)
                .bold()
                .foregroundStyle(.secondary)
                .padding(.horizontal, DesignSystem.Spacing.small)
            Rectangle()
                .frame(height: 1)
                .foregroundStyle(.secondary)
        }
    }
}

// MARK: - Previews

#if canImport(AuthenticationFeatureTestSupport)
    import AuthenticationFeatureTestSupport

    #Preview("Default") {
        NavigationStack {
            SignInEmailView(
                engine: AuthenticationEngine(
                    authClient: FakeAuthenticationClient(),
                    userProfileRepository: FakeUserProfileRepository(),
                ),
            )
        }
    }

    #Preview("Email Validation Error") {
        NavigationStack {
            let engine = AuthenticationEngine(
                authClient: FakeAuthenticationClient(),
                userProfileRepository: FakeUserProfileRepository(),
            )
            SignInEmailView(engine: engine)
                .onAppear {
                    engine.errorMessage = "Please enter a valid email address."
                }
        }
    }
#endif
