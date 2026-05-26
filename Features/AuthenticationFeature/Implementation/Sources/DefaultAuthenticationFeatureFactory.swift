import AuthenticationCapabilityInterface
import SwiftUI

@_exported import AuthenticationFeatureInterface

/// Composition root for the authentication flow.
public struct DefaultAuthenticationFeatureFactory: AuthenticationFeatureFactory {
    private let authClient: any AuthenticationClient
    private let userProfileRepository: any UserProfileRepository
    private let onSkip: (() -> Void)?

    public init(
        authClient: any AuthenticationClient,
        userProfileRepository: any UserProfileRepository,
        onSkip: (() -> Void)? = nil,
    ) {
        self.authClient = authClient
        self.userProfileRepository = userProfileRepository
        self.onSkip = onSkip
    }

    public func makeRootView() -> AnyView {
        AnyView(
            AuthenticationRootView(
                authClient: authClient,
                userProfileRepository: userProfileRepository,
                onSkip: onSkip,
            ),
        )
    }
}
