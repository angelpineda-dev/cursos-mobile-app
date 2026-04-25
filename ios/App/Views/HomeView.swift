import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var session: SessionStore
    @StateObject private var viewModel = ActivitiesViewModel()
    @State private var showingCreate = false
    @State private var showingTags = false
    @State private var showingGoals = false
    @State private var showingHistory = false
    @State private var showingReminders = false
    @State private var showingReports = false

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView("Loading activities...")
                } else if viewModel.activities.isEmpty {
                    ContentUnavailableView("No activities yet", systemImage: "figure.walk", description: Text("Tap + to log your first activity."))
                } else {
                    List(viewModel.activities) { activity in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(activity.title)
                                .font(.headline)
                            Text("\(activity.durationMin) min")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            if let tagName = viewModel.categoryName(for: activity.categoryId) {
                                Text("#\(tagName)")
                                    .font(.caption)
                                    .foregroundStyle(.blue)
                            }
                            if let notes = activity.notes, !notes.isEmpty {
                                Text(notes)
                                    .font(.footnote)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Today")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Logout") { session.logout() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    HStack {
                        Button {
                            showingReports = true
                        } label: {
                            Image(systemName: "chart.bar")
                        }
                        Button {
                            showingReminders = true
                        } label: {
                            Image(systemName: "bell")
                        }
                        Button {
                            showingHistory = true
                        } label: {
                            Image(systemName: "calendar")
                        }
                        Button {
                            showingGoals = true
                        } label: {
                            Image(systemName: "target")
                        }
                        Button {
                            showingTags = true
                        } label: {
                            Image(systemName: "tag")
                        }
                        Button {
                            showingCreate = true
                        } label: {
                            Image(systemName: "plus")
                        }
                    }
                }
            }
            .sheet(isPresented: $showingCreate) {
                CreateActivityView(viewModel: viewModel)
                    .environmentObject(session)
            }
            .sheet(isPresented: $showingTags) {
                NavigationStack {
                    CategoryManagerView(viewModel: viewModel)
                        .environmentObject(session)
                }
            }
            .sheet(isPresented: $showingGoals) {
                GoalsView()
                    .environmentObject(session)
            }
            .sheet(isPresented: $showingHistory) {
                HistoryView()
                    .environmentObject(session)
            }
            .sheet(isPresented: $showingReminders) {
                RemindersView()
                    .environmentObject(session)
            }
            .sheet(isPresented: $showingReports) {
                ReportsView()
                    .environmentObject(session)
            }
            .task {
                guard let token = session.token else { return }
                await viewModel.load(token: token)
                await viewModel.loadCategories(token: token)
            }
        }
    }
}
