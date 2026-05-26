// MARK: - FirebaseCloudStorageClient

// This is a Capability Implementation module — it wraps Firebase Firestore
// behind the `CloudStorageClient` protocol defined in the Interface. This is the only
// place in the codebase where `import FirebaseFirestore` appears.
//
// The `@_exported import` re-exports the Interface so that consumers importing
// `CloudStorageCapability` automatically get the protocol and domain types.

import Foundation

@_exported import CloudStorageCapabilityInterface
import FirebaseFirestore

/// Concrete `CloudStorageClient` implementation backed by Firebase Firestore.
///
/// The App layer creates an instance and injects it into feature factories.
/// Features only see the `CloudStorageClient` protocol — they don't know Firestore exists.
public struct FirebaseCloudStorageClient: CloudStorageClient {
    private let db: Firestore

    public init() {
        db = Firestore.firestore()
    }

    // MARK: - Get Document

    public func getDocument<T: Codable & Sendable>(
        collection: String,
        documentId: String,
        type _: T.Type,
    ) async throws -> T? {
        do {
            let snapshot = try await db.collection(collection).document(documentId).getDocument()
            guard snapshot.exists else { return nil }
            return try snapshot.data(as: T.self)
        } catch let error as CloudStorageError {
            throw error
        } catch let error as DecodingError {
            throw CloudStorageError.decodingFailed(error.localizedDescription)
        } catch {
            throw mapFirestoreError(error)
        }
    }

    // MARK: - Set Document

    public func setDocument(
        _ value: some Codable & Sendable,
        collection: String,
        documentId: String,
    ) async throws {
        do {
            try await db.collection(collection).document(documentId).setData(from: value)
        } catch let error as EncodingError {
            throw CloudStorageError.encodingFailed(error.localizedDescription)
        } catch {
            throw mapFirestoreError(error)
        }
    }

    // MARK: - Merge Document

    public func mergeDocument(
        _ value: some Codable & Sendable,
        collection: String,
        documentId: String,
    ) async throws {
        do {
            try await db.collection(collection).document(documentId).setData(from: value, merge: true)
        } catch let error as EncodingError {
            throw CloudStorageError.encodingFailed(error.localizedDescription)
        } catch {
            throw mapFirestoreError(error)
        }
    }

    // MARK: - Delete Document

    public func deleteDocument(
        collection: String,
        documentId: String,
    ) async throws {
        do {
            try await db.collection(collection).document(documentId).delete()
        } catch {
            throw mapFirestoreError(error)
        }
    }

    // MARK: - Error Mapping

    private func mapFirestoreError(_ error: Error) -> CloudStorageError {
        let nsError = error as NSError
        guard nsError.domain == FirestoreErrorDomain else {
            return .unknown(error.localizedDescription)
        }

        guard let errorCode = FirestoreErrorCode.Code(rawValue: nsError.code) else {
            return .unknown(error.localizedDescription)
        }

        switch errorCode {
        case .notFound:
            return .documentNotFound
        case .permissionDenied, .unauthenticated:
            return .permissionDenied
        case .resourceExhausted:
            return .quotaExceeded
        case .unavailable:
            return .unavailable
        case .cancelled, .deadlineExceeded:
            return .networkError(error.localizedDescription)
        default:
            return .unknown(error.localizedDescription)
        }
    }
}
