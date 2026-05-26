import CloudStorageCapabilityInterface
import Foundation
@testable import MusicFeature
import MusicFeatureInterface
import MusicFeatureTestSupport
import Testing

// MARK: - Test Helpers

/// Creates a FullScreenPlayerEngine wired with fakes for isolated testing.
@MainActor
private func makeEngine(
    repo: FakeFavoriteSongRepository = FakeFavoriteSongRepository(),
    appLogger: FakeAppLogger = FakeAppLogger(),
    errorReporter: FakeErrorReporter = FakeErrorReporter(),
    userId: String? = "test-user",
    songTitle: String? = "Test Song",
    artistName: String? = "Test Artist",
) -> (FullScreenPlayerEngine, MusicEngine, FakeFavoriteSongRepository, FakeErrorReporter) {
    let musicEngine = MusicEngine(
        audioClient: FakeAudioPlaybackClient(),
        nowPlayingService: FakeNowPlayingService(),
        errorReporter: FakeErrorReporter(),
    )
    musicEngine.songTitle = songTitle
    musicEngine.artistName = artistName
    let engine = FullScreenPlayerEngine(
        musicEngine: musicEngine,
        favoriteSongRepository: repo,
        appLogger: appLogger,
        errorReporter: errorReporter,
        userId: userId,
    )
    return (engine, musicEngine, repo, errorReporter)
}

/// A test double that throws a specific CloudStorageError on mutation operations.
/// Used for error classification tests where the exact error type matters.
private final class CloudStorageErrorThrowingRepo: FavoriteSongRepository, @unchecked Sendable {
    let errorToThrow: CloudStorageError

    init(errorToThrow: CloudStorageError) {
        self.errorToThrow = errorToThrow
    }

    func isFavorite(songTitle _: String, artistName _: String, userId _: String) async throws -> Bool {
        false
    }

    func addFavorite(_: FavoriteSong, userId _: String) async throws {
        throw errorToThrow
    }

    func removeFavorite(songTitle _: String, artistName _: String, userId _: String) async throws {
        throw errorToThrow
    }
}

// MARK: - Initial State Tests

@MainActor
struct FullScreenPlayerEngineInitialStateTests {
    @Test("Given new engine with userId, then isFavorite is false")
    func initialIsFavorite() {
        let (engine, _, _, _) = makeEngine()
        #expect(!engine.isFavorite)
    }

    @Test("Given new engine with userId, then isSavingFavorite is false")
    func initialIsSavingFavorite() {
        let (engine, _, _, _) = makeEngine()
        #expect(!engine.isSavingFavorite)
    }

    @Test("Given new engine with userId, then canFavorite is true")
    func initialCanFavoriteWithUser() {
        let (engine, _, _, _) = makeEngine(userId: "test-user")
        #expect(engine.canFavorite)
    }

    @Test("Given new engine with nil userId, then canFavorite is false")
    func initialCanFavoriteWithoutUser() {
        let (engine, _, _, _) = makeEngine(userId: nil)
        #expect(!engine.canFavorite)
    }

    @Test("Given new engine, then activeSleepTimer is nil")
    func initialActiveSleepTimer() {
        let (engine, _, _, _) = makeEngine()
        #expect(engine.activeSleepTimer == nil)
    }

    @Test("Given new engine, then activeHearts is empty")
    func initialActiveHearts() {
        let (engine, _, _, _) = makeEngine()
        #expect(engine.activeHearts.isEmpty)
    }

    @Test("Given new engine, then favoriteErrorMessage is nil")
    func initialFavoriteErrorMessage() {
        let (engine, _, _, _) = makeEngine()
        #expect(engine.favoriteErrorMessage == nil)
    }

    @Test("Given new engine, then favoriteSignInMessage is nil")
    func initialFavoriteSignInMessage() {
        let (engine, _, _, _) = makeEngine()
        #expect(engine.favoriteSignInMessage == nil)
    }
}

// MARK: - Favorite Check Tests

@MainActor
struct FullScreenPlayerEngineFavoriteCheckTests {
    @Test("Given song in favorites repo, when checkIfFavorite called, then isFavorite is true", .timeLimit(.minutes(1)))
    func songInRepoIsFavorite() async {
        let repo = FakeFavoriteSongRepository(songs: [
            FavoriteSong(songTitle: "Test Song", artistName: "Test Artist"),
        ])
        let (engine, _, _, _) = makeEngine(repo: repo)
        await engine.checkIfFavorite()
        #expect(engine.isFavorite)
    }

