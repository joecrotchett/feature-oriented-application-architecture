import AuthenticationFeatureInterface
import SwiftUI
import TelemetryCapabilityInterface

@_exported import OnboardingFeatureInterface

/// Composition root for the onboarding permission flow.
public struct DefaultOnboardingFeatureFactory: OnboardingFeatureFactory {
    private let userProfileRepository: any UserProfileRepository
    private let logger: any AppLogger
    private let errorReporter: any ErrorReporter
    private let userId: String?
    private let onComplete: () -> Void

    public init(
        userProfileRepository: any UserProfileRepository,
        logger: any AppLogger,
        errorReporter: any ErrorReporter,
        userId: String?,
        onComplete: @escaping () -> Void,
    ) {
        self.userProfileRepository = userProfileRepository
        self.logger = logger
        self.errorReporter = errorReporter
        self.userId = userId
        self.onComplete = onComplete
    }

    @MainActor public func makeRootView() -> AnyView {
        AnyView(
            OnboardingRootView(
                userProfileRepository: userProfileRepository,
                logger: logger,
                errorReporter: errorReporter,
                locationRequester: CLLocationPermissionRequester(),
                notificationRequester: UNNotificationPermissionRequester(),
                userId: userId,
                onComplete: onComplete,
            ),
        )
    }
}
