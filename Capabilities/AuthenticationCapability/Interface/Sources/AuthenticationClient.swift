import AuthenticationServices

public protocol AuthenticationClient: Sendable {
    func signIn(email: String, password: String) async throws -> AuthUser
    func signUp(email: String, password: String) async throws -> AuthUser
    func signInWithGoogle(presenting window: UIWindow) async throws -> AuthUser
    func signInWithApple(credential: ASAuthorizationAppleIDCredential, nonce: String) async throws -> AuthUser
    func sendPasswordReset(to email: String) async throws
    func signOut() throws
    var currentUser: AuthUser? { get }
    var authStateChanges: AsyncStream<AuthUser?> { get }
}
