import Foundation

/// A user's profile persisted to cloud storage.
///
/// Lives in the Interface so other features can access user profile data
/// (e.g., display the user's name or photo) without depending on the
/// AuthenticationFeature Implementation.
public struct UserProfile: Codable, Sendable, Equatable, Identifiable {
    public let id: String
    public var email: String
    public var displayName: String
    public var photoURL: String?
    public var createdAt: Date
    public var updatedAt: Date
    public var hasCompletedOnboarding: Bool

    public init(
        id: String,
        email: String,
        displayName: String,
        photoURL: String? = nil,
        createdAt: Date,
        updatedAt: Date,
        hasCompletedOnboarding: Bool = false,
    ) {
        self.id = id
        self.email = email
        self.displayName = displayName
        self.photoURL = photoURL
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.hasCompletedOnboarding = hasCompletedOnboarding
    }

    // Custom decoder: defaults hasCompletedOnboarding to false when the field
    // is missing from older Firestore documents created before onboarding existed.
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        email = try container.decode(String.self, forKey: .email)
        displayName = try container.decode(String.self, forKey: .displayName)
        photoURL = try container.decodeIfPresent(String.self, forKey: .photoURL)
        createdAt = try container.decode(Date.self, forKey: .createdAt)
        updatedAt = try container.decode(Date.self, forKey: .updatedAt)
        hasCompletedOnboarding = try container.decodeIfPresent(Bool.self, forKey: .hasCompletedOnboarding) ?? false
    }
}
