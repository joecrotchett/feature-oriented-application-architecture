import TelemetryCapabilityInterface

/// Recording fake for AppLogger — captures log calls for test assertions.
public final class FakeAppLogger: AppLogger, @unchecked Sendable {
    public var loggedMessages: [(LogLevel, String)] = []

    public init() {}

    public func log(_ level: LogLevel, _ message: String, attributes _: [String: any Sendable]) {
        loggedMessages.append((level, message))
    }
}
