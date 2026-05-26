import AuthenticationFeatureInterface
import AuthenticationFeatureTestSupport
import Foundation
@testable import OnboardingFeature
import OnboardingFeatureTestSupport
import TelemetryCapabilityInterface
import Testing

// Tests verify *expected* behavior, not implemented behavior.
// If a test fails, fix the code — not the test.

// MARK: - State Tests

@MainActor
struct OnboardingEngineStateTests {
    @Test("Given engine created, then currentStep is location")
    func initialStepIsLocation() {
        let engine = makeEngine()
        #expect(engine.currentStep == .location)
    }

    @Test("Given engine created, then isLoading is false")
    func initialLoadingIsFalse() {
        let engine = makeEngine()
        #expect(engine.isLoading == false)
    }

    @Test("Given engine created, then errorMessage is nil")
    func initialErrorIsNil() {
        let engine = makeEngine()
        #expect(engine.errorMessage == nil)
    }

    @Test("Given location step, when continueAction called, then currentStep becomes notifications")
    func continueFromLocationAdvances() async {
        let engine = makeEngine()
        await engine.continueAction()
        #expect(engine.currentStep == .notifications)
    }

    @Test("Given notifications step, when continueAction called, then onComplete fires")
    func continueFromNotificationsCompletes() async {
        var completed = false
        let engine = makeEngine(onComplete: { completed = true })
        engine.currentStep = .notifications
        await engine.continueAction()
        #expect(completed)
    }

    @Test("Given location step, when skipStep called, then currentStep becomes notifications")
    func skipFromLocationAdvances() async {
        let engine = makeEngine()
        await engine.skipStep()
        #expect(engine.currentStep == .notifications)
    }

    @Test("Given notifications step, when skipStep called, then onComplete fires")
    func skipFromNotificationsCompletes() async {
        var completed = false
        let engine = makeEngine(onComplete: { completed = true })
        engine.currentStep = .notifications
        await engine.skipStep()
        #expect(completed)
    }

    @Test("Given skipAll called from location step, then onComplete fires")
    func skipAllCompletes() async {
        var completed = false
        let engine = makeEngine(onComplete: { completed = true })
        await engine.skipAll()
        #expect(completed)
    }
}

// MARK: - Validation Tests

@MainActor
struct OnboardingEngineValidationTests {
    @Test("Given location step, when continueAction called, then location permission is requested")
    func continueRequestsLocationPermission() async {
        let locationRequester = FakeLocationPermissionRequester()
        let engine = makeEngine(locationRequester: locationRequester)
        await engine.continueAction()
        #expect(locationRequester.requestCount == 1)
    }

    @Test("Given notifications step, when continueAction called, then notification permission is requested")
    func continueRequestsNotificationPermission() async {
        let notificationRequester = FakeNotificationPermissionRequester()
        let engine = makeEngine(notificationRequester: notificationRequester)
        engine.currentStep = .notifications
        await engine.continueAction()
        #expect(notificationRequester.requestCount == 1)
    }

    @Test("Given location step, when skipStep called, then location permission is NOT requested")
    func skipDoesNotRequestLocationPermission() async {
        let locationRequester = FakeLocationPermissionRequester()
        let engine = makeEngine(locationRequester: locationRequester)
        await engine.skipStep()
        #expect(locationRequester.requestCount == 0)
    }

    @Test("Given notifications step, when skipStep called, then notification permission is NOT requested")
    func skipDoesNotRequestNotificationPermission() async {
        let notificationRequester = FakeNotificationPermissionRequester()
        let engine = makeEngine(notificationRequester: notificationRequester)
        engine.currentStep = .notifications
        await engine.skipStep()
        #expect(notificationRequester.requestCount == 0)
    }
}

// MARK: - Interaction Tests

@MainActor
struct OnboardingEngineInteractionTests {
    @Test("Given location permission granted, when continueAction called, then step advances to notifications")
    func grantedLocationAdvances() async {
        let engine = makeEngine(locationRequester: FakeLocationPermissionRequester(grantPermission: true))
        await engine.continueAction()
        #expect(engine.currentStep == .notifications)
    }

    @Test("Given location permission denied, when continueAction called, then step still advances to notifications")
    func deniedLocationStillAdvances() async {
        let engine = makeEngine(locationRequester: FakeLocationPermissionRequester(grantPermission: false))
        await engine.continueAction()
        #expect(engine.currentStep == .notifications)
        #expect(engine.errorMessage == nil)
    }

