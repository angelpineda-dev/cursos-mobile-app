import SwiftUI

struct CreateActivityView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var session: SessionStore

    @ObservedObject var viewModel: ActivitiesViewModel

    @State private var title = ""
    @State private var duration = "30"
    @State private var notes = ""
    @State private var date = Date()
    @State private var selectedCategoryId = ""
    @State private var newCategoryName = ""

    var body: some View {
        NavigationStack {
            Form {
                TextField("Title", text: $title)
                TextField("Duration (minutes)", text: $duration)
                    .keyboardType(.numberPad)
                DatePicker("Date", selection: $date)
                TextField("Notes", text: $notes, axis: .vertical)
                    .lineLimit(3...6)

                Section("Category") {
                    Picker("Tag", selection: $selectedCategoryId) {
                        Text("No tag").tag("")
                        ForEach(viewModel.categories) { category in
                            Text(category.name).tag(category.id)
                        }
                    }
                }

                Section("Create New Tag") {
                    TextField("Tag name", text: $newCategoryName)
                    Button("Add Tag") {
                        Task {
                            guard let token = session.token, !newCategoryName.isEmpty else { return }
                            await viewModel.createCategory(token: token, name: newCategoryName, color: nil)
                            newCategoryName = ""
                        }
                    }
                    .disabled(newCategoryName.isEmpty)
                }
            }
            .navigationTitle("New Activity")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        Task {
                            guard let token = session.token, let durationMin = Int(duration), durationMin > 0 else { return }
                            await viewModel.create(
                                token: token,
                                title: title,
                                durationMin: durationMin,
                                notes: notes,
                                date: date,
                                categoryId: selectedCategoryId.isEmpty ? nil : selectedCategoryId
                            )
                            dismiss()
                        }
                    }
                    .disabled(title.isEmpty)
                }
            }
            .task {
                guard let token = session.token else { return }
                await viewModel.loadCategories(token: token)
            }
        }
    }
}
