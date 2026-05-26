import ProjectDescription

private let nameAttr = Template.Attribute.required("name")
private let bundleIDAttr = Template.Attribute.optional("bundle-id-base", default: "com.joecrotchett")

private let template = Template(
    description: "Creates a new Capability module with Interface and Implementation targets. Capabilities wrap 3rd-party SDKs behind protocol abstractions.",
    attributes: [
        nameAttr,
        bundleIDAttr
    ],
    items: [
        // MARK: - Interface
        // The Interface defines the protocol and SDK-agnostic types.
        // It has zero internal dependencies — Features depend on this.
        .string(
            path: "Capabilities/\(nameAttr)/Interface/Sources/\(nameAttr)Interface.swift",
            contents: """
            import Foundation

            /// Version marker for the \(nameAttr) module.
            public enum \(nameAttr) {
                public static var version = "1.0"
            }

            /// Protocol defining the \(nameAttr) contract.
            ///
            /// Features depend on this protocol, never on the concrete SDK implementation.
            /// Define SDK-agnostic methods here that describe *what* the capability does,
            /// not *how* it does it.
            public protocol \(nameAttr)Client: Sendable {
                // TODO: Define capability methods
            }
            """
        ),

        // MARK: - Implementation
        // The Implementation wraps the 3rd-party SDK behind the Interface protocol.
        // Only the App layer depends on this (for wiring).
        .string(
            path: "Capabilities/\(nameAttr)/Implementation/Sources/Default\(nameAttr)Client.swift",
            contents: """
            import Foundation
            @_exported import \(nameAttr)Interface

            /// Concrete implementation of `\(nameAttr)Client`.
            ///
            /// This is where you import and wrap the 3rd-party SDK.
            /// The `@_exported import` re-exports the Interface so consumers
            /// get both the protocol and this implementation with a single import.
            public struct Default\(nameAttr)Client: \(nameAttr)Client {
                public init() {}

                // TODO: Implement capability methods using the 3rd-party SDK
            }
            """
        ),

        // MARK: - Tuist manifest
        .file(path: "Capabilities/\(nameAttr)/Project.swift", templatePath: "Project.swift.stencil")
    ]
)
