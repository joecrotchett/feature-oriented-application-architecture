import FeatureFlagCapabilityInterface
import Testing

// MARK: - FeatureFlag Enum Tests

struct FeatureFlagTests {
    // MARK: Boundaries

    @Test("Given FeatureFlag allCases, then count matches expected number of flags")
    func allCasesCount() {
        #expect(FeatureFlag.allCases.count == 4) // placeholder + musicEnabled + faithEnabled + moreEnabled
    }
}

// MARK: - FeatureFlagError Tests

struct FeatureFlagErrorTests {
    @Test(
        "Given each FeatureFlagError case, then it conforms to Error",
        arguments: [
            FeatureFlagError.fetchFailed("timeout"),
            FeatureFlagError.activationFailed("stale config"),
            FeatureFlagError.unknown("something went wrong"),
        ],
    )
    func errorConformance(error: FeatureFlagError) {
        #expect(error is any Error)
    }

    @Test("Given fetchFailed error, then associated value is preserved")
    func fetchFailedPreservesMessage() {
        if case let .fetchFailed(message) = FeatureFlagError.fetchFailed("timeout") {
            #expect(message == "timeout")
        } else {
            Issue.record("Expected .fetchFailed case")
        }
    }

    @Test("Given unknown error, then associated value is preserved")
    func unknownPreservesMessage() {
        if case let .unknown(message) = FeatureFlagError.unknown("something went wrong") {
            #expect(message == "something went wrong")
        } else {
            Issue.record("Expected .unknown case")
        }
    }
}

// MARK: - FakeFeatureFlagClient Tests

struct FakeFeatureFlagClientTests {
    // MARK: Default Behavior

    @Test("Given no overrides, when boolValue called, then returns flag defaultValue for each flag")
    func defaultBoolValues() {
        let client = FakeFeatureFlagClient()
        for flag in FeatureFlag.allCases {
            #expect(client.boolValue(for: flag) == flag.defaultValue)
        }
    }

    // MARK: Fetch and Activate

    @Test("Given default fake, when fetchAndActivate called, then completes without throwing")
    func fetchAndActivateSucceeds() async throws {
        let client = FakeFeatureFlagClient()
        try await client.fetchAndActivate()
    }

    @Test("Given shouldThrowOnFetch is true, when fetchAndActivate called, then throws FeatureFlagError")
    func fetchAndActivateThrows() async {
        let client = FakeFeatureFlagClient(shouldThrowOnFetch: true)
        await #expect(throws: FeatureFlagError.self) {
            try await client.fetchAndActivate()
        }
    }

    // MARK: Flag Changes Stream

    @Test("Given no overrides, when observing flagChanges, then emits dictionary with defaults")
    func flagChangesEmitsDefaults() async {
        let client = FakeFeatureFlagClient()

        for await values in client.flagChanges {
            for flag in FeatureFlag.allCases {
                #expect(values[flag] == flag.defaultValue)
            }
            break
        }
    }
}

// MARK: - Version Test

@Test("FeatureFlagCapability version is 1.0")
func featureFlagCapabilityVersion() {
    #expect(FeatureFlagCapabilityVersion.version == "1.0")
}
