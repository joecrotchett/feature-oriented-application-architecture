import AudioPlaybackCapabilityInterface
import CloudStorageCapabilityInterface
import DesignSystem
import MusicFeatureInterface
import SwiftUI
import TelemetryCapabilityInterface

/// Internal view for the MusicFeature. Thin view — engine holds all state and logic.
struct MusicView: View {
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
        _engine = State(initialValue: MusicEngine(audioClient: audioClient, nowPlayingService: nowPlayingService, errorReporter: errorReporter))
        self.errorReporter = errorReporter
        self.appLogger = appLogger
        self.cloudStorageClient = cloudStorageClient
        self.userId = userId
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: DesignSystem.Spacing.large) {
                Spacer()

                Button {
                    isPlayerPresented = true
                } label: {
                    NowPlayingHeader(engine: engine)
                }
                .buttonStyle(.plain)

                PlaybackStateIndicator(state: engine.playbackState)

                TransportControls(engine: engine, isPlayerPresented: $isPlayerPresented)

                if let errorMessage = engine.errorMessage {
                    ErrorMessageView(message: errorMessage)
                }

                Spacer()
            }
            .padding(DesignSystem.Spacing.medium)
            .navigationTitle("Music")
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
}

// MARK: - Now Playing Header

private struct NowPlayingHeader: View {
    let engine: MusicEngine

    var body: some View {
        VStack(spacing: DesignSystem.Spacing.medium) {
            if let albumArtURL = engine.albumArtURL {
                AsyncImage(url: albumArtURL) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    stationIcon
                }
                .frame(width: DesignSystem.IconSize.albumArt, height: DesignSystem.IconSize.albumArt)
                .clipShape(.rect(cornerRadius: DesignSystem.CornerRadius.large))
            } else {
                stationIcon
            }

            VStack(spacing: DesignSystem.Spacing.small) {
                Text(engine.stationName)
                    .font(.title2)
                    .bold()

                if let songTitle = engine.songTitle {
                    Text(songTitle)
                        .font(.headline)
                        .lineLimit(2)
                        .multilineTextAlignment(.center)
                }

                if let artistName = engine.artistName {
                    Text(artistName)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private var stationIcon: some View {
        Image(systemName: "radio")
            .font(.system(size: DesignSystem.IconSize.logo))
            .foregroundStyle(.secondary)
    }
}

// MARK: - Playback State Indicator

private struct PlaybackStateIndicator: View {
    let state: AudioPlaybackState

    var body: some View {
        HStack(spacing: DesignSystem.Spacing.small) {
            stateIcon
            Text(stateLabel)
                .font(.headline)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, DesignSystem.Spacing.small)
    }

    @ViewBuilder
    private var stateIcon: some View {
        switch state {
        case .idle:
            Image(systemName: "stop.circle")
                .foregroundStyle(.secondary)
        case .loading:
            ProgressView()
        case .playing:
            Image(systemName: "waveform")
                .foregroundStyle(.green)
                .symbolEffect(.variableColor.iterative)
        case .paused:
            Image(systemName: "pause.circle")
                .foregroundStyle(.orange)
        case .failed:
            Image(systemName: "exclamationmark.triangle")
                .foregroundStyle(.red)
        }
    }

    private var stateLabel: String {
        switch state {
        case .idle: "Stopped"
        case .loading: "Loading..."
        case .playing: "Playing"
        case .paused: "Paused"
        case .failed: "Error"
        }
    }
}

// MARK: - Transport Controls

private struct TransportControls: View {
    let engine: MusicEngine
    @Binding var isPlayerPresented: Bool

    var body: some View {
        HStack(spacing: DesignSystem.Spacing.large) {
            Button("Play", systemImage: "play.fill") {
                Task {
                    if engine.playbackState == .paused {
                        engine.resume()
                    } else {
                        await engine.play()
                    }
                    isPlayerPresented = true
                }
            }
            .disabled(!engine.canPlay)

            Button("Pause", systemImage: "pause.fill") {
                engine.pause()
            }
            .disabled(!engine.isPlaying)

            Button("Stop", systemImage: "stop.fill") {
                engine.stop()
            }
            .disabled(engine.playbackState == .idle)
        }
        .font(.title)
    }
}

// MARK: - Error Message

private struct ErrorMessageView: View {
    let message: String

    var body: some View {
        Text(message)
            .font(.callout)
            .foregroundStyle(.red)
            .padding(DesignSystem.Spacing.medium)
            .background(.red.opacity(0.1))
            .clipShape(.rect(cornerRadius: DesignSystem.CornerRadius.medium))
    }
}

// MARK: - Previews

#if canImport(MusicFeatureTestSupport)
    import MusicFeatureTestSupport

    #Preview("Idle") {
        MusicView(audioClient: FakeAudioPlaybackClient(), nowPlayingService: FakeNowPlayingService(), errorReporter: FakeErrorReporter(), appLogger: FakeAppLogger(), cloudStorageClient: FakeCloudStorageClient(), userId: "preview-user")
    }

    #Preview("Playing") {
        MusicView(audioClient: FakeAudioPlaybackClient(initialState: .playing), nowPlayingService: FakeNowPlayingService(), errorReporter: FakeErrorReporter(), appLogger: FakeAppLogger(), cloudStorageClient: FakeCloudStorageClient(), userId: "preview-user")
    }

    #Preview("Playing Without Metadata") {
        MusicView(audioClient: FakeAudioPlaybackClient(initialState: .playing), nowPlayingService: FakeNowPlayingService(result: nil), errorReporter: FakeErrorReporter(), appLogger: FakeAppLogger(), cloudStorageClient: FakeCloudStorageClient(), userId: "preview-user")
    }

    #Preview("Loading") {
        MusicView(audioClient: FakeAudioPlaybackClient(initialState: .loading), nowPlayingService: FakeNowPlayingService(), errorReporter: FakeErrorReporter(), appLogger: FakeAppLogger(), cloudStorageClient: FakeCloudStorageClient(), userId: "preview-user")
    }

    #Preview("Paused") {
        MusicView(audioClient: FakeAudioPlaybackClient(initialState: .paused), nowPlayingService: FakeNowPlayingService(), errorReporter: FakeErrorReporter(), appLogger: FakeAppLogger(), cloudStorageClient: FakeCloudStorageClient(), userId: "preview-user")
    }

    #Preview("Error") {
        MusicView(audioClient: FakeAudioPlaybackClient(initialState: .failed(.networkError("timeout"))), nowPlayingService: FakeNowPlayingService(), errorReporter: FakeErrorReporter(), appLogger: FakeAppLogger(), cloudStorageClient: FakeCloudStorageClient(), userId: "preview-user")
    }
#endif
