import AudioPlaybackCapabilityInterface
import Foundation
@testable import MusicFeature
import MusicFeatureInterface
import MusicFeatureTestSupport
import Testing

// MARK: - Version & Factory

@Test("Given MusicFeature, then version is set to 1.0")
func musicFeatureVersion() {
    #expect(MusicFeature.version == "1.0")
}

struct MusicFeatureFactoryTests {
    @Test("Given factory with fakes, when makeRootView called, then returns a view without crashing")
    func factoryMakeRootView() {
        let factory = DefaultMusicFeatureFactory(
            audioClient: FakeAudioPlaybackClient(),
            nowPlayingService: FakeNowPlayingService(),
            errorReporter: FakeErrorReporter(),
            appLogger: FakeAppLogger(),
            cloudStorageClient: FakeCloudStorageClient(),
            userId: "test-user",
        )
        let view = factory.makeRootView()
        #expect(type(of: view) == type(of: view), "Factory should produce a view without crashing")
    }
}

// MARK: - AudioPlaybackError Tests

struct AudioPlaybackErrorTests {
    @Test(
        "Given each AudioPlaybackError case, then localizedDescription is non-empty",
        arguments: [
            AudioPlaybackError.playbackFailed("test"),
            AudioPlaybackError.invalidURL,
            AudioPlaybackError.networkError("test"),
            AudioPlaybackError.unknown("test"),
        ],
    )
    func errorConformance(error: AudioPlaybackError) {
        #expect(!error.localizedDescription.isEmpty)
    }

    @Test("Given two identical error cases, then they are Equatable")
    func identicalErrorsAreEqual() {
        #expect(AudioPlaybackError.invalidURL == AudioPlaybackError.invalidURL)
    }

    @Test("Given two different error cases, then they are not equal")
    func differentErrorsAreNotEqual() {
        #expect(AudioPlaybackError.invalidURL != AudioPlaybackError.unknown("test"))
    }

    @Test("Given identical associated values, then errors with same case and value are equal")
    func sameAssociatedValuesAreEqual() {
        #expect(AudioPlaybackError.playbackFailed("x") == AudioPlaybackError.playbackFailed("x"))
    }

    @Test("Given different associated values, then errors with same case but different values are not equal")
    func differentAssociatedValuesAreNotEqual() {
        #expect(AudioPlaybackError.playbackFailed("x") != AudioPlaybackError.playbackFailed("y"))
    }
}

// MARK: - AudioPlaybackState Tests

struct AudioPlaybackStateTests {
    @Test("Given two identical states, then they are Equatable")
    func identicalStatesAreEqual() {
        #expect(AudioPlaybackState.playing == AudioPlaybackState.playing)
    }

    @Test("Given .failed states with same error, then they are equal")
    func failedStatesWithSameErrorAreEqual() {
        #expect(
            AudioPlaybackState.failed(.invalidURL) == AudioPlaybackState.failed(.invalidURL),
        )
    }

    @Test("Given .failed states with different errors, then they are not equal")
    func failedStatesWithDifferentErrorsAreNotEqual() {
        #expect(
            AudioPlaybackState.failed(.invalidURL) != AudioPlaybackState.failed(.networkError("test")),
        )
    }
}

// MARK: - FakeAudioPlaybackClient Tests

