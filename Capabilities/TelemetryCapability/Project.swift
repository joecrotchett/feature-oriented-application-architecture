// MARK: - TelemetryCapability Tuist Manifest

//
// This manifest defines a Capability module — a protocol wrapper around Sentry
// for logging and error reporting. Capabilities have 2 targets:
//
// 1. Interface (zero deps) — AppLogger and ErrorReporter protocols
// 2. Implementation — concrete Sentry wrappers
//
// Features depend on the Interface only. The App layer depends on the Implementation
// for wiring. This keeps the Sentry SDK coupling isolated to a single module.

import ProjectDescription
import ProjectDescriptionHelpers

let project = Project(
    name: "TelemetryCapability",
    settings: .settings(
        base: [
            "ENABLE_MODULE_VERIFIER": "YES",
            "MODULE_VERIFIER_SUPPORTED_LANGUAGE_STANDARDS": "gnu17 gnu++20",
            "ENABLE_USER_SCRIPT_SANDBOXING": "YES",
            "SWIFT_EMIT_LOC_STRINGS": "YES",
        ],
    ),
    targets: [
        // MARK: Interface — zero dependencies, pure protocols

        // Any module can depend on this without pulling in Sentry.
        .target(
            name: "TelemetryCapabilityInterface",
            destinations: .iOS,
            product: .framework,
            bundleId: "com.joecrotchett.telemetrycapability.interface",
            buildableFolders: [
                "Interface/Sources",
            ],
            dependencies: [],
            metadata: .metadata(tags: [Tag.telemetry]),
        ),

        // MARK: Implementation — wraps Sentry behind the protocols

        // Only the App layer should depend on this (for wiring).
        .target(
            name: "TelemetryCapability",
            destinations: .iOS,
            product: .staticFramework,
            bundleId: "com.joecrotchett.telemetrycapability.impl",
            buildableFolders: [
                "Implementation/Sources",
            ],
            dependencies: [
                .target(name: "TelemetryCapabilityInterface"),
                .external(name: "Sentry"),
            ],
            metadata: .metadata(tags: [Tag.telemetry]),
        ),

        // MARK: Tests — unit tests for Interface types

        .target(
            name: "TelemetryCapabilityTests",
            destinations: .iOS,
            product: .unitTests,
            bundleId: "com.joecrotchett.telemetrycapability.tests",
            infoPlist: .default,
            buildableFolders: [
                "Tests/Sources",
            ],
            dependencies: [
                .target(name: "TelemetryCapabilityInterface"),
            ],
            metadata: .metadata(tags: [Tag.telemetry]),
        ),
    ],
)
