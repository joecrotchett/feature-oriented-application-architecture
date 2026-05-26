// MARK: - FirebaseAuthenticationClient

// This is a Capability Implementation module — it wraps Firebase Auth and Google Sign-In
// behind the `AuthenticationClient` protocol defined in the Interface. This is the only
// place in the codebase where `import FirebaseAuth` and `import GoogleSignIn` appear.
// Features never import these SDKs directly; they depend on
// `AuthenticationCapabilityInterface` instead.
//
// The `@_exported import` re-exports the Interface so that consumers importing
// `AuthenticationCapability` automatically get the protocol and domain types.

@_exported import AuthenticationCapabilityInterface
import AuthenticationServices
import FirebaseAuth
import GoogleSignIn
import GoogleSignInSwift

/// Concrete `AuthenticationClient` implementation backed by Firebase Auth and Google Sign-In.
///
/// The App layer creates an instance of this and injects it into feature factories.
/// Features only see the `AuthenticationClient` protocol — they don't know Firebase exists.
public struct FirebaseAuthenticationClient: AuthenticationClient {
    public init() {}

    // MARK: - Email/Password

    public func signIn(email: String, password: String) async throws -> AuthUser {
        do {
            let result = try await Auth.auth().signIn(withEmail: email, password: password)
            return result.user.toAuthUser()
        } catch {
            throw mapFirebaseError(error)
        }
    }

    public func signUp(email: String, password: String) async throws -> AuthUser {
        do {
            let result = try await Auth.auth().createUser(withEmail: email, password: password)
            return result.user.toAuthUser()
        } catch {
            throw mapFirebaseError(error)
        }
    }

    // MARK: - Google Sign-In

    public func signInWithGoogle(presenting window: UIWindow) async throws -> AuthUser {
        guard let rootViewController = window.rootViewController else {
            throw AuthenticationError.unknown("No root view controller available.")
        }

        do {
            let result = try await GIDSignIn.sharedInstance.signIn(withPresenting: rootViewController)

            guard let idToken = result.user.idToken?.tokenString else {
                throw AuthenticationError.unknown("Missing Google ID token.")
            }

            let credential = GoogleAuthProvider.credential(
                withIDToken: idToken,
                accessToken: result.user.accessToken.tokenString,
            )

            let authResult = try await Auth.auth().signIn(with: credential)
            return authResult.user.toAuthUser()
        } catch {
            throw mapFirebaseError(error)
        }
    }

    // MARK: - Apple Sign-In

    public func signInWithApple(
        credential: ASAuthorizationAppleIDCredential,
        nonce: String,
    ) async throws -> AuthUser {
        guard let identityToken = credential.identityToken,
              let tokenString = String(data: identityToken, encoding: .utf8)
        else {
            throw AuthenticationError.unknown("Unable to retrieve Apple identity token.")
        }

        do {
            let oauthCredential = OAuthProvider.appleCredential(
                withIDToken: tokenString,
                rawNonce: nonce,
                fullName: credential.fullName,
            )

            let authResult = try await Auth.auth().signIn(with: oauthCredential)
            return authResult.user.toAuthUser()
        } catch {
            throw mapFirebaseError(error)
        }
    }

    // MARK: - Password Reset

    public func sendPasswordReset(to email: String) async throws {
        do {
            try await Auth.auth().sendPasswordReset(withEmail: email)
        } catch {
            throw mapFirebaseError(error)
        }
    }

    // MARK: - Sign Out

    public func signOut() throws {
        do {
            try Auth.auth().signOut()
        } catch {
            throw mapFirebaseError(error)
        }
    }

    // MARK: - Current User

    public var currentUser: AuthUser? {
        Auth.auth().currentUser?.toAuthUser()
    }

    // MARK: - Auth State Changes

    public var authStateChanges: AsyncStream<AuthUser?> {
        AsyncStream { continuation in
            let handle = Auth.auth().addStateDidChangeListener { _, user in
                continuation.yield(user?.toAuthUser())
            }

            continuation.onTermination = { _ in
                Auth.auth().removeStateDidChangeListener(handle)
            }
        }
    }

    // MARK: - Error Mapping

    private func mapFirebaseError(_ error: Error) -> AuthenticationError {
        let nsError = error as NSError

        guard nsError.domain == AuthErrors.domain else {
            // Check for Google Sign-In cancellation
            if nsError.domain == GIDSignInError.errorDomain,
               nsError.code == GIDSignInError.canceled.rawValue
            {
                return .cancelled
            }
            return .unknown(error.localizedDescription)
        }

        guard let errorCode = AuthErrorCode(rawValue: nsError.code) else {
            return .unknown(error.localizedDescription)
        }

        switch errorCode {
        case .invalidEmail:
            return .invalidEmail
        case .wrongPassword, .invalidCredential:
            return .wrongPassword
        case .emailAlreadyInUse:
            return .emailAlreadyInUse
        case .weakPassword:
            return .weakPassword
        case .userNotFound:
            return .userNotFound
        case .networkError:
            return .networkError
        case .tooManyRequests:
            return .tooManyRequests
        case .userTokenExpired, .userDisabled:
            return .unknown(error.localizedDescription)
        default:
            return .unknown(error.localizedDescription)
        }
    }
}

// MARK: - Firebase User Extension

private extension FirebaseAuth.User {
    func toAuthUser() -> AuthUser {
        AuthUser(
            id: uid,
            email: email,
            displayName: displayName,
            isEmailVerified: isEmailVerified,
        )
    }
}
