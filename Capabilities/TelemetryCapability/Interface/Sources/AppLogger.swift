/// Protocol for structured application logging.
///
/// Features depend on this protocol, never on Sentry directly.
/// The single `log()` method keeps conformance simple; convenience
/// methods for each level are provided via the default extension.
public protocol AppLogger: Sendable {
    /// Log a message at the given level with optional structured attributes.
    func log(_ level: LogLevel, _ message: String, attributes: [String: any Sendable])
}

public extension AppLogger {
    func trace(_ message: String, attributes: [String: any Sendable] = [:]) {
        log(.trace, message, attributes: attributes)
    }

    func debug(_ message: String, attributes: [String: any Sendable] = [:]) {
        log(.debug, message, attributes: attributes)
    }

    func info(_ message: String, attributes: [String: any Sendable] = [:]) {
        log(.info, message, attributes: attributes)
    }

    func warn(_ message: String, attributes: [String: any Sendable] = [:]) {
        log(.warn, message, attributes: attributes)
    }

    func error(_ message: String, attributes: [String: any Sendable] = [:]) {
        log(.error, message, attributes: attributes)
    }

    func fatal(_ message: String, attributes: [String: any Sendable] = [:]) {
        log(.fatal, message, attributes: attributes)
    }
}
