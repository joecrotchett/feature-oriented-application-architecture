import AuthenticationFeature
import AuthenticationFeatureTestSupport
import SwiftUI

@main
struct AuthenticationFeatureExampleApp: App {
    var body: some Scene {
        WindowGroup {
            DefaultAuthenticationFeatureFactory(
                authClient: FakeAuthenticationClient(),
                userProfileRepository: FakeUserProfileRepository(),
                onSkip: {},
            ).makeRootView()
        }
    }
}
