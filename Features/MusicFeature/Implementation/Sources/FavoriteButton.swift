import DesignSystem
import SwiftUI

/// Favorite button with floating hearts animation for the player toolbar.
struct FavoriteButton: View {
    let engine: FullScreenPlayerEngine

    var body: some View {
        Button {
            Task {
                await engine.toggleFavorite()
            }
        } label: {
            VStack(spacing: DesignSystem.Spacing.inlineText) {
                Image(systemName: engine.isFavorite ? "heart.fill" : "heart")
                    .font(.title3)
                    .overlay {
                        // Hearts float upward from the icon position
                        ForEach(engine.activeHearts) { heart in
                            FloatingHeartView(
                                particle: heart,
                                color: DesignSystem.BrandColor.kLoveBlue,
                            )
                        }
                    }

                Text(engine.isFavorite ? "Unfavorite" : "Favorite")
                    .font(.caption2)
                    .fontWeight(.medium)
            }
            .foregroundStyle(favoriteColor)
            .frame(maxWidth: .infinity)
        }
        .opacity(engine.isSavingFavorite ? 0.5 : 1.0)
    }

    private var favoriteColor: some ShapeStyle {
        if !engine.canFavorite {
            return AnyShapeStyle(.tertiary)
        }
        if engine.isFavorite {
            return AnyShapeStyle(DesignSystem.BrandColor.kLoveBlue)
        }
        return AnyShapeStyle(.primary)
    }
}
