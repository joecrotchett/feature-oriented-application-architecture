import OnboardingFeatureInterface
import UserNotifications

/// Concrete implementation using UNUserNotificationCenter.
struct UNNotificationPermissionRequester: NotificationPermissionRequester {
    func requestAuthorization() async throws -> Bool {
        try await UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .badge, .sound])
    }
}
