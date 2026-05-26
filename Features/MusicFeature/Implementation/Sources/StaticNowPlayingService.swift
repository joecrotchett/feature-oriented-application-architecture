import Foundation
import MusicFeatureInterface

/// Provides static "now playing" metadata for the live radio stream.
///
/// The royalty-free public stream exposes no per-track API, so we surface the
/// station's identity rather than a specific song. Conforms to `NowPlayingService`
/// so the engine and Now Playing info center keep working through the same seam —
/// a network-backed implementation could be dropped in without touching the engine.
public struct StaticNowPlayingService: NowPlayingService {
    public init() {}

    public func fetchNowPlaying() async throws -> NowPlayingInfo? {
        NowPlayingInfo(
            songTitle: "K-LOVE",
            artistName: "Live Radio",
        )
    }
}
