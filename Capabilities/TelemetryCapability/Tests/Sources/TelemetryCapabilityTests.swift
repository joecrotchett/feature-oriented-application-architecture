import TelemetryCapabilityInterface
import Testing

// MARK: - LogLevel Tests

struct LogLevelTests {
    @Test("Given LogLevel allCases, then count is 6")
    func allCasesCount() {
        #expect(LogLevel.allCases.count == 6)
    }

    @Test(
        "Given each LogLevel case, then rawValue matches expected string",
        arguments: [
            (LogLevel.trace, "trace"),
            (LogLevel.debug, "debug"),
            (LogLevel.info, "info"),
            (LogLevel.warn, "warn"),
            (LogLevel.error, "error"),
            (LogLevel.fatal, "fatal"),
        ],
    )
    func logLevelRawValue(level: LogLevel, expected: String) {
        #expect(level.rawValue == expected)
    }
}

// MARK: - Version Test

@Test("TelemetryCapability version is 1.0")
func telemetryCapabilityVersion() {
    #expect(TelemetryCapabilityVersion.version == "1.0")
}
