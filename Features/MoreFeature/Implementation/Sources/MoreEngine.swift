import AuthenticationCapabilityInterface
import Observation

/// Manages account state and sign-out for the More tab.
@Observable
@MainActor
final class MoreEngine {
    private let authClient: any AuthenticationClient

    var user: AuthUser? {
        authClient.currentUser
    }

    init(authClient: any AuthenticationClient) {
        self.authClient = authClient
    }

    func signOut() {
        try? authClient.signOut()
    }
}
