/// Repository protocol for user profile persistence.
///
/// Lives in the Interface so the concrete implementation (which uses
/// `CloudStorageClient`) is in Implementation, while fakes in TestSupport
/// depend only on this protocol.
public protocol UserProfileRepository: Sendable {
    /// Retrieve a user profile by user ID. Returns `nil` if no profile exists.
    func getProfile(userId: String) async throws -> UserProfile?

    /// Save a user profile. Creates or overwrites the profile for the given user ID.
    func saveProfile(_ profile: UserProfile) async throws

    /// Delete a user profile by user ID.
    func deleteProfile(userId: String) async throws
}
