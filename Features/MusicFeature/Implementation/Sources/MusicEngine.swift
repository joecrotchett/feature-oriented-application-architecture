import AudioPlaybackCapabilityInterface
import Foundation
import MusicFeatureInterface
import Observation
import TelemetryCapabilityInterface

/// Manages music playback state and coordinates with the AudioPlaybackClient.
/// Follows the Engine pattern: @Observable @MainActor, injected capability interface.
@Observable
@MainActor
final class MusicEngine {
    var playbackState: AudioPlaybackState = .idle
    var errorMessage: String?

    // MARK: - Now Playing Metadata

    var songTitle: String?
    var artistName: String?
    var albumArtURL: URL?

    private let audioClient: any AudioPlaybackClient
    private let nowPlayingService: any NowPlayingService
    private let errorReporter: any ErrorReporter

    /// Royalty-free public HLS radio stream (free for personal and commercial use).
    private let streamURL = URL(string: "https://streams.radiomast.io/ref-128k-aaclc-stereo/hls.m3u8")!
    let stationName = "K-LOVE"

    init(
        audioClient: any AudioPlaybackClient,
        nowPlayingService: any NowPlayingService,
        errorReporter: any ErrorReporter,
    ) {
        self.audioClient = audioClient
        self.nowPlayingService = nowPlayingService
        self.errorReporter = errorReporter
    }

    func play() async {
        errorMessage = nil

        // Start playback first — MPNowPlayingInfoCenter requires an active audio session
        // with a playing player for the lock screen widget to appear
        await audioClient.play(url: streamURL)

        // Fetch metadata after playback starts so the Now Playing info center
        // has an active player to associate with
        await fetchNowPlayingMetadata()
    }

    /// Fetches metadata once and updates engine state. Silent on failure.
    /// Also pushes metadata to the system Now Playing info center for lock screen display.
    private func fetchNowPlayingMetadata() async {
        if let info = try? await nowPlayingService.fetchNowPlaying() {
            songTitle = info.songTitle
            artistName = info.artistName
            albumArtURL = info.albumArtURL

            // Push metadata to lock screen / Now Playing info center
            let metadata = NowPlayingMetadata(
                title: info.songTitle,
                artist: info.artistName,
                artworkURL: info.albumArtURL,
                isLiveStream: true,
            )
            await audioClient.updateNowPlayingInfo(metadata)
        }
    }

    func pause() {
        audioClient.pause()
    }

    func resume() {
        audioClient.resume()
    }

    func stop() {
        audioClient.stop()
        audioClient.clearNowPlayingInfo()
        errorMessage = nil
        songTitle = nil
        artistName = nil
        albumArtURL = nil
    }

    func observeState() async {
        for await state in audioClient.stateChanges {
            playbackState = state
            if case let .failed(error) = state {
                errorMessage = userMessage(for: error)
                // Only report non-network errors to Sentry — network errors are expected conditions
                if case .networkError = error {
                    // Log only, don't report to Sentry
                } else {
                    errorReporter.capture(error: error)
                }
            }
        }
    }

    /// Polls for metadata updates while playing. The initial fetch happens in `play()` —
    /// this loop handles subsequent song changes during continuous playback.
    func observeNowPlaying() async {
        while !Task.isCancelled {
            if isPlaying {
                await fetchNowPlayingMetadata()
                try? await Task.sleep(for: .seconds(15))
            } else {
                try? await Task.sleep(for: .seconds(1))
            }
        }
    }

    // MARK: - Computed State

    var isPlaying: Bool {
        playbackState == .playing
    }

    var isLoading: Bool {
        playbackState == .loading
    }

    var shouldShowMiniPlayer: Bool {
        switch playbackState {
        case .playing, .paused:
            true
        case .idle, .loading, .failed:
            false
        }
    }

    var canPlay: Bool {
        switch playbackState {
        case .idle, .paused, .failed:
            true
        case .loading, .playing:
            false
        }
    }

    // MARK: - Error Mapping

    private func userMessage(for error: AudioPlaybackError) -> String {
        switch error {
        case .playbackFailed:
            String(localized: "Playback failed. Please try again.", bundle: .module)
        case .invalidURL:
            String(localized: "The stream address is invalid.", bundle: .module)
        case .networkError:
            String(localized: "Connection problem. Check your internet and try again.", bundle: .module)
        case .unknown:
            String(localized: "Something went wrong. Please try again.", bundle: .module)
        }
    }
}
