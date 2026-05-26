import Sentry

/// Concrete `ErrorReporter` implementation backed by Sentry.
///
/// Captures errors and messages to the Sentry dashboard.
/// User context enriches error reports with user identity.
public struct SentryErrorReporter: ErrorReporter {
    public init() {}

    public func capture(error: any Error) {
        SentrySDK.capture(error: error)
    }

    public func capture(message: String) {
        SentrySDK.capture(message: message)
    }

    public func setUser(id: String?, email: String?, username: String?) {
        let user = User()
        user.userId = id
        user.email = email
        user.username = username
        SentrySDK.setUser(user)
    }

    public func clearUser() {
        SentrySDK.setUser(nil)
    }
}
