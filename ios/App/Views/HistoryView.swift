import SwiftUI

struct HistoryView: View {
    @EnvironmentObject private var session: SessionStore
    @StateObject private var viewModel = HistoryViewModel()

    var body: some View {
        NavigationStack {
            List {
                Section("Date") {
                    DatePicker(
                        "Select day",
                        selection: $viewModel.selectedDate,
                        displayedComponents: .date
                    )
                    .datePickerStyle(.graphical)
                }

                Section("Summary") {
                    HStack {
                        Text("Entries")
                        Spacer()
                        Text("\(viewModel.activities.count)")
                            .fontWeight(.semibold)
                    }
                    HStack {
                        Text("Total minutes")
                        Spacer()
                        Text("\(viewModel.totalMinutes)")
                            .fontWeight(.semibold)
                    }
                }

                Section("Activities") {
                    if viewModel.activities.isEmpty {
                        Text("No activities for this day")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(viewModel.activities) { activity in
                            VStack(alignment: .leading, spacing: 6) {
                                Text(activity.title)
                                    .font(.headline)
                                Text("\(activity.durationMin) min")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                if let tagName = viewModel.categoryName(for: activity.categoryId) {
                                    Text("#\(tagName)")
                                        .font(.caption)
                                        .foregroundStyle(.blue)
                                }
                                if let notes = activity.notes, !notes.isEmpty {
                                    Text(notes)
                                        .font(.footnote)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("History")
            .overlay {
                if viewModel.isLoading {
                    ProgressView("Loading...")
                }
            }
            .task {
                guard let token = session.token else { return }
                await viewModel.load(token: token)
            }
            .onChange(of: viewModel.selectedDate) { _ in
                Task {
                    guard let token = session.token else { return }
                    await viewModel.load(token: token)
                }
            }
        }
    }
}