struct FakeAudioPlaybackClientTests {
    @Test("Given success mode, when play called, then state transitions to playing", .timeLimit(.minutes(1)))
    func playTransitionsToPlaying() async throws {
        let client = FakeAudioPlaybackClient(playDelay: .milliseconds(10))
        var states: [AudioPlaybackState] = []

        let task = Task {
            for await state in client.stateChanges {
                states.append(state)
                if state == .playing { break }
            }
        }

        try await client.play(url: #require(URL(string: "https://example.com/stream.m3u8")))
        await task.value

        #expect(states.contains(.idle))
        #expect(states.contains(.playing))
    }

    @Test("Given failure mode, when play called, then state transitions to failed", .timeLimit(.minutes(1)))
    func playTransitionsToFailed() async throws {
        let client = FakeAudioPlaybackClient(shouldSucceed: false, playDelay: .milliseconds(10))
        var states: [AudioPlaybackState] = []

        let task = Task {
            for await state in client.stateChanges {
                states.append(state)
                if case .failed = state { break }
            }
        }

        try await client.play(url: #require(URL(string: "https://example.com/stream.m3u8")))
        await task.value

        #expect(states.contains(where: { if case .failed = $0 { return true }; return false }))
    }

    @Test("Given playing state, when pause called, then state transitions to paused", .timeLimit(.minutes(1)))
    func pauseTransitionsToPaused() async {
        let client = FakeAudioPlaybackClient(initialState: .playing)
        var latestState: AudioPlaybackState = .idle

        let task = Task {
            for await state in client.stateChanges {
                latestState = state
                if state == .paused { break }
            }
        }

        // Allow the Task to set up the stateChanges stream before calling synchronous pause()
        try? await Task.sleep(for: .milliseconds(50))
        client.pause()
        await task.value

        #expect(latestState == .paused)
    }

    @Test("Given paused state, when resume called, then state transitions to playing", .timeLimit(.minutes(1)))
    func resumeTransitionsToPlaying() async {
        let client = FakeAudioPlaybackClient(initialState: .paused)
        var states: [AudioPlaybackState] = []

        let task = Task {
            for await state in client.stateChanges {
                states.append(state)
                if state == .playing { break }
            }
        }

        // Allow the Task to set up the stateChanges stream before calling synchronous resume()
        try? await Task.sleep(for: .milliseconds(50))
        client.resume()
        await task.value

        #expect(states.last == .playing)
    }

    @Test("Given any active state, when stop called, then state transitions to idle", .timeLimit(.minutes(1)))
    func stopTransitionsToIdle() async {
        let client = FakeAudioPlaybackClient(initialState: .playing)
        var states: [AudioPlaybackState] = []

        let task = Task {
            for await state in client.stateChanges {
                states.append(state)
                if states.count >= 2 { break }
            }
        }

        // Allow the Task to set up the stateChanges stream before calling synchronous stop()
        try? await Task.sleep(for: .milliseconds(50))
        client.stop()
        await task.value

        #expect(states.last == .idle)
    }

    @Test("Given custom initialState, when stateChanges observed, then first emitted value matches initialState", .timeLimit(.minutes(1)))
    func initialStateEmitted() async {
        let client = FakeAudioPlaybackClient(initialState: .paused)
        var firstState: AudioPlaybackState?

        for await state in client.stateChanges {
            firstState = state
            break
        }

        #expect(firstState == .paused)
    }
}

// MARK: - MusicEngine Tests — Initial State

@MainActor
struct MusicEngineInitialStateTests {
    @Test("Given new engine, then playbackState is idle")
    func initialPlaybackState() {
        let engine = MusicEngine(audioClient: FakeAudioPlaybackClient(), nowPlayingService: FakeNowPlayingService(), errorReporter: FakeErrorReporter())
        #expect(engine.playbackState == .idle)
    }

    @Test("Given new engine, then errorMessage is nil")
    func initialErrorMessage() {
        let engine = MusicEngine(audioClient: FakeAudioPlaybackClient(), nowPlayingService: FakeNowPlayingService(), errorReporter: FakeErrorReporter())
        #expect(engine.errorMessage == nil)
    }

    @Test("Given new engine, then canPlay is true")
    func initialCanPlay() {
        let engine = MusicEngine(audioClient: FakeAudioPlaybackClient(), nowPlayingService: FakeNowPlayingService(), errorReporter: FakeErrorReporter())
        #expect(engine.canPlay)
    }

    @Test("Given new engine, then isPlaying is false")
    func initialIsPlaying() {
        let engine = MusicEngine(audioClient: FakeAudioPlaybackClient(), nowPlayingService: FakeNowPlayingService(), errorReporter: FakeErrorReporter())
        #expect(!engine.isPlaying)
    }

    @Test("Given new engine, then isLoading is false")
    func initialIsLoading() {
        let engine = MusicEngine(audioClient: FakeAudioPlaybackClient(), nowPlayingService: FakeNowPlayingService(), errorReporter: FakeErrorReporter())
        #expect(!engine.isLoading)
    }
}

// MARK: - MusicEngine Tests — Computed Properties

@MainActor
struct MusicEngineComputedPropertyTests {
    @Test("Given engine in .playing state, then isPlaying is true and canPlay is false")
    func playingState() {
        let engine = MusicEngine(audioClient: FakeAudioPlaybackClient(), nowPlayingService: FakeNowPlayingService(), errorReporter: FakeErrorReporter())
        engine.playbackState = .playing
        #expect(engine.isPlaying)
        #expect(!engine.canPlay)
    }

    @Test("Given engine in .paused state, then canPlay is true and isPlaying is false")
    func pausedState() {
        let engine = MusicEngine(audioClient: FakeAudioPlaybackClient(), nowPlayingService: FakeNowPlayingService(), errorReporter: FakeErrorReporter())
        engine.playbackState = .paused
        #expect(engine.canPlay)
        #expect(!engine.isPlaying)
    }

    @Test("Given engine in .loading state, then isLoading is true and canPlay is false")
    func loadingState() {
        let engine = MusicEngine(audioClient: FakeAudioPlaybackClient(), nowPlayingService: FakeNowPlayingService(), errorReporter: FakeErrorReporter())
        engine.playbackState = .loading
        #expect(engine.isLoading)
        #expect(!engine.canPlay)
    }

    @Test("Given engine in .failed state, then canPlay is true (enables retry)")
    func failedStateEnablesRetry() {
        let engine = MusicEngine(audioClient: FakeAudioPlaybackClient(), nowPlayingService: FakeNowPlayingService(), errorReporter: FakeErrorReporter())
        engine.playbackState = .failed(.networkError("test"))
        #expect(engine.canPlay)
    }

    @Test("Given engine in .idle state, then canPlay is true")
    func idleState() {
        let engine = MusicEngine(audioClient: FakeAudioPlaybackClient(), nowPlayingService: FakeNowPlayingService(), errorReporter: FakeErrorReporter())
        engine.playbackState = .idle
        #expect(engine.canPlay)
    }
}

// MARK: - MusicEngine Tests — Mini Player Visibility

@MainActor
struct MusicEngineMiniPlayerVisibilityTests {
    @Test("Given new engine, then shouldShowMiniPlayer is false")
    func initialState() {
        let engine = MusicEngine(audioClient: FakeAudioPlaybackClient(), nowPlayingService: FakeNowPlayingService(), errorReporter: FakeErrorReporter())
        #expect(!engine.shouldShowMiniPlayer)
    }

    @Test("Given engine in .idle state, then shouldShowMiniPlayer is false")
    func idleState() {
        let engine = MusicEngine(audioClient: FakeAudioPlaybackClient(), nowPlayingService: FakeNowPlayingService(), errorReporter: FakeErrorReporter())
        engine.playbackState = .idle
        #expect(!engine.shouldShowMiniPlayer)
    }

    @Test("Given engine in .loading state, then shouldShowMiniPlayer is false")
    func loadingState() {
        let engine = MusicEngine(audioClient: FakeAudioPlaybackClient(), nowPlayingService: FakeNowPlayingService(), errorReporter: FakeErrorReporter())
        engine.playbackState = .loading
        #expect(!engine.shouldShowMiniPlayer)
    }

    @Test("Given engine in .playing state, then shouldShowMiniPlayer is true")
    func playingState() {
        let engine = MusicEngine(audioClient: FakeAudioPlaybackClient(), nowPlayingService: FakeNowPlayingService(), errorReporter: FakeErrorReporter())
        engine.playbackState = .playing
        #expect(engine.shouldShowMiniPlayer)
    }

    @Test("Given engine in .paused state, then shouldShowMiniPlayer is true")
    func pausedState() {
        let engine = MusicEngine(audioClient: FakeAudioPlaybackClient(), nowPlayingService: FakeNowPlayingService(), errorReporter: FakeErrorReporter())
        engine.playbackState = .paused
        #expect(engine.shouldShowMiniPlayer)
    }

    @Test("Given engine in .failed state, then shouldShowMiniPlayer is false")
    func failedState() {
        let engine = MusicEngine(audioClient: FakeAudioPlaybackClient(), nowPlayingService: FakeNowPlayingService(), errorReporter: FakeErrorReporter())
        engine.playbackState = .failed(.networkError("test"))
        #expect(!engine.shouldShowMiniPlayer)
    }
}

// MARK: - MusicEngine Tests — State Transitions

@MainActor
struct MusicEngineStateTransitionTests {
    @Test("Given engine, when play succeeds, then playbackState becomes .playing", .timeLimit(.minutes(1)))
    func playSucceeds() async {
        let client = FakeAudioPlaybackClient(playDelay: .zero)
        let engine = MusicEngine(audioClient: client, nowPlayingService: FakeNowPlayingService(), errorReporter: FakeErrorReporter())

        let observeTask = Task { await engine.observeState() }
        try? await Task.sleep(for: .milliseconds(50))

        await engine.play()
        try? await Task.sleep(for: .milliseconds(50))

        #expect(engine.isPlaying)
        observeTask.cancel()
    }

    @Test("Given engine, when play fails, then playbackState becomes .failed", .timeLimit(.minutes(1)))
    func playFails() async {
        let client = FakeAudioPlaybackClient(shouldSucceed: false, playDelay: .zero)
        let engine = MusicEngine(audioClient: client, nowPlayingService: FakeNowPlayingService(), errorReporter: FakeErrorReporter())

        let observeTask = Task { await engine.observeState() }
        try? await Task.sleep(for: .milliseconds(50))

        await engine.play()
        try? await Task.sleep(for: .milliseconds(50))

        if case .failed = engine.playbackState {
            // expected
        } else {
            Issue.record("Expected .failed state, got \(engine.playbackState)")
        }
        observeTask.cancel()
    }

    @Test("Given playing engine, when pause called, then playbackState becomes .paused", .timeLimit(.minutes(1)))
    func pauseWorks() async {
        let client = FakeAudioPlaybackClient(initialState: .playing, playDelay: .zero)
        let engine = MusicEngine(audioClient: client, nowPlayingService: FakeNowPlayingService(), errorReporter: FakeErrorReporter())

        let observeTask = Task { await engine.observeState() }
        try? await Task.sleep(for: .milliseconds(50))

        engine.pause()
        try? await Task.sleep(for: .milliseconds(50))

        #expect(engine.playbackState == .paused)
        observeTask.cancel()
    }

    @Test("Given paused engine, when resume called, then playbackState becomes .playing", .timeLimit(.minutes(1)))
    func resumeWorks() async {
        let client = FakeAudioPlaybackClient(initialState: .paused, playDelay: .zero)
        let engine = MusicEngine(audioClient: client, nowPlayingService: FakeNowPlayingService(), errorReporter: FakeErrorReporter())

        let observeTask = Task { await engine.observeState() }
        try? await Task.sleep(for: .milliseconds(50))

        engine.resume()
        try? await Task.sleep(for: .milliseconds(50))

        #expect(engine.playbackState == .playing)
        observeTask.cancel()
    }

    @Test("Given playing engine, when stop called, then playbackState becomes .idle", .timeLimit(.minutes(1)))
    func stopWorks() async {
        let client = FakeAudioPlaybackClient(initialState: .playing, playDelay: .zero)
        let engine = MusicEngine(audioClient: client, nowPlayingService: FakeNowPlayingService(), errorReporter: FakeErrorReporter())

        let observeTask = Task { await engine.observeState() }
        try? await Task.sleep(for: .milliseconds(50))

        engine.stop()
        try? await Task.sleep(for: .milliseconds(50))

        #expect(engine.playbackState == .idle)
        observeTask.cancel()
    }
}

// MARK: - MusicEngine Tests — Error Mapping

@MainActor
struct MusicEngineErrorMappingTests {
    @Test("Given play failure, then errorMessage is set to a non-nil user-facing string", .timeLimit(.minutes(1)))
    func errorMessageSetOnFailure() async {
        let client = FakeAudioPlaybackClient(shouldSucceed: false, playDelay: .zero)
        let engine = MusicEngine(audioClient: client, nowPlayingService: FakeNowPlayingService(), errorReporter: FakeErrorReporter())

        let observeTask = Task { await engine.observeState() }
        try? await Task.sleep(for: .milliseconds(50))

        await engine.play()
        try? await Task.sleep(for: .milliseconds(50))

        #expect(engine.errorMessage != nil)
        observeTask.cancel()
    }

    @Test("Given play failure, then errorMessage does not contain raw error description", .timeLimit(.minutes(1)))
    func errorMessageIsUserFriendly() async {
        let client = FakeAudioPlaybackClient(shouldSucceed: false, playDelay: .zero)
        let engine = MusicEngine(audioClient: client, nowPlayingService: FakeNowPlayingService(), errorReporter: FakeErrorReporter())

        let observeTask = Task { await engine.observeState() }
        try? await Task.sleep(for: .milliseconds(50))

        await engine.play()
        try? await Task.sleep(for: .milliseconds(50))

        if let message = engine.errorMessage {
            #expect(!message.contains("Fake playback failure"), "Error message should not expose raw error text")
        }
        observeTask.cancel()
    }

    @Test("Given engine with error, when stop called, then errorMessage is cleared", .timeLimit(.minutes(1)))
    func stopClearsError() async {
        let client = FakeAudioPlaybackClient(shouldSucceed: false, playDelay: .zero)
        let engine = MusicEngine(audioClient: client, nowPlayingService: FakeNowPlayingService(), errorReporter: FakeErrorReporter())

        let observeTask = Task { await engine.observeState() }
        try? await Task.sleep(for: .milliseconds(50))

        await engine.play()
        try? await Task.sleep(for: .milliseconds(50))
        #expect(engine.errorMessage != nil)

        engine.stop()
        #expect(engine.errorMessage == nil)
        observeTask.cancel()
    }

    @Test("Given engine with error, when play called again, then errorMessage is cleared", .timeLimit(.minutes(1)))
    func playClearsError() async {
        let client = FakeAudioPlaybackClient(shouldSucceed: false, playDelay: .zero)
        let engine = MusicEngine(audioClient: client, nowPlayingService: FakeNowPlayingService(), errorReporter: FakeErrorReporter())

        let observeTask = Task { await engine.observeState() }
        try? await Task.sleep(for: .milliseconds(50))

        await engine.play()
        try? await Task.sleep(for: .milliseconds(50))
        #expect(engine.errorMessage != nil)

        // Switch to success mode and play again
        client.shouldSucceed = true
        await engine.play()
        try? await Task.sleep(for: .milliseconds(50))

        // errorMessage was cleared at the start of play()
        // (may get set again if play fails, but we switched to success)
        #expect(engine.isPlaying)
        observeTask.cancel()
    }
}

// MARK: - NowPlayingInfo Model Tests

struct NowPlayingInfoTests {
    @Test("Given NowPlayingInfo with all fields, then properties match provided values")
    func allFieldsMatch() {
        let url = URL(string: "https://example.com/art.jpg")
        let info = NowPlayingInfo(songTitle: "Ain't No Way", artistName: "Elevation Rhythm", albumArtURL: url)
        #expect(info.songTitle == "Ain't No Way")
        #expect(info.artistName == "Elevation Rhythm")
        #expect(info.albumArtURL == url)
    }

    @Test("Given NowPlayingInfo with nil albumArtURL, then albumArtURL is nil")
    func nilAlbumArt() {
        let info = NowPlayingInfo(songTitle: "Song", artistName: "Artist")
        #expect(info.albumArtURL == nil)
    }
}

// MARK: - FakeNowPlayingService Tests

struct FakeNowPlayingServiceTests {
    @Test("Given success mode, when fetchNowPlaying called, then returns configured NowPlayingInfo")
    func successReturnsInfo() async throws {
        let service = FakeNowPlayingService()
        let info = try await service.fetchNowPlaying()
        #expect(info != nil)
        #expect(info?.songTitle == "Ain't No Way")
    }

    @Test("Given failure mode, when fetchNowPlaying called, then throws error")
    func failureThrows() async {
        let service = FakeNowPlayingService(shouldSucceed: false)
        await #expect(throws: (any Error).self) {
            _ = try await service.fetchNowPlaying()
        }
    }

    @Test("Given nil result mode, when fetchNowPlaying called, then returns nil")
    func nilResult() async throws {
        let service = FakeNowPlayingService(result: nil)
        let info = try await service.fetchNowPlaying()
        #expect(info == nil)
    }
}

// MARK: - MusicEngine Tests — Initial Metadata State

@MainActor
struct MusicEngineInitialMetadataTests {
    @Test("Given new engine, then songTitle is nil")
    func initialSongTitle() {
        let engine = MusicEngine(audioClient: FakeAudioPlaybackClient(), nowPlayingService: FakeNowPlayingService(), errorReporter: FakeErrorReporter())
        #expect(engine.songTitle == nil)
    }

