import MusicFeatureInterface

/// Configurable fake for previews, ExampleApps, and tests.
/// Depends only on MusicFeatureInterface — never Implementation.
public final class FakeNowPlayingService: NowPlayingService, @unchecked Sendable {
    public var shouldSucceed: Bool
    public var result: NowPlayingInfo?

    public init(
        shouldSucceed: Bool = true,
        result: NowPlayingInfo? = NowPlayingInfo(
            songTitle: "Ain't No Way",
            artistName: "Elevation Rhythm",
            albumArtURL: nil,
        ),
    ) {
        self.shouldSucceed = shouldSucceed
        self.result = result
    }

    public func fetchNowPlaying() async throws -> NowPlayingInfo? {
        if shouldSucceed {
            return result
        } else {
            throw FakeNowPlayingError.fetchFailed
        }
    }
}

enum FakeNowPlayingError: Error {
    case fetchFailed
}
