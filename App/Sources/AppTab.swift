/// Defines the app's main tab navigation.
/// Lives in App layer — this is app-specific composition, not a reusable Foundation component.
enum AppTab: String, CaseIterable, Identifiable {
    case music
    case faith
    case more

    var id: String {
        rawValue
    }

    var icon: String {
        switch self {
        case .music: "music.note.list"
        case .faith: "book"
        case .more: "line.3.horizontal"
        }
    }

    var title: String {
        switch self {
        case .music: "Music"
        case .faith: "Faith"
        case .more: "More"
        }
    }
}
