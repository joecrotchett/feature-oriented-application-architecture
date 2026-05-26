import DesignSystem
import SwiftUI

/// Bottom sheet for selecting a sleep timer duration.
struct SleepTimerSheet: View {
    let playerEngine: FullScreenPlayerEngine
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: DesignSystem.Spacing.large) {
            Text("Stop audio in...")
                .font(.title3)
                .fontWeight(.medium)

            TimerDurationList(playerEngine: playerEngine, dismiss: dismiss)

            CloseButton(dismiss: dismiss)
        }
        .padding(DesignSystem.Spacing.large)
        .padding(.bottom, DesignSystem.Spacing.extraLarge)
        .background(DesignSystem.SurfaceColor.timerSheet)
    }
}

// MARK: - Timer Duration List

private struct TimerDurationList: View {
    let playerEngine: FullScreenPlayerEngine
    let dismiss: DismissAction

    var body: some View {
        VStack(spacing: 0) {
            ForEach(SleepTimerDuration.allCases, id: \.self) { duration in
                Button {
                    playerEngine.setSleepTimer(duration)
                    dismiss()
                } label: {
                    Text(duration.displayName)
                        .font(.headline)
                        .foregroundStyle(.primary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, DesignSystem.Spacing.buttonVertical)
                        .background(Color(.systemBackground))
                }

                if duration != SleepTimerDuration.allCases.last {
                    Divider()
                        .padding(.horizontal)
                }
            }
        }
        .clipShape(.rect(cornerRadius: DesignSystem.CornerRadius.extraLarge))
    }
}

// MARK: - Close Button

private struct CloseButton: View {
    let dismiss: DismissAction

    var body: some View {
        Button("Close") {
            dismiss()
        }
        .font(.headline)
        .bold()
        .foregroundStyle(.primary)
        .frame(maxWidth: .infinity)
        .padding(.vertical, DesignSystem.Spacing.medium)
        .background(Color(.systemBackground))
        .clipShape(.capsule)
    }
}

// MARK: - Previews

#if canImport(MusicFeatureTestSupport)
    import MusicFeatureTestSupport

    #Preview("Sleep Timer") {
        Color.clear
            .sheet(isPresented: .constant(true)) {
                SleepTimerSheet(
                    playerEngine: FullScreenPlayerEngine(
                        musicEngine: MusicEngine(
                            audioClient: FakeAudioPlaybackClient(),
                            nowPlayingService: FakeNowPlayingService(),
                            errorReporter: FakeErrorReporter(),
                        ),
                        favoriteSongRepository: FakeFavoriteSongRepository(),
                        appLogger: FakeAppLogger(),
                        errorReporter: FakeErrorReporter(),
                        userId: nil,
                    ),
                )
                .presentationDetents([.medium])
            }
    }
#endif
