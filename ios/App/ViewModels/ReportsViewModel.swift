import Foundation

@MainActor
final class ReportsViewModel: ObservableObject {
    @Published var selectedPeriod = "weekly"
    @Published var report: ReportSummary?
    @Published var categories: [Category] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    func load(token: String) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            async let reportTask = APIClient.shared.fetchReport(token: token, period: selectedPeriod)
            async let categoriesTask = APIClient.shared.fetchCategories(token: token)
            report = try await reportTask
            categories = try await categoriesTask
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func categoryName(for categoryId: String) -> String {
        if categoryId == "uncategorized" { return "Uncategorized" }
        return categories.first(where: { $0.id == categoryId })?.name ?? categoryId
    }
}
