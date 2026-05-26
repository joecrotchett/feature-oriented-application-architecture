import AudioPlaybackCapabilityInterface
import AuthenticationFeatureTestSupport
import CloudStorageCapabilityInterface
import FeatureFlagCapabilityInterface
import Foundation
@testable import KLoveClone
import MusicFeatureInterface
import OnboardingFeatureTestSupport
import TelemetryCapabilityInterface
import Testing

/// Inline fakes for capability interfaces not covered by feature TestSupport.
private struct TestFeatureFlagClient: FeatureFlagClient {
    func fetchAndActivate() async throws {}
    func boolValue(for flag: FeatureFlag) -> Bool {
        flag.defaultValue
    }

    var flagChanges: AsyncStream<[FeatureFlag: Bool]> {
        AsyncStream { $0.yield([:]) }
    }
}

private struct TestErrorReporter: ErrorReporter {
    func capture(error _: any Error) {}
    func capture(message _: String) {}
    func setUser(id _: String?, email _: String?, username _: String?) {}
    func clearUser() {}
}

private struct TestAudioPlaybackClient: AudioPlaybackClient {
    func play(url _: URL) async {}
    func pause() {}
    func resume() {}
    func stop() {}
    var stateChanges: AsyncStream<AudioPlaybackState> {
        AsyncStream { $0.yield(.idle) }
    }

    func updateNowPlayingInfo(_: NowPlayingMetadata) async {}
    func clearNowPlayingInfo() {}
}

private struct TestNowPlayingService: NowPlayingService {
    func fetchNowPlaying() async throws -> NowPlayingInfo? {
        nil
    }
}

private struct TestCloudStorageClient: CloudStorageClient {
    func getDocument<T: Codable & Sendable>(collection _: String, documentId _: String, type _: T.Type) async throws -> T? {
        nil
    }

    func setDocument(_: some Codable & Sendable, collection _: String, documentId _: String) async throws {}
    func mergeDocument(_: some Codable & Sendable, collection _: String, documentId _: String) async throws {}
    func deleteDocument(collection _: String, documentId _: String) async throws {}
}

struct KLoveCloneTests {
    @Test("App target compiles and ContentView is accessible")
    func appTargetCompiles() {
        let view = ContentView(
            authClient: FakeAuthenticationClient(),
            userProfileRepository: FakeUserProfileRepository(),
            featureFlagClient: TestFeatureFlagClient(),
            audioClient: TestAudioPlaybackClient(),
            nowPlayingService: TestNowPlayingService(),
            logger: FakeAppLogger(),
            errorReporter: TestErrorReporter(),
            cloudStorageClient: TestCloudStorageClient(),
        )
        #expect(type(of: view) == ContentView.self)
    }
}
