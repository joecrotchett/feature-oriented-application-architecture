import AuthenticationCapabilityInterface
import AuthenticationFeatureTestSupport
@testable import MoreFeature
@testable import MoreFeatureInterface
import SwiftUI
import Testing

// Tests verify *expected* behavior, not implemented behavior.
// If a test fails, fix the code — not the test.

@Test("MoreFeature version is 1.0")
func testVersion() {
    #expect(MoreFeature.version == "1.0")
}

// MARK: - Engine State Tests

@MainActor
struct MoreEngineStateTests {
    @Test("Given signed-in user, then engine.user returns that user")
    func signedInUser() async throws {
        let client = FakeAuthenticationClient()
        _ = try await client.signIn(email: "a@b.com", password: "pass")
        let engine = MoreEngine(authClient: client)
        let user = try #require(engine.user)
        #expect(user.email == "test@example.com")
        #expect(user.displayName == "Test User")
    }

    @Test("Given no signed-in user, then engine.user is nil")
    func noUser() {
        let client = FakeAuthenticationClient()
        let engine = MoreEngine(authClient: client)
        #expect(engine.user == nil)
    }

    @Test("Given user with nil email, then engine.user.email is nil")
    func nilEmail() async throws {
        let client = FakeAuthenticationClient(
            fakeUser: AuthUser(id: "uid", email: nil, displayName: "Name", isEmailVerified: false),
        )
        _ = try await client.signIn(email: "", password: "")
        let engine = MoreEngine(authClient: client)
        let user = try #require(engine.user)
        #expect(user.email == nil)
    }

    @Test("Given user with nil displayName, then engine.user.displayName is nil")
    func nilDisplayName() async throws {
        let client = FakeAuthenticationClient(
            fakeUser: AuthUser(id: "uid", email: "a@b.com", displayName: nil, isEmailVerified: false),
        )
        _ = try await client.signIn(email: "", password: "")
        let engine = MoreEngine(authClient: client)
        let user = try #require(engine.user)
        #expect(user.displayName == nil)
    }
}

// MARK: - Engine Interaction Tests

@MainActor
struct MoreEngineInteractionTests {
    @Test("Given signed-in user, when signOut called, then engine.user becomes nil")
    func signOut() async throws {
        let client = FakeAuthenticationClient()
        _ = try await client.signIn(email: "a@b.com", password: "pass")
        let engine = MoreEngine(authClient: client)
        #expect(engine.user != nil)
        engine.signOut()
        #expect(engine.user == nil)
    }
}

// MARK: - Factory Tests

@MainActor
struct MoreFeatureFactoryTests {
    @Test("Factory creates view without crashing")
    func factoryCreatesView() {
        let factory = DefaultMoreFeatureFactory(authClient: FakeAuthenticationClient())
        let view = factory.makeRootView()
        #expect(type(of: view) == AnyView.self)
    }
}
