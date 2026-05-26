import DesignSystem
import SwiftUI

/// Hero artist card with gradient overlay and floating play/stop button.
struct MusicHeroCard: View {
    @Bindable var engine: MusicEngine

    /// Placeholder image used when no album art is available from the now playing service.
    private let placeholderImageURL = URL(string: "https://picsum.photos/seed/philwickham/800/800")

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            // Hero image with gradient overlay
            ZStack(alignment: .bottomLeading) {
                AsyncImage(url: engine.albumArtURL ?? placeholderImageURL) { image in
                    image.resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Color.gray.opacity(0.2)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 300) // One-off hero card height
                .clipped()
                .clipShape(.rect(cornerRadius: DesignSystem.CornerRadius.large))
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)

                // Gradient overlay for text readability
                LinearGradient(
                    colors: [.black.opacity(0.6), .clear],
                    startPoint: .bottom,
                    endPoint: .center,
                )
                .clipShape(.rect(cornerRadius: DesignSystem.CornerRadius.large))

                // Song title + artist
                VStack(alignment: .leading, spacing: DesignSystem.Spacing.inlineText) {
                    Text(engine.songTitle ?? engine.stationName)
                        .font(.title2)
                        .bold()
                    if let artistName = engine.artistName {
                        Text(artistName)
                            .font(.headline)
                            .opacity(0.9)
                    }
                }
                .foregroundStyle(.white)
                .padding(DesignSystem.Spacing.large)
            }

            // Floating play/stop button
            Button {
                Task {
                    if engine.isPlaying {
                        engine.stop()
                    } else {
                        if engine.playbackState == .paused {
                            engine.resume()
                        } else {
                            await engine.play()
                        }
                    }
                }
            } label: {
                if engine.playbackState == .loading {
                    ProgressView()
                        .tint(Color(white: 0.1))
                } else {
                    Image(systemName: engine.isPlaying ? "stop.fill" : "play.fill")
                        .font(.title2)
                }
            }
            .foregroundStyle(Color(white: 0.1))
            .frame(width: 64, height: 64) // One-off play button size
            .disabled(engine.playbackState == .loading)
            .background(
                Circle()
                    .fill(.white)
                    .shadow(color: .black.opacity(0.15), radius: 10, x: 0, y: 5)
                    .overlay(
                        Circle()
                            .stroke(Color.orange.opacity(0.4), lineWidth: 2),
                    ),
            )
            .offset(x: -DesignSystem.Spacing.extraLarge, y: DesignSystem.Spacing.large)
        }
        .padding(.horizontal, DesignSystem.Spacing.medium)
        .padding(.top, -DesignSystem.Spacing.medium) // Overlap slightly with blue header
    }
}

// MARK: - Previews

#if canImport(MusicFeatureTestSupport)
    import MusicFeatureTestSupport

    #Preview("Idle") {
        MusicHeroCard(
            engine: MusicEngine(
                audioClient: FakeAudioPlaybackClient(),
                nowPlayingService: FakeNowPlayingService(),
                errorReporter: FakeErrorReporter(),
            ),
        )
    }

    #Preview("Playing") {
        MusicHeroCard(
            engine: MusicEngine(
                audioClient: FakeAudioPlaybackClient(initialState: .playing),
                nowPlayingService: FakeNowPlayingService(),
                errorReporter: FakeErrorReporter(),
            ),
        )
    }
#endif
