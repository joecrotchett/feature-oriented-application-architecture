import CoreLocation
import OnboardingFeatureInterface

/// Concrete implementation using CLLocationManager.
@MainActor
final class CLLocationPermissionRequester: NSObject, LocationPermissionRequester, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    private var continuation: CheckedContinuation<Bool, Never>?

    override init() {
        super.init()
        manager.delegate = self
    }

    func requestWhenInUseAuthorization() async -> Bool {
        let status = manager.authorizationStatus
        if status != .notDetermined {
            return status == .authorizedWhenInUse || status == .authorizedAlways
        }

        return await withCheckedContinuation { continuation in
            self.continuation = continuation
            manager.requestWhenInUseAuthorization()
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        guard let continuation else { return }
        self.continuation = nil
        let granted = manager.authorizationStatus == .authorizedWhenInUse
            || manager.authorizationStatus == .authorizedAlways
        continuation.resume(returning: granted)
    }
}
