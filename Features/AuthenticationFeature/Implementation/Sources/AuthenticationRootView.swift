import AuthenticationCapabilityInterface
import SwiftUI

enum AuthDestination: Hashable {
    case signUp
    case forgotPassword
}

struct AuthenticationRootView: View {
    let onSkip: (() -> Void)?
    @State private var engine: AuthenticationEngine
    @State private var showSignIn = false

    init(
        authClient: any AuthenticationClient,
        userProfileRepository: any UserProfileRepository,
        onSkip: (() -> Void)?,
    ) {
        self.onSkip = onSkip
        _engine = State(
            initialValue: AuthenticationEngine(
                authClient: authClient,
                userProfileRepository: userProfileRepository,
            ),
        )
    }

    var body: some View {
        NavigationStack {
            WelcomeView(engine: engine, onSkip: onSkip, onSignIn: { showSignIn = true })
                .navigationDestination(for: AuthDestination.self) { destination in
                    switch destination {
                    case .signUp:
                        SignUpView(engine: engine)
                    case .forgotPassword:
                        ForgotPasswordView(engine: engine)
                    }
                }
        }
        .fullScreenCover(isPresented: $showSignIn) {
            NavigationStack {
                SignInEmailView(engine: engine)
                    .navigationDestination(for: AuthDestination.self) { destination in
                        switch destination {
                        case .signUp:
                            SignUpView(engine: engine)
                        case .forgotPassword:
                            ForgotPasswordView(engine: engine)
                        }
                    }
            }
        }
    }
}

#if canImport(AuthenticationFeatureTestSupport)
    import AuthenticationFeatureTestSupport

    #Preview {
        AuthenticationRootView(
            authClient: FakeAuthenticationClient(),
            userProfileRepository: FakeUserProfileRepository(),
            onSkip: {},
        )
    }
#endif
