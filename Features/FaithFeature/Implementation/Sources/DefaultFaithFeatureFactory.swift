import SwiftUI

@_exported import FaithFeatureInterface

public struct DefaultFaithFeatureFactory: FaithFeatureFactory {
    public init() {}

    public func makeRootView() -> AnyView {
        AnyView(FaithView())
    }
}