    @Test("Given song NOT in favorites repo, when checkIfFavorite called, then isFavorite is false", .timeLimit(.minutes(1)))
    func songNotInRepoIsNotFavorite() async {
        let repo = FakeFavoriteSongRepository(songs: [
            FavoriteSong(songTitle: "Different Song", artistName: "Different Artist"),
        ])
        let (engine, _, _, _) = makeEngine(repo: repo)
        await engine.checkIfFavorite()
        #expect(!engine.isFavorite)
    }

    @Test("Given repo failure, when checkIfFavorite called, then isFavorite stays false", .timeLimit(.minutes(1)))
    func repoFailureSilentlyFalse() async {
        let repo = FakeFavoriteSongRepository(shouldSucceed: false)
        let (engine, _, _, _) = makeEngine(repo: repo)
        await engine.checkIfFavorite()
        #expect(!engine.isFavorite)
    }

    @Test("Given nil userId, when checkIfFavorite called, then isFavorite stays false", .timeLimit(.minutes(1)))
    func nilUserIdStaysFalse() async {
        let repo = FakeFavoriteSongRepository(songs: [
            FavoriteSong(songTitle: "Test Song", artistName: "Test Artist"),
        ])
        let (engine, _, _, _) = makeEngine(repo: repo, userId: nil)
        await engine.checkIfFavorite()
        #expect(!engine.isFavorite)
    }
}

// MARK: - Favorite Toggle (Authenticated) Tests

@MainActor
struct FullScreenPlayerEngineFavoriteToggleTests {
    @Test("Given song not favorited, when toggleFavorite called, then isFavorite becomes true", .timeLimit(.minutes(1)))
    func toggleToFavoriteOptimistic() async {
        let (engine, _, _, _) = makeEngine()
        await engine.toggleFavorite()
        #expect(engine.isFavorite)
    }

    @Test("Given song not favorited, when toggleFavorite succeeds, then addFavorite called on repository", .timeLimit(.minutes(1)))
    func toggleToFavoriteCallsAdd() async {
        let (engine, _, repo, _) = makeEngine()
        await engine.toggleFavorite()
        #expect(repo.addFavoriteCallCount == 1)
    }

    @Test("Given song not favorited, when toggleFavorite called, then activeHearts has 5 particles", .timeLimit(.minutes(1)))
    func toggleToFavoriteSpawnsHearts() async {
        let (engine, _, _, _) = makeEngine()
        await engine.toggleFavorite()
        #expect(engine.activeHearts.count == 5)
    }

    @Test("Given song favorited, when toggleFavorite called, then isFavorite becomes false", .timeLimit(.minutes(1)))
    func toggleToUnfavorite() async {
        let repo = FakeFavoriteSongRepository(songs: [
            FavoriteSong(songTitle: "Test Song", artistName: "Test Artist"),
        ])
        let (engine, _, _, _) = makeEngine(repo: repo)
        await engine.checkIfFavorite()
        #expect(engine.isFavorite)
        await engine.toggleFavorite()
        #expect(!engine.isFavorite)
    }

    @Test("Given song favorited, when toggleFavorite succeeds, then removeFavorite called on repository", .timeLimit(.minutes(1)))
    func toggleToUnfavoriteCallsRemove() async {
        let repo = FakeFavoriteSongRepository(songs: [
            FavoriteSong(songTitle: "Test Song", artistName: "Test Artist"),
        ])
        let (engine, _, _, _) = makeEngine(repo: repo)
        await engine.checkIfFavorite()
        await engine.toggleFavorite()
        #expect(repo.removeFavoriteCallCount == 1)
    }

    @Test("Given song favorited, when toggleFavorite called, then no heart particles spawned", .timeLimit(.minutes(1)))
    func toggleToUnfavoriteNoHearts() async {
        let repo = FakeFavoriteSongRepository(songs: [
            FavoriteSong(songTitle: "Test Song", artistName: "Test Artist"),
        ])
        let (engine, _, _, _) = makeEngine(repo: repo)
        await engine.checkIfFavorite()
        await engine.toggleFavorite()
        #expect(engine.activeHearts.isEmpty)
    }
}

// MARK: - Favorite Rollback Tests

