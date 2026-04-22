import SwiftUI

struct TradeDetailView: View {
    @ObservedObject var viewModel: TradeListViewModel
    @State var trade: Trade

    var body: some View {
        List {
            Section("Trade") {
                keyValue("Ticker", trade.ticker)
                keyValue("Quantity", "\(trade.quantity)")
                keyValue("Entry", String(format: "%.2f", trade.entryPrice))
                keyValue("Exit", String(format: "%.2f", trade.exitPrice))
                keyValue("Hold", String(format: "%.0f min", trade.holdMinutes))
                keyValue("P&L", String(format: "%.2f (%.2f%%)", trade.pnl, trade.pnlPercent))
            }

            Section("Context") {
                keyValue("Setup", trade.setupTag ?? "-")
                keyValue("Confidence", trade.confidence.map(String.init) ?? "-")
                keyValue("Emotion", trade.emotion?.capitalized ?? "-")
                keyValue("Notes", trade.notes ?? "-")
            }

            Section("Behavior Tags") {
                if trade.behaviorTags.isEmpty {
                    Text("No behavior tags detected")
                        .foregroundColor(.secondary)
                } else {
                    ForEach(trade.behaviorTags, id: \.self) { tag in
                        Text(tag)
                    }
                }
            }
        }
        .navigationTitle(trade.ticker)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Refresh") {
                    Task {
                        trade = await viewModel.refreshTrade(trade)
                    }
                }
            }
        }
    }

    private func keyValue(_ key: String, _ value: String) -> some View {
        HStack {
            Text(key)
            Spacer()
            Text(value)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.trailing)
        }
    }
}
