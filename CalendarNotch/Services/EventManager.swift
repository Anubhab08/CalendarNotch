import Foundation
import Combine

@MainActor
final class EventManager: ObservableObject {
    static let shared = EventManager()

    @Published private(set) var events: [CalendarEvent] = []

    private let storageURL: URL
    private let calendar = Calendar.current

    init() {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let folder = appSupport.appendingPathComponent("CalendarNotch", isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        storageURL = folder.appendingPathComponent("events.json")
        load()
    }

    func load() {
        guard let data = try? Data(contentsOf: storageURL),
              let decoded = try? JSONDecoder().decode([CalendarEvent].self, from: data) else { return }
        events = decoded
    }

    func save() {
        guard let data = try? JSONEncoder().encode(events) else { return }
        try? data.write(to: storageURL, options: .atomic)
    }

    func add(_ event: CalendarEvent) {
        events.append(event)
        save()
        NotificationService.shared.scheduleNotification(for: event)
    }

    func update(_ event: CalendarEvent) {
        guard let index = events.firstIndex(where: { $0.id == event.id }) else { return }
        events[index] = event
        save()
        NotificationService.shared.scheduleNotification(for: event)
    }

    func delete(_ event: CalendarEvent) {
        events.removeAll { $0.id == event.id }
        save()
        NotificationService.shared.cancelNotification(for: event)
    }

    func events(on date: Date) -> [CalendarEvent] {
        let dayStart = calendar.startOfDay(for: date)
        guard let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart) else { return [] }
        return expandedEvents.filter { event in
            event.startDate < dayEnd && event.endDate > dayStart
        }
    }

    func events(from start: Date, to end: Date) -> [CalendarEvent] {
        expandedEvents.filter { event in
            event.startDate < end && event.endDate > start
        }
    }

    private var expandedEvents: [CalendarEvent] {
        var result: [CalendarEvent] = []
        let horizon = calendar.date(byAdding: .year, value: 2, to: Date()) ?? Date()

        for event in events {
            result.append(contentsOf: expand(event, until: horizon))
        }
        return result.sorted { $0.startDate < $1.startDate }
    }

    private func expand(_ event: CalendarEvent, until horizon: Date) -> [CalendarEvent] {
        guard event.recurrence.frequency != .none else { return [event] }

        var instances: [CalendarEvent] = []
        var current = event
        let maxInstances = 500

        for _ in 0..<maxInstances {
            if current.startDate > horizon { break }
            if let end = event.recurrence.endDate, current.startDate > end { break }
            instances.append(current)

            guard let nextStart = nextOccurrence(from: current.startDate, rule: event.recurrence),
                  let nextEnd = nextOccurrence(from: current.endDate, rule: event.recurrence) else { break }

            current = CalendarEvent(
                id: event.id,
                title: event.title,
                startDate: nextStart,
                endDate: nextEnd,
                location: event.location,
                notes: event.notes,
                recurrence: event.recurrence
            )
        }
        return instances
    }

    private func nextOccurrence(from date: Date, rule: RecurrenceRule) -> Date? {
        let interval = max(rule.interval, 1)
        switch rule.frequency {
        case .none: return nil
        case .daily: return calendar.date(byAdding: .day, value: interval, to: date)
        case .weekly: return calendar.date(byAdding: .weekOfYear, value: interval, to: date)
        case .monthly: return calendar.date(byAdding: .month, value: interval, to: date)
        case .yearly: return calendar.date(byAdding: .year, value: interval, to: date)
        case .custom: return calendar.date(byAdding: .day, value: interval, to: date)
        }
    }
}
