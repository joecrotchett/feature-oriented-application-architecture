import Foundation

/// Manages favorite songs for a user. Features depend on this protocol;
/// concrete implementations (e.g., Firestore-backed) live in Implementation.
public protocol FavoriteSongRepository: Sendable {
    /// Check if a song is in the user's favorites.
    func isFavorite(songTitle: String, artistName: String, userId: String) async throws -> Bool

    /// Add a song to the user's favorites.
    func addFavorite(_ song: FavoriteSong, userId: String) async throws

    /// Remove a song from the user's favorites.
    func removeFavorite(songTitle: String, artistName: String, userId: String) async throws
}
