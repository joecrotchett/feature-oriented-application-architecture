/// Log severity levels, ordered from least to most severe.
public enum LogLevel: String, Sendable, CaseIterable {
    case trace
    case debug
    case info
    case warn
    case error
    case fatal
}
