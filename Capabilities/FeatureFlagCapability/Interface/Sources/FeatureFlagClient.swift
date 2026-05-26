/// Protocol defining the feature flag contract.
///
/// Feature flags are a composition concern handled in the App layer.
/// The App layer creates an instance and reads flag values to decide
/// which features to show. No Feature module depends on this protocol.
public protocol FeatureFlagClient: Sendable {
    /// Fetch the latest flag values from the remote source and activate them.
    /// Call this once at app startup. Throws if the network fetch fails,
    /// but local defaults remain usable regardless.
    func fetchAndActivate() async throws

    /// Returns the current boolean value for the given flag.
    /// If remote values haven't been fetched, returns the flag's default value.
    func boolValue(for flag: FeatureFlag) -> Bool

    /// An async stream that emits the full set of flag values whenever any flag changes.
    /// Useful for real-time updates via Firebase Remote Config's real-time listener.
    var flagChanges: AsyncStream<[FeatureFlag: Bool]> { get }
}
