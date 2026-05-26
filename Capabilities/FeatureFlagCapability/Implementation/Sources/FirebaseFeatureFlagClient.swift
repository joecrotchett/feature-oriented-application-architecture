// MARK: - FirebaseFeatureFlagClient

// This is a Capability Implementation module — it wraps Firebase Remote Config
// behind the `FeatureFlagClient` protocol defined in the Interface. This is the only
// place in the codebase where `import FirebaseRemoteConfig` appears.
//
// The `@_exported import` re-exports the Interface so that consumers importing
// `FeatureFlagCapability` automatically get the protocol and domain types.

@_exported import FeatureFlagCapabilityInterface
import FirebaseRemoteConfig
import os

private let logger = Logger(subsystem: "com.joecrotchett.kloveclone", category: "FeatureFlagCapability")

/// Concrete `FeatureFlagClient` implementation backed by Firebase Remote Config.
///
/// The App layer creates an instance and uses it to gate feature visibility.
/// No feature module knows Firebase Remote Config exists.
public struct FirebaseFeatureFlagClient: FeatureFlagClient {
    private let remoteConfig: RemoteConfig

    public init() {
        remoteConfig = RemoteConfig.remoteConfig()

        // Set in-app defaults from the FeatureFlag enum so values are available
        // immediately, before any network fetch completes.
        let defaults = Dictionary(
            uniqueKeysWithValues: FeatureFlag.allCases.map { flag in
                (flag.rawValue, flag.defaultValue as NSObject)
            },
        )
        remoteConfig.setDefaults(defaults)

        // Configure fetch settings — use a reasonable minimum fetch interval.
        // In debug, you may want to set this to 0 for faster iteration.
        let settings = RemoteConfigSettings()
        settings.minimumFetchInterval = 3600 // 1 hour for production
        remoteConfig.configSettings = settings
    }

    // MARK: - Fetch and Activate

    public func fetchAndActivate() async throws {
        do {
            _ = try await remoteConfig.fetchAndActivate()
        } catch {
            throw FeatureFlagError.fetchFailed(error.localizedDescription)
        }
    }

    // MARK: - Read Flag Value

    public func boolValue(for flag: FeatureFlag) -> Bool {
        remoteConfig.configValue(forKey: flag.rawValue).boolValue
    }

    // MARK: - Real-Time Flag Changes

    public var flagChanges: AsyncStream<[FeatureFlag: Bool]> {
        AsyncStream { continuation in
            // Emit current values immediately
            continuation.yield(currentFlagValues())

            // Listen for real-time updates from Firebase Remote Config
            let registration = remoteConfig.addOnConfigUpdateListener { _, error in
                guard error == nil else {
                    logger.warning("Remote Config update failed: \(error!.localizedDescription, privacy: .public)")
                    return
                }

                // Activate the updated config before reading values
                remoteConfig.activate { _, _ in
                    continuation.yield(currentFlagValues())
                }
            }

            continuation.onTermination = { _ in
                registration.remove()
            }
        }
    }

    // MARK: - Private Helpers

    private func currentFlagValues() -> [FeatureFlag: Bool] {
        Dictionary(
            uniqueKeysWithValues: FeatureFlag.allCases.map { flag in
                (flag, boolValue(for: flag))
            },
        )
    }
}
