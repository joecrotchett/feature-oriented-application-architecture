import SwiftUI

public protocol AuthenticationFeatureFactory {
    func makeRootView() -> AnyView
}
