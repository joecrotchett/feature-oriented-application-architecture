import Foundation

/// Errors that can occur during feature flag operations.
public enum FeatureFlagError: Error, Sendable, Equatable {
    case fetchFailed(String)
    case activationFailed(String)
    case unknown(String)
}
