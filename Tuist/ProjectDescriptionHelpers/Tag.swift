// MARK: - Tags
// Tags enable focused generation with `tuist generate --filter <tag>`.
// Each target includes its tag via `metadata: .metadata(tags: [Tag.xxx])`.
// This lets developers generate only the targets they're working on,
// speeding up workspace load times and enabling `tuist cache` granularity.

public enum Tag {
    // Feature tags
    public static let music = "music"

    // Capability tags
    public static let network = "network"
    public static let authentication = "authentication"
    public static let featureFlag = "feature-flag"
    public static let cloudStorage = "cloud-storage"
    public static let telemetry = "telemetry"
    public static let audioPlayback = "audio-playback"
    public static let onboarding = "onboarding"
    public static let faith = "faith"
    public static let more = "more"
}
