import ProjectDescription

/// ProjectDescriptionHelper that consolidates Foundation module manifest logic.
/// Generates a framework + unit-test target pair from a name and bundle ID base,
/// eliminating repeated boilerplate across shared/core modules.
public struct FoundationLibrary: Sendable {
    public let name: String
    public var bundleIDBase: String = "com.joecrotchett"
    public var includeResources: Bool = false

    public init(name: String, bundleIDBase: String? = nil, includeResources: Bool = false) {
        self.name = name
        if let bundleIDBase {
            self.bundleIDBase = bundleIDBase
        }
        self.includeResources = includeResources
    }

    public var targets: [Target] {
        var folders: [BuildableFolder] = [
            .folder("Foundation/\(name)/Sources")
        ]
        if includeResources {
            folders.append(.folder("Foundation/\(name)/Resources"))
        }
        return [
            .target(
                name: name,
                destinations: .iOS,
                product: .framework,
                bundleId: "\(bundleIDBase).\(name.lowercased())",
                buildableFolders: folders,
                settings: .settings(base: ["DEFINES_MODULE": "NO"])
            ),
            .target(
                name: "\(name)Tests",
                destinations: .iOS,
                product: .unitTests,
                bundleId: "\(bundleIDBase).\(name.lowercased()).tests",
                buildableFolders: [
                    .folder("Foundation/\(name)/Tests")
                ],
                dependencies: [
                    .target(name: name)
                ]
            )
        ]
    }
}
