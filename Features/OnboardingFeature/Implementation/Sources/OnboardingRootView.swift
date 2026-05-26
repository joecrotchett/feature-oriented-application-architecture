import AuthenticationFeatureInterface
import DesignSystem
import OnboardingFeatureInterface
import SwiftUI
import TelemetryCapabilityInterface

/// Root view for the onboarding permission flow.
/// Manages step transitions with animated slide effects.
struct OnboardingRootView: View {
    @State private var engine: OnboardingEngine

    init(
        userProfileRepository: any UserProfileRepository,
        logger: any AppLogger,
        errorReporter: any ErrorReporter,
        locationRequester: any LocationPermissionRequester,
        notificationRequester: any NotificationPermissionRequester,
        userId: String?,
        onComplete: @escaping () -> Void,
    ) {
        _engine = State(
            initialValue: OnboardingEngine(
                userProfileRepository: userProfileRepository,
                logger: logger,
                errorReporter: errorReporter,
                locationRequester: locationRequester,
                notificationRequester: notificationRequester,
                userId: userId,
                onComplete: onComplete,
            ),
        )
    }

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            OnboardingStepContent(step: engine.currentStep)
                .id(engine.currentStep)
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing).combined(with: .opacity),
                    removal: .move(edge: .leading).combined(with: .opacity),
                ))

            Spacer()

            VStack(spacing: DesignSystem.Spacing.medium) {
                ErrorBanner(message: engine.errorMessage)

                Button {
                    Task {
                        await engine.continueAction()
                    }
                } label: {
                    Text("Continue")
                }
                .animation(.spring(response: 0.5, dampingFraction: 0.8), value: engine.currentStep)
                .buttonStyle(.brand)
                .disabled(engine.isLoading)
                .overlay {
                    if engine.isLoading {
                        ProgressView()
                    }
                }

                Button {
                    Task {
                        await engine.skipAll()
                    }
                } label: {
                    Text("Skip")
                        .font(.headline)
                        .bold()
                        .foregroundStyle(DesignSystem.BrandColor.kLoveBlue)
                        .padding(.vertical, DesignSystem.Spacing.small)
                }
            }
            .padding(.horizontal, DesignSystem.Spacing.extraLarge)
            .padding(.bottom, DesignSystem.Spacing.section)
        }
        .background(Color(.systemBackground))
        .task {
            engine.logOnboardingStarted()
        }
    }
}

/// Extracted subview — renders the correct step content based on the current onboarding step.
private struct OnboardingStepContent: View {
    let step: OnboardingStep

    var body: some View {
        VStack(spacing: DesignSystem.Spacing.large) {
            switch step {
            case .location:
                LocationStepView()
            case .notifications:
                NotificationStepView()
            }
        }
        .padding(.horizontal, DesignSystem.Spacing.extraLarge)
        .multilineTextAlignment(.center)
    }
}

// MARK: - Previews

#if canImport(OnboardingFeatureTestSupport)
    import AuthenticationFeatureTestSupport
    import OnboardingFeatureTestSupport

    #Preview("Location Step") {
        OnboardingRootView(
            userProfileRepository: FakeUserProfileRepository(),
            logger: FakeAppLogger(),
            errorReporter: FakeErrorReporter(),
            locationRequester: FakeLocationPermissionRequester(),
            notificationRequester: FakeNotificationPermissionRequester(),
            userId: "preview-user",
            onComplete: {},
        )
    }

    #Preview("Notification Step") {
        OnboardingRootView(
            userProfileRepository: FakeUserProfileRepository(),
            logger: FakeAppLogger(),
            errorReporter: FakeErrorReporter(),
            locationRequester: FakeLocationPermissionRequester(),
            notificationRequester: FakeNotificationPermissionRequester(),
            userId: "preview-user",
            onComplete: {},
        )
    }

    #Preview("Error") {
        OnboardingRootView(
            userProfileRepository: FakeUserProfileRepository(shouldSucceed: false),
            logger: FakeAppLogger(),
            errorReporter: FakeErrorReporter(),
            locationRequester: FakeLocationPermissionRequester(),
            notificationRequester: FakeNotificationPermissionRequester(),
            userId: "preview-user",
            onComplete: {},
        )
    }

    #Preview("Loading") {
        OnboardingRootView(
            userProfileRepository: FakeUserProfileRepository(),
            logger: FakeAppLogger(),
            errorReporter: FakeErrorReporter(),
            locationRequester: FakeLocationPermissionRequester(),
            notificationRequester: FakeNotificationPermissionRequester(),
            userId: "preview-user",
            onComplete: {},
        )
    }
#endif
