import Sentry

/// A Sentry DSN is not a secret. It's a public key —
/// it ships inside your app binary, and anyone can
/// extract it by inspecting the IPA. Sentry DSNs are
/// designed to be safe to expose; they only allow
/// sending events, not reading them. Sentry has
/// server-side rate limiting and abuse protections to
/// handle this.
private let sentryDSN = "https://cc5b38d3a7b9b2d8a373ae14c918dea5@o4508485837062144.ingest.us.sentry.io/4510615066609408"

/// Configures the Sentry SDK. Call `start()` once during app launch,
/// before any logging or error reporting calls.
///
/// The DSN is owned by this module — the App layer just calls `start()`
/// without needing to know Sentry configuration details.
public enum SentryConfigurator {
    public static func start() {
        SentrySDK.start { options in
            options.dsn = sentryDSN
            options.enableLogs = true
        }
    }
}
