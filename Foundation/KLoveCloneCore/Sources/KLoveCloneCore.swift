// MARK: - KLoveCloneCore

// Foundation module for app-specific core types shared across features.
// Unlike CommonFoundation (generic utilities) or DesignSystem (UI),
// this module holds types specific to the KLoveClone domain that
// multiple features need but that don't belong to any single feature.

import Foundation

/// Version marker for the KLoveCloneCore module.
public enum KLoveCloneCore {
    public static var version = "1.0"
}

// MARK: - App Constants

/// App-wide constants shared across features.
public enum AppConstants {
    /// The default animation duration used across features.
    public static let defaultAnimationDuration: Double = 0.3

    /// The app's bundle identifier prefix.
    public static let bundleIDPrefix = "app.fatbaby.dev"
}

// MARK: - App Errors

/// Errors shared across features.
public enum AppError: Error, Sendable {
    /// The requested feature is not available on this device.
    case featureUnavailable(String)

    /// A required permission was not granted.
    case permissionDenied(String)

    /// An unexpected error occurred.
    case unexpected(String)
}