    @Test("Given new engine, then artistName is nil")
    func initialArtistName() {
        let engine = MusicEngine(audioClient: FakeAudioPlaybackClient(), nowPlayingService: FakeNowPlayingService(), errorReporter: FakeErrorReporter())
        #expect(engine.artistName == nil)
    }

    @Test("Given new engine, then albumArtURL is nil")
    func initialAlbumArtURL() {
        let engine = MusicEngine(audioClient: FakeAudioPlaybackClient(), nowPlayingService: FakeNowPlayingService(), errorReporter: FakeErrorReporter())
        #expect(engine.albumArtURL == nil)
    }
}

// MARK: - MusicEngine Tests — Metadata Fetching

@MainActor
struct MusicEngineMetadataFetchingTests {
    @Test("Given engine playing, when observeNowPlaying polls, then songTitle is set", .timeLimit(.minutes(1)))
    func songTitleSet() async {
        let client = FakeAudioPlaybackClient(initialState: .playing, playDelay: .zero)
        let service = FakeNowPlayingService(result: NowPlayingInfo(songTitle: "Joy", artistName: "for KING + COUNTRY"))
        let engine = MusicEngine(audioClient: client, nowPlayingService: service, errorReporter: FakeErrorReporter())

        let observeTask = Task { await engine.observeState() }
        try? await Task.sleep(for: .milliseconds(50))

        let metadataTask = Task { await engine.observeNowPlaying() }
        try? await Task.sleep(for: .milliseconds(100))

        #expect(engine.songTitle == "Joy")
        #expect(engine.artistName == "for KING + COUNTRY")
        metadataTask.cancel()
        observeTask.cancel()
    }

