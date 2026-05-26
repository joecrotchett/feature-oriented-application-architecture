/// Known feature flags with compile-time safety.
///
/// Each case maps to a Firebase Remote Config key and carries a default value.
/// Add new flags here as the app grows. The raw value is the Remote Config key.
///
/// Example:
/// ```swift
/// case myFeatureEnabled = "ff_my_feature_enabled"
/// ```
public enum FeatureFlag: String, Sendable, CaseIterable, Hashable {
    // Add feature flag cases here as the app grows.
    // Example: case radioEnabled = "ff_radio_enabled"
    case _placeholder
    case musicEnabled = "ff_music_enabled"
    case faithEnabled = "ff_faith_enabled"
    case moreEnabled = "ff_more_enabled"

    /// The fallback value used when Remote Config hasn't fetched yet or the key is missing.
    /// Defaults are `true` so features are visible unless explicitly disabled remotely.
    public var defaultValue: Bool {
        switch self {
        case ._placeholder: false
        case .musicEnabled: true
        case .faithEnabled: true
        case .moreEnabled: true
        }
    }
}
