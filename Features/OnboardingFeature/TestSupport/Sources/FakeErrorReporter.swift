import TelemetryCapabilityInterface

/// Recording fake for ErrorReporter — captures reported errors for test assertions.
public final class FakeErrorReporter: ErrorReporter, @unchecked Sendable {
    public var capturedErrors: [any Error] = []
    public var capturedMessages: [String] = []

    public init() {}

    public func capture(error: any Error) {
        capturedErrors.append(error)
    }

    public func capture(message: String) {
        capturedMessages.append(message)
    }

    public func setUser(id _: String?, email _: String?, username _: String?) {}
    public func clearUser() {}
}
