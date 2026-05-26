import AuthenticationCapabilityInterface
import AuthenticationServices

/// Fake conformance of `AuthenticationClient` for SwiftUI previews, ExampleApps, and unit tests.
/// Depends only on Interface — never on Implementation or Firebase.
public final class FakeAuthenticationClient: AuthenticationClient, @unchecked Sendable {
    public var shouldSucceed: Bool
    public var fakeUser: AuthUser
    /// When set, all failing methods throw this error instead of their default.
    public var failureError: AuthenticationError?
    private var _currentUser: AuthUser?
    private var continuation: AsyncStream<AuthUser?>.Continuation?

    public init(
        shouldSucceed: Bool = true,
        fakeUser: AuthUser = AuthUser(
            id: "fake-uid",
            email: "test@example.com",
            displayName: "Test User",
            isEmailVerified: true,
        ),
        failureError: AuthenticationError? = nil,
    ) {
        self.shouldSucceed = shouldSucceed
        self.fakeUser = fakeUser
        self.failureError = failureError
    }

    public var currentUser: AuthUser? {
        _currentUser
    }

    public var authStateChanges: AsyncStream<AuthUser?> {
        AsyncStream { continuation in
            self.continuation = continuation
            continuation.yield(self._currentUser)
        }
    }

    public func signIn(email _: String, password _: String) async throws -> AuthUser {
        guard shouldSucceed else { throw failureError ?? .wrongPassword }
        _currentUser = fakeUser
        continuation?.yield(fakeUser)
        return fakeUser
    }

    public func signUp(email _: String, password _: String) async throws -> AuthUser {
        guard shouldSucceed else { throw failureError ?? .emailAlreadyInUse }
        _currentUser = fakeUser
        continuation?.yield(fakeUser)
        return fakeUser
    }

    public func signInWithGoogle(presenting _: UIWindow) async throws -> AuthUser {
        guard shouldSucceed else { throw failureError ?? .cancelled }
        _currentUser = fakeUser
        continuation?.yield(fakeUser)
        return fakeUser
    }

    public func signInWithApple(credential _: ASAuthorizationAppleIDCredential, nonce _: String) async throws -> AuthUser {
        guard shouldSucceed else { throw failureError ?? .cancelled }
        _currentUser = fakeUser
        continuation?.yield(fakeUser)
        return fakeUser
    }

    public func sendPasswordReset(to _: String) async throws {
        guard shouldSucceed else { throw failureError ?? .userNotFound }
    }

    public func signOut() throws {
        _currentUser = nil
        continuation?.yield(nil)
    }
}