    @Test("Given notification permission granted, when continueAction called, then onboarding completes")
    func grantedNotificationCompletes() async {
        var completed = false
        let engine = makeEngine(
            notificationRequester: FakeNotificationPermissionRequester(grantPermission: true),
            onComplete: { completed = true },
        )
        engine.currentStep = .notifications
        await engine.continueAction()
        #expect(completed)
    }

    @Test("Given notification permission denied, when continueAction called, then onboarding still completes")
    func deniedNotificationStillCompletes() async {
        var completed = false
        let engine = makeEngine(
            notificationRequester: FakeNotificationPermissionRequester(grantPermission: false),
            onComplete: { completed = true },
        )
        engine.currentStep = .notifications
        await engine.continueAction()
        #expect(completed)
        #expect(engine.errorMessage == nil)
    }

    @Test("Given continueAction on location then skipStep on notifications, then onComplete fires")
    func mixedFlowCompletes() async {
        var completed = false
        let engine = makeEngine(onComplete: { completed = true })
        await engine.continueAction() // location → notifications
        await engine.skipStep() // notifications → complete
        #expect(completed)
    }

    @Test("Given Firestore save fails, when user retries via continueAction, then save is re-attempted")
    func retryAfterFailure() async {
        let repo = FakeUserProfileRepository(shouldSucceed: false)
        let profile = UserProfile(id: "user-1", email: "a@b.com", displayName: "A", createdAt: .now, updatedAt: .now)
        repo.storedProfiles["user-1"] = profile
        var completed = false
        let engine = makeEngine(repo: repo, userId: "user-1", onComplete: { completed = true })
        engine.currentStep = .notifications

        await engine.continueAction()
        #expect(engine.errorMessage != nil)
        #expect(!completed)

        // Fix the repo and retry
        repo.shouldSucceed = true
        await engine.continueAction()
        #expect(engine.errorMessage == nil)
        #expect(completed)
    }
}

// MARK: - Boundary Tests

@MainActor
struct OnboardingEngineBoundaryTests {
    @Test("Given no existing profile, when markOnboardingComplete called, then a new profile is created")
    func noProfileCreatesNew() async {
        let repo = FakeUserProfileRepository()
        var completed = false
        let engine = makeEngine(repo: repo, userId: "new-user", onComplete: { completed = true })
        await engine.skipAll()
        #expect(completed)
        #expect(repo.storedProfiles["new-user"]?.hasCompletedOnboarding == true)
    }

    @Test("Given profile with hasCompletedOnboarding already true, when markOnboardingComplete called, then save still succeeds")
    func alreadyCompletedStillSaves() async {
        let profile = UserProfile(id: "user-1", email: "a@b.com", displayName: "A", createdAt: .now, updatedAt: .now, hasCompletedOnboarding: true)
        let repo = FakeUserProfileRepository(storedProfiles: ["user-1": profile])
        var completed = false
        let engine = makeEngine(repo: repo, userId: "user-1", onComplete: { completed = true })
        await engine.skipAll()
        #expect(completed)
    }
}

// MARK: - Error Tests

@MainActor
struct OnboardingEngineErrorTests {
    @Test("Given Firestore save failure, then errorMessage is set")
    func saveFailureSetsError() async {
        let repo = FakeUserProfileRepository(shouldSucceed: false)
        let profile = UserProfile(id: "user-1", email: "a@b.com", displayName: "A", createdAt: .now, updatedAt: .now)
        repo.storedProfiles["user-1"] = profile
        let engine = makeEngine(repo: repo, userId: "user-1")
        await engine.skipAll()
        #expect(engine.errorMessage != nil)
    }

    @Test("Given Firestore save failure, then isLoading returns to false")
    func saveFailureResetsLoading() async {
        let repo = FakeUserProfileRepository(shouldSucceed: false)
        let profile = UserProfile(id: "user-1", email: "a@b.com", displayName: "A", createdAt: .now, updatedAt: .now)
        repo.storedProfiles["user-1"] = profile
        let engine = makeEngine(repo: repo, userId: "user-1")
        await engine.skipAll()
        #expect(engine.isLoading == false)
    }

    @Test("Given Firestore profile fetch failure, then errorMessage is set")
    func fetchFailureSetsError() async {
        let repo = FakeUserProfileRepository(shouldSucceed: false)
        let engine = makeEngine(repo: repo, userId: "user-1")
        await engine.skipAll()
        #expect(engine.errorMessage != nil)
    }

