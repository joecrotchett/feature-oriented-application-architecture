import AuthenticationFeatureInterface
import Foundation

/// Fake conformance of `UserProfileRepository` for SwiftUI previews, ExampleApps, and unit tests.
/// Depends only on Interface — never on Implementation or CloudStorageCapability.
public final class FakeUserProfileRepository: UserProfileRepository, @unchecked Sendable {
    public var shouldSucceed: Bool
    public var storedProfiles: [String: UserProfile]

    public init(
        shouldSucceed: Bool = true,
        storedProfiles: [String: UserProfile] = [:],
    ) {
        self.shouldSucceed = shouldSucceed
        self.storedProfiles = storedProfiles
    }

    public func getProfile(userId: String) async throws -> UserProfile? {
        guard shouldSucceed else {
            throw FakeUserProfileError.simulatedFailure
        }
        return storedProfiles[userId]
    }

    public func saveProfile(_ profile: UserProfile) async throws {
        guard shouldSucceed else {
            throw FakeUserProfileError.simulatedFailure
        }
        storedProfiles[profile.id] = profile
    }

    public func deleteProfile(userId: String) async throws {
        guard shouldSucceed else {
            throw FakeUserProfileError.simulatedFailure
        }
        storedProfiles.removeValue(forKey: userId)
    }
}

/// Simple error for fake failure simulation.
enum FakeUserProfileError: Error, LocalizedError {
    case simulatedFailure

    var errorDescription: String? {
        "Simulated profile repository failure."
    }
}
