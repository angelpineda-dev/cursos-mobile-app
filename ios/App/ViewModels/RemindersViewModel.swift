import Foundation

@MainActor
final class RemindersViewModel: ObservableObject {
    @Published var reminders: [ReminderItem] = []
    @Published var isLoading = false
    @Published var notificationsEnabled = false
    @Published var errorMessage: String?

    func load(token: String) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            reminders = try await APIClient.shared.fetchReminders(token: token)
            await NotificationManager.shared.syncDailyReminders(reminders)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func requestNotificationPermission() async {
        do {
            notificationsEnabled = try await NotificationManager.shared.requestPermission()
        } catch {
            notificationsEnabled = false
            errorMessage = error.localizedDescription
        }
    }

    func createReminder(token: String, title: String, timeOfDay: String, enabled: Bool) async {
        do {
            _ = try await APIClient.shared.createReminder(
                token: token,
                title: title,
                timeOfDay: timeOfDay,
                enabled: enabled
            )
            await load(token: token)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func updateReminder(token: String, id: String, title: String, timeOfDay: String, enabled: Bool) async {
        do {
            try await APIClient.shared.updateReminder(
                token: token,
                id: id,
                title: title,
                timeOfDay: timeOfDay,
                enabled: enabled
            )
            await load(token: token)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
