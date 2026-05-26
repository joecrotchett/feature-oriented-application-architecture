import CloudStorageCapabilityInterface
import Foundation

/// Configurable fake for previews, ExampleApps, and tests.
/// Depends only on CloudStorageCapabilityInterface — never on Firestore.
public final class FakeCloudStorageClient: CloudStorageClient, @unchecked Sendable {
    public var shouldSucceed: Bool

    /// In-memory document store: collection name -> (document ID -> encoded Data).
    public var store: [String: [String: Data]]

    public init(shouldSucceed: Bool = true) {
        self.shouldSucceed = shouldSucceed
        store = [:]
    }

    public func getDocument<T: Codable & Sendable>(
        collection: String,
        documentId: String,
        type _: T.Type,
    ) async throws -> T? {
        if !shouldSucceed {
            throw CloudStorageError.unknown("Fake failure")
        }

        guard let data = store[collection]?[documentId] else {
            return nil
        }

        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw CloudStorageError.decodingFailed(error.localizedDescription)
        }
    }

    public func setDocument(
        _ value: some Codable & Sendable,
        collection: String,
        documentId: String,
    ) async throws {
        if !shouldSucceed {
            throw CloudStorageError.unknown("Fake failure")
        }

        let data: Data
        do {
            data = try JSONEncoder().encode(value)
        } catch {
            throw CloudStorageError.encodingFailed(error.localizedDescription)
        }

        store[collection, default: [:]][documentId] = data
    }

    public func mergeDocument(
        _ value: some Codable & Sendable,
        collection: String,
        documentId: String,
    ) async throws {
        // For a fake, merge behaves the same as set — overwrites the document.
        try await setDocument(value, collection: collection, documentId: documentId)
    }

    public func deleteDocument(
        collection: String,
        documentId: String,
    ) async throws {
        if !shouldSucceed {
            throw CloudStorageError.unknown("Fake failure")
        }

        store[collection]?[documentId] = nil
    }
}
