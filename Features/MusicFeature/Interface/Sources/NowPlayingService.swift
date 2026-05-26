import Foundation

/// Metadata about the currently playing track.
public struct NowPlayingInfo: Sendable, Equatable {
    public let songTitle: String
    public let artistName: String
    public let albumArtURL: URL?

    public init(songTitle: String, artistName: String, albumArtURL: URL? = nil) {
        self.songTitle = songTitle
        self.artistName = artistName
        self.albumArtURL = albumArtURL
    }
}

/// Fetches "now playing" metadata for a radio station.
/// Features depend on this protocol; concrete implementations live in Implementation.
public protocol NowPlayingService: Sendable {
    /// Fetches the current track metadata. Returns nil if no data is available.
    func fetchNowPlaying() async throws -> NowPlayingInfo?
}
