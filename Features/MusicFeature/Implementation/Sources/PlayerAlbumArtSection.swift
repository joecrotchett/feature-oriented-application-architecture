import DesignSystem
import SwiftUI

/// Album art image with song title and artist name beneath.
/// Uses retained metadata from the engine so art persists after stop.
struct PlayerAlbumArtSection: View {
    let musicEngine: MusicEngine
    let playerEngine: FullScreenPlayerEngine
    /// Prefer live metadata from MusicEngine; fall back to retained snapshot.
    private var displayArtURL: URL? {
        musicEngine.albumArtURL ?? playerEngine.lastAlbumArtURL
    }

    private var displaySongTitle: String? {
        musicEngine.songTitle ?? playerEngine.lastSongTitle
    }

    private var displayArtistName: String? {
        musicEngine.artistName ?? playerEngine.lastArtistName
    }

    var body: some View {
        VStack(spacing: DesignSystem.Spacing.section) {
            AlbumArtImage(albumArtURL: displayArtURL)

            VStack(spacing: DesignSystem.Spacing.small) {
                Text(displaySongTitle ?? "")
                    .font(.title2)
                    .bold()
                    .lineLimit(2)
                    .multilineTextAlignment(.center)

                Text(displayArtistName ?? "")
                    .font(.title3)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, DesignSystem.Spacing.extraLarge)
    }
}

// MARK: - Album Art Image

private struct AlbumArtImage: View {
    let albumArtURL: URL?

    var body: some View {
        if let albumArtURL {
            AsyncImage(url: albumArtURL) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } placeholder: {
                AlbumArtPlaceholder()
            }
            .frame(
                width: DesignSystem.IconSize.albumArtFullScreen,
                height: DesignSystem.IconSize.albumArtFullScreen,
            )
            .clipShape(.rect(cornerRadius: DesignSystem.CornerRadius.extraLarge))
            .shadow(color: .black.opacity(0.2), radius: 20, y: 10)
        } else {
            AlbumArtPlaceholder()
        }
    }
}

// MARK: - Album Art Placeholder

private struct AlbumArtPlaceholder: View {
    var body: some View {
        RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.extraLarge)
            .fill(Color.gray.opacity(0.1))
            .frame(
                width: DesignSystem.IconSize.albumArtFullScreen,
                height: DesignSystem.IconSize.albumArtFullScreen,
            )
            .overlay {
                Image(systemName: "radio")
                    .font(.largeTitle)
                    .foregroundStyle(.secondary)
            }
            .shadow(color: .black.opacity(0.2), radius: 20, y: 10)
    }
}
