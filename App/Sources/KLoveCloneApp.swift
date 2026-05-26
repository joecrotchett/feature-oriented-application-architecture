import AudioPlaybackCapability
import AuthenticationCapability
import AuthenticationFeature
import CloudStorageCapability
import FeatureFlagCapability
import FirebaseCore
import MusicFeature
import SwiftUI
import TelemetryCapability

/// App entry point. Configures SDKs, creates all concrete dependencies,
/// and passes them to `ContentView` as protocol-typed values.
/// Per FOAA, this is the only place concrete implementations are referenced.
@main
struct KLoveCloneApp: App {
    let authClient: any AuthenticationClient
    let userProfileRepository: any UserProfileRepository
    let featureFlagClient: any FeatureFlagClient
    let audioClient: any AudioPlaybackClient
    let nowPlayingService: any NowPlayingService
    let logger: any AppLogger
    let errorReporter: any ErrorReporter
    let cloudStorageClient: any CloudStorageClient

    init() {
        FirebaseApp.configure()
        SentryConfigurator.start()

        authClient = FirebaseAuthenticationClient()
        cloudStorageClient = FirebaseCloudStorageClient()
        userProfileRepository = CloudUserProfileRepository(storageClient: cloudStorageClient)
        logger = SentryAppLogger()
        featureFlagClient = FirebaseFeatureFlagClient()
        audioClient = AVPlayerAudioPlaybackClient()
        nowPlayingService = StaticNowPlayingService()
        errorReporter = SentryErrorReporter()
    }

    var body: some Scene {
        WindowGroup {
            ContentView(
                authClient: authClient,
                userProfileRepository: userProfileRepository,
                featureFlagClient: featureFlagClient,
                audioClient: audioClient,
                nowPlayingService: nowPlayingService,
                logger: logger,
                errorReporter: errorReporter,
                cloudStorageClient: cloudStorageClient,
            )
        }
    }
}
