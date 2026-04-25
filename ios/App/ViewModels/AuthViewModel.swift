import Foundation

@MainActor
final class AuthViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    @Published var name = ""
    @Published var isLogin = true
    @Published var isLoading = false
    @Published var errorMessage: String?

    func submit(session: SessionStore) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let response: AuthResponse
            if isLogin {
                response = try await APIClient.shared.login(email: email, password: password)
            } else {
                response = try await APIClient.shared.signup(email: email, password: password, name: name)
            }
            session.setSession(response: response)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
