// MARK: - App Composition Layer

//
// Pure composition view — receives protocol-typed dependencies via init,
// wires them to feature factories, and manages app-level view state
// (auth gating, onboarding gating, feature flags, tab routing).
//
// All concrete dependency creation happens in KLoveCloneApp.
// This view never references Implementation types directly.
//

import AudioPlaybackCapabilityInterface
import AuthenticationCapabilityInterface
import AuthenticationFeature
import CloudStorageCapabilityInterface
import CommonFoundation
import DesignSystem
import FaithFeature
import FeatureFlagCapabilityInterface
import MoreFeature
import MusicFeature
import OnboardingFeature
import SwiftUI
import TelemetryCapabilityInterface

public struct ContentView: View {
    let authClient: any AuthenticationClient
    let userProfileRepository: any UserProfileRepository
    let featureFlagClient: any FeatureFlagClient
    let audioClient: any AudioPlaybackClient
    let nowPlayingService: any NowPlayingService
    let logger: any AppLogger
    let errorReporter: any ErrorReporter
    let cloudStorageClient: any CloudStorageClient

    @State private var currentUser: AuthUser?
    @State private var hasCheckedAuth = false
    @State private var didSkipAuth = false
    @State private var hasCompletedOnboarding = false
    @State private var selectedTab: AppTab = .music
    @State private var flagValues: [FeatureFlag: Bool] = [:]

    public var body: some View {
        Group {
            if !hasCheckedAuth {
                ProgressView()
            } else if currentUser == nil, !didSkipAuth {
                DefaultAuthenticationFeatureFactory(
                    authClient: authClient,
                    userProfileRepository: userProfileRepository,
                    onSkip: {
                        didSkipAuth = true
                        hasCompletedOnboarding = true
                    },
                ).makeRootView()
            } else if !hasCompletedOnboarding {
                // Onboarding for both authenticated and anonymous (skipped-auth) users.
                // Anonymous users pass nil userId — engine skips Firestore save.
                DefaultOnboardingFeatureFactory(
                    userProfileRepository: userProfileRepository,
                    logger: logger,
                    errorReporter: errorReporter,
                    userId: currentUser?.id,
                    onComplete: { hasCompletedOnboarding = true },
                ).makeRootView()
            } else {
                // Custom flat tab bar — replaces TabView to avoid iOS 26 Liquid Glass pill
                Group {
                    switch selectedTab {
                    case .music:
                        DefaultMusicFeatureFactory(
                            audioClient: audioClient,
                            nowPlayingService: nowPlayingService,
                            errorReporter: errorReporter,
                            appLogger: logger,
                            cloudStorageClient: cloudStorageClient,
                            userId: currentUser?.id,
                        ).makeRootView()
                    case .faith:
                        DefaultFaithFeatureFactory().makeRootView()
                    case .more:
                        DefaultMoreFeatureFactory(authClient: authClient, onSignIn: { didSkipAuth = false }).makeRootView()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .safeAreaInset(edge: .bottom) {
                    CustomTabBar(selectedTab: $selectedTab)
                }
            }
        }
        .task {
            try? await featureFlagClient.fetchAndActivate()
        }
        .task {
            for await user in authClient.authStateChanges {
                currentUser = user

                if let user {
                    await checkOnboardingStatus(userId: user.id)
                } else {
                    hasCompletedOnboarding = false
                }

                hasCheckedAuth = true
            }
        }
        .task {
            for await values in featureFlagClient.flagChanges {
                flagValues = values
            }
        }
        .onChange(of: currentUser) { _, newValue in
            if let user = newValue {
                errorReporter.setUser(id: user.id, email: user.email, username: user.displayName)
            } else {
                errorReporter.clearUser()
            }
        }
    }

    private func checkOnboardingStatus(userId: String) async {
        do {
            let profile = try await userProfileRepository.getProfile(userId: userId)
            hasCompletedOnboarding = profile?.hasCompletedOnboarding ?? false
        } catch {
            hasCompletedOnboarding = false
        }
    }
}

// MARK: - Previews

#if canImport(AuthenticationFeatureTestSupport)
    import AuthenticationFeatureTestSupport
    import OnboardingFeatureTestSupport

    private struct PreviewFeatureFlagClient: FeatureFlagClient {
        func fetchAndActivate() async throws {}
        func boolValue(for flag: FeatureFlag) -> Bool {
            flag.defaultValue
        }

        var flagChanges: AsyncStream<[FeatureFlag: Bool]> {
            AsyncStream { continuation in
                continuation.yield([:])
            }
        }
    }

    private struct PreviewAudioPlaybackClient: AudioPlaybackClient {
        func play(url _: URL) async {}
        func pause() {}
        func resume() {}
        func stop() {}
        var stateChanges: AsyncStream<AudioPlaybackState> {
            AsyncStream { continuation in
                continuation.yield(.idle)
            }
        }

        func updateNowPlayingInfo(_: NowPlayingMetadata) async {}
        func clearNowPlayingInfo() {}
    }

    private struct PreviewNowPlayingService: NowPlayingService {
        func fetchNowPlaying() async throws -> NowPlayingInfo? {
            nil
        }
    }

    private struct PreviewCloudStorageClient: CloudStorageClient {
        func getDocument<T: Codable & Sendable>(
            collection _: String,
            documentId _: String,
            type _: T.Type,
        ) async throws -> T? {
            nil
        }

        func setDocument(
            _: some Codable & Sendable,
            collection _: String,
            documentId _: String,
        ) async throws {}

        func mergeDocument(
            _: some Codable & Sendable,
            collection _: String,
            documentId _: String,
        ) async throws {}

        func deleteDocument(
            collection _: String,
            documentId _: String,
        ) async throws {}
    }

    #Preview {
        ContentView(
            authClient: FakeAuthenticationClient(),
            userProfileRepository: FakeUserProfileRepository(),
            featureFlagClient: PreviewFeatureFlagClient(),
            audioClient: PreviewAudioPlaybackClient(),
            nowPlayingService: PreviewNowPlayingService(),
            logger: FakeAppLogger(),
            errorReporter: FakeErrorReporter(),
            cloudStorageClient: PreviewCloudStorageClient(),
        )
    }
#endif