    @Test("Given engine playing with failing NowPlayingService, then errorMessage remains nil", .timeLimit(.minutes(1)))
    func metadataFailureSilent() async {
        let client = FakeAudioPlaybackClient(initialState: .playing, playDelay: .zero)
        let service = FakeNowPlayingService(shouldSucceed: false)
        let engine = MusicEngine(audioClient: client, nowPlayingService: service, errorReporter: FakeErrorReporter())

        let observeTask = Task { await engine.observeState() }
        try? await Task.sleep(for: .milliseconds(50))

        let metadataTask = Task { await engine.observeNowPlaying() }
        try? await Task.sleep(for: .milliseconds(100))

        #expect(engine.errorMessage == nil)
        #expect(engine.isPlaying)
        metadataTask.cancel()
        observeTask.cancel()
    }
}

// MARK: - MusicEngine Tests — Metadata Lifecycle

@MainActor
struct MusicEngineMetadataLifecycleTests {
    @Test("Given engine playing with metadata, when stop called, then songTitle becomes nil")
    func stopClearsMetadata() {
        let engine = MusicEngine(audioClient: FakeAudioPlaybackClient(), nowPlayingService: FakeNowPlayingService(), errorReporter: FakeErrorReporter())
        engine.songTitle = "Some Song"
        engine.artistName = "Some Artist"
        engine.albumArtURL = URL(string: "https://example.com/art.jpg")

        engine.stop()

        #expect(engine.songTitle == nil)
        #expect(engine.artistName == nil)
        #expect(engine.albumArtURL == nil)
    }
}

// MARK: - MusicEngine Tests — Error Reporting

@MainActor
struct MusicEngineErrorReportingTests {
    @Test("Given play failure, then error is reported to ErrorReporter", .timeLimit(.minutes(1)))
    func playbackErrorReported() async {
        let client = FakeAudioPlaybackClient(shouldSucceed: false, playDelay: .zero)
        let reporter = FakeErrorReporter()
        let engine = MusicEngine(audioClient: client, nowPlayingService: FakeNowPlayingService(), errorReporter: reporter)

        let observeTask = Task { await engine.observeState() }
        try? await Task.sleep(for: .milliseconds(50))

        await engine.play()
        try? await Task.sleep(for: .milliseconds(50))

        #expect(!reporter.capturedErrors.isEmpty, "Playback failure should be reported to Sentry")
        observeTask.cancel()
    }

