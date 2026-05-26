import DesignSystem
import MusicFeatureInterface
import SwiftUI
import TelemetryCapabilityInterface

/// Fullscreen player presented as a `.fullScreenCover` from MusicView.
/// Receives the shared `MusicEngine` for playback control and creates its own
/// `FullScreenPlayerEngine` for favorites and sleep timer state.
struct FullScreenPlayerView: View {
    let musicEngine: MusicEngine

    @State private var playerEngine: FullScreenPlayerEngine
    init(
        musicEngine: MusicEngine,
        favoriteSongRepository: any FavoriteSongRepository,
        appLogger: any AppLogger,
        errorReporter: any ErrorReporter,
        userId: String?,
    ) {
        self.musicEngine = musicEngine
        _playerEngine = State(
            initialValue: FullScreenPlayerEngine(
                musicEngine: musicEngine,
                favoriteSongRepository: favoriteSongRepository,
                appLogger: appLogger,
                errorReporter: errorReporter,
                userId: userId,
            ),
        )
    }

    var body: some View {
        VStack(spacing: 0) {
            PlayerHeader(stationName: musicEngine.stationName)

            Spacer()

            PlayerAlbumArtSection(musicEngine: musicEngine, playerEngine: playerEngine)

            Spacer()

            PlayerPlayButton(musicEngine: musicEngine)

            Spacer()

            PlayerToolbar(playerEngine: playerEngine)
        }
        .background(Color(.systemBackground))
        .ignoresSafeArea()
        .task {
            playerEngine.retainCurrentMetadata()
            await playerEngine.checkIfFavorite()
        }
        .onChange(of: musicEngine.songTitle) { _, _ in
            playerEngine.retainCurrentMetadata()
            Task {
                await playerEngine.checkIfFavorite()
            }
        }
        .onDisappear {
            playerEngine.tearDown()
        }
        .sheet(isPresented: $playerEngine.isTimerSheetPresented) {
            SleepTimerSheet(playerEngine: playerEngine)
                .presentationDetents([.medium])
        }
        .alert(
            "Favorite",
            isPresented: Binding(
                get: { playerEngine.favoriteAlertMessage != nil },
                set: { if !$0 { playerEngine.favoriteAlertMessage = nil } }
            )
        ) {
            Button("OK") {
                playerEngine.favoriteAlertMessage = nil
            }
        } message: {
            if let message = playerEngine.favoriteAlertMessage {
                Text(message)
            }
        }
    }
}

// MARK: - Previews

#if canImport(MusicFeatureTestSupport)
    import MusicFeatureTestSupport

    #Preview("Playing") {
        FullScreenPlayerView(
            musicEngine: {
                let e = MusicEngine(
                    audioClient: FakeAudioPlaybackClient(initialState: .playing),
                    nowPlayingService: FakeNowPlayingService(),
                    errorReporter: FakeErrorReporter(),
                )
                e.songTitle = "Stand In Your Love"
                e.artistName = "Josh Baldwin"
                return e
            }(),
            favoriteSongRepository: FakeFavoriteSongRepository(),
            appLogger: FakeAppLogger(),
            errorReporter: FakeErrorReporter(),
            userId: "user123",
        )
    }

    #Preview("Anonymous") {
        FullScreenPlayerView(
            musicEngine: {
                let e = MusicEngine(
                    audioClient: FakeAudioPlaybackClient(initialState: .playing),
                    nowPlayingService: FakeNowPlayingService(),
                    errorReporter: FakeErrorReporter(),
                )
                e.songTitle = "Forever"
                e.artistName = "Kari Jobe"
                return e
            }(),
            favoriteSongRepository: FakeFavoriteSongRepository(),
            appLogger: FakeAppLogger(),
            errorReporter: FakeErrorReporter(),
            userId: nil,
        )
    }
#endif
