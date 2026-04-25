import Foundation

enum APIError: Error, LocalizedError {
    case invalidURL
    case requestFailed(String?)
    case decodingFailed
    case unauthorized

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid API URL"
        case let .requestFailed(message):
            return message ?? "Request failed"
        case .decodingFailed:
            return "Failed to decode server response"
        case .unauthorized:
            return "Unauthorized. Please log in again."
        }
    }
}

final class APIClient {
    static let shared = APIClient()

    private let baseURL = "http://localhost:4000"
    private let decoder: JSONDecoder
    private let encoder: JSONEncoder

    private init() {
        decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
    }

    func signup(email: String, password: String, name: String) async throws -> AuthResponse {
        let payload: [String: Any] = [
            "email": email,
            "password": password,
            "name": name
        ]
        return try await request(path: "/auth/signup", method: "POST", body: payload, token: nil)
    }

    func login(email: String, password: String) async throws -> AuthResponse {
        let payload: [String: Any] = [
            "email": email,
            "password": password
        ]
        return try await request(path: "/auth/login", method: "POST", body: payload, token: nil)
    }

    func fetchActivities(token: String) async throws -> [Activity] {
        try await request(path: "/activities", method: "GET", body: Optional<[String: String]>.none, token: token)
    }

    func fetchActivities(token: String, date: Date) async throws -> [Activity] {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        let dateString = formatter.string(from: date)
        return try await request(
            path: "/activities?date=\(dateString)",
            method: "GET",
            body: Optional<[String: String]>.none,
            token: token
        )
    }

    func fetchCategories(token: String) async throws -> [Category] {
        try await request(path: "/categories", method: "GET", body: Optional<[String: String]>.none, token: token)
    }

    func createCategory(token: String, name: String, color: String?) async throws -> Category {
        var payload: [String: Any] = ["name": name]
        if let color, !color.isEmpty {
            payload["color"] = color
        }
        return try await request(path: "/categories", method: "POST", body: payload, token: token)
    }

    func updateCategory(token: String, id: String, name: String, color: String?) async throws {
        var payload: [String: Any] = ["name": name]
        payload["color"] = color ?? NSNull()
        let _: CategoryUpdateResponse = try await request(path: "/categories/\(id)", method: "PATCH", body: payload, token: token)
    }

    func deleteCategory(token: String, id: String, reassignTo: String?) async throws {
        var path = "/categories/\(id)"
        if let reassignTo, !reassignTo.isEmpty {
            path += "?reassignTo=\(reassignTo)"
        }
        let _: CategoryDeleteResponse = try await request(path: path, method: "DELETE", body: Optional<[String: String]>.none, token: token)
    }

    func createActivity(
        token: String,
        title: String,
        durationMin: Int,
        notes: String,
        date: Date,
        categoryId: String?
    ) async throws -> Activity {
        let payload: [String: Any] = [
            "title": title,
            "durationMin": durationMin,
            "notes": notes,
            "date": ISO8601DateFormatter().string(from: date),
            "categoryId": categoryId ?? NSNull()
        ]

        return try await request(path: "/activities", method: "POST", body: payload, token: token)
    }

    func fetchGoals(token: String) async throws -> [DailyGoal] {
        try await request(path: "/goals", method: "GET", body: Optional<[String: String]>.none, token: token)
    }

    func createGoal(token: String, title: String, targetMinutes: Int) async throws -> DailyGoal {
        let payload: [String: Any] = [
            "title": title,
            "targetMinutes": targetMinutes,
            "active": true
        ]
        return try await request(path: "/goals", method: "POST", body: payload, token: token)
    }

    func fetchStreak(token: String) async throws -> StreakResponse {
        try await request(path: "/streaks", method: "GET", body: Optional<[String: String]>.none, token: token)
    }

    func refreshSession(token: String) async throws -> AuthResponse {
        try await request(path: "/auth/refresh", method: "POST", body: Optional<[String: String]>.none, token: token)
    }

    func fetchReport(token: String, period: String) async throws -> ReportSummary {
        try await request(path: "/reports/\(period)", method: "GET", body: Optional<[String: String]>.none, token: token)
    }

    func fetchReminders(token: String) async throws -> [ReminderItem] {
        try await request(path: "/reminders", method: "GET", body: Optional<[String: String]>.none, token: token)
    }

    func createReminder(token: String, title: String, timeOfDay: String, enabled: Bool) async throws -> ReminderItem {
        let payload: [String: Any] = [
            "title": title,
            "timeOfDay": timeOfDay,
            "enabled": enabled
        ]
        return try await request(path: "/reminders", method: "POST", body: payload, token: token)
    }

    func updateReminder(token: String, id: String, title: String, timeOfDay: String, enabled: Bool) async throws {
        let payload: [String: Any] = [
            "title": title,
            "timeOfDay": timeOfDay,
            "enabled": enabled
        ]
        let _: ReminderUpdateResponse = try await request(
            path: "/reminders/\(id)",
            method: "PATCH",
            body: payload,
            token: token
        )
    }

    private func request<T: Decodable>(path: String, method: String, body: Any?, token: String?) async throws -> T {
        guard let url = URL(string: baseURL + path) else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        if let token {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        if let body {
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
        }

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.requestFailed(nil)
        }

        if httpResponse.statusCode == 401 {
            throw APIError.unauthorized
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            let message = try? JSONDecoder().decode(APIErrorResponse.self, from: data).error
            throw APIError.requestFailed(message)
        }

        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw APIError.decodingFailed
        }
    }
}

private struct CategoryUpdateResponse: Decodable {
    let updated: Int
}

private struct CategoryDeleteResponse: Decodable {
    let deleted: Int
}

private struct APIErrorResponse: Decodable {
    let error: String
}

private struct ReminderUpdateResponse: Decodable {
    let updated: Int
}
