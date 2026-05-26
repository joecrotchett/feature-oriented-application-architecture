import AuthenticationCapabilityInterface
import SwiftUI

@_exported import MoreFeatureInterface

public struct DefaultMoreFeatureFactory: MoreFeatureFactory {
    private let authClient: any AuthenticationClient
    private let onSignIn: (() -> Void)?

    public init(authClient: any AuthenticationClient, onSignIn: (() -> Void)? = nil) {
        self.authClient = authClient
        self.onSignIn = onSignIn
    }

    public func makeRootView() -> AnyView {
        AnyView(MoreView(authClient: authClient, onSignIn: onSignIn))
    }
}
