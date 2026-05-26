import DesignSystem
import SwiftUI

/// Large circular play/stop button with animated gradient ring.
struct PlayerPlayButton: View {
    let musicEngine: MusicEngine

    private let gradientColors: [Color] = [.orange, .red, .purple]

    var body: some View {
        Button {
            Task {
                if musicEngine.isPlaying {
                    musicEngine.pause()
                } else if musicEngine.playbackState == .paused {
                    musicEngine.resume()
                } else {
                    await musicEngine.play()
                }
            }
        } label: {
            ZStack {
                // Gradient glow background
                Circle()
                    .fill(
                        LinearGradient(
                            colors: gradientColors,
                            startPoint: .leading,
                            endPoint: .trailing,
                        ),
                    )
                    .frame(
                        width: DesignSystem.IconSize.playButton + 4,
                        height: DesignSystem.IconSize.playButton + 4,
                    )
                    .blur(radius: 15)
                    .opacity(0.5)

                // White circle with gradient stroke ring
                Circle()
                    .fill(.white)
                    .frame(
                        width: DesignSystem.IconSize.playButton,
                        height: DesignSystem.IconSize.playButton,
                    )
                    .shadow(color: .black.opacity(0.1), radius: 10)
                    .overlay {
                        Circle()
                            .stroke(
                                LinearGradient(
                                    colors: gradientColors,
                                    startPoint: .leading,
                                    endPoint: .trailing,
                                ),
                                lineWidth: 4,
                            )
                    }

                // Play/pause icon or loading spinner
                if musicEngine.playbackState == .loading {
                    ProgressView()
                        .tint(Color(white: 0.1))
                } else {
                    Image(systemName: musicEngine.isPlaying ? "pause.fill" : "play.fill")
                        .font(.title)
                        .foregroundStyle(Color(white: 0.1))
                        .offset(x: musicEngine.isPlaying ? 0 : 2)
                }
            }
        }
        .buttonStyle(.plain)
        .disabled(musicEngine.playbackState == .loading)
    }
}
