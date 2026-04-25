import Foundation

struct Activity: Codable, Identifiable {
    let id: String
    let title: String
    let durationMin: Int
    let notes: String?
    let date: Date
    let categoryId: String?
}

struct Category: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    let color: String?
}

struct UserProfile: Codable {
    let id: String
    let email: String
    let name: String?
    let timezone: String
}

struct AuthResponse: Codable {
    let token: String
    let user: UserProfile
}

struct DailyGoal: Codable, Identifiable {
    let id: String
    let title: String
    let targetMinutes: Int
    let active: Bool
}

struct StreakResponse: Codable {
    let currentStreakDays: Int
}

struct ReminderItem: Codable, Identifiable {
    let id: String
    let title: String
    let timeOfDay: String
    let enabled: Bool
}

struct ReportSummary: Codable {
    let period: String
    let startDate: String
    let totalEntries: Int
    let totalMinutes: Int
    let byCategory: [String: Int]
}
