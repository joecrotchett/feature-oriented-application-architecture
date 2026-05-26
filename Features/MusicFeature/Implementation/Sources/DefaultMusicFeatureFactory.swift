import AudioPlaybackCapabilityInterface
import CloudStorageCapabilityInterface
@_exported import MusicFeatureInterface
import SwiftUI
import TelemetryCapabilityInterface

/// Composition root for MusicFeature. Dependencies are injected by the App layer.
public struct DefaultMusicFeatureFactory: MusicFeatureFactory {
    private let audioClient: any AudioPlaybackClient
    private let nowPlayingService: any NowPlayingService
    private let errorReporter: any ErrorReporter
    private let appLogger: any AppLogger
    private let cloudStorageClient: any CloudStorageClient
    private let userId: String?

    public init(
        audioClient: any AudioPlaybackClient,
        nowPlayingService: any NowPlayingService,
        errorReporter: any ErrorReporter,
        appLogger: any AppLogger,
        cloudStorageClient: any CloudStorageClient,
        userId: String?,
    ) {
        self.audioClient = audioClient
        self.nowPlayingService = nowPlayingService
        self.errorReporter = errorReporter
        self.appLogger = appLogger
        self.cloudStorageClient = cloudStorageClient
        self.userId = userId
    }

    public func makeRootView() -> AnyView {
        AnyView(MusicScreenView(audioClient: audioClient, nowPlayingService: nowPlayingService, errorReporter: errorReporter, appLogger: appLogger, cloudStorageClient: cloudStorageClient, userId: userId))
    }
}
