import MusicFeature
import MusicFeatureTestSupport
import SwiftUI

@main
struct MusicFeatureExampleApp: App {
    var body: some Scene {
        WindowGroup {
            DefaultMusicFeatureFactory(
                audioClient: FakeAudioPlaybackClient(),
                nowPlayingService: FakeNowPlayingService(),
                errorReporter: FakeErrorReporter(),
                appLogger: FakeAppLogger(),
                cloudStorageClient: FakeCloudStorageClient(),
                userId: "example-user",
            ).makeRootView()
        }
    }
}
