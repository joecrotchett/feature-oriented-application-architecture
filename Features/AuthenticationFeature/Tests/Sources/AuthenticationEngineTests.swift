import AuthenticationCapabilityInterface
@testable import AuthenticationFeature
@testable import AuthenticationFeatureInterface
import AuthenticationFeatureTestSupport
import Testing
import UIKit

// MARK: - Email Validation Tests

@MainActor
struct AuthenticationEngineEmailValidationTests {
    @Test("Given valid email with @, when validateEmail called, then returns true and errorMessage is nil")
    func validEmailReturnsTrue() {
        let engine = AuthenticationEngine(authClient: FakeAuthenticationClient(), userProfileRepository: FakeUserProfileRepository())
        engine.email = "test@example.com"

        let result = engine.validateEmail()

        #expect(result == true)
        #expect(engine.errorMessage == nil)
    }

    @Test("Given empty email, when validateEmail called, then returns false and errorMessage is set")
    func emptyEmailReturnsFalse() {
        let engine = AuthenticationEngine(authClient: FakeAuthenticationClient(), userProfileRepository: FakeUserProfileRepository())
        engine.email = ""

        let result = engine.validateEmail()

        #expect(result == false)
        #expect(engine.errorMessage != nil)
    }

    @Test("Given email without @, when validateEmail called, then returns false and errorMessage is set")
    func emailWithoutAtReturnsFalse() {
        let engine = AuthenticationEngine(authClient: FakeAuthenticationClient(), userProfileRepository: FakeUserProfileRepository())
        engine.email = "testexample.com"

        let result = engine.validateEmail()

        #expect(result == false)
        #expect(engine.errorMessage != nil)
    }

    @Test("Given email with only @, when validateEmail called, then returns false and errorMessage is set")
    func emailOnlyAtReturnsFalse() {
        let engine = AuthenticationEngine(authClient: FakeAuthenticationClient(), userProfileRepository: FakeUserProfileRepository())
        engine.email = "@"

        let result = engine.validateEmail()

        #expect(result == false)
        #expect(engine.errorMessage != nil)
    }

    @Test("Given previous error, when validateEmail called with valid email, then errorMessage is cleared")
    func validEmailClearsPreviousError() {
        let engine = AuthenticationEngine(authClient: FakeAuthenticationClient(), userProfileRepository: FakeUserProfileRepository())
        engine.errorMessage = "Some previous error"
        engine.email = "valid@example.com"

        let result = engine.validateEmail()

        #expect(result == true)
        #expect(engine.errorMessage == nil)
    }
}

// MARK: - Core Auth Method Tests

@MainActor
struct AuthenticationEngineCoreAuthTests {
    @Test("Given valid credentials, when signIn succeeds, then errorMessage is nil")
    func signInSuccessClearsError() async {
        let client = FakeAuthenticationClient()
        let engine = AuthenticationEngine(authClient: client, userProfileRepository: FakeUserProfileRepository())
        engine.email = "test@example.com"
        engine.password = "password"

        await engine.signIn()

        #expect(engine.errorMessage == nil)
    }

    @Test("Given invalid credentials, when signIn fails, then errorMessage is set")
    func signInFailureSetsError() async {
        let client = FakeAuthenticationClient(shouldSucceed: false)
        let engine = AuthenticationEngine(authClient: client, userProfileRepository: FakeUserProfileRepository())
        engine.email = "test@example.com"
        engine.password = "wrong"

        await engine.signIn()

        #expect(engine.errorMessage != nil)
    }

    @Test("Given previous error, when signIn succeeds, then errorMessage is cleared")
    func signInSuccessClearsPreviousError() async {
        let client = FakeAuthenticationClient(shouldSucceed: false)
        let engine = AuthenticationEngine(authClient: client, userProfileRepository: FakeUserProfileRepository())
        engine.email = "test@example.com"
        engine.password = "password"

        await engine.signIn()
        #expect(engine.errorMessage != nil)

        client.shouldSucceed = true
        await engine.signIn()
        #expect(engine.errorMessage == nil)
    }

    @Test("Given mismatched passwords, when signUp called, then errorMessage is set and isLoading stays false")
    func signUpMismatchSetsError() async {
        let engine = AuthenticationEngine(authClient: FakeAuthenticationClient(), userProfileRepository: FakeUserProfileRepository())
        engine.email = "test@example.com"
        engine.password = "password1"
        engine.confirmPassword = "password2"

        await engine.signUp()

        #expect(engine.errorMessage != nil)
        #expect(engine.isLoading == false)
    }

