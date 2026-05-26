import SwiftUI

public protocol OnboardingFeatureFactory {
    func makeRootView() -> AnyView
}
