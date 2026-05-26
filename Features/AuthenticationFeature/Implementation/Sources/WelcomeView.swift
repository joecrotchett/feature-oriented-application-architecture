import DesignSystem
import SwiftUI

/// The landing screen for the authentication flow.
/// Provides options to create an account, sign in, or skip.
struct WelcomeView: View {
    @Bindable var engine: AuthenticationEngine
    let onSkip: (() -> Void)?
    let onSignIn: () -> Void
    @State private var isAnimating = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            KLoveLogoView()
                .scaleEffect(isAnimating ? 1.0 : 0.8)
                .opacity(isAnimating ? 1.0 : 0.0)

            Spacer()

            VStack(spacing: DesignSystem.Spacing.medium) {
                NavigationLink(value: AuthDestination.signUp) {
                    Text("Create an account")
                        .font(.headline)
                        .bold()
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, DesignSystem.Spacing.buttonVertical)
                        .background(DesignSystem.BrandColor.kLoveBlue)
                        .clipShape(.capsule)
                        .shadow(color: .black.opacity(0.15), radius: 10, x: 0, y: 5)
                }

                Button {
                    onSignIn()
                } label: {
                    Text("Sign in")
                        .font(.headline)
                        .bold()
                        .foregroundStyle(.primary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, DesignSystem.Spacing.buttonVertical)
                        .background(Color(.secondarySystemBackground))
                        .clipShape(.capsule)
                }

                if let onSkip {
                    Button {
                        onSkip()
                    } label: {
                        Text("Skip")
                            .font(.headline)
                            .bold()
                            .foregroundStyle(DesignSystem.BrandColor.kLoveBlue)
                            .padding(.vertical, DesignSystem.Spacing.small)
                    }
                }

                LegalFooterView()
                    .padding(.top, DesignSystem.Spacing.small)
            }
            .padding(.horizontal, DesignSystem.Spacing.extraLarge)
            .padding(.bottom, DesignSystem.Spacing.section)
        }
        .background(Color(.systemBackground))
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
                isAnimating = true
            }
        }
    }
}

// MARK: - K-LOVE Logo

/// K-LOVE brand logo from the DesignSystem asset catalog.
struct KLoveLogoView: View {
    var body: some View {
        DesignSystem.BrandImage.kLoveLogo
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(height: DesignSystem.IconSize.brandLogo)
            .accessibilityLabel("K-LOVE")
    }
}

// MARK: - Legal Footer

/// Terms of Use and Privacy Policy links.
struct LegalFooterView: View {
    private let termsURL = URL(string: "https://account.emfmedia.com/policies/terms-of-use")!
    private let privacyURL = URL(string: "https://account.emfmedia.com/policies/privacy-policy")!

    var body: some View {
        HStack(spacing: 0) {
            Text("By using this app you agree to our ")
                +
                Text("[Terms of Use](\(termsURL.absoluteString))")
                .foregroundStyle(DesignSystem.BrandColor.kLoveBlue)
                +
                Text(" and our ")
                +
                Text("[Privacy Policy](\(privacyURL.absoluteString))")
                .foregroundStyle(DesignSystem.BrandColor.kLoveBlue)
        }
        .font(.caption2)
        .foregroundStyle(.secondary)
        .multilineTextAlignment(.center)
        .lineSpacing(4)
        .padding(.horizontal, DesignSystem.Spacing.large)
    }
}

// MARK: - Previews

#if canImport(AuthenticationFeatureTestSupport)
    import AuthenticationFeatureTestSupport

    #Preview {
        NavigationStack {
            WelcomeView(
                engine: AuthenticationEngine(
                    authClient: FakeAuthenticationClient(),
                    userProfileRepository: FakeUserProfileRepository(),
                ),
                onSkip: {},
                onSignIn: {},
            )
        }
    }
#endif
