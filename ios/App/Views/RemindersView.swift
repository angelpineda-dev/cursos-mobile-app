import SwiftUI

struct RemindersView: View {
    @EnvironmentObject private var session: SessionStore
    @StateObject private var viewModel = RemindersViewModel()

    @State private var title = ""
    @State private var selectedTime = Date()
    @State private var enabled = true
    @State private var editingReminder: ReminderItem?
    @State private var editTitle = ""
    @State private var editTime = Date()
    @State private var editEnabled = true

    var body: some View {
        NavigationStack {
            List {
                Section("Notifications") {
                    Button("Allow Notifications") {
                        Task { await viewModel.requestNotificationPermission() }
                    }

                    Text(viewModel.notificationsEnabled ? "Permission granted" : "Permission not granted")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section("Add Reminder") {
                    TextField("Title", text: $title)
                    DatePicker("Time", selection: $selectedTime, displayedComponents: .hourAndMinute)
                    Toggle("Enabled", isOn: $enabled)
                    Button("Save Reminder") {
                        Task {
                            guard let token = session.token, !title.isEmpty else { return }
                            await viewModel.createReminder(
                                token: token,
                                title: title,
                                timeOfDay: formatTime(selectedTime),
                                enabled: enabled
                            )
                            title = ""
                            selectedTime = Date()
                            enabled = true
                        }
                    }
                    .disabled(title.isEmpty)
                }

                Section("Your Reminders") {
                    if viewModel.reminders.isEmpty {
                        Text("No reminders yet")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(viewModel.reminders) { reminder in
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(reminder.title)
                                    Text(reminder.timeOfDay)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Image(systemName: reminder.enabled ? "bell.fill" : "bell.slash")
                                    .foregroundStyle(reminder.enabled ? .blue : .secondary)
                            }
                            .contentShape(Rectangle())
                            .onTapGesture {
                                editingReminder = reminder
                                editTitle = reminder.title
                                editTime = parseTime(reminder.timeOfDay) ?? Date()
                                editEnabled = reminder.enabled
                            }
                        }
                    }
                }
            }
            .navigationTitle("Reminders")
            .overlay {
                if viewModel.isLoading {
                    ProgressView("Loading...")
                }
            }
            .task {
                guard let token = session.token else { return }
                await viewModel.load(token: token)
            }
            .sheet(item: $editingReminder) { reminder in
                NavigationStack {
                    Form {
                        TextField("Title", text: $editTitle)
                        DatePicker("Time", selection: $editTime, displayedComponents: .hourAndMinute)
                        Toggle("Enabled", isOn: $editEnabled)
                    }
                    .navigationTitle("Edit Reminder")
                    .toolbar {
                        ToolbarItem(placement: .topBarLeading) {
                            Button("Cancel") { editingReminder = nil }
                        }
                        ToolbarItem(placement: .topBarTrailing) {
                            Button("Save") {
                                Task {
                                    guard let token = session.token, !editTitle.isEmpty else { return }
                                    await viewModel.updateReminder(
                                        token: token,
                                        id: reminder.id,
                                        title: editTitle,
                                        timeOfDay: formatTime(editTime),
                                        enabled: editEnabled
                                    )
                                    editingReminder = nil
                                }
                            }
                            .disabled(editTitle.isEmpty)
                        }
                    }
                }
            }
        }
    }

    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter.string(from: date)
    }

    private func parseTime(_ value: String) -> Date? {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter.date(from: value)
    }
}
