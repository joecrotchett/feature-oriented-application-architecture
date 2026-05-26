import FaithFeature
import SwiftUI

@main
struct FaithFeatureExampleApp: App {
    var body: some Scene {
        WindowGroup {
            DefaultFaithFeatureFactory().makeRootView()
        }
    }
}
