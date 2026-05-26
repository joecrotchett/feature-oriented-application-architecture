import Foundation
import MusicFeatureInterface

/// Configurable fake for previews, ExampleApps, and tests.
/// Depends only on MusicFeatureInterface — never Implementation.
public final class FakeFavoriteSongRepository: FavoriteSongRepository, @unchecked Sendable {
    public var shouldSucceed: Bool
    public var songs: [FavoriteSong]
    public var addFavoriteCallCount = 0
    public var removeFavoriteCallCount = 0

    public init(shouldSucceed: Bool = true, songs: [FavoriteSong] = []) {
        self.shouldSucceed = shouldSucceed
        self.songs = songs
    }

    public func isFavorite(songTitle: String, artistName: String, userId _: String) async throws -> Bool {
        if shouldSucceed {
            return songs.contains { $0.songTitle == songTitle && $0.artistName == artistName }
        } else {
            throw NSError(domain: "FakeFavoriteSongRepository", code: 1, userInfo: [NSLocalizedDescriptionKey: "Fake failure"])
        }
    }

    public func addFavorite(_ song: FavoriteSong, userId _: String) async throws {
        if shouldSucceed {
            addFavoriteCallCount += 1
            songs.append(song)
        } else {
            throw NSError(domain: "FakeFavoriteSongRepository", code: 1, userInfo: [NSLocalizedDescriptionKey: "Fake failure"])
        }
    }

    public func removeFavorite(songTitle: String, artistName: String, userId _: String) async throws {
        if shouldSucceed {
            removeFavoriteCallCount += 1
            songs.removeAll { $0.songTitle == songTitle && $0.artistName == artistName }
        } else {
            throw NSError(domain: "FakeFavoriteSongRepository", code: 1, userInfo: [NSLocalizedDescriptionKey: "Fake failure"])
        }
    }
}
