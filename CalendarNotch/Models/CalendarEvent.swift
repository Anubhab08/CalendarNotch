import Foundation

struct CalendarEvent: Identifiable, Codable, Equatable {
    var id: UUID
    var title: String
    var startDate: Date
    var endDate: Date
    var location: String
    var notes: String
    var recurrence: RecurrenceRule

    init(
        id: UUID = UUID(),
        title: String,
        startDate: Date,
        endDate: Date,
        location: String = "",
        notes: String = "",
        recurrence: RecurrenceRule = .none
    ) {
        self.id = id
        self.title = title
        self.startDate = startDate
        self.endDate = endDate
        self.location = location
        self.notes = notes
        self.recurrence = recurrence
    }
}