@MainActor
struct FullScreenPlayerEngineFavoriteRollbackTests {
    @Test("Given repo failure, when toggleFavorite to favorite, then isFavorite reverts to false", .timeLimit(.minutes(1)))
    func rollbackOnAddFailure() async {
        let repo = FakeFavoriteSongRepository(shouldSucceed: false)
        let (engine, _, _, _) = makeEngine(repo: repo)
        #expect(!engine.isFavorite)
        await engine.toggleFavorite()
        #expect(!engine.isFavorite)
    }

    @Test("Given repo failure, when toggleFavorite to unfavorite, then isFavorite reverts to true", .timeLimit(.minutes(1)))
    func rollbackOnRemoveFailure() async {
        // Start with a successful repo so we can check and set isFavorite to true
        let repo = FakeFavoriteSongRepository(songs: [
            FavoriteSong(songTitle: "Test Song", artistName: "Test Artist"),
        ])
        let (engine, _, _, _) = makeEngine(repo: repo)
        await engine.checkIfFavorite()
        #expect(engine.isFavorite)

        // Now switch to failure mode before toggling
        repo.shouldSucceed = false
        await engine.toggleFavorite()
        #expect(engine.isFavorite, "isFavorite should revert to true after failed unfavorite")
    }

    @Test("Given repo failure, when toggleFavorite called, then favoriteAlertMessage is set", .timeLimit(.minutes(1)))
    func rollbackSetsErrorMessage() async {
        let repo = FakeFavoriteSongRepository(shouldSucceed: false)
        let (engine, _, _, _) = makeEngine(repo: repo)
        await engine.toggleFavorite()
        #expect(engine.favoriteAlertMessage != nil)
    }

    @Test("Given repo failure, when toggleFavorite called, then favoriteAlertMessage does not contain raw error text", .timeLimit(.minutes(1)))
    func rollbackErrorMessageIsUserFriendly() async {
        let repo = FakeFavoriteSongRepository(shouldSucceed: false)
        let (engine, _, _, _) = makeEngine(repo: repo)
        await engine.toggleFavorite()
        if let message = engine.favoriteAlertMessage {
            #expect(!message.contains("FakeFavoriteSongRepository"), "Error message should not expose raw error text")
            #expect(!message.contains("Fake failure"), "Error message should not expose raw error text")
        }
    }
}

// MARK: - Anonymous User Tests

@MainActor
struct FullScreenPlayerEngineAnonymousTests {
    @Test("Given nil userId, when toggleFavorite called, then isFavorite stays false", .timeLimit(.minutes(1)))
    func anonymousToggleStaysFalse() async {
        let (engine, _, _, _) = makeEngine(userId: nil)
        await engine.toggleFavorite()
        #expect(!engine.isFavorite)
    }

    @Test("Given nil userId, when toggleFavorite called, then favoriteAlertMessage is set", .timeLimit(.minutes(1)))
    func anonymousToggleSetsSignInMessage() async {
        let (engine, _, _, _) = makeEngine(userId: nil)
        await engine.toggleFavorite()
        #expect(engine.favoriteAlertMessage != nil)
    }

    @Test("Given nil userId, when toggleFavorite called, then repository is NOT called", .timeLimit(.minutes(1)))
    func anonymousToggleDoesNotCallRepo() async {
        let repo = FakeFavoriteSongRepository()
        let (engine, _, _, _) = makeEngine(repo: repo, userId: nil)
        await engine.toggleFavorite()
        #expect(repo.addFavoriteCallCount == 0)
        #expect(repo.removeFavoriteCallCount == 0)
    }
}

// MARK: - Error Reporting Tests

@MainActor
struct FullScreenPlayerEngineErrorReportingTests {
    @Test("Given repo failure with unexpected error, when toggleFavorite called, then errorReporter.capture is called", .timeLimit(.minutes(1)))
    func unexpectedErrorReported() async {
        let repo = FakeFavoriteSongRepository(shouldSucceed: false)
        let errorReporter = FakeErrorReporter()
        let (engine, _, _, _) = makeEngine(repo: repo, errorReporter: errorReporter)
        await engine.toggleFavorite()
        #expect(!errorReporter.capturedErrors.isEmpty, "Unexpected errors should be reported to error reporter")
    }

