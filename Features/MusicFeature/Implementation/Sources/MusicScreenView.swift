import AudioPlaybackCapabilityInterface
import CloudStorageCapabilityInterface
import DesignSystem
import MusicFeatureInterface
import SwiftUI
import TelemetryCapabilityInterface

/// New music screen matching the design comp — blue K-LOVE header, hero artist card, floating play button.
/// Replaces the temporary MusicView as the feature's root view.
struct MusicScreenView: View {
    @State private var engine: MusicEngine
    @State private var isPlayerPresented = false

    private let errorReporter: any ErrorReporter
    private let appLogger: any AppLogger
    private let cloudStorageClient: any CloudStorageClient
    private let userId: String?

    init(
        audioClient: any AudioPlaybackClient,
        nowPlayingService: any NowPlayingService,
        errorReporter: any ErrorReporter,
        appLogger: any AppLogger,
        cloudStorageClient: any CloudStorageClient,
        userId: String?,
    ) {
        _engine = State(initialValue: MusicEngine(
            audioClient: audioClient,
            nowPlayingService: nowPlayingService,
            errorReporter: errorReporter,
        ))
        self.errorReporter = errorReporter
        self.appLogger = appLogger
        self.cloudStorageClient = cloudStorageClient
        self.userId = userId
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                MusicHeaderBar()
                MusicHeroCard(engine: engine)
            }

            if let errorMessage = engine.errorMessage {
                ErrorBanner(message: errorMessage)
                    .padding(.horizontal, DesignSystem.Spacing.medium)
                    .padding(.top, DesignSystem.Spacing.medium)
            }
        }
        .scrollIndicators(.hidden)
        .safeAreaInset(edge: .bottom) {
            MiniPlayerBar(engine: engine, isPlayerPresented: $isPlayerPresented)
                .animation(.spring(response: 0.4, dampingFraction: 0.8), value: engine.shouldShowMiniPlayer)
        }
        .background(Color(.systemBackground))
        .ignoresSafeArea(edges: .top)
        .task {
            await engine.observeState()
        }
        .task {
            await engine.observeNowPlaying()
        }
        .fullScreenCover(isPresented: $isPlayerPresented) {
            FullScreenPlayerView(
                musicEngine: engine,
                favoriteSongRepository: CloudFavoriteSongRepository(storageClient: cloudStorageClient),
                appLogger: appLogger,
                errorReporter: errorReporter,
                userId: userId,
            )
        }
    }
}

// MARK: - Previews

#if canImport(MusicFeatureTestSupport)
    import MusicFeatureTestSupport

    #Preview("Idle") {
        MusicScreenView(
            audioClient: FakeAudioPlaybackClient(),
            nowPlayingService: FakeNowPlayingService(),
            errorReporter: FakeErrorReporter(),
            appLogger: FakeAppLogger(),
            cloudStorageClient: FakeCloudStorageClient(),
            userId: "preview-user",
        )
    }

    #Preview("Playing") {
        MusicScreenView(
            audioClient: FakeAudioPlaybackClient(initialState: .playing),
            nowPlayingService: FakeNowPlayingService(),
            errorReporter: FakeErrorReporter(),
            appLogger: FakeAppLogger(),
            cloudStorageClient: FakeCloudStorageClient(),
            userId: "preview-user",
        )
    }
#endif
