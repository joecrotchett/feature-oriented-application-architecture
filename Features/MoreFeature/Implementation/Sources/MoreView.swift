import AuthenticationCapabilityInterface
import DesignSystem
import SwiftUI

/// Account screen for the More tab — shows user info and sign-out, or sign-in for anonymous users.
struct MoreView: View {
    @State private var engine: MoreEngine
    private let onSignIn: (() -> Void)?

    init(authClient: any AuthenticationClient, onSignIn: (() -> Void)? = nil) {
        _engine = State(initialValue: MoreEngine(authClient: authClient))
        self.onSignIn = onSignIn
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                MoreHeaderView()

                VStack(spacing: DesignSystem.Spacing.large) {
                    if let user = engine.user {
                        MoreAccountCard(user: user)

                        MoreActionRow(icon: "rectangle.portrait.and.arrow.right.fill", label: "Sign Out") {
                            engine.signOut()
                        }
                    } else {
                        MoreActionRow(icon: "person.fill", label: "Sign In") {
                            onSignIn?()
                        }
                    }
                }
                .padding(.horizontal, DesignSystem.Spacing.medium)
                .offset(y: -DesignSystem.Spacing.large)
            }
        }
        .scrollIndicators(.hidden)
        .background(DesignSystem.SurfaceColor.screenBackground)
        .ignoresSafeArea(edges: .top)
    }
}

// MARK: - Previews

#if canImport(AuthenticationFeatureTestSupport)
    import AuthenticationFeatureTestSupport

    #Preview("Signed In") {
        MoreView(authClient: {
            let client = FakeAuthenticationClient()
            Task { try? await client.signIn(email: "", password: "") }
            return client
        }())
    }

    #Preview("Not Signed In") {
        MoreView(authClient: FakeAuthenticationClient())
    }
#endif
