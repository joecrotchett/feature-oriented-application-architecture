import AuthenticationCapabilityInterface
@testable import AuthenticationFeature
@testable import AuthenticationFeatureInterface
import AuthenticationFeatureTestSupport
import AuthenticationServices
import Testing
import UIKit

// MARK: - Version Tests

@Test("AuthenticationFeature version is set")
func authenticationFeatureVersion() {
    #expect(AuthenticationFeature.version == "1.0")
}

// MARK: - FakeAuthenticationClient Tests

struct FakeAuthenticationClientTests {
    @Test("Given success mode, when signIn called, then returns fakeUser")
    func signInReturnsUser() async throws {
        let client = FakeAuthenticationClient()
        let user = try await client.signIn(email: "test@example.com", password: "password")
        #expect(user == client.fakeUser)
    }

    @Test("Given failure mode, when signIn called, then throws wrongPassword")
    func signInThrowsWrongPassword() async {
        let client = FakeAuthenticationClient(shouldSucceed: false)
        await #expect(throws: AuthenticationError.wrongPassword) {
            _ = try await client.signIn(email: "test@example.com", password: "wrong")
        }
    }

    @Test("Given success mode, when signUp called, then returns fakeUser")
    func signUpReturnsUser() async throws {
        let client = FakeAuthenticationClient()
        let user = try await client.signUp(email: "test@example.com", password: "password")
        #expect(user == client.fakeUser)
    }

    @Test("Given failure mode, when signUp called, then throws emailAlreadyInUse")
    func signUpThrowsEmailInUse() async {
        let client = FakeAuthenticationClient(shouldSucceed: false)
        await #expect(throws: AuthenticationError.emailAlreadyInUse) {
            _ = try await client.signUp(email: "test@example.com", password: "password")
        }
    }

    @Test("Given signIn success, when checking currentUser, then it is set")
    func currentUserSetAfterSignIn() async throws {
        let client = FakeAuthenticationClient()
        _ = try await client.signIn(email: "test@example.com", password: "password")
        #expect(client.currentUser == client.fakeUser)
    }

    @Test("Given signed in user, when signOut called, then currentUser is nil")
    func signOutClearsCurrentUser() async throws {
        let client = FakeAuthenticationClient()
        _ = try await client.signIn(email: "test@example.com", password: "password")
        try client.signOut()
        #expect(client.currentUser == nil)
    }

    @Test("Given client, when signIn called, then authStateChanges yields user", .timeLimit(.minutes(1)))
    func authStateChangesYieldsUser() async throws {
        let client = FakeAuthenticationClient()

        let task = Task {
            var values: [AuthUser?] = []
            for await user in client.authStateChanges {
                values.append(user)
                if values.count >= 2 { break }
            }
            return values
        }

        try await Task.sleep(for: .milliseconds(50))
        _ = try await client.signIn(email: "test@example.com", password: "password")

        let values = await task.value
        #expect(values.count >= 2)
        #expect(values.last == client.fakeUser)
    }

    @Test("Given signed in user, when signOut called, then currentUser becomes nil")
    func signOutMakesCurrentUserNil() async throws {
        let client = FakeAuthenticationClient()
        _ = try await client.signIn(email: "test@example.com", password: "password")
        #expect(client.currentUser != nil)

        try client.signOut()
        #expect(client.currentUser == nil)
    }

    @Test("Given success mode, when sendPasswordReset called, then does not throw")
    func sendPasswordResetSucceeds() async throws {
        let client = FakeAuthenticationClient()
        try await client.sendPasswordReset(to: "test@example.com")
    }

    @Test("Given failure mode, when sendPasswordReset called, then throws userNotFound")
    func sendPasswordResetThrowsUserNotFound() async {
        let client = FakeAuthenticationClient(shouldSucceed: false)
        await #expect(throws: AuthenticationError.userNotFound) {
            try await client.sendPasswordReset(to: "test@example.com")
        }
    }

    @Test("Given success mode, when signInWithGoogle called, then returns fakeUser")
    @MainActor
    func signInWithGoogleReturnsUser() async throws {
        let client = FakeAuthenticationClient()
        let window = UIWindow()
        let user = try await client.signInWithGoogle(presenting: window)
        #expect(user == client.fakeUser)
    }
}

// MARK: - AuthenticationError Tests