    @Test("Given Firestore save succeeds, then errorMessage remains nil")
    func saveSuccessKeepsErrorNil() async {
        let repo = FakeUserProfileRepository()
        let profile = UserProfile(id: "user-1", email: "a@b.com", displayName: "A", createdAt: .now, updatedAt: .now)
        repo.storedProfiles["user-1"] = profile
        let engine = makeEngine(repo: repo, userId: "user-1")
        await engine.skipAll()
        #expect(engine.errorMessage == nil)
    }

    @Test("Given previous error, when markOnboardingComplete succeeds on retry, then errorMessage is cleared")
    func retrySuccessClearsError() async {
        let repo = FakeUserProfileRepository(shouldSucceed: false)
        let profile = UserProfile(id: "user-1", email: "a@b.com", displayName: "A", createdAt: .now, updatedAt: .now)
        repo.storedProfiles["user-1"] = profile
        let engine = makeEngine(repo: repo, userId: "user-1")

        await engine.skipAll()
        #expect(engine.errorMessage != nil)

        repo.shouldSucceed = true
        await engine.skipAll()
        #expect(engine.errorMessage == nil)
    }
}

// MARK: - Telemetry Tests

@MainActor
struct OnboardingEngineTelemetryTests {
    @Test("Given continueAction on location step, then logger.info is called with permission result")
    func continueLogsPermissionResult() async {
        let logger = FakeAppLogger()
        let engine = makeEngine(logger: logger)
        await engine.continueAction()
        let messages = logger.loggedMessages.map(\.1)
        #expect(messages.contains("Location permission requested"))
    }

    @Test("Given skipStep called, then logger.info is called with step skipped")
    func skipStepLogs() async {
        let logger = FakeAppLogger()
        let engine = makeEngine(logger: logger)
        await engine.skipStep()
        let messages = logger.loggedMessages.map(\.1)
        #expect(messages.contains("Onboarding step skipped"))
    }

    @Test("Given skipAll called, then logger.info is called with skipped entirely")
    func skipAllLogs() async {
        let logger = FakeAppLogger()
        let engine = makeEngine(logger: logger)
        await engine.skipAll()
        let messages = logger.loggedMessages.map(\.1)
        #expect(messages.contains("Onboarding skipped entirely"))
    }

    @Test("Given markOnboardingComplete succeeds, then logger.info is called with completed")
    func completionLogs() async {
        let logger = FakeAppLogger()
        let repo = FakeUserProfileRepository()
        let profile = UserProfile(id: "user-1", email: "a@b.com", displayName: "A", createdAt: .now, updatedAt: .now)
        repo.storedProfiles["user-1"] = profile
        let engine = makeEngine(repo: repo, logger: logger, userId: "user-1")
        await engine.skipAll()
        let messages = logger.loggedMessages.map(\.1)
        #expect(messages.contains("Onboarding completed"))
    }

    @Test("Given Firestore save failure, then errorReporter.capture is called")
    func saveFailureReportsError() async {
        let reporter = FakeErrorReporter()
        let repo = FakeUserProfileRepository(shouldSucceed: false)
        let profile = UserProfile(id: "user-1", email: "a@b.com", displayName: "A", createdAt: .now, updatedAt: .now)
        repo.storedProfiles["user-1"] = profile
        let engine = makeEngine(repo: repo, errorReporter: reporter, userId: "user-1")
        await engine.skipAll()
        #expect(!reporter.capturedErrors.isEmpty)
    }

    @Test("Given Firestore save failure, then logger.error is called")
    func saveFailureLogsError() async {
        let logger = FakeAppLogger()
        let repo = FakeUserProfileRepository(shouldSucceed: false)
        let profile = UserProfile(id: "user-1", email: "a@b.com", displayName: "A", createdAt: .now, updatedAt: .now)
        repo.storedProfiles["user-1"] = profile
        let engine = makeEngine(repo: repo, logger: logger, userId: "user-1")
        await engine.skipAll()
        let errorMessages = logger.loggedMessages.filter { $0.0 == .error }.map(\.1)
        #expect(errorMessages.contains("Failed to save onboarding completion"))
    }

    @Test("Given skipAll called successfully, then errorReporter.capture is NOT called")
    func skipAllDoesNotReport() async {
        let reporter = FakeErrorReporter()
        let engine = makeEngine(errorReporter: reporter)
        await engine.skipAll()
        #expect(reporter.capturedErrors.isEmpty)
    }