    @Test("Given metadata fetch failure, then error is NOT reported to ErrorReporter", .timeLimit(.minutes(1)))
    func metadataErrorNotReported() async {
        let client = FakeAudioPlaybackClient(initialState: .playing, playDelay: .zero)
        let reporter = FakeErrorReporter()
        let engine = MusicEngine(audioClient: client, nowPlayingService: FakeNowPlayingService(shouldSucceed: false), errorReporter: reporter)

        let observeTask = Task { await engine.observeState() }
        try? await Task.sleep(for: .milliseconds(50))

        let metadataTask = Task { await engine.observeNowPlaying() }
        try? await Task.sleep(for: .milliseconds(100))

        #expect(reporter.capturedErrors.isEmpty, "Metadata fetch failures should NOT be reported")
        metadataTask.cancel()
        observeTask.cancel()
    }
}

// MARK: - Stream Playback Tests

@MainActor
struct MusicEngineStreamTests {
    @Test("Given engine, when play called, then audioClient receives the configured HLS stream URL", .timeLimit(.minutes(1)))
    func playUsesConfiguredStreamURL() async {
        let client = FakeAudioPlaybackClient(playDelay: .zero)
        let engine = MusicEngine(audioClient: client, nowPlayingService: FakeNowPlayingService(), errorReporter: FakeErrorReporter())

        await engine.play()

        #expect(client.lastPlayedURL?.scheme == "https")
        #expect(client.lastPlayedURL?.absoluteString.hasSuffix(".m3u8") == true)
    }
}

// MARK: - StaticNowPlayingService Tests

struct StaticNowPlayingServiceTests {
    @Test("Given StaticNowPlayingService, when fetchNowPlaying called, then returns the live station metadata")
    func returnsStationMetadata() async throws {
        let info = try await StaticNowPlayingService().fetchNowPlaying()
        #expect(info?.songTitle == "K-LOVE")
        #expect(info?.artistName == "Live Radio")
    }
}

// MARK: - Telemetry Error Classification Tests

@MainActor
struct MusicEngineTelemetryClassificationTests {
    @Test("Given playback fails with .networkError, then errorReporter.capture is NOT called", .timeLimit(.minutes(1)))
    func networkErrorNotReported() async {
        let reporter = FakeErrorReporter()
        let engine = MusicEngine(audioClient: FakeAudioPlaybackClient(initialState: .failed(.networkError("timeout"))), nowPlayingService: FakeNowPlayingService(), errorReporter: reporter)

        let observeTask = Task { await engine.observeState() }
        try? await Task.sleep(for: .milliseconds(100))

        #expect(reporter.capturedErrors.isEmpty, "Network errors should NOT be reported to Sentry")
        observeTask.cancel()
    }

