import Foundation

/// Metadata to display on the system's Now Playing info center (lock screen, Control Center).
///
/// This is a capability-level type — features create it from their own metadata models.
/// Separate from `NowPlayingInfo` (MusicFeatureInterface) which is the feature-level model.
public struct NowPlayingMetadata: Sendable, Equatable {
    public let title: String
    public let artist: String
    public let artworkURL: URL?
    public let isLiveStream: Bool

    public init(
        title: String,
        artist: String,
        artworkURL: URL? = nil,
        isLiveStream: Bool = false,
    ) {
        self.title = title
        self.artist = artist
        self.artworkURL = artworkURL
        self.isLiveStream = isLiveStream
    }
}
