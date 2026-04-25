import Foundation
import UserNotifications

@MainActor
final class NotificationManager {
    static let shared = NotificationManager()
    private init() {}

    func requestPermission() async throws -> Bool {
        try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
    }

    func syncDailyReminders(_ reminders: [ReminderItem]) async {
        let center = UNUserNotificationCenter.current()
        let ids = reminders.map { "reminder-\($0.id)" }
        center.removePendingNotificationRequests(withIdentifiers: ids)

        for reminder in reminders where reminder.enabled {
            guard let components = parseTime(reminder.timeOfDay) else { continue }

            let content = UNMutableNotificationContent()
            content.title = reminder.title
            content.body = "Time to log your activity."
            content.sound = .default

            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
            let request = UNNotificationRequest(
                identifier: "reminder-\(reminder.id)",
                content: content,
                trigger: trigger
            )

            try? await center.add(request)
        }
    }

    private func parseTime(_ time: String) -> DateComponents? {
        let parts = time.split(separator: ":")
        guard parts.count == 2,
              let hour = Int(parts[0]),
              let minute = Int(parts[1]),
              (0...23).contains(hour),
              (0...59).contains(minute) else { return nil }

        var components = DateComponents()
        components.hour = hour
        components.minute = minute
        return components
    }
}
