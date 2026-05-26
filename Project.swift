// MARK: - Root Tuist Manifest
//
// This is the top-level manifest for the KLoveClone app. It defines:
// - The app target (thin composition layer — wires features, capabilities, and foundation)
// - The app test target
// - Foundation module targets (via FoundationLibrary helper)
//
// Feature and Capability modules have their own Project.swift manifests under
// Features/ and Capabilities/ respectively. They are referenced here via
// .project(target:path:) dependencies.

import ProjectDescription
import ProjectDescriptionHelpers

// MARK: - Foundation Modules
// FoundationLibrary is a ProjectDescriptionHelper that generates framework + test
// target pairs, eliminating boilerplate. See Tuist/ProjectDescriptionHelpers/.
let commonFoundationLibrary = FoundationLibrary(name: "CommonFoundation")
let designSystem = FoundationLibrary(name: "DesignSystem", includeResources: true)
let kloveCloneCore = FoundationLibrary(name: "KLoveCloneCore")

// MARK: - App Target Settings
// -ObjC forces the linker to load all ObjC categories and +load methods from
// static libraries. Required because Firebase uses ObjC +load to register
// components (Auth, etc.) with FirebaseCore's container at startup.
let appSettings: Settings = .settings(
    base: [
        "OTHER_LDFLAGS": "$(inherited) -ObjC",
    ]
)

// MARK: - App TestSupport Dependencies (for previews)
// Same pattern as the conditional includeTestSupport flag in feature Project.swift files.
// Enables #if canImport(XTestSupport) previews in ContentView.
let includeTestSupport = true

// MARK: - App Target (extracted to avoid Swift type-checker timeout)
let appTarget: Target = .target(
    name: "KLoveClone",
    destinations: .iOS,
    product: .app,
    bundleId: "app.fatbaby.dev",
    infoPlist: .extendingDefault(
        with: [
            "CFBundleDisplayName": "K-LOVE",
            "UILaunchScreen": [
                "UIColorName": "",
                "UIImageName": "klove-logo-small",
            ],
            "NSLocationWhenInUseUsageDescription": "Allow K-LOVE to use your location to help find nearby radio stations.",
            "UIBackgroundModes": .array([.string("audio")]),
            "UIApplicationSceneManifest": [
                "UIApplicationSupportsMultipleScenes": true,
                "UISceneConfigurations": [
                    "CPTemplateApplicationSceneSessionRoleApplication": .array([
                        .dictionary([
                            "UISceneConfigurationName": "CarPlay",
                            "UISceneDelegateClassName": "$(PRODUCT_MODULE_NAME).CarPlaySceneDelegate",
                        ]),
                    ]),
                ],
            ],
        ]
    ),
    buildableFolders: [
        "App/Sources",
        "App/Resources",
    ],
    // Entitlements removed for personal team development.
    // Re-add for App Store distribution:
    //   "com.apple.developer.applesignin": .array([.string("Default")])
    //   "com.apple.developer.carplay-audio": .boolean(true)
    entitlements: .dictionary([:]),
    dependencies: [
        // Foundation modules (shared utilities, UI, core types)
        .target(name: commonFoundationLibrary.name),
        .target(name: designSystem.name),
        .target(name: kloveCloneCore.name),

        // Feature Implementations (for composition/wiring)
        .project(target: "AuthenticationFeature", path: "Features/AuthenticationFeature"),
        .project(target: "MusicFeature", path: "Features/MusicFeature"),
        .project(target: "OnboardingFeature", path: "Features/OnboardingFeature"),
        .project(target: "FaithFeature", path: "Features/FaithFeature"),
        .project(target: "MoreFeature", path: "Features/MoreFeature"),

        // Capability Implementations (for wiring concrete SDK wrappers)
        .project(target: "AudioPlaybackCapability", path: "Capabilities/AudioPlaybackCapability"),
        .project(target: "AuthenticationCapability", path: "Capabilities/AuthenticationCapability"),
        .project(target: "FeatureFlagCapability", path: "Capabilities/FeatureFlagCapability"),
        .project(target: "CloudStorageCapability", path: "Capabilities/CloudStorageCapability"),
        .project(target: "TelemetryCapability", path: "Capabilities/TelemetryCapability"),

        // Firebase SDKs linked directly into the app target so that
        // Firebase's ObjC component registration runs in the same binary.
        .external(name: "FirebaseCore"),
        .external(name: "FirebaseAuth"),
        .external(name: "FirebaseRemoteConfig"),
        .external(name: "FirebaseFirestore"),

        // Non-Firebase SDKs linked directly for the same static linking reasons.
        .external(name: "Sentry"),
    ] + (includeTestSupport ? [
        // Feature TestSupport modules for previews (fakes for ContentView)
        .project(target: "AuthenticationFeatureTestSupport", path: "Features/AuthenticationFeature"),
        .project(target: "MusicFeatureTestSupport", path: "Features/MusicFeature"),
        .project(target: "OnboardingFeatureTestSupport", path: "Features/OnboardingFeature"),
        .project(target: "FaithFeatureTestSupport", path: "Features/FaithFeature"),
        .project(target: "MoreFeatureTestSupport", path: "Features/MoreFeature"),
    ] : []),
    settings: appSettings
)

let project = Project(
    name: "KLoveClone",
    settings: .settings(
        base: [
            "ENABLE_MODULE_VERIFIER": "YES",
            "MODULE_VERIFIER_SUPPORTED_LANGUAGE_STANDARDS": "gnu17 gnu++20",
            "ENABLE_USER_SCRIPT_SANDBOXING": "YES",
            "SWIFT_EMIT_LOC_STRINGS": "YES",
        ]
    ),
    targets: [
        appTarget,

        // MARK: - App Unit Tests
        .target(
            name: "KLoveCloneTests",
            destinations: .iOS,
            product: .unitTests,
            bundleId: "app.fatbaby.dev.tests",
            infoPlist: .default,
            buildableFolders: [
                "App/Tests",
            ],
            dependencies: [.target(name: "KLoveClone")]
        ),

        // MARK: - App UI Tests
        .target(
            name: "KLoveCloneUITests",
            destinations: .iOS,
            product: .uiTests,
            bundleId: "app.fatbaby.dev.uitests",
            infoPlist: .default,
            buildableFolders: [
                "App/UITests",
            ],
            dependencies: [.target(name: "KLoveClone")]
        ),
    ]
    + commonFoundationLibrary.targets
    + designSystem.targets
    + kloveCloneCore.targets
)
