import Foundation
import UserNotifications

final class NotificationService {
    static let shared = NotificationService()

    private init() {}

    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }

    func scheduleNotification(for event: CalendarEvent) {
        cancelNotification(for: event)

        let content = UNMutableNotificationContent()
        content.title = event.title
        content.body = formattedBody(for: event)
        content.sound = .default

        let triggerDate = max(event.startDate.timeIntervalSinceNow, 1)
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: triggerDate, repeats: false)
        let request = UNNotificationRequest(
            identifier: event.id.uuidString,
            content: content,
            trigger: trigger
        )
        UNUserNotificationCenter.current().add(request)
    }

    func cancelNotification(for event: CalendarEvent) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(
            withIdentifiers: [event.id.uuidString]
        )
    }

    func notifyFocusComplete() {
        let content = UNMutableNotificationContent()
        content.title = "Focus session complete"
        content.body = "Nice work — your focus timer finished."
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: "focus.session.complete",
            content: content,
            trigger: nil
        )
        UNUserNotificationCenter.current().add(request)
    }

    private func formattedBody(for event: CalendarEvent) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        var parts = [formatter.string(from: event.startDate)]
        if !event.location.isEmpty { parts.append(event.location) }
        return parts.joined(separator: " · ")
    }
}
