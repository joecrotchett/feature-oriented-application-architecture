import Foundation

public enum AuthenticationError: Error, Sendable, Equatable {
    case invalidEmail
    case wrongPassword
    case emailAlreadyInUse
    case weakPassword
    case userNotFound
    case networkError
    case tooManyRequests
    case cancelled
    case unknown(String)
}
