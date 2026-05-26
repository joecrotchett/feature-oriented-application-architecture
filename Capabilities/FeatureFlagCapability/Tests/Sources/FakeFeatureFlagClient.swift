import FeatureFlagCapabilityInterface

/// Configurable fake `FeatureFlagClient` for App-layer tests.
///
/// Since no Feature module depends on `FeatureFlagCapabilityInterface`,
/// this fake lives in `App/Tests/` rather than a Feature's TestSupport.
struct FakeFeatureFlagClient: FeatureFlagClient {
    var overrides: [FeatureFlag: Bool] = [:]
    var shouldThrowOnFetch = false

    func fetchAndActivate() async throws {
        if shouldThrowOnFetch {
            throw FeatureFlagError.fetchFailed("Fake fetch failure")
        }
    }

    func boolValue(for flag: FeatureFlag) -> Bool {
        overrides[flag] ?? flag.defaultValue
    }

    var flagChanges: AsyncStream<[FeatureFlag: Bool]> {
        AsyncStream { continuation in
            let values = Dictionary(
                uniqueKeysWithValues: FeatureFlag.allCases.map { flag in
                    (flag, overrides[flag] ?? flag.defaultValue)
                },
            )
            continuation.yield(values)
            continuation.finish()
        }
    }
}
