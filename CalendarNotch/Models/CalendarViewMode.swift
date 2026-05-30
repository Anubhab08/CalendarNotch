import Foundation

enum CalendarViewMode: String, CaseIterable, Identifiable {
    case day, week, month, year

    var id: String { rawValue }

    var label: String {
        switch self {
        case .day: "Day"
        case .week: "Week"
        case .month: "Month"
        case .year: "Year"
        }
    }

    var shortcut: String {
        switch self {
        case .day: "⌘1"
        case .week: "⌘2"
        case .month: "⌘3"
        case .year: "⌘4"
        }
    }
}

enum NotchExpansionPhase: Equatable {
    case collapsed
    case expanding
    case expanded
    case collapsing
}
