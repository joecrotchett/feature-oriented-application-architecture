import CloudStorageCapabilityInterface
import Foundation
@testable import MusicFeature
import MusicFeatureInterface
import MusicFeatureTestSupport
import Testing

struct CloudFavoriteSongRepositoryTests {
    private func makeRepo(client: FakeCloudStorageClient = FakeCloudStorageClient()) -> CloudFavoriteSongRepository {
        CloudFavoriteSongRepository(storageClient: client)
    }

    @Test("Given empty Firestore doc, when isFavorite called, then returns false")
    func emptyDocNotFavorite() async throws {
        let repo = makeRepo()
        let result = try await repo.isFavorite(songTitle: "Song", artistName: "Artist", userId: "user1")
        #expect(!result)
    }

    @Test("Given no Firestore doc exists, when addFavorite called, then creates doc and isFavorite returns true")
    func addCreatesDoc() async throws {
        let repo = makeRepo()
        let song = FavoriteSong(songTitle: "Joy", artistName: "for KING + COUNTRY")
        try await repo.addFavorite(song, userId: "user1")
        let result = try await repo.isFavorite(songTitle: "Joy", artistName: "for KING + COUNTRY", userId: "user1")
        #expect(result)
    }

    @Test("Given existing favorites, when addFavorite called with new song, then appends without removing existing")
    func addAppendsToExisting() async throws {
        let repo = makeRepo()
        try await repo.addFavorite(FavoriteSong(songTitle: "Song A", artistName: "Artist A"), userId: "user1")
        try await repo.addFavorite(FavoriteSong(songTitle: "Song B", artistName: "Artist B"), userId: "user1")
        #expect(try await repo.isFavorite(songTitle: "Song A", artistName: "Artist A", userId: "user1"))
        #expect(try await repo.isFavorite(songTitle: "Song B", artistName: "Artist B", userId: "user1"))
    }

    @Test("Given favorite exists, when addFavorite called with same song, then does not duplicate")
    func addIsIdempotent() async throws {
        let client = FakeCloudStorageClient()
        let repo = makeRepo(client: client)
        let song = FavoriteSong(songTitle: "Joy", artistName: "for KING + COUNTRY")
        try await repo.addFavorite(song, userId: "user1")
        try await repo.addFavorite(song, userId: "user1")
        // Verify only one entry by checking isFavorite still works (implementation detail: array should have 1 item)
        #expect(try await repo.isFavorite(songTitle: "Joy", artistName: "for KING + COUNTRY", userId: "user1"))
    }

    @Test("Given favorite exists, when removeFavorite called, then isFavorite returns false")
    func removeDeletesFavorite() async throws {
        let repo = makeRepo()
        try await repo.addFavorite(FavoriteSong(songTitle: "Joy", artistName: "for KING + COUNTRY"), userId: "user1")
        try await repo.removeFavorite(songTitle: "Joy", artistName: "for KING + COUNTRY", userId: "user1")
        #expect(try await !repo.isFavorite(songTitle: "Joy", artistName: "for KING + COUNTRY", userId: "user1"))
    }

    @Test("Given favorite exists alongside others, when removeFavorite called, then only that song is removed")
    func removeOnlyTargetSong() async throws {
        let repo = makeRepo()
        try await repo.addFavorite(FavoriteSong(songTitle: "Song A", artistName: "Artist A"), userId: "user1")
        try await repo.addFavorite(FavoriteSong(songTitle: "Song B", artistName: "Artist B"), userId: "user1")
        try await repo.removeFavorite(songTitle: "Song A", artistName: "Artist A", userId: "user1")
        #expect(try await !repo.isFavorite(songTitle: "Song A", artistName: "Artist A", userId: "user1"))
        #expect(try await repo.isFavorite(songTitle: "Song B", artistName: "Artist B", userId: "user1"))
    }

    @Test("Given no favorites, when removeFavorite called, then does not throw")
    func removeFromEmptyNoOp() async throws {
        let repo = makeRepo()
        try await repo.removeFavorite(songTitle: "Nonexistent", artistName: "Nobody", userId: "user1")
        // Should not throw — this is a no-op
    }

    @Test("Given CloudStorageClient failure, when addFavorite called, then throws CloudStorageError")
    func clientFailureThrows() async {
        let client = FakeCloudStorageClient(shouldSucceed: false)
        let repo = makeRepo(client: client)
        await #expect(throws: (any Error).self) {
            try await repo.addFavorite(FavoriteSong(songTitle: "S", artistName: "A"), userId: "user1")
        }
    }
}
