// MARK: - CloudStorageCapability Tuist Manifest

//
// This manifest defines a Capability module — a protocol wrapper around Firebase
// Firestore. Capabilities have 2 targets:
//
// 1. Interface (zero deps) — the protocol and SDK-agnostic types that Features depend on
// 2. Implementation — the concrete wrapper that imports Firebase Firestore
//
// Features depend on the Interface only. The App layer depends on the Implementation
// for wiring. This keeps the Firestore SDK coupling isolated to a single module.

import ProjectDescription
import ProjectDescriptionHelpers

let project = Project(
    name: "CloudStorageCapability",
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

        // Any module can depend on this without pulling in Firebase Firestore.
        .target(
            name: "CloudStorageCapabilityInterface",
            destinations: .iOS,
            product: .framework,
            bundleId: "com.joecrotchett.cloudstoragecapability.interface",
            buildableFolders: [
                "Interface/Sources",
            ],
            dependencies: [],
            metadata: .metadata(tags: [Tag.cloudStorage]),
        ),

        // MARK: Implementation — wraps Firebase Firestore behind the protocol

        // Only the App layer should depend on this (for wiring).
        .target(
            name: "CloudStorageCapability",
            destinations: .iOS,
            product: .staticFramework,
            bundleId: "com.joecrotchett.cloudstoragecapability.impl",
            buildableFolders: [
                "Implementation/Sources",
            ],
            dependencies: [
                .target(name: "CloudStorageCapabilityInterface"),
                .external(name: "FirebaseFirestore"),
            ],
            metadata: .metadata(tags: [Tag.cloudStorage]),
        ),

        // MARK: Tests — unit tests for Interface types

        .target(
            name: "CloudStorageCapabilityTests",
            destinations: .iOS,
            product: .unitTests,
            bundleId: "com.joecrotchett.cloudstoragecapability.tests",
            infoPlist: .default,
            buildableFolders: [
                "Tests/Sources",
            ],
            dependencies: [
                .target(name: "CloudStorageCapabilityInterface"),
            ],
            metadata: .metadata(tags: [Tag.cloudStorage]),
        ),
    ],
)
