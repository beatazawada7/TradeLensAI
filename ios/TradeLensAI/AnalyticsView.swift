import SwiftUI
#if canImport(Charts)
import Charts
#endif

struct AnalyticsView: View {
    @ObservedObject var viewModel: TradeListViewModel

    var body: some View {
        NavigationView {
            List {
                windowPicker

                if let summary = viewModel.analyticsSummary {
                    Section("Performance") {
                        row("Total Trades", "\(summary.totalTrades)")
                        row("Win Rate", String(format: "%.2f%%", summary.winRate))
                        row("Total P&L", String(format: "%.2f", summary.totalPnl))
                        row("Average P&L", String(format: "%.2f", summary.avgPnl))
                        row("Avg Hold", String(format: "%.1f min", summary.avgHoldMinutes))
                    }

                    Section("Behavior Patterns") {
                        if summary.behaviorCounts.isEmpty {
                            Text("No behavior tags detected for this window")
                                .foregroundColor(.secondary)
                        } else {
                            ForEach(summary.behaviorCounts.keys.sorted(), id: \.self) { key in
                                row(key, "\(summary.behaviorCounts[key] ?? 0)")
                            }
                        }
                    }

                    #if canImport(Charts)
                    if #available(iOS 16.0, *) {
                        Section("Behavior (chart)") {
                            behaviorBarChart(from: summary)
                                .frame(minHeight: max(200, CGFloat(summary.behaviorCounts.count) * 22))
                        }
                    }
                    #endif
                } else {
                    Section {
                        Text("No analytics yet. Pull to refresh or add trades first.")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("Analytics")
            .refreshable {
                await viewModel.loadAnalytics()
            }
            .task {
                if viewModel.analyticsSummary == nil {
                    await viewModel.loadAnalytics()
                }
            }
        }
    }

    private var windowPicker: some View {
        Section("Window") {
            Picker("Window", selection: $viewModel.selectedWindow) {
                ForEach(InsightsWindow.allCases) { window in
                    Text(window.title).tag(window)
                }
            }
            .pickerStyle(.segmented)
            .onChange(of: viewModel.selectedWindow) { _ in
                Task {
                    await viewModel.loadAnalytics()
                }
            }
        }
    }

    private func row(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
            Spacer()
            Text(value)
                .foregroundColor(.secondary)
        }
    }

    #if canImport(Charts)
    @ViewBuilder
    @available(iOS 16.0, *)
    private func behaviorBarChart(from summary: AnalyticsSummary) -> some View {
        let rows = summary.behaviorCounts
            .map { BehaviorBarRow(name: $0.key, count: $0.value) }
            .sorted { $0.name < $1.name }

        Chart(rows) { row in
            BarMark(
                x: .value("Count", row.count),
                y: .value("Pattern", row.name)
            )
        }
    }
    #endif
}

#if canImport(Charts)
private struct BehaviorBarRow: Identifiable {
    var id: String { name }
    let name: String
    let count: Int
}
#endif
