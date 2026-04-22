import SwiftUI

struct CoachingView: View {
    @ObservedObject var viewModel: TradeListViewModel

    var body: some View {
        NavigationView {
            List {
                Section("Window") {
                    Picker("Window", selection: $viewModel.selectedWindow) {
                        ForEach(InsightsWindow.allCases) { window in
                            Text(window.title).tag(window)
                        }
                    }
                    .pickerStyle(.segmented)

                    Button("Generate Coaching") {
                        Task {
                            await viewModel.loadCoaching()
                        }
                    }
                    .disabled(viewModel.isLoadingInsights)
                }

                if let coaching = viewModel.coachingSummary {
                    Section("Summary") {
                        Text(coaching.summary)
                    }

                    Section("Strengths") {
                        ForEach(coaching.strengths, id: \.self) { item in
                            Text("• \(item)")
                        }
                    }

                    Section("Weaknesses") {
                        ForEach(coaching.weaknesses, id: \.self) { item in
                            Text("• \(item)")
                        }
                    }

                    Section("Actions") {
                        ForEach(coaching.actions, id: \.self) { item in
                            Text("• \(item)")
                        }
                    }
                } else {
                    Section {
                        Text("Generate a coaching summary to see strengths, weaknesses, and next actions.")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("AI Coach")
            .refreshable {
                await viewModel.loadCoaching()
            }
        }
    }
}
