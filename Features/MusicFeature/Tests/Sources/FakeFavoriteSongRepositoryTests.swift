import Foundation
import MusicFeatureInterface
import MusicFeatureTestSupport
import Testing

struct FakeFavoriteSongRepositoryTests {
    @Test("Given success mode with empty store, when isFavorite called, then returns false")
    func emptyStoreNotFavorite() async throws {
        let repo = FakeFavoriteSongRepository()
        let result = try await repo.isFavorite(songTitle: "Song", artistName: "Artist", userId: "user1")
        #expect(!result)
    }

    @Test("Given success mode, when addFavorite called then isFavorite called, then returns true")
    func addMakesFavorite() async throws {
        let repo = FakeFavoriteSongRepository()
        let song = FavoriteSong(songTitle: "Joy", artistName: "for KING + COUNTRY")
        try await repo.addFavorite(song, userId: "user1")
        let result = try await repo.isFavorite(songTitle: "Joy", artistName: "for KING + COUNTRY", userId: "user1")
        #expect(result)
        #expect(repo.addFavoriteCallCount == 1)
    }

    @Test("Given success mode with favorite, when removeFavorite called then isFavorite called, then returns false")
    func removeMakesNotFavorite() async throws {
        let repo = FakeFavoriteSongRepository()
        let song = FavoriteSong(songTitle: "Joy", artistName: "for KING + COUNTRY")
        try await repo.addFavorite(song, userId: "user1")
        try await repo.removeFavorite(songTitle: "Joy", artistName: "for KING + COUNTRY", userId: "user1")
        let result = try await repo.isFavorite(songTitle: "Joy", artistName: "for KING + COUNTRY", userId: "user1")
        #expect(!result)
        #expect(repo.removeFavoriteCallCount == 1)
    }

    @Test("Given failure mode, when addFavorite called, then throws error")
    func failureThrowsOnAdd() async {
        let repo = FakeFavoriteSongRepository(shouldSucceed: false)
        await #expect(throws: (any Error).self) {
            try await repo.addFavorite(FavoriteSong(songTitle: "S", artistName: "A"), userId: "user1")
        }
    }

    @Test("Given failure mode, when isFavorite called, then throws error")
    func failureThrowsOnCheck() async {
        let repo = FakeFavoriteSongRepository(shouldSucceed: false)
        await #expect(throws: (any Error).self) {
            _ = try await repo.isFavorite(songTitle: "S", artistName: "A", userId: "user1")
        }
    }
}
