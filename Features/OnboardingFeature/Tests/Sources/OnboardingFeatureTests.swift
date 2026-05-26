@testable import OnboardingFeatureInterface
import Testing

@Test("OnboardingFeature version is set")
func onboardingFeatureVersion() {
    #expect(OnboardingFeature.version == "1.0")
}
