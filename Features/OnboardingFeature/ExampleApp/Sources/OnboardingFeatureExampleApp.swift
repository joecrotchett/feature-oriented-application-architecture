import AuthenticationFeatureTestSupport
import OnboardingFeature
import OnboardingFeatureTestSupport
import SwiftUI

@main
struct OnboardingFeatureExampleApp: App {
    var body: some Scene {
        WindowGroup {
            DefaultOnboardingFeatureFactory(
                userProfileRepository: FakeUserProfileRepository(),
                logger: FakeAppLogger(),
                errorReporter: FakeErrorReporter(),
                userId: "example-user",
                onComplete: {},
            ).makeRootView()
        }
    }
}
