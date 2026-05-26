import DesignSystem
import SwiftUI

/// Compact player bar pinned above the tab bar when audio is playing or paused.
/// Tapping the bar opens the fullscreen player; the stop button stops playback.
struct MiniPlayerBar: View {
    let engine: MusicEngine
    @Binding var isPlayerPresented: Bool

    var body: some View {
        if engine.shouldShowMiniPlayer {
            Button {
                isPlayerPresented = true
            } label: {
                HStack(spacing: DesignSystem.Spacing.small) {
                    // Album art thumbnail
                    AsyncImage(url: engine.albumArtURL) { image in
                        image.resizable()
                            .aspectRatio(contentMode: .fill)
                    } placeholder: {
                        Color.gray.opacity(0.2)
                    }
                    .frame(
                        width: DesignSystem.IconSize.miniPlayerThumbnail,
                        height: DesignSystem.IconSize.miniPlayerThumbnail,
                    )
                    .clipShape(.rect(cornerRadius: DesignSystem.CornerRadius.extraSmall))

                    // Song title + artist
                    VStack(alignment: .leading, spacing: DesignSystem.Spacing.inlineText) {
                        Text(engine.songTitle ?? engine.stationName)
                            .font(.subheadline)
                            .bold()
                            .foregroundStyle(.primary)
                            .lineLimit(1)

                        if let artistName = engine.artistName {
                            Text(artistName)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                    }

                    Spacer()

                    // Stop button — intercepts tap before outer button
                    Button("Stop", systemImage: "stop.fill") {
                        engine.stop()
                    }
                    .labelStyle(.iconOnly)
                    .font(.title3)
                    .foregroundStyle(.primary)
                    .frame(width: DesignSystem.minimumTapTarget, height: DesignSystem.minimumTapTarget)
                }
                .padding(DesignSystem.Spacing.small)
                .background(Color(.systemBackground))
                .clipShape(.rect(cornerRadius: DesignSystem.CornerRadius.medium))
                .overlay(
                    RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.medium)
                        .stroke(Color(.systemGray6), lineWidth: 1),
                )
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
            }
            .buttonStyle(.plain)
            .padding(.horizontal, DesignSystem.Spacing.medium)
            .padding(.bottom, DesignSystem.Spacing.small)
            .transition(.move(edge: .bottom).combined(with: .opacity))
        }
    }
}

// MARK: - Previews

#if canImport(MusicFeatureTestSupport)
    import MusicFeatureTestSupport

    #Preview("Playing") {
        VStack {
            Spacer()
            MiniPlayerBar(
                engine: {
                    let e = MusicEngine(
                        audioClient: FakeAudioPlaybackClient(initialState: .playing),
                        nowPlayingService: FakeNowPlayingService(),
                        errorReporter: FakeErrorReporter(),
                    )
                    e.songTitle = "Testimony"
                    e.artistName = "Terrian"
                    return e
                }(),
                isPlayerPresented: .constant(false),
            )
        }
    }

    #Preview("Hidden - Idle") {
        VStack {
            Spacer()
            MiniPlayerBar(
                engine: MusicEngine(
                    audioClient: FakeAudioPlaybackClient(),
                    nowPlayingService: FakeNowPlayingService(),
                    errorReporter: FakeErrorReporter(),
                ),
                isPlayerPresented: .constant(false),
            )
        }
    }
#endif
