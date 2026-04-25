import Foundation

@MainActor
final class ActivitiesViewModel: ObservableObject {
    @Published var activities: [Activity] = []
    @Published var categories: [Category] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    func load(token: String) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            activities = try await APIClient.shared.fetchActivities(token: token)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func create(token: String, title: String, durationMin: Int, notes: String, date: Date) async {
        do {
            _ = try await APIClient.shared.createActivity(
                token: token,
                title: title,
                durationMin: durationMin,
                notes: notes,
                date: date,
                categoryId: nil
            )
            await load(token: token)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func create(
        token: String,
        title: String,
        durationMin: Int,
        notes: String,
        date: Date,
        categoryId: String?
    ) async {
        do {
            _ = try await APIClient.shared.createActivity(
                token: token,
                title: title,
                durationMin: durationMin,
                notes: notes,
                date: date,
                categoryId: categoryId
            )
            await load(token: token)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func loadCategories(token: String) async {
        do {
            categories = try await APIClient.shared.fetchCategories(token: token)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func createCategory(token: String, name: String, color: String?) async {
        do {
            _ = try await APIClient.shared.createCategory(token: token, name: name, color: color)
            await loadCategories(token: token)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func categoryName(for categoryId: String?) -> String? {
        guard let categoryId else { return nil }
        return categories.first(where: { $0.id == categoryId })?.name
    }

    func updateCategory(token: String, id: String, name: String, color: String?) async {
        do {
            try await APIClient.shared.updateCategory(token: token, id: id, name: name, color: color)
            await loadCategories(token: token)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func deleteCategory(token: String, id: String, reassignTo: String?) async {
        do {
            try await APIClient.shared.deleteCategory(token: token, id: id, reassignTo: reassignTo)
            await loadCategories(token: token)
            await load(token: token)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
