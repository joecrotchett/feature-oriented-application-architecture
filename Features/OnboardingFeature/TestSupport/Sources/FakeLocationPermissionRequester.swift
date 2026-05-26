import OnboardingFeatureInterface

/// Configurable fake for LocationPermissionRequester.
public final class FakeLocationPermissionRequester: LocationPermissionRequester, @unchecked Sendable {
    public var grantPermission: Bool
    public var requestCount = 0

    public init(grantPermission: Bool = true) {
        self.grantPermission = grantPermission
    }

    public func requestWhenInUseAuthorization() async -> Bool {
        requestCount += 1
        return grantPermission
    }
}
