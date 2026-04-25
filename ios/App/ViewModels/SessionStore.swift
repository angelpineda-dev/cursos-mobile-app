import Foundation

@MainActor
final class SessionStore: ObservableObject {
    @Published var token: String?
    @Published var user: UserProfile?
    @Published var isBootstrapping = true

    private let tokenKey = "session.token"
    private let userKey = "session.user"

    var isLoggedIn: Bool { token != nil }

    init() {
        restoreSession()
    }

    func setSession(response: AuthResponse) {
        token = response.token
        user = response.user
        persistSession()
    }

    func logout() {
        token = nil
        user = nil
        clearPersistence()
    }

    func refreshIfNeeded() async {
        guard let token else {
            isBootstrapping = false
            return
        }

        do {
            let response = try await APIClient.shared.refreshSession(token: token)
            setSession(response: response)
        } catch {
            logout()
        }
        isBootstrapping = false
    }

    private func restoreSession() {
        defer { isBootstrapping = false }
        let defaults = UserDefaults.standard
        guard
            let token = defaults.string(forKey: tokenKey),
            let userData = defaults.data(forKey: userKey),
            let user = try? JSONDecoder().decode(UserProfile.self, from: userData)
        else { return }

        self.token = token
        self.user = user
    }

    private func persistSession() {
        let defaults = UserDefaults.standard
        defaults.set(token, forKey: tokenKey)
        if let user, let userData = try? JSONEncoder().encode(user) {
            defaults.set(userData, forKey: userKey)
        }
    }

    private func clearPersistence() {
        let defaults = UserDefaults.standard
        defaults.removeObject(forKey: tokenKey)
        defaults.removeObject(forKey: userKey)
    }
}
