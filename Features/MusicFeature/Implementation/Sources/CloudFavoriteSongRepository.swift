import CloudStorageCapabilityInterface
import Foundation
import MusicFeatureInterface

/// Firestore-backed implementation of FavoriteSongRepository.
/// Stores all favorites for a user in a single document: favorites/{userId}
public struct CloudFavoriteSongRepository: FavoriteSongRepository {
    private let storageClient: any CloudStorageClient
    private let collection = "favorites"

    public init(storageClient: any CloudStorageClient) {
        self.storageClient = storageClient
    }

    public func isFavorite(songTitle: String, artistName: String, userId: String) async throws -> Bool {
        let favorites = try await fetchFavorites(userId: userId)
        return favorites.contains { $0.songTitle == songTitle && $0.artistName == artistName }
    }

    public func addFavorite(_ song: FavoriteSong, userId: String) async throws {
        var favorites = try await fetchFavorites(userId: userId)
        // Idempotent — don't add if already present
        guard !favorites.contains(where: { $0.songTitle == song.songTitle && $0.artistName == song.artistName }) else {
            return
        }
        favorites.append(song)
        try await saveFavorites(favorites, userId: userId)
    }

    public func removeFavorite(songTitle: String, artistName: String, userId: String) async throws {
        var favorites = try await fetchFavorites(userId: userId)
        favorites.removeAll { $0.songTitle == songTitle && $0.artistName == artistName }
        try await saveFavorites(favorites, userId: userId)
    }

    // MARK: - Private

    private func fetchFavorites(userId: String) async throws -> [FavoriteSong] {
        let doc = try await storageClient.getDocument(
            collection: collection,
            documentId: userId,
            type: UserFavorites.self,
        )
        return doc?.songs ?? []
    }

    private func saveFavorites(_ songs: [FavoriteSong], userId: String) async throws {
        try await storageClient.setDocument(
            UserFavorites(songs: songs),
            collection: collection,
            documentId: userId,
        )
    }
}

/// Private wrapper for the Firestore document structure.
private struct UserFavorites: Codable {
    let songs: [FavoriteSong]
}
