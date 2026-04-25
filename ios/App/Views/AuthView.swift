import SwiftUI

struct AuthView: View {
    @EnvironmentObject private var session: SessionStore
    @StateObject private var viewModel = AuthViewModel()

    var body: some View {
        NavigationStack {
            Form {
                if !viewModel.isLogin {
                    TextField("Name", text: $viewModel.name)
                }
                TextField("Email", text: $viewModel.email)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                SecureField("Password", text: $viewModel.password)

                if let error = viewModel.errorMessage {
                    Text(error)
                        .foregroundStyle(.red)
                }

                Button(viewModel.isLogin ? "Login" : "Create account") {
                    Task { await viewModel.submit(session: session) }
                }
                .disabled(viewModel.isLoading || viewModel.email.isEmpty || viewModel.password.count < 8)
            }
            .navigationTitle(viewModel.isLogin ? "Login" : "Sign Up")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(viewModel.isLogin ? "Sign up" : "Login") {
                        viewModel.isLogin.toggle()
                    }
                }
            }
        }
    }
}
