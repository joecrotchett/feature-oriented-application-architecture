import DesignSystem
import SwiftUI

/// Pill-shaped footer toolbar with timer, lyrics, favorite, and stations buttons.
struct PlayerToolbar: View {
    let playerEngine: FullScreenPlayerEngine
    var body: some View {
        HStack(spacing: 0) {
            PlayerToolbarButton(
                title: playerEngine.activeSleepTimer?.displayName ?? "Timer",
                systemImage: "timer",
                isActive: playerEngine.activeSleepTimer != nil
            ) {
                playerEngine.isTimerSheetPresented = true
            }

            PlayerToolbarButton(title: "Lyrics", systemImage: "text.quote", isDisabled: true) {}

            FavoriteButton(engine: playerEngine)

            PlayerToolbarButton(title: "Stations", systemImage: "dot.radiowaves.left.and.right", isDisabled: true) {}
        }
        .padding(.vertical, DesignSystem.Spacing.medium)
        .padding(.horizontal, DesignSystem.Spacing.small)
        .background {
            Capsule()
                .fill(DesignSystem.SurfaceColor.playerToolbar)
                .shadow(color: .black.opacity(0.05), radius: 5)
        }
        .padding(.horizontal, DesignSystem.Spacing.large)
        .padding(.bottom, DesignSystem.Spacing.section)
    }
}
