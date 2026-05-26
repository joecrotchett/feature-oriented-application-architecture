import OnboardingFeatureInterface

/// Configurable fake for NotificationPermissionRequester.
public final class FakeNotificationPermissionRequester: NotificationPermissionRequester, @unchecked Sendable {
    public var grantPermission: Bool
    public var requestCount = 0

    public init(grantPermission: Bool = true) {
        self.grantPermission = grantPermission
    }

    public func requestAuthorization() async throws -> Bool {
        requestCount += 1
        return grantPermission
    }
}