    @Test("Given permission denied, then errorReporter.capture is NOT called")
    func permissionDeniedDoesNotReport() async {
        let reporter = FakeErrorReporter()
        let engine = makeEngine(
            locationRequester: FakeLocationPermissionRequester(grantPermission: false),
            errorReporter: reporter,
        )
        await engine.continueAction()
        #expect(reporter.capturedErrors.isEmpty)
    }
}

// MARK: - Persistence Tests

@MainActor
struct OnboardingEnginePersistenceTests {
    @Test("Given markOnboardingComplete succeeds, then profile has hasCompletedOnboarding true")
    func completionSetsFlag() async {
        let repo = FakeUserProfileRepository()
        let profile = UserProfile(id: "user-1", email: "a@b.com", displayName: "A", createdAt: .now, updatedAt: .now)
        repo.storedProfiles["user-1"] = profile
        let engine = makeEngine(repo: repo, userId: "user-1")
        await engine.skipAll()
        #expect(repo.storedProfiles["user-1"]?.hasCompletedOnboarding == true)
    }

    @Test("Given markOnboardingComplete succeeds, then profile has recent updatedAt")
    func completionUpdatesTimestamp() async throws {
        let oldDate = Date(timeIntervalSince1970: 0)
        let repo = FakeUserProfileRepository()
        let profile = UserProfile(id: "user-1", email: "a@b.com", displayName: "A", createdAt: oldDate, updatedAt: oldDate)
        repo.storedProfiles["user-1"] = profile
        let engine = makeEngine(repo: repo, userId: "user-1")
        await engine.skipAll()
        let updatedProfile = try #require(repo.storedProfiles["user-1"])
        #expect(updatedProfile.updatedAt > oldDate)
    }
}

// MARK: - Anonymous User Tests

@MainActor
struct OnboardingEngineAnonymousTests {
    @Test("Given userId is nil, when skipAll called, then onComplete fires without Firestore interaction")
    func anonymousSkipAllCompletes() async {
        var completed = false
        let repo = FakeUserProfileRepository()
        let engine = makeEngine(repo: repo, userId: nil, onComplete: { completed = true })
        await engine.skipAll()
        #expect(completed)
        #expect(repo.storedProfiles.isEmpty)
    }

    @Test("Given userId is nil, when continueAction completes both steps, then onComplete fires without Firestore error")
    func anonymousFullFlowCompletes() async {
        var completed = false
        let engine = makeEngine(userId: nil, onComplete: { completed = true })
        await engine.continueAction() // location → notifications
        await engine.continueAction() // notifications → complete
        #expect(completed)
        #expect(engine.errorMessage == nil)
    }

    @Test("Given userId is nil, when markOnboardingComplete called, then FakeUserProfileRepository has zero save calls")
    func anonymousNoFirestoreSave() async {
        let repo = FakeUserProfileRepository()
        let engine = makeEngine(repo: repo, userId: nil)
        await engine.skipAll()
        #expect(repo.storedProfiles.isEmpty)
    }

    @Test("Given userId is nil, when onboarding completes, then logger.info is called with anonymous message")
    func anonymousLogsCompletion() async {
        let logger = FakeAppLogger()
        let engine = makeEngine(logger: logger, userId: nil)
        await engine.skipAll()
        let messages = logger.loggedMessages.map(\.1)
        #expect(messages.contains("Onboarding completed (anonymous)"))
    }

    @Test("Given userId is nil, when onboarding completes, then errorReporter.capture is NOT called")
    func anonymousNoErrorReport() async {
        let reporter = FakeErrorReporter()
        let engine = makeEngine(errorReporter: reporter, userId: nil)
        await engine.skipAll()
        #expect(reporter.capturedErrors.isEmpty)
    }
}

// MARK: - Test Helper

@MainActor
private func makeEngine(
    repo: FakeUserProfileRepository = FakeUserProfileRepository(),
    logger: FakeAppLogger = FakeAppLogger(),
    locationRequester: FakeLocationPermissionRequester = FakeLocationPermissionRequester(),
    notificationRequester: FakeNotificationPermissionRequester = FakeNotificationPermissionRequester(),
    errorReporter: FakeErrorReporter = FakeErrorReporter(),
    userId: String? = "test-user",
    onComplete: @escaping () -> Void = {},
) -> OnboardingEngine {
    OnboardingEngine(
        userProfileRepository: repo,
        logger: logger,
        errorReporter: errorReporter,
        locationRequester: locationRequester,
        notificationRequester: notificationRequester,
        userId: userId,
        onComplete: onComplete,
    )
}