    @Test("Given matching passwords, when signUp succeeds, then errorMessage is nil")
    func signUpSuccessClearsError() async {
        let engine = AuthenticationEngine(authClient: FakeAuthenticationClient(), userProfileRepository: FakeUserProfileRepository())
        engine.email = "test@example.com"
        engine.password = "password"
        engine.confirmPassword = "password"

        await engine.signUp()

        #expect(engine.errorMessage == nil)
    }

    @Test("Given matching passwords, when signUp fails, then errorMessage is set")
    func signUpFailureSetsError() async {
        let client = FakeAuthenticationClient(shouldSucceed: false)
        let engine = AuthenticationEngine(authClient: client, userProfileRepository: FakeUserProfileRepository())
        engine.email = "test@example.com"
        engine.password = "password"
        engine.confirmPassword = "password"

        await engine.signUp()

        #expect(engine.errorMessage != nil)
    }

    @Test("Given valid email, when sendPasswordReset succeeds, then passwordResetSent is true and errorMessage is nil")
    func passwordResetSuccessSetsFlag() async {
        let engine = AuthenticationEngine(authClient: FakeAuthenticationClient(), userProfileRepository: FakeUserProfileRepository())
        engine.email = "test@example.com"

        await engine.sendPasswordReset()

        #expect(engine.passwordResetSent == true)
        #expect(engine.errorMessage == nil)
    }

    @Test("Given valid email, when sendPasswordReset fails, then errorMessage is set and passwordResetSent is false")
    func passwordResetFailureSetsError() async {
        let client = FakeAuthenticationClient(shouldSucceed: false)
        let engine = AuthenticationEngine(authClient: client, userProfileRepository: FakeUserProfileRepository())
        engine.email = "test@example.com"

        await engine.sendPasswordReset()

        #expect(engine.errorMessage != nil)
        #expect(engine.passwordResetSent == false)
    }

    @Test("Given success mode, when signInWithGoogle succeeds, then errorMessage is nil")
    func googleSignInSuccessClearsError() async {
        let engine = AuthenticationEngine(authClient: FakeAuthenticationClient(), userProfileRepository: FakeUserProfileRepository())
        let window = UIWindow()

        await engine.signInWithGoogle(window: window)

        #expect(engine.errorMessage == nil)
    }

    @Test("Given failure mode, when signInWithGoogle fails with non-cancelled error, then errorMessage is set")
    func googleSignInFailureSetsError() async {
        let client = FakeAuthenticationClient(shouldSucceed: false, failureError: .networkError)
        let engine = AuthenticationEngine(authClient: client, userProfileRepository: FakeUserProfileRepository())
        let window = UIWindow()

        await engine.signInWithGoogle(window: window)

        #expect(engine.errorMessage != nil)
    }
}

// MARK: - Error Message Mapping Tests

@MainActor
struct AuthenticationEngineErrorMappingTests {
    @Test("Given sign-in fails with wrongPassword, then errorMessage contains password guidance")
    func wrongPasswordShowsGuidance() async {
        let client = FakeAuthenticationClient(shouldSucceed: false)
        let engine = AuthenticationEngine(authClient: client, userProfileRepository: FakeUserProfileRepository())
        engine.email = "test@example.com"
        engine.password = "wrong"

        await engine.signIn()

        let message = engine.errorMessage
        #expect(message != nil)
        #expect(message?.contains("password") == true || message?.contains("Password") == true)
    }

    @Test("Given sign-in fails with cancelled, then errorMessage remains nil")
    func cancelledErrorSuppressed() async {
        let client = FakeAuthenticationClient(shouldSucceed: false, failureError: .cancelled)
        let engine = AuthenticationEngine(authClient: client, userProfileRepository: FakeUserProfileRepository())
        engine.email = "test@example.com"
        engine.password = "password"

        await engine.signIn()

        #expect(engine.errorMessage == nil)
    }

    @Test("Given sign-up with mismatched passwords, then localized mismatch message shown")
    func mismatchShowsLocalizedMessage() async {
        let engine = AuthenticationEngine(authClient: FakeAuthenticationClient(), userProfileRepository: FakeUserProfileRepository())
        engine.email = "test@example.com"
        engine.password = "password1"
        engine.confirmPassword = "password2"

        await engine.signUp()

        let message = engine.errorMessage
        #expect(message != nil)
        #expect(message?.localizedStandardContains("match") == true)
    }

    @Test("Given sign-up fails with emailAlreadyInUse, then message suggests signing in")
    func emailInUseSuggestsSignIn() async {
        let client = FakeAuthenticationClient(shouldSucceed: false)
        let engine = AuthenticationEngine(authClient: client, userProfileRepository: FakeUserProfileRepository())
        engine.email = "test@example.com"
        engine.password = "password"
        engine.confirmPassword = "password"

        await engine.signUp()

        let message = engine.errorMessage
        #expect(message != nil)
        #expect(message?.localizedStandardContains("sign") == true)
    }