    @Test("Given repo failure with networkError, when toggleFavorite called, then errorReporter.capture is NOT called", .timeLimit(.minutes(1)))
    func networkErrorNotReported() async {
        let errorReporter = FakeErrorReporter()
        let networkErrorRepo = CloudStorageErrorThrowingRepo(errorToThrow: .networkError("timeout"))
        let musicEngine = MusicEngine(
            audioClient: FakeAudioPlaybackClient(),
            nowPlayingService: FakeNowPlayingService(),
            errorReporter: FakeErrorReporter(),
        )
        musicEngine.songTitle = "Test Song"
        musicEngine.artistName = "Test Artist"
        let engine = FullScreenPlayerEngine(
            musicEngine: musicEngine,
            favoriteSongRepository: networkErrorRepo,
            appLogger: FakeAppLogger(),
            errorReporter: errorReporter,
            userId: "test-user",
        )
        await engine.toggleFavorite()
        #expect(errorReporter.capturedErrors.isEmpty, "Network errors should NOT be reported — only logged")
    }
}

// MARK: - Sleep Timer Tests

@MainActor
struct FullScreenPlayerEngineSleepTimerTests {
    @Test("Given no active timer, when setSleepTimer called, then activeSleepTimer is set")
    func setTimerUpdatesState() {
        let (engine, _, _, _) = makeEngine()
        engine.setSleepTimer(.fifteenMinutes)
        #expect(engine.activeSleepTimer == .fifteenMinutes)
    }

    @Test("Given active timer, when cancelSleepTimer called, then activeSleepTimer becomes nil")
    func cancelTimerClearsState() {
        let (engine, _, _, _) = makeEngine()
        engine.setSleepTimer(.thirtyMinutes)
        engine.cancelSleepTimer()
        #expect(engine.activeSleepTimer == nil)
    }

    @Test("Given active timer, when setSleepTimer with different duration called, then activeSleepTimer updates to new duration")
    func setTimerReplacesExisting() {
        let (engine, _, _, _) = makeEngine()
        engine.setSleepTimer(.fifteenMinutes)
        engine.setSleepTimer(.oneHour)
        #expect(engine.activeSleepTimer == .oneHour)
    }

    @Test("Given engine, when tearDown called, then activeSleepTimer becomes nil")
    func tearDownCancelsTimer() {
        let (engine, _, _, _) = makeEngine()
        engine.setSleepTimer(.fortyFiveMinutes)
        engine.tearDown()
        #expect(engine.activeSleepTimer == nil)
    }
}

// MARK: - Retained Metadata Tests

@MainActor
struct FullScreenPlayerEngineRetainedMetadataTests {
    @Test("Given engine with song playing, when musicEngine.stop() clears metadata, then lastSongTitle retains the previous value")
    func retainsSongTitleAfterStop() {
        let (engine, musicEngine, _, _) = makeEngine(songTitle: "Joy", artistName: "for KING + COUNTRY")
        engine.retainCurrentMetadata()
        musicEngine.stop()
        #expect(engine.lastSongTitle == "Joy")
    }

    @Test("Given engine with song playing, when musicEngine.stop() clears metadata, then lastArtistName retains the previous value")
    func retainsArtistNameAfterStop() {
        let (engine, musicEngine, _, _) = makeEngine(songTitle: "Joy", artistName: "for KING + COUNTRY")
        engine.retainCurrentMetadata()
        musicEngine.stop()
        #expect(engine.lastArtistName == "for KING + COUNTRY")
    }

    @Test("Given engine with song playing, when musicEngine.stop() clears metadata, then lastAlbumArtURL retains the previous value")
    func retainsAlbumArtAfterStop() {
        let (engine, musicEngine, _, _) = makeEngine(songTitle: "Joy", artistName: "Artist")
        musicEngine.albumArtURL = URL(string: "https://example.com/art.jpg")
        engine.retainCurrentMetadata()
        musicEngine.stop()
        #expect(engine.lastAlbumArtURL?.absoluteString == "https://example.com/art.jpg")
    }

    @Test("Given engine with no prior song, then lastSongTitle is nil")
    func initialRetainedMetadataIsNil() {
        let (engine, _, _, _) = makeEngine(songTitle: nil, artistName: nil)
        #expect(engine.lastSongTitle == nil)
        #expect(engine.lastArtistName == nil)
        #expect(engine.lastAlbumArtURL == nil)
    }

    @Test("Given engine, when song changes from A to B, then lastSongTitle reflects song B")
    func tracksLatestSong() {
        let (engine, musicEngine, _, _) = makeEngine(songTitle: "Song A", artistName: "Artist A")
        engine.retainCurrentMetadata()
        musicEngine.songTitle = "Song B"
        musicEngine.artistName = "Artist B"
        engine.retainCurrentMetadata()
        #expect(engine.lastSongTitle == "Song B")
        #expect(engine.lastArtistName == "Artist B")
    }
}