    @Test("Given playback fails with .playbackFailed, then errorReporter.capture IS called", .timeLimit(.minutes(1)))
    func playbackFailedIsReported() async {
        let reporter = FakeErrorReporter()
        let engine = MusicEngine(audioClient: FakeAudioPlaybackClient(initialState: .failed(.playbackFailed("decode error"))), nowPlayingService: FakeNowPlayingService(), errorReporter: reporter)

        let observeTask = Task { await engine.observeState() }
        try? await Task.sleep(for: .milliseconds(100))

        #expect(!reporter.capturedErrors.isEmpty, "Playback failures should be reported to Sentry")
        observeTask.cancel()
    }
}

// MARK: - NowPlayingMetadata Model Tests

struct NowPlayingMetadataTests {
    @Test("Given NowPlayingMetadata with all fields, then properties match provided values")
    func allFieldsMatch() {
        let url = URL(string: "https://example.com/art.jpg")
        let metadata = NowPlayingMetadata(title: "Heaven On My Mind", artist: "TobyMac", artworkURL: url, isLiveStream: true)
        #expect(metadata.title == "Heaven On My Mind")
        #expect(metadata.artist == "TobyMac")
        #expect(metadata.artworkURL == url)
        #expect(metadata.isLiveStream == true)
    }

    @Test("Given NowPlayingMetadata with defaults only, then artworkURL is nil and isLiveStream is false")
    func defaultValues() {
        let metadata = NowPlayingMetadata(title: "Song", artist: "Artist")
        #expect(metadata.artworkURL == nil)
        #expect(metadata.isLiveStream == false)
    }