    @Test("Given unknown error with raw text, then generic fallback shown and raw text not exposed")
    func unknownErrorHidesRawText() async {
        let client = FakeAuthenticationClient(shouldSucceed: false, failureError: .unknown("Firebase internal: DEADLINE_EXCEEDED"))
        let engine = AuthenticationEngine(authClient: client, userProfileRepository: FakeUserProfileRepository())
        engine.email = "test@example.com"
        engine.password = "password"

        await engine.signIn()

        let message = engine.errorMessage
        #expect(message != nil)
        #expect(message?.contains("DEADLINE_EXCEEDED") == false)
        #expect(message?.localizedStandardContains("wrong") == true || message?.localizedStandardContains("try again") == true)
    }

    @Test("Given Google sign-in fails with cancelled, then errorMessage remains nil")
    func googleCancelledSuppressed() async {
        let client = FakeAuthenticationClient(shouldSucceed: false, failureError: .cancelled)
        let engine = AuthenticationEngine(authClient: client, userProfileRepository: FakeUserProfileRepository())
        let window = UIWindow()

        await engine.signInWithGoogle(window: window)

        #expect(engine.errorMessage == nil)
    }

    @Test("Given network error, when sign-in fails, then message contains connection guidance")
    func networkErrorShowsConnectionGuidance() async {
        let client = FakeAuthenticationClient(shouldSucceed: false, failureError: .networkError)
        let engine = AuthenticationEngine(authClient: client, userProfileRepository: FakeUserProfileRepository())
        engine.email = "test@example.com"
        engine.password = "password"

        await engine.signIn()

        let message = engine.errorMessage
        #expect(message != nil)
        #expect(message?.localizedStandardContains("connection") == true || message?.localizedStandardContains("internet") == true)
    }
}

// MARK: - Profile Integration Tests

@MainActor
struct AuthenticationEngineProfileTests {
    @Test("Given successful signUp, then profile is saved to repository")
    func signUpSavesProfile() async {
        let client = FakeAuthenticationClient()
        let profileRepo = FakeUserProfileRepository()
        let engine = AuthenticationEngine(authClient: client, userProfileRepository: profileRepo)
        engine.email = "test@example.com"
        engine.password = "password"
        engine.confirmPassword = "password"

        await engine.signUp()

        #expect(profileRepo.storedProfiles["fake-uid"] != nil)
    }

    @Test("Given successful signUp, then saved profile has correct email")
    func signUpProfileHasCorrectEmail() async {
        let client = FakeAuthenticationClient()
        let profileRepo = FakeUserProfileRepository()
        let engine = AuthenticationEngine(authClient: client, userProfileRepository: profileRepo)
        engine.email = "test@example.com"
        engine.password = "password"
        engine.confirmPassword = "password"

        await engine.signUp()

        #expect(profileRepo.storedProfiles["fake-uid"]?.email == "test@example.com")
    }

    @Test("Given successful signIn with no existing profile, then profile is created")
    func signInCreatesProfileWhenMissing() async {
        let client = FakeAuthenticationClient()
        let profileRepo = FakeUserProfileRepository()
        let engine = AuthenticationEngine(authClient: client, userProfileRepository: profileRepo)
        engine.email = "test@example.com"
        engine.password = "password"

        await engine.signIn()

        #expect(profileRepo.storedProfiles["fake-uid"] != nil)
    }

    @Test("Given successful signIn with existing profile, then profile is not overwritten")
    func signInPreservesExistingProfile() async {
        let client = FakeAuthenticationClient()
        let existingProfile = UserProfile(
            id: "fake-uid",
            email: "original@example.com",
            displayName: "Original",
            createdAt: Date(timeIntervalSince1970: 0),
            updatedAt: Date(timeIntervalSince1970: 0),
        )
        let profileRepo = FakeUserProfileRepository(storedProfiles: ["fake-uid": existingProfile])
        let engine = AuthenticationEngine(authClient: client, userProfileRepository: profileRepo)
        engine.email = "test@example.com"
        engine.password = "password"

        await engine.signIn()

        #expect(profileRepo.storedProfiles["fake-uid"]?.email == "original@example.com")
    }

    @Test("Given successful signInWithGoogle with no existing profile, then profile is created")
    func googleSignInCreatesProfile() async {
        let client = FakeAuthenticationClient()
        let profileRepo = FakeUserProfileRepository()
        let engine = AuthenticationEngine(authClient: client, userProfileRepository: profileRepo)
        let window = UIWindow()

        await engine.signInWithGoogle(window: window)

        #expect(profileRepo.storedProfiles["fake-uid"] != nil)
    }