struct AuthenticationErrorTests {
    @Test(
        "Given an AuthenticationError case, then it conforms to Error",
        arguments: [
            AuthenticationError.invalidEmail,
            AuthenticationError.wrongPassword,
            AuthenticationError.emailAlreadyInUse,
            AuthenticationError.weakPassword,
            AuthenticationError.userNotFound,
            AuthenticationError.networkError,
            AuthenticationError.tooManyRequests,
            AuthenticationError.cancelled,
            AuthenticationError.unknown("Something went wrong"),
        ],
    )
    func errorConformance(error: AuthenticationError) {
        #expect(error is any Error)
    }

    @Test("Given unknown error with message, then associated value is preserved")
    func unknownErrorPreservesMessage() {
        let message = "Custom error message"
        let error = AuthenticationError.unknown(message)
        if case let .unknown(value) = error {
            #expect(value == message)
        } else {
            Issue.record("Expected .unknown case")
        }
    }
}

// MARK: - AuthUser Tests

struct AuthUserTests {
    @Test("Given two users with same id, then they are equal")
    func equalityById() {
        let user1 = AuthUser(id: "abc", email: "a@b.com", displayName: "A", isEmailVerified: true)
        let user2 = AuthUser(id: "abc", email: "a@b.com", displayName: "A", isEmailVerified: true)
        #expect(user1 == user2)
    }

    @Test("Given a user, then id property works for Identifiable")
    func identifiableId() {
        let user = AuthUser(id: "test-id", email: "test@test.com", displayName: nil, isEmailVerified: false)
        #expect(user.id == "test-id")
    }
}

// MARK: - UserProfile Tests

struct UserProfileTests {
    @Test("Given two profiles with same values, then they are equal")
    func profileEquality() {
        let date = Date.now
        let profile1 = UserProfile(id: "uid-1", email: "a@b.com", displayName: "A", createdAt: date, updatedAt: date)
        let profile2 = UserProfile(id: "uid-1", email: "a@b.com", displayName: "A", createdAt: date, updatedAt: date)
        #expect(profile1 == profile2)
    }

    @Test("Given a profile, then id matches the provided Firebase UID")
    func profileIdMatchesUid() {
        let profile = UserProfile(id: "uid-1", email: "a@b.com", displayName: "A", createdAt: .now, updatedAt: .now)
        #expect(profile.id == "uid-1")
    }
}

// MARK: - FakeUserProfileRepository Tests

struct FakeUserProfileRepositoryTests {
    @Test("Given success mode, when saveProfile called, then profile is stored")
    func saveProfileStores() async throws {
        let repo = FakeUserProfileRepository()
        let profile = UserProfile(id: "uid-1", email: "a@b.com", displayName: "A", createdAt: .now, updatedAt: .now)
        try await repo.saveProfile(profile)
        let fetched = try await repo.getProfile(userId: "uid-1")
        #expect(fetched == profile)
    }

    @Test("Given success mode, when getProfile called for existing profile, then returns profile")
    func getExistingProfileReturns() async throws {
        let profile = UserProfile(id: "uid-1", email: "a@b.com", displayName: "A", createdAt: .now, updatedAt: .now)
        let repo = FakeUserProfileRepository(storedProfiles: ["uid-1": profile])
        let fetched = try await repo.getProfile(userId: "uid-1")
        #expect(fetched == profile)
    }

    @Test("Given success mode, when getProfile called for nonexistent profile, then returns nil")
    func getNonexistentProfileReturnsNil() async throws {
        let repo = FakeUserProfileRepository()
        let fetched = try await repo.getProfile(userId: "uid-1")
        #expect(fetched == nil)
    }

    @Test("Given success mode, when deleteProfile called, then profile is removed")
    func deleteProfileRemoves() async throws {
        let profile = UserProfile(id: "uid-1", email: "a@b.com", displayName: "A", createdAt: .now, updatedAt: .now)
        let repo = FakeUserProfileRepository(storedProfiles: ["uid-1": profile])
        try await repo.deleteProfile(userId: "uid-1")
        let fetched = try await repo.getProfile(userId: "uid-1")
        #expect(fetched == nil)
    }

    @Test("Given failure mode, when getProfile called, then throws error")
    func getProfileFailureThrows() async {
        let repo = FakeUserProfileRepository(shouldSucceed: false)
        await #expect(throws: (any Error).self) {
            _ = try await repo.getProfile(userId: "uid-1")
        }
    }

    @Test("Given failure mode, when saveProfile called, then throws error")
    func saveProfileFailureThrows() async {
        let repo = FakeUserProfileRepository(shouldSucceed: false)
        let profile = UserProfile(id: "uid-1", email: "a@b.com", displayName: "A", createdAt: .now, updatedAt: .now)
        await #expect(throws: (any Error).self) {
            try await repo.saveProfile(profile)
        }
    }
}
