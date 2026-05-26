import AudioPlaybackCapabilityInterface
import Foundation

/// Fake conformance of `AudioPlaybackClient` for SwiftUI previews, ExampleApps, and tests.
/// Depends only on AudioPlaybackCapabilityInterface — never on AVFoundation.
public final class FakeAudioPlaybackClient: AudioPlaybackClient, @unchecked Sendable {
    public var shouldSucceed: Bool
    public var initialState: AudioPlaybackState
    public var playDelay: Duration

    /// The most recent URL passed to `play(url:)` — used by tests to verify routing.
    public var lastPlayedURL: URL?

    private var continuation: AsyncStream<AudioPlaybackState>.Continuation?

    public init(
        shouldSucceed: Bool = true,
        initialState: AudioPlaybackState = .idle,
        playDelay: Duration = .milliseconds(300),
    ) {
        self.shouldSucceed = shouldSucceed
        self.initialState = initialState
        self.playDelay = playDelay
    }

    public var stateChanges: AsyncStream<AudioPlaybackState> {
        let (stream, continuation) = AsyncStream<AudioPlaybackState>.makeStream()
        self.continuation = continuation
        continuation.yield(initialState)
        return stream
    }

    public func play(url: URL) async {
        lastPlayedURL = url
        continuation?.yield(.loading)
        try? await Task.sleep(for: playDelay)
        if shouldSucceed {
            continuation?.yield(.playing)
        } else {
            continuation?.yield(.failed(.playbackFailed("Fake playback failure")))
        }
    }

    public func pause() {
        continuation?.yield(.paused)
    }

    public func resume() {
        continuation?.yield(.playing)
    }

    public func stop() {
        continuation?.yield(.idle)
    }

    // MARK: - Now Playing Info Center

    public var lastUpdatedMetadata: NowPlayingMetadata?
    public var updateNowPlayingInfoCallCount = 0
    public var clearNowPlayingInfoCallCount = 0

    public func updateNowPlayingInfo(_ metadata: NowPlayingMetadata) async {
        lastUpdatedMetadata = metadata
        updateNowPlayingInfoCallCount += 1
    }

    public func clearNowPlayingInfo() {
        lastUpdatedMetadata = nil
        clearNowPlayingInfoCallCount += 1
    }
}
