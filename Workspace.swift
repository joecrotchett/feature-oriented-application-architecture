import ProjectDescription

let workspace = Workspace(
    name: "KLoveClone",
    projects: [
        ".",
        "Features/**",
        "Capabilities/**",
    ],
    schemes: [
        .scheme(
            name: "AllTests",
            buildAction: .buildAction(targets: [
                .project(path: ".", target: "KLoveClone"),
            ]),
            testAction: .targets([
                // App tests
                .testableTarget(target: .project(path: ".", target: "KLoveCloneTests")),
                // Feature tests
                .testableTarget(target: .project(path: "Features/AuthenticationFeature", target: "AuthenticationFeatureTests")),
                .testableTarget(target: .project(path: "Features/MusicFeature", target: "MusicFeatureTests")),
                .testableTarget(target: .project(path: "Features/OnboardingFeature", target: "OnboardingFeatureTests")),
                .testableTarget(target: .project(path: "Features/FaithFeature", target: "FaithFeatureTests")),
                .testableTarget(target: .project(path: "Features/MoreFeature", target: "MoreFeatureTests")),
                // Capability tests
                .testableTarget(target: .project(path: "Capabilities/FeatureFlagCapability", target: "FeatureFlagCapabilityTests")),
                .testableTarget(target: .project(path: "Capabilities/CloudStorageCapability", target: "CloudStorageCapabilityTests")),
                .testableTarget(target: .project(path: "Capabilities/TelemetryCapability", target: "TelemetryCapabilityTests")),
                // Foundation tests
                .testableTarget(target: .project(path: ".", target: "KLoveCloneCoreTests")),
                .testableTarget(target: .project(path: ".", target: "CommonFoundationTests")),
                .testableTarget(target: .project(path: ".", target: "DesignSystemTests")),
            ])
        ),
    ]
)
