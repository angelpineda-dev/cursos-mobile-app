import SwiftUI

struct ReportsView: View {
    @EnvironmentObject private var session: SessionStore
    @StateObject private var viewModel = ReportsViewModel()

    private let periods = ["daily", "weekly", "monthly"]

    var body: some View {
        NavigationStack {
            List {
                Section("Period") {
                    Picker("Period", selection: $viewModel.selectedPeriod) {
                        ForEach(periods, id: \.self) { period in
                            Text(period.capitalized).tag(period)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                if let report = viewModel.report {
                    Section("Overview") {
                        HStack {
                            Text("Entries")
                            Spacer()
                            Text("\(report.totalEntries)")
                                .fontWeight(.semibold)
                        }
                        HStack {
                            Text("Minutes")
                            Spacer()
                            Text("\(report.totalMinutes)")
                                .fontWeight(.semibold)
                        }
                    }

                    Section("By Category") {
                        if report.byCategory.isEmpty {
                            Text("No data for selected period")
                                .foregroundStyle(.secondary)
                        } else {
                            ForEach(report.byCategory.keys.sorted(), id: \.self) { categoryId in
                                let minutes = report.byCategory[categoryId] ?? 0
                                VStack(alignment: .leading, spacing: 6) {
                                    HStack {
                                        Text(viewModel.categoryName(for: categoryId))
                                        Spacer()
                                        Text("\(minutes) min")
                                            .foregroundStyle(.secondary)
                                    }
                                    ProgressView(value: report.totalMinutes == 0 ? 0 : Double(minutes), total: Double(max(report.totalMinutes, 1)))
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Reports")
            .overlay {
                if viewModel.isLoading {
                    ProgressView("Loading...")
                }
            }
            .task {
                guard let token = session.token else { return }
                await viewModel.load(token: token)
            }
            .onChange(of: viewModel.selectedPeriod) { _ in
                Task {
                    guard let token = session.token else { return }
                    await viewModel.load(token: token)
                }
            }
        }
    }
}
