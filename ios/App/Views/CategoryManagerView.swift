import SwiftUI

struct CategoryManagerView: View {
    @EnvironmentObject private var session: SessionStore
    @ObservedObject var viewModel: ActivitiesViewModel

    @State private var categoryName = ""
    @State private var categoryColor = ""
    @State private var editingCategory: Category?
    @State private var editName = ""
    @State private var editColor = ""
    @State private var reassignToCategoryId = ""

    var body: some View {
        List {
            Section("Create Tag") {
                TextField("Tag name", text: $categoryName)
                TextField("Color (optional hex)", text: $categoryColor)
                    .textInputAutocapitalization(.never)
                Button("Add Tag") {
                    Task {
                        guard let token = session.token, !categoryName.isEmpty else { return }
                        let color = categoryColor.isEmpty ? nil : categoryColor
                        await viewModel.createCategory(token: token, name: categoryName, color: color)
                        categoryName = ""
                        categoryColor = ""
                    }
                }
                .disabled(categoryName.isEmpty)
            }

            Section("Your Tags") {
                if viewModel.categories.isEmpty {
                    Text("No tags yet")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(viewModel.categories) { category in
                        HStack {
                            Text(category.name)
                            Spacer()
                            if let color = category.color, !color.isEmpty {
                                Text(color)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            editingCategory = category
                            editName = category.name
                            editColor = category.color ?? ""
                            reassignToCategoryId = ""
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) {
                                Task {
                                    guard let token = session.token else { return }
                                    await viewModel.deleteCategory(token: token, id: category.id, reassignTo: nil)
                                }
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("Tags")
        .task {
            guard let token = session.token else { return }
            await viewModel.loadCategories(token: token)
        }
        .sheet(item: $editingCategory) { category in
            NavigationStack {
                Form {
                    TextField("Tag name", text: $editName)
                    TextField("Color (optional hex)", text: $editColor)
                        .textInputAutocapitalization(.never)

                    Section("Delete Tag") {
                        Picker("Reassign existing activities to", selection: $reassignToCategoryId) {
                            Text("No reassignment").tag("")
                            ForEach(viewModel.categories.filter { $0.id != category.id }) { candidate in
                                Text(candidate.name).tag(candidate.id)
                            }
                        }

                        Button(role: .destructive) {
                            Task {
                                guard let token = session.token else { return }
                                let reassignTo = reassignToCategoryId.isEmpty ? nil : reassignToCategoryId
                                await viewModel.deleteCategory(token: token, id: category.id, reassignTo: reassignTo)
                                editingCategory = nil
                            }
                        } label: {
                            Text("Delete Tag")
                        }
                    }
                }
                .navigationTitle("Edit Tag")
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Cancel") {
                            editingCategory = nil
                        }
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Save") {
                            Task {
                                guard let token = session.token, !editName.isEmpty else { return }
                                let color = editColor.isEmpty ? nil : editColor
                                await viewModel.updateCategory(
                                    token: token,
                                    id: category.id,
                                    name: editName,
                                    color: color
                                )
                                editingCategory = nil
                            }
                        }
                        .disabled(editName.isEmpty)
                    }
                }
            }
        }
    }
}
