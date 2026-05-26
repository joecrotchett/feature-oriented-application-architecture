import CarPlay

/// CarPlay scene delegate — manages the CarPlay interface lifecycle.
///
/// Sets `CPNowPlayingTemplate.shared` as the root template, which automatically
/// reads song metadata from `MPNowPlayingInfoCenter` and playback controls from
/// `MPRemoteCommandCenter` — both already configured by `AVPlayerAudioPlaybackClient`.
///
/// This is App-layer composition code (like `KLoveCloneApp.swift`), not a Capability.
/// CarPlay is a system framework for scene lifecycle, not a 3rd-party SDK.
///
/// **Entitlement required:** `com.apple.developer.carplay-audio` — must be requested
/// at https://developer.apple.com/carplay and added to the provisioning profile.
class CarPlaySceneDelegate: UIResponder, CPTemplateApplicationSceneDelegate {
    private var interfaceController: CPInterfaceController?

    func templateApplicationScene(
        _: CPTemplateApplicationScene,
        didConnect interfaceController: CPInterfaceController,
    ) {
        self.interfaceController = interfaceController

        let nowPlayingTemplate = CPNowPlayingTemplate.shared
        interfaceController.setRootTemplate(nowPlayingTemplate, animated: true, completion: nil)
    }

    func templateApplicationScene(
        _: CPTemplateApplicationScene,
        didDisconnect _: CPInterfaceController,
    ) {
        interfaceController = nil
    }
}
