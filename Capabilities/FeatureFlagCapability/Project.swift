// MARK: - FeatureFlagCapability Tuist Manifest

//
// This manifest defines a Capability module — a protocol wrapper around Firebase
// Remote Config. Capabilities have 2 targets:
//
// 1. Interface (zero deps) — the protocol and SDK-agnostic types that the App layer uses
// 2. Implementation — the concrete wrapper that imports Firebase Remote Config
//
// Feature flags are a composition concern: the App layer checks flags and decides
// which features to show. No Feature module depends on this Capability's Interface.

import ProjectDescription
import ProjectDescriptionHelpers

let project = Project(
    name: "FeatureFlagCapability",
    settings: .settings(
        base: [
            "ENABLE_MODULE_VERIFIER": "YES",
            "MODULE_VERIFIER_SUPPORTED_LANGUAGE_STANDARDS": "gnu17 gnu++20",
            "ENABLE_USER_SCRIPT_SANDBOXING": "YES",
            "SWIFT_EMIT_LOC_STRINGS": "YES",
        ],
    ),
    targets: [
        // MARK: Interface — zero dependencies, pure protocol

        // Any module can depend on this without pulling in Firebase Remote Config.
        .target(
            name: "FeatureFlagCapabilityInterface",
            destinations: .iOS,
            product: .framework,
            bundleId: "com.joecrotchett.featureflagcapability.interface",
            buildableFolders: [
                "Interface/Sources",
            ],
            dependencies: [],
            metadata: .metadata(tags: [Tag.featureFlag]),
        ),

        // MARK: Implementation — wraps Firebase Remote Config behind the protocol

        // Only the App layer should depend on this (for wiring).
        .target(
            name: "FeatureFlagCapability",
            destinations: .iOS,
            product: .staticFramework,
            bundleId: "com.joecrotchett.featureflagcapability.impl",
            buildableFolders: [
                "Implementation/Sources",
            ],
            dependencies: [
                .target(name: "FeatureFlagCapabilityInterface"),
                .external(name: "FirebaseRemoteConfig"),
            ],
            metadata: .metadata(tags: [Tag.featureFlag]),
        ),

        // MARK: Tests — unit tests for Interface types (enums, error descriptions, fakes)

        .target(
            name: "FeatureFlagCapabilityTests",
            destinations: .iOS,
            product: .unitTests,
            bundleId: "com.joecrotchett.featureflagcapability.tests",
            infoPlist: .default,
            buildableFolders: [
                "Tests/Sources",
            ],
            dependencies: [
                .target(name: "FeatureFlagCapabilityInterface"),
            ],
            metadata: .metadata(tags: [Tag.featureFlag]),
        ),
    ],
)
