/// Protocol wrapping location permission requests for testability.
public protocol LocationPermissionRequester: Sendable {
    func requestWhenInUseAuthorization() async -> Bool
}

/// Protocol wrapping notification permission requests for testability.
public protocol NotificationPermissionRequester: Sendable {
    func requestAuthorization() async throws -> Bool
}
