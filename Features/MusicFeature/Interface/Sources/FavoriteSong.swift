import Foundation

/// A song the user has marked as a favorite.
public struct FavoriteSong: Codable, Sendable, Equatable {
    public let songTitle: String
    public let artistName: String
    public let albumArtURL: String?
    public let favoritedAt: Date

    public init(songTitle: String, artistName: String, albumArtURL: String? = nil, favoritedAt: Date = .now) {
        self.songTitle = songTitle
        self.artistName = artistName
        self.albumArtURL = albumArtURL
        self.favoritedAt = favoritedAt
    }
}