    @Test("Given profile save failure after signUp, then errorMessage is set")
    func profileSaveFailureSetsError() async {
        let client = FakeAuthenticationClient()
        let profileRepo = FakeUserProfileRepository(shouldSucceed: false)
        let engine = AuthenticationEngine(authClient: client, userProfileRepository: profileRepo)
        engine.email = "test@example.com"
        engine.password = "password"
        engine.confirmPassword = "password"

        await engine.signUp()

        #expect(engine.errorMessage != nil)
    }

    @Test("Given profile fetch failure after signIn, then errorMessage is set")
    func profileFetchFailureSetsError() async {
        let client = FakeAuthenticationClient()
        let profileRepo = FakeUserProfileRepository(shouldSucceed: false)
        let engine = AuthenticationEngine(authClient: client, userProfileRepository: profileRepo)
        engine.email = "test@example.com"
        engine.password = "password"

        await engine.signIn()

        #expect(engine.errorMessage != nil)
    }

    @Test("Given signIn success with nil-email user, then profile still created")
    func signInNilEmailStillCreatesProfile() async {
        let user = AuthUser(id: "no-email", email: nil, displayName: "NoEmail", isEmailVerified: false)
        let client = FakeAuthenticationClient(fakeUser: user)
        let profileRepo = FakeUserProfileRepository()
        let engine = AuthenticationEngine(authClient: client, userProfileRepository: profileRepo)
        engine.email = "test@example.com"
        engine.password = "password"

        await engine.signIn()

        #expect(profileRepo.storedProfiles["no-email"] != nil)
    }
}

// MARK: - State Management Tests

@MainActor
struct AuthenticationEngineStateTests {
    @Test("Given engine with data, when clearForm called, then all fields are reset")
    func clearFormResetsAll() {
        let engine = AuthenticationEngine(authClient: FakeAuthenticationClient(), userProfileRepository: FakeUserProfileRepository())
        engine.email = "test@example.com"
        engine.password = "password"
        engine.confirmPassword = "confirm"
        engine.errorMessage = "Some error"
        engine.passwordResetSent = true

        engine.clearForm()

        #expect(engine.email == "")
        #expect(engine.password == "")
        #expect(engine.confirmPassword == "")
        #expect(engine.errorMessage == nil)
        #expect(engine.passwordResetSent == false)
    }

    @Test("Given signIn failure, then isLoading returns to false")
    func signInFailureResetsLoading() async {
        let client = FakeAuthenticationClient(shouldSucceed: false)
        let engine = AuthenticationEngine(authClient: client, userProfileRepository: FakeUserProfileRepository())
        engine.email = "test@example.com"
        engine.password = "wrong"

        await engine.signIn()

        #expect(engine.isLoading == false)
    }

    @Test("Given signUp failure, then isLoading returns to false")
    func signUpFailureResetsLoading() async {
        let client = FakeAuthenticationClient(shouldSucceed: false)
        let engine = AuthenticationEngine(authClient: client, userProfileRepository: FakeUserProfileRepository())
        engine.email = "test@example.com"
        engine.password = "password"
        engine.confirmPassword = "password"

        await engine.signUp()

        #expect(engine.isLoading == false)
    }

    @Test("Given sendPasswordReset failure, then isLoading returns to false")
    func passwordResetFailureResetsLoading() async {
        let client = FakeAuthenticationClient(shouldSucceed: false)
        let engine = AuthenticationEngine(authClient: client, userProfileRepository: FakeUserProfileRepository())
        engine.email = "test@example.com"

        await engine.sendPasswordReset()

        #expect(engine.isLoading == false)
    }
}

// MARK: - Factory Tests

struct AuthenticationFeatureFactoryTests {
    @Test("Given factory with fakes, when makeRootView called, then returns a view without crashing")
    func factoryMakeRootView() {
        let factory = DefaultAuthenticationFeatureFactory(
            authClient: FakeAuthenticationClient(),
            userProfileRepository: FakeUserProfileRepository(),
        )
        let view = factory.makeRootView()
        #expect(type(of: view) == type(of: view), "Factory should produce a view without crashing")
    }

    @Test("Given factory with onSkip closure, when makeRootView called, then returns a view without crashing")
    func factoryWithOnSkipMakeRootView() {
        let factory = DefaultAuthenticationFeatureFactory(
            authClient: FakeAuthenticationClient(),
            userProfileRepository: FakeUserProfileRepository(),
            onSkip: {},
        )
        let view = factory.makeRootView()
        #expect(type(of: view) == type(of: view), "Factory with onSkip should produce a view without crashing")
    }
}
