import ProjectDescription
import ProjectDescriptionHelpers

private let nameAttr = Template.Attribute.required("name")
private let bundleIDAttr = Template.Attribute.optional("bundle-id-base", default: "com.joecrotchett")

private let template = Template(
    description: "Creates a new feature with interface, implementation, tests, test support, and an example app.",
    attributes: [
        nameAttr,
        bundleIDAttr
    ],
    items: [
        // MARK: - Interface
        // Interface files: public API surface (namespace enum + factory protocol).
        // These have zero dependencies and define the contracts other modules consume.
        .string(
            path: "Features/\(nameAttr)/Interface/Sources/\(nameAttr).swift",
            contents: """
            public enum \(nameAttr) {
                public static var version = "1.0"
            }
            """
        ),
        
        .string(
            path: "Features/\(nameAttr)/Interface/Sources/\(nameAttr)Factory.swift",
            contents: """
            import SwiftUI
            
            public protocol \(nameAttr)Factory {
                func makeRootView() -> AnyView
            }
            """
        ),

        // MARK: - Implementation
        // Implementation: concrete factory that re-exports Interface via @_exported import.
        // Contains the real views and logic hidden behind the factory's AnyView return.
        .string(
            path: "Features/\(nameAttr)/Implementation/Sources/Default\(nameAttr)Factory.swift",
            contents: """
            import SwiftUI
            @_exported import \(nameAttr)Interface
            
            public struct Default\(nameAttr)Factory: \(nameAttr)Factory {
                public init() {
                }
            
                public func makeRootView() -> AnyView {
                    AnyView(
                        VStack {
                            Text("\(nameAttr)")
                            Text("Version: \\(\(nameAttr).version)")
                        }
                    )
                }
            }
            """
        ),
        
        // TestSupport: placeholder for fakes/stubs. Depends only on Interface.
        .string(
            path: "Features/\(nameAttr)/TestSupport/Sources/\(nameAttr)TestSupport.swift",
            contents: """
            // TODO
            """
        ),
        
        // ExampleApp: standalone app entry point for isolated feature development.
        .string(
            path: "Features/\(nameAttr)/ExampleApp/Sources/\(nameAttr)ExampleApp.swift",
            contents: """
            import SwiftUI
            import \(nameAttr)
            
            @main
            struct \(nameAttr)ExampleApp: App {
                var body: some Scene {
                    WindowGroup {
                        Default\(nameAttr)Factory().makeRootView()
                    }
                }
            }
            """
        ),

        // Tests: unit tests with access to Interface, Implementation, and TestSupport.
        .string(
            path: "Features/\(nameAttr)/Tests/Sources/\(nameAttr)Tests.swift",
            contents: """
            import Testing
            @testable import \(nameAttr)Interface
            
            @Test
            func testVersion() {
                #expect(\(nameAttr).version == "1.0")
            }
            """
        ),
        
        // MARK: - Tuist manifest
        // Generated Project.swift makes the module self-contained with its own 5-target structure.
        .file(path: "Features/\(nameAttr)/Project.swift", templatePath: "Project.swift.stencil")
    ]
)
