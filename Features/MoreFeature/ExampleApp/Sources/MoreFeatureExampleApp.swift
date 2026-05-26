import AuthenticationFeatureTestSupport
import MoreFeature
import SwiftUI

@main
struct MoreFeatureExampleApp: App {
    var body: some Scene {
        WindowGroup {
            DefaultMoreFeatureFactory(
                authClient: FakeAuthenticationClient(),
            ).makeRootView()
        }
    }
}
