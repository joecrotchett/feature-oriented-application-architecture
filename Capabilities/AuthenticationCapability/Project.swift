// MARK: - AuthenticationCapability Tuist Manifest

//
// This manifest defines a Capability module — a protocol wrapper around Firebase Auth
// and Google Sign-In SDKs. Capabilities have 2 targets:
//
// 1. Interface (zero deps) — the protocol and SDK-agnostic types that Features depend on
// 2. Implementation — the concrete wrapper that imports the SDKs
//
// Features depend on the Interface only. The App layer depends on the Implementation
// for wiring. This keeps 3rd-party SDK coupling isolated to a single module.

import ProjectDescription
import ProjectDescriptionHelpers

let project = Project(
    name: "AuthenticationCapability",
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

        // Any module can depend on this without pulling in Firebase or Google Sign-In.
        .target(
            name: "AuthenticationCapabilityInterface",
            destinations: .iOS,
            product: .framework,
            bundleId: "com.joecrotchett.authenticationcapability.interface",
            buildableFolders: [
                "Interface/Sources",
            ],
            dependencies: [],
            metadata: .metadata(tags: [Tag.authentication]),
        ),

        // MARK: Implementation — wraps Firebase Auth & Google Sign-In behind the protocol

        // Only the App layer should depend on this (for wiring).
        // Features depend on the Interface above, never this target.
        .target(
            name: "AuthenticationCapability",
            destinations: .iOS,
            product: .staticFramework,
            bundleId: "com.joecrotchett.authenticationcapability.impl",
            buildableFolders: [
                "Implementation/Sources",
            ],
            dependencies: [
                .target(name: "AuthenticationCapabilityInterface"),
                .external(name: "FirebaseAuth"),
                .external(name: "GoogleSignIn"),
                .external(name: "GoogleSignInSwift"),
            ],
            metadata: .metadata(tags: [Tag.authentication]),
        ),
    ],
)
