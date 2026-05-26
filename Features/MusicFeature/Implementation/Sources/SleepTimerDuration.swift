import Foundation

/// Duration options for the sleep timer. Shown in the timer sheet.
enum SleepTimerDuration: CaseIterable {
    case fifteenMinutes
    case thirtyMinutes
    case fortyFiveMinutes
    case oneHour

    var duration: Duration {
        switch self {
        case .fifteenMinutes: .seconds(15 * 60)
        case .thirtyMinutes: .seconds(30 * 60)
        case .fortyFiveMinutes: .seconds(45 * 60)
        case .oneHour: .seconds(60 * 60)
        }
    }

    var displayName: String {
        switch self {
        case .fifteenMinutes: String(localized: "15 Minutes", bundle: .module)
        case .thirtyMinutes: String(localized: "30 Minutes", bundle: .module)
        case .fortyFiveMinutes: String(localized: "45 Minutes", bundle: .module)
        case .oneHour: String(localized: "1 hour", bundle: .module)
        }
    }
}
