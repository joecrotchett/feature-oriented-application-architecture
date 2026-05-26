import CloudStorageCapabilityInterface

/// Concrete `UserProfileRepository` backed by cloud document storage.
///
/// Uses `CloudStorageClient` to persist user profiles to a "users" collection.
/// Each document is keyed by the Firebase UID, making lookups O(1).
public struct CloudUserProfileRepository: UserProfileRepository {
    private let storageClient: any CloudStorageClient
    private let collection = "users"

    public init(storageClient: any CloudStorageClient) {
        self.storageClient = storageClient
    }

    public func getProfile(userId: String) async throws -> UserProfile? {
        try await storageClient.getDocument(
            collection: collection,
            documentId: userId,
            type: UserProfile.self,
        )
    }

    public func saveProfile(_ profile: UserProfile) async throws {
        try await storageClient.setDocument(
            profile,
            collection: collection,
            documentId: profile.id,
        )
    }

    public func deleteProfile(userId: String) async throws {
        try await storageClient.deleteDocument(
            collection: collection,
            documentId: userId,
        )
    }
}
