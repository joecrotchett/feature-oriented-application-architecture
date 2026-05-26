import CoreGraphics
import SwiftUI

public enum DesignSystem {
    public static var version = "1.0"

    public enum Spacing {
        public static let inlineText: CGFloat = 4
        public static let small: CGFloat = 8
        public static let medium: CGFloat = 16
        public static let buttonVerticalCompact: CGFloat = 14
        public static let buttonVertical: CGFloat = 18
        public static let large: CGFloat = 24
        public static let extraLarge: CGFloat = 32
        public static let section: CGFloat = 48
    }

    public enum CornerRadius {
        public static let extraSmall: CGFloat = 4
        public static let small: CGFloat = 8
        public static let medium: CGFloat = 12
        public static let large: CGFloat = 16
        public static let card: CGFloat = 20
        public static let extraLarge: CGFloat = 24
    }

    /// Apple HIG minimum tap target size (44x44pt).
    public static let minimumTapTarget: CGFloat = 44

    public enum IconSize {
        public static let brandLogo: CGFloat = 40
        public static let logo: CGFloat = 80
        public static let albumArt: CGFloat = 200
        public static let albumArtFullScreen: CGFloat = 320
        public static let miniPlayerThumbnail: CGFloat = 40
        public static let playButton: CGFloat = 96
        public static let playButtonIcon: CGFloat = 32
    }

    public enum SurfaceColor {
        public static let screenBackground = Color(.secondarySystemBackground)
        public static let card = Color(.systemBackground)
        public static let playerToolbar = Color(.secondarySystemGroupedBackground)
        public static let timerSheet = Color(.systemGroupedBackground)
    }

    public enum MessageColor {
        public static let user: Color = .green
        public static let ai: Color = .blue
        public static let error: Color = .red
        public static let loadingBackground: Color = .blue.opacity(0.3)
    }

    public enum BrandColor {
        public static let kLoveBlue = Color(red: 0 / 255, green: 174 / 255, blue: 239 / 255) // #00AEEF
        public static let kLovePink = Color(red: 255 / 255, green: 75 / 255, blue: 145 / 255) // #FF4B91
    }

    public enum BrandImage {
        /// K-LOVE logo image from DesignSystem asset catalog.
        public static let kLoveLogo = Image("klove-logo", bundle: .module)
        /// White K-LOVE logo for use on blue backgrounds.
        public static let kLoveLogoWhite = Image("klove-logo-white", bundle: .module)
    }
}

// MARK: - Shared Button Styles

public struct PrimaryButtonStyle: ButtonStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .bold()
            .foregroundStyle(Color(.systemBackground))
            .frame(maxWidth: .infinity)
            .padding(.vertical, DesignSystem.Spacing.buttonVertical)
            .background(Color(.label))
            .clipShape(.capsule)
            .opacity(configuration.isPressed ? 0.8 : 1.0)
    }
}

public extension ButtonStyle where Self == PrimaryButtonStyle {
    static var primary: PrimaryButtonStyle {
        PrimaryButtonStyle()
    }
}

public struct BrandButtonStyle: ButtonStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .bold()
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, DesignSystem.Spacing.buttonVertical)
            .background(DesignSystem.BrandColor.kLoveBlue)
            .clipShape(.capsule)
            .shadow(color: .black.opacity(0.15), radius: 10, x: 0, y: 5)
            .opacity(configuration.isPressed ? 0.8 : 1.0)
    }
}

public extension ButtonStyle where Self == BrandButtonStyle {
    static var brand: BrandButtonStyle {
        BrandButtonStyle()
    }
}
