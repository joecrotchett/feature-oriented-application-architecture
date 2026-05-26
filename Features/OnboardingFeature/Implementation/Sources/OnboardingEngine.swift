import AuthenticationFeatureInterface
import Foundation
import OnboardingFeatureInterface
import TelemetryCapabilityInterface

/// Manages onboarding state, permission requests, and Firestore profile persistence.
@Observable
@MainActor
final class OnboardingEngine {
    var currentStep: OnboardingStep = .location
    var isLoading: Bool = false
    var errorMessage: String?

    private let userProfileRepository: any UserProfileRepository
    private let logger: any AppLogger
    private let errorReporter: any ErrorReporter
    private let locationRequester: any LocationPermissionRequester
    private let notificationRequester: any NotificationPermissionRequester
    private let userId: String?
    private let onComplete: () -> Void

    init(
        userProfileRepository: any UserProfileRepository,
        logger: any AppLogger,
        errorReporter: any ErrorReporter,
        locationRequester: any LocationPermissionRequester,
        notificationRequester: any NotificationPermissionRequester,
        userId: String?,
        onComplete: @escaping () -> Void,
    ) {
        self.userProfileRepository = userProfileRepository
        self.logger = logger
        self.errorReporter = errorReporter
        self.locationRequester = locationRequester
        self.notificationRequester = notificationRequester
        self.userId = userId
        self.onComplete = onComplete
    }

    // MARK: - Lifecycle

    func logOnboardingStarted() {
        logger.info("Onboarding started", attributes: ["feature": "onboarding", "step": currentStep.rawValue])
    }

    // MARK: - Actions

    func continueAction() async {
        switch currentStep {
        case .location:
            let granted = await locationRequester.requestWhenInUseAuthorization()
            logger.info("Location permission requested", attributes: ["feature": "onboarding", "granted": granted])
            logger.info("Step advanced", attributes: ["feature": "onboarding", "from": "location", "to": "notifications"])
            currentStep = .notifications
        case .notifications:
            let granted = await (try? notificationRequester.requestAuthorization()) ?? false
            logger.info("Notification permission requested", attributes: ["feature": "onboarding", "granted": granted])
            await markOnboardingComplete()
        }
    }

    func skipStep() async {
        logger.info("Onboarding step skipped", attributes: ["feature": "onboarding", "step": currentStep.rawValue])
        switch currentStep {
        case .location:
            currentStep = .notifications
        case .notifications:
            await markOnboardingComplete()
        }
    }

    func skipAll() async {
        logger.info("Onboarding skipped entirely", attributes: ["feature": "onboarding"])
        await markOnboardingComplete()
    }

    // MARK: - Persistence

    private func markOnboardingComplete() async {
        // Anonymous users (no userId) skip Firestore — just complete
        guard let userId else {
            logger.info("Onboarding completed (anonymous)", attributes: ["feature": "onboarding"])
            onComplete()
            return
        }

        isLoading = true
        errorMessage = nil
        do {
            var profile = try await userProfileRepository.getProfile(userId: userId)
            if var profile {
                profile.hasCompletedOnboarding = true
                profile.updatedAt = .now
                try await userProfileRepository.saveProfile(profile)
            } else {
                let newProfile = UserProfile(
                    id: userId,
                    email: "",
                    displayName: "",
                    createdAt: .now,
                    updatedAt: .now,
                    hasCompletedOnboarding: true,
                )
                try await userProfileRepository.saveProfile(newProfile)
            }
            logger.info("Onboarding completed", attributes: ["feature": "onboarding"])
            isLoading = false
            onComplete()
        } catch {
            logger.error("Failed to save onboarding completion", attributes: ["feature": "onboarding"])
            errorReporter.capture(error: error)
            errorMessage = String(localized: "Something went wrong. Please try again.", bundle: .module)
            isLoading = false
        }
    }
}
