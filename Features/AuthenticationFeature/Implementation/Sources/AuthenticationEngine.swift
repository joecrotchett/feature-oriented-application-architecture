import AuthenticationCapabilityInterface
import AuthenticationFeatureInterface
import AuthenticationServices
import Foundation

/// Manages authentication state and coordinates sign-in flows.
/// Adds email validation for the two-screen sign-in flow.
@Observable
@MainActor
final class AuthenticationEngine {
    var email: String = ""
    var password: String = ""
    var confirmPassword: String = ""
    var isLoading: Bool = false
    var errorMessage: String?
    var passwordResetSent: Bool = false

    private let authClient: any AuthenticationClient
    private let userProfileRepository: any UserProfileRepository

    init(
        authClient: any AuthenticationClient,
        userProfileRepository: any UserProfileRepository,
    ) {
        self.authClient = authClient
        self.userProfileRepository = userProfileRepository
    }

    // MARK: - Email Validation

    /// Validates email format for the "Next" button in the two-screen sign-in flow.
    /// Returns `true` if the email is valid and navigation should proceed.
    func validateEmail() -> Bool {
        let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, trimmed.contains("@"), trimmed.count > 1 else {
            errorMessage = String(localized: "Please enter a valid email address.", bundle: .module)
            return false
        }
        errorMessage = nil
        return true
    }

    // MARK: - Auth Methods

    func signIn() async {
        isLoading = true
        errorMessage = nil
        do {
            let user = try await authClient.signIn(email: email, password: password)
            try await fetchOrCreateProfile(for: user)
        } catch {
            setUserMessage(for: error)
        }
        isLoading = false
    }

    func signUp() async {
        guard password == confirmPassword else {
            errorMessage = String(localized: "Passwords don't match. Please re-enter.", bundle: .module)
            return
        }
        isLoading = true
        errorMessage = nil
        do {
            let user = try await authClient.signUp(email: email, password: password)
            try await createProfile(for: user)
        } catch {
            setUserMessage(for: error)
        }
        isLoading = false
    }

    func signInWithGoogle(window: UIWindow) async {
        isLoading = true
        errorMessage = nil
        do {
            let user = try await authClient.signInWithGoogle(presenting: window)
            try await fetchOrCreateProfile(for: user)
        } catch {
            setUserMessage(for: error)
        }
        isLoading = false
    }

    func signInWithApple(credential: ASAuthorizationAppleIDCredential, nonce: String) async {
        isLoading = true
        errorMessage = nil
        do {
            let user = try await authClient.signInWithApple(credential: credential, nonce: nonce)
            try await fetchOrCreateProfile(for: user)
        } catch {
            setUserMessage(for: error)
        }
        isLoading = false
    }

    func sendPasswordReset() async {
        isLoading = true
        errorMessage = nil
        do {
            try await authClient.sendPasswordReset(to: email)
            passwordResetSent = true
        } catch {
            setUserMessage(for: error)
            passwordResetSent = false
        }
        isLoading = false
    }

    func clearForm() {
        email = ""
        password = ""
        confirmPassword = ""
        errorMessage = nil
        passwordResetSent = false
        isLoading = false
    }

    // MARK: - Error Mapping

    private func setUserMessage(for error: Error) {
        let message = userMessage(for: error)
        if !message.isEmpty {
            errorMessage = message
        }
    }

    private func userMessage(for error: Error) -> String {
        if let authError = error as? AuthenticationError {
            switch authError {
            case .cancelled:
                return ""
            case .invalidEmail:
                return String(localized: "Please enter a valid email address.", bundle: .module)
            case .wrongPassword:
                return String(localized: "Incorrect password. Try again or reset your password.", bundle: .module)
            case .emailAlreadyInUse:
                return String(localized: "An account with this email already exists. Try signing in instead.", bundle: .module)
            case .weakPassword:
                return String(localized: "Password is too weak. Use at least 6 characters with a mix of letters and numbers.", bundle: .module)
            case .userNotFound:
                return String(localized: "No account found with this email. Check the address or sign up.", bundle: .module)
            case .networkError:
                return String(localized: "Connection problem. Check your internet and try again.", bundle: .module)
            case .tooManyRequests:
                return String(localized: "Too many attempts. Please wait a moment and try again.", bundle: .module)
            case .unknown:
                return String(localized: "Something went wrong. Please try again.", bundle: .module)
            }
        }
        return String(localized: "Something went wrong. Please try again.", bundle: .module)
    }

    // MARK: - Profile Management

    private func createProfile(for user: AuthUser) async throws {
        let now = Date.now
        let profile = UserProfile(
            id: user.id,
            email: user.email ?? "",
            displayName: user.displayName ?? "",
            createdAt: now,
            updatedAt: now,
        )
        try await userProfileRepository.saveProfile(profile)
    }

    private func fetchOrCreateProfile(for user: AuthUser) async throws {
        let existingProfile = try await userProfileRepository.getProfile(userId: user.id)
        if existingProfile == nil {
            try await createProfile(for: user)
        }
    }
}
