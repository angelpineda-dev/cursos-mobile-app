import Foundation

@MainActor
final class HistoryViewModel: ObservableObject {
    @Published var activities: [Activity] = []
    @Published var categories: [Category] = []
    @Published var selectedDate = Date()
    @Published var isLoading = false
    @Published var errorMessage: String?

    var totalMinutes: Int {
        activities.reduce(0) { $0 + $1.durationMin }
    }

    func load(token: String) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            async let categoriesTask = APIClient.shared.fetchCategories(token: token)
            async let activitiesTask = APIClient.shared.fetchActivities(token: token, date: selectedDate)
            categories = try await categoriesTask
            activities = try await activitiesTask
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func categoryName(for categoryId: String?) -> String? {
        guard let categoryId else { return nil }
        return categories.first(where: { $0.id == categoryId })?.name
    }
}
