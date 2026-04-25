import SwiftUI

struct RootView: View {
    @EnvironmentObject private var session: SessionStore

    var body: some View {
        Group {
            if session.isBootstrapping {
                ProgressView("Starting...")
            } else if session.isLoggedIn {
                HomeView()
            } else {
                AuthView()
            }
        }
        .task {
            await session.refreshIfNeeded()
        }
    }
}
