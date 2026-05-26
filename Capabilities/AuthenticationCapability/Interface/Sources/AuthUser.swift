import Foundation

public struct AuthUser: Sendable, Equatable, Identifiable {
    public let id: String
    public let email: String?
    public let displayName: String?
    public let isEmailVerified: Bool

    public init(id: String, email: String?, displayName: String?, isEmailVerified: Bool) {
        self.id = id
        self.email = email
        self.displayName = displayName
        self.isEmailVerified = isEmailVerified
    }
}
