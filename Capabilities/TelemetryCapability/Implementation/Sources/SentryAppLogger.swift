// MARK: - SentryAppLogger

// Wraps Sentry's structured logging behind the `AppLogger` protocol.
// This is one of two files in the codebase where `import Sentry` appears
// (the other is SentryErrorReporter).

import Sentry
@_exported import TelemetryCapabilityInterface

/// Concrete `AppLogger` implementation backed by Sentry's structured logging.
///
/// Maps `LogLevel` to Sentry's logger methods. Attributes are passed
/// through as-is since Sentry supports String, Int, Double, and Bool values.
public struct SentryAppLogger: AppLogger {
    public init() {}

    public func log(_ level: LogLevel, _ message: String, attributes: [String: any Sendable]) {
        let logger = SentrySDK.logger
        switch level {
        case .trace: logger.trace(message, attributes: attributes)
        case .debug: logger.debug(message, attributes: attributes)
        case .info: logger.info(message, attributes: attributes)
        case .warn: logger.warn(message, attributes: attributes)
        case .error: logger.error(message, attributes: attributes)
        case .fatal: logger.fatal(message, attributes: attributes)
        }
    }
}
