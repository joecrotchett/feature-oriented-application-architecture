// MARK: - MusicFeature Tuist Manifest

//
// This manifest defines a Feature module — a throwaway test harness for audio playback.
// 5 targets: ExampleApp, Interface, Implementation, TestSupport, Tests.
//
// The Implementation depends on AudioPlaybackCapabilityInterface (never the Implementation).
// The App layer wires the concrete AVPlayerAudioPlaybackClient via the factory.

import ProjectDescription
import ProjectDescriptionHelpers

let project = Project(
    name: "MusicFeature",
    settings: .settings(
        base: [
            "ENABLE_MODULE_VERIFIER": "YES",
            "MODULE_VERIFIER_SUPPORTED_LANGUAGE_STANDARDS": "gnu17 gnu++20",
            "ENABLE_USER_SCRIPT_SANDBOXING": "YES",
            "SWIFT_EMIT_LOC_STRINGS": "YES",
        ],
    ),
    targets: [
        .target(
            name: "MusicFeatureExampleApp",
            destinations: .iOS,
            product: .app,
            bundleId: "com.joecrotchett.musicfeature.example-app",
            infoPlist: .extendingDefault(
                with: [
                    "UILaunchScreen": [
                        "UIColorName": "",
                        "UIImageName": "",
                    ],
                ],
            ),
            buildableFolders: [
                "ExampleApp/Sources",
            ],
            dependencies: [
                .target(name: "MusicFeature"),
                .target(name: "MusicFeatureInterface"),
                .target(name: "MusicFeatureTestSupport"),
            ],
            metadata: .metadata(tags: [Tag.music]),
        ),

        .target(
            name: "MusicFeatureInterface",
            destinations: .iOS,
            product: .framework,
            bundleId: "com.joecrotchett.musicfeature",
            buildableFolders: [
                "Interface/Sources",
            ],
            dependencies: [],
            metadata: .metadata(tags: [Tag.music]),
        ),

        .target(
            name: "MusicFeature",
            destinations: .iOS,
            product: .framework,
            bundleId: "com.joecrotchett.musicfeature.impl",
            buildableFolders: [
                "Implementation/Sources",
                "Implementation/Resources",
            ],
            dependencies: [
                .target(name: "MusicFeatureInterface"),
                .target(name: "MusicFeatureTestSupport"),
                .project(target: "AudioPlaybackCapabilityInterface", path: "../../Capabilities/AudioPlaybackCapability"),
                .project(target: "CloudStorageCapabilityInterface", path: "../../Capabilities/CloudStorageCapability"),
                .project(target: "TelemetryCapabilityInterface", path: "../../Capabilities/TelemetryCapability"),
                .project(target: "DesignSystem", path: "../../"),
            ],
            metadata: .metadata(tags: [Tag.music]),
        ),

        .target(
            name: "MusicFeatureTestSupport",
            destinations: .iOS,
            product: .framework,
            bundleId: "com.joecrotchett.musicfeature.test-support",
            buildableFolders: [
                "TestSupport/Sources",
            ],
            dependencies: [
                .target(name: "MusicFeatureInterface"),
                .project(target: "AudioPlaybackCapabilityInterface", path: "../../Capabilities/AudioPlaybackCapability"),
                .project(target: "CloudStorageCapabilityInterface", path: "../../Capabilities/CloudStorageCapability"),
                .project(target: "TelemetryCapabilityInterface", path: "../../Capabilities/TelemetryCapability"),
            ],
            metadata: .metadata(tags: [Tag.music]),
        ),

        .target(
            name: "MusicFeatureTests",
            destinations: .iOS,
            product: .unitTests,
            bundleId: "com.joecrotchett.musicfeature.tests",
            infoPlist: .default,
            buildableFolders: [
                "Tests/Sources",
            ],
            dependencies: [
                .target(name: "MusicFeatureInterface"),
                .target(name: "MusicFeature"),
                .target(name: "MusicFeatureTestSupport"),
            ],
            metadata: .metadata(tags: [Tag.music]),
        ),
    ],
)