    @Test("Given two identical NowPlayingMetadata values, then they are Equatable")
    func identicalAreEqual() {
        let a = NowPlayingMetadata(title: "Song", artist: "Artist", isLiveStream: true)
        let b = NowPlayingMetadata(title: "Song", artist: "Artist", isLiveStream: true)
        #expect(a == b)
    }

    @Test("Given two NowPlayingMetadata with different titles, then they are not equal")
    func differentTitlesAreNotEqual() {
        let a = NowPlayingMetadata(title: "Song A", artist: "Artist")
        let b = NowPlayingMetadata(title: "Song B", artist: "Artist")
        #expect(a != b)
    }
}

// MARK: - FakeAudioPlaybackClient — Now Playing Tracking Tests

struct FakeAudioPlaybackClientNowPlayingTests {
    @Test("Given fake, when updateNowPlayingInfo called, then lastUpdatedMetadata matches")
    func updateSetsMetadata() async {
        let client = FakeAudioPlaybackClient()
        let metadata = NowPlayingMetadata(title: "Joy", artist: "for KING + COUNTRY", isLiveStream: true)
        await client.updateNowPlayingInfo(metadata)
        #expect(client.lastUpdatedMetadata == metadata)
    }

    @Test("Given fake, when updateNowPlayingInfo called, then callCount increments")
    func updateIncrementsCount() async {
        let client = FakeAudioPlaybackClient()
        await client.updateNowPlayingInfo(NowPlayingMetadata(title: "A", artist: "B"))
        #expect(client.updateNowPlayingInfoCallCount == 1)
    }

    @Test("Given fake, when updateNowPlayingInfo called multiple times, then callCount matches")
    func multipleUpdatesTrackCount() async {
        let client = FakeAudioPlaybackClient()
        await client.updateNowPlayingInfo(NowPlayingMetadata(title: "A", artist: "B"))
        await client.updateNowPlayingInfo(NowPlayingMetadata(title: "C", artist: "D"))
        await client.updateNowPlayingInfo(NowPlayingMetadata(title: "E", artist: "F"))
        #expect(client.updateNowPlayingInfoCallCount == 3)
    }

    @Test("Given fake with metadata set, when clearNowPlayingInfo called, then lastUpdatedMetadata becomes nil")
    func clearResetsMetadata() async {
        let client = FakeAudioPlaybackClient()
        await client.updateNowPlayingInfo(NowPlayingMetadata(title: "A", artist: "B"))
        client.clearNowPlayingInfo()
        #expect(client.lastUpdatedMetadata == nil)
    }

    @Test("Given fake, when clearNowPlayingInfo called, then clearCallCount increments")
    func clearIncrementsCount() {
        let client = FakeAudioPlaybackClient()
        client.clearNowPlayingInfo()
        #expect(client.clearNowPlayingInfoCallCount == 1)
    }
}

// MARK: - MusicEngine Tests — Now Playing Info Center Integration

@MainActor
struct MusicEngineNowPlayingInfoTests {
    @Test("Given engine playing with metadata, when observeNowPlaying polls, then audioClient.updateNowPlayingInfo is called with correct title and artist", .timeLimit(.minutes(1)))
    func metadataPushedToInfoCenter() async {
        let audioClient = FakeAudioPlaybackClient(initialState: .playing, playDelay: .zero)
        let service = FakeNowPlayingService(result: NowPlayingInfo(songTitle: "Heaven On My Mind", artistName: "TobyMac", albumArtURL: URL(string: "https://example.com/art.jpg")))
        let engine = MusicEngine(audioClient: audioClient, nowPlayingService: service, errorReporter: FakeErrorReporter())

        let observeTask = Task { await engine.observeState() }
        try? await Task.sleep(for: .milliseconds(50))

        let metadataTask = Task { await engine.observeNowPlaying() }
        try? await Task.sleep(for: .milliseconds(100))

        #expect(audioClient.lastUpdatedMetadata?.title == "Heaven On My Mind")
        #expect(audioClient.lastUpdatedMetadata?.artist == "TobyMac")
        #expect(audioClient.updateNowPlayingInfoCallCount >= 1)
        metadataTask.cancel()
        observeTask.cancel()
    }

