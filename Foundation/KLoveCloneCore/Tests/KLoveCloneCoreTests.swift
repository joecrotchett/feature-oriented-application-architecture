@testable import KLoveCloneCore
import Testing

@Test("Given KLoveCloneCore, then version is 1.0")
func kloveCloneCoreVersion() {
    #expect(KLoveCloneCore.version == "1.0")
}

@Test("Given AppConstants, then defaultAnimationDuration is 0.3")
func appConstantsAnimationDuration() {
    #expect(AppConstants.defaultAnimationDuration == 0.3)
}

@Test("Given AppConstants, then bundleIDPrefix matches app bundle")
func appConstantsBundleIDPrefix() {
    #expect(AppConstants.bundleIDPrefix == "app.fatbaby.dev")
}
