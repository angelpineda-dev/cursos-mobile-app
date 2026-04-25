import Foundation

@MainActor
final class GoalsViewModel: ObservableObject {
    @Published var goals: [DailyGoal] = []
    @Published var currentStreakDays = 0
    @Published var isLoading = false
    @Published var errorMessage: String?

    func load(token: String) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            async let goalsTask = APIClient.shared.fetchGoals(token: token)
            async let streakTask = APIClient.shared.fetchStreak(token: token)
            goals = try await goalsTask
            currentStreakDays = try await streakTask.currentStreakDays
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func createGoal(token: String, title: String, targetMinutes: Int) async {
        do {
            _ = try await APIClient.shared.createGoal(token: token, title: title, targetMinutes: targetMinutes)
            await load(token: token)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
