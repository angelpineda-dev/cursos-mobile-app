import SwiftUI

struct GoalsView: View {
    @EnvironmentObject private var session: SessionStore
    @StateObject private var viewModel = GoalsViewModel()
    @State private var newGoalTitle = ""
    @State private var newGoalTargetMinutes = "60"

    var body: some View {
        NavigationStack {
            List {
                Section("Current Streak") {
                    HStack {
                        Text("Active days")
                        Spacer()
                        Text("\(viewModel.currentStreakDays) days")
                            .fontWeight(.semibold)
                    }
                }

                Section("Add Daily Goal") {
                    TextField("Goal title", text: $newGoalTitle)
                    TextField("Target minutes", text: $newGoalTargetMinutes)
                        .keyboardType(.numberPad)
                    Button("Save Goal") {
                        Task {
                            guard
                                let token = session.token,
                                let target = Int(newGoalTargetMinutes),
                                target > 0,
                                !newGoalTitle.isEmpty
                            else { return }
                            await viewModel.createGoal(token: token, title: newGoalTitle, targetMinutes: target)
                            newGoalTitle = ""
                            newGoalTargetMinutes = "60"
                        }
                    }
                    .disabled(newGoalTitle.isEmpty)
                }

                Section("Your Goals") {
                    if viewModel.goals.isEmpty {
                        Text("No goals yet")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(viewModel.goals) { goal in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(goal.title)
                                    .font(.headline)
                                Text("\(goal.targetMinutes) min/day")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                Text(goal.active ? "Active" : "Inactive")
                                    .font(.caption)
                                    .foregroundStyle(goal.active ? .green : .secondary)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Goals")
            .overlay {
                if viewModel.isLoading {
                    ProgressView("Loading...")
                }
            }
            .task {
                guard let token = session.token else { return }
                await viewModel.load(token: token)
            }
        }
    }
}
