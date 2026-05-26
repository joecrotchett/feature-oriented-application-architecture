import Foundation

/// Protocol defining the audio playback contract.
///
/// Features depend on this protocol, never on AVFoundation directly.
/// Supports HLS streaming and basic transport controls.
public protocol AudioPlaybackClient: Sendable {
    /// Start playing audio from the given URL (supports HLS .m3u8).
    func play(url: URL) async

    /// Pause the current playback.
    func pause()

    /// Resume playback from the paused position.
    func resume()

    /// Stop playback and reset the player.
    func stop()

    /// Observe playback state changes.
    var stateChanges: AsyncStream<AudioPlaybackState> { get }

    /// Update the system Now Playing info center with the given metadata.
    /// The implementation handles artwork downloading and MPNowPlayingInfoCenter updates.
    func updateNowPlayingInfo(_ metadata: NowPlayingMetadata) async

    /// Clear the system Now Playing info center.
    func clearNowPlayingInfo()
}
