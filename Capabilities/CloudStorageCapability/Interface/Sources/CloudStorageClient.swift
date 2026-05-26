import Foundation

/// Protocol defining the cloud document storage contract.
///
/// Features depend on this protocol, never on the concrete Firestore
/// implementation. All operations use `Codable` types and string-based
/// collection/document paths, making the protocol SDK-agnostic.
public protocol CloudStorageClient: Sendable {
    /// Retrieve a document by its ID from a collection.
    /// Returns `nil` if the document does not exist.
    func getDocument<T: Codable & Sendable>(
        collection: String,
        documentId: String,
        type: T.Type,
    ) async throws -> T?

    /// Create or overwrite a document in a collection.
    func setDocument(
        _ value: some Codable & Sendable,
        collection: String,
        documentId: String,
    ) async throws

    /// Merge fields into an existing document without overwriting it entirely.
    /// Creates the document if it does not exist.
    func mergeDocument(
        _ value: some Codable & Sendable,
        collection: String,
        documentId: String,
    ) async throws

    /// Delete a document from a collection.
    func deleteDocument(
        collection: String,
        documentId: String,
    ) async throws
}
