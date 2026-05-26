import TelemetryCapabilityInterface

/// Fake error reporter for MusicFeature previews, ExampleApps, and tests.
/// Records captured errors for assertion in tests.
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
