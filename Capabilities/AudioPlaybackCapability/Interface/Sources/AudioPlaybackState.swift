import Foundation

/// Represents the current state of audio playback.
/// Used by features to observe and react to player state changes.
public enum AudioPlaybackState: Sendable, Equatable {
    case idle
    case loading
    case playing
    case paused
    case failed(AudioPlaybackError)
}
