import Foundation

/// Errors that can occur during audio playback operations.
public enum AudioPlaybackError: Error, Sendable, Equatable {
    case playbackFailed(String)
    case invalidURL
    case networkError(String)
    case unknown(String)
}
