import Foundation

enum RecurrenceFrequency: String, Codable, CaseIterable, Identifiable {
    case none, daily, weekly, monthly, yearly, custom

    var id: String { rawValue }

    var label: String {
        switch self {
        case .none: "None"
        case .daily: "Daily"
        case .weekly: "Weekly"
        case .monthly: "Monthly"
        case .yearly: "Yearly"
        case .custom: "Custom"
        }
    }
}

struct RecurrenceRule: Codable, Equatable {
    var frequency: RecurrenceFrequency = .none
    var interval: Int = 1
    var endDate: Date?

    static let none = RecurrenceRule(frequency: .none)
}
