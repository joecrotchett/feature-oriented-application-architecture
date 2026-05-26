/// Protocol for error and crash reporting.
///
/// Features depend on this protocol, never on Sentry directly.
/// Supports capturing errors, messages, and setting user context
/// for richer error reports.
public protocol ErrorReporter: Sendable {
    /// Capture an error and send it to the reporting backend.
    func capture(error: any Error)

    /// Capture a text message as an event.
    func capture(message: String)

    /// Set the current user context for error reports.
    func setUser(id: String?, email: String?, username: String?)

    /// Clear the current user context.
    func clearUser()
}