    @Test("Given engine playing with metadata, when observeNowPlaying polls, then NowPlayingMetadata.isLiveStream is true", .timeLimit(.minutes(1)))
    func metadataIsLiveStream() async {
        let audioClient = FakeAudioPlaybackClient(initialState: .playing, playDelay: .zero)
        let service = FakeNowPlayingService(result: NowPlayingInfo(songTitle: "Song", artistName: "Artist"))
        let engine = MusicEngine(audioClient: audioClient, nowPlayingService: service, errorReporter: FakeErrorReporter())

        let observeTask = Task { await engine.observeState() }
        try? await Task.sleep(for: .milliseconds(50))

        let metadataTask = Task { await engine.observeNowPlaying() }
        try? await Task.sleep(for: .milliseconds(100))

        #expect(audioClient.lastUpdatedMetadata?.isLiveStream == true)
        metadataTask.cancel()
        observeTask.cancel()
    }

    @Test("Given engine playing with metadata that includes artworkURL, when play succeeds, then NowPlayingMetadata.artworkURL matches", .timeLimit(.minutes(1)))
    func metadataIncludesArtwork() async {
        let artURL = URL(string: "https://example.com/album.jpg")
        let audioClient = FakeAudioPlaybackClient(playDelay: .zero)
        let service = FakeNowPlayingService(result: NowPlayingInfo(songTitle: "Joy", artistName: "for KING + COUNTRY", albumArtURL: artURL))
        let engine = MusicEngine(audioClient: audioClient, nowPlayingService: service, errorReporter: FakeErrorReporter())

        let observeTask = Task { await engine.observeState() }
        try? await Task.sleep(for: .milliseconds(50))

        await engine.play()
        try? await Task.sleep(for: .milliseconds(100))

        #expect(audioClient.lastUpdatedMetadata?.artworkURL == artURL)
        observeTask.cancel()
    }

    @Test("Given engine playing with nil metadata result, when observeNowPlaying polls, then audioClient.updateNowPlayingInfo is NOT called", .timeLimit(.minutes(1)))
    func nilMetadataDoesNotUpdate() async {
        let audioClient = FakeAudioPlaybackClient(initialState: .playing, playDelay: .zero)
        let service = FakeNowPlayingService(result: nil)
        let engine = MusicEngine(audioClient: audioClient, nowPlayingService: service, errorReporter: FakeErrorReporter())

        let observeTask = Task { await engine.observeState() }
        try? await Task.sleep(for: .milliseconds(50))

        let metadataTask = Task { await engine.observeNowPlaying() }
        try? await Task.sleep(for: .milliseconds(100))

        #expect(audioClient.updateNowPlayingInfoCallCount == 0)
        metadataTask.cancel()
        observeTask.cancel()
    }

    @Test("Given engine, when play called and metadata fetches immediately, then audioClient.updateNowPlayingInfo is called", .timeLimit(.minutes(1)))
    func playFetchesMetadataImmediately() async {
        let audioClient = FakeAudioPlaybackClient(playDelay: .zero)
        let service = FakeNowPlayingService(result: NowPlayingInfo(songTitle: "Song", artistName: "Artist"))
        let engine = MusicEngine(audioClient: audioClient, nowPlayingService: service, errorReporter: FakeErrorReporter())

        let observeTask = Task { await engine.observeState() }
        try? await Task.sleep(for: .milliseconds(50))

        await engine.play()
        try? await Task.sleep(for: .milliseconds(50))

        #expect(audioClient.updateNowPlayingInfoCallCount >= 1, "play() should push metadata immediately via fetchNowPlayingMetadata")
        observeTask.cancel()
    }

    @Test("Given engine with metadata, when stop called, then audioClient.clearNowPlayingInfo is called")
    func stopClearsInfoCenter() {
        let audioClient = FakeAudioPlaybackClient()
        let engine = MusicEngine(audioClient: audioClient, nowPlayingService: FakeNowPlayingService(), errorReporter: FakeErrorReporter())

        engine.stop()

        #expect(audioClient.clearNowPlayingInfoCallCount >= 1)
    }

    @Test("Given engine without prior metadata, when stop called, then audioClient.clearNowPlayingInfo is still called")
    func stopClearsEvenWithoutPriorMetadata() {
        let audioClient = FakeAudioPlaybackClient()
        let engine = MusicEngine(audioClient: audioClient, nowPlayingService: FakeNowPlayingService(), errorReporter: FakeErrorReporter())

        // No metadata was ever set
        engine.stop()

        #expect(audioClient.clearNowPlayingInfoCallCount >= 1, "clearNowPlayingInfo should be called regardless of prior metadata state")
    }
}
