import Foundation
import Combine

@MainActor
final class CalendarViewModel: ObservableObject {
    @Published var selectedDate: Date = Date()
    @Published var viewMode: CalendarViewMode = .month
    @Published var showingEventEditor = false
    @Published var editingEvent: CalendarEvent?

    let eventManager = EventManager.shared
    private let calendar = Calendar.current

    func goToToday() {
        selectedDate = Date()
    }

    func previousPeriod() {
        selectedDate = shiftedDate(by: -1)
    }

    func nextPeriod() {
        selectedDate = shiftedDate(by: 1)
    }

    func createNewEvent() {
        let start = calendar.date(bySettingHour: 9, minute: 0, second: 0, of: selectedDate) ?? selectedDate
        let end = calendar.date(byAdding: .hour, value: 1, to: start) ?? start
        editingEvent = CalendarEvent(title: "", startDate: start, endDate: end)
        showingEventEditor = true
    }

    func editEvent(_ event: CalendarEvent) {
        editingEvent = event
        showingEventEditor = true
    }

    func saveEvent(_ event: CalendarEvent) {
        if eventManager.events.contains(where: { $0.id == event.id }) {
            eventManager.update(event)
        } else {
            eventManager.add(event)
        }
        showingEventEditor = false
        editingEvent = nil
    }

    func deleteEvent(_ event: CalendarEvent) {
        eventManager.delete(event)
        showingEventEditor = false
        editingEvent = nil
    }

    private func shiftedDate(by direction: Int) -> Date {
        switch viewMode {
        case .day:
            return calendar.date(byAdding: .day, value: direction, to: selectedDate) ?? selectedDate
        case .week:
            return calendar.date(byAdding: .weekOfYear, value: direction, to: selectedDate) ?? selectedDate
        case .month:
            return calendar.date(byAdding: .month, value: direction, to: selectedDate) ?? selectedDate
        case .year:
            return calendar.date(byAdding: .year, value: direction, to: selectedDate) ?? selectedDate
        }
    }
}
