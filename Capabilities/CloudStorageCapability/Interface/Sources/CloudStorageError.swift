import Foundation

/// Errors that can occur during cloud document storage operations.
public enum CloudStorageError: Error, Sendable, Equatable {
    case documentNotFound
    case permissionDenied
    case encodingFailed(String)
    case decodingFailed(String)
    case networkError(String)
    case quotaExceeded
    case unavailable
    case unknown(String)
}
