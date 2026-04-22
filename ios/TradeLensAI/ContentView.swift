import SwiftUI

struct ContentView: View {
    @StateObject var viewModel: TradeListViewModel
    @State private var isPresentingAddTrade = false

    var body: some View {
        NavigationView {
            List(viewModel.trades) { trade in
                NavigationLink(destination: TradeDetailView(viewModel: viewModel, trade: trade)) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(trade.ticker)
                            .font(.headline)
                        Text("P&L: \(trade.pnl, specifier: "%.2f") | Hold: \(trade.holdMinutes, specifier: "%.0f")m")
                            .font(.subheadline)
                            .foregroundColor(trade.pnl >= 0 ? .green : .red)
                    }
                }
            }
            .navigationTitle("TradeLens AI")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isPresentingAddTrade = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $isPresentingAddTrade) {
                AddTradeView(viewModel: viewModel)
            }
            .refreshable {
                await viewModel.loadTrades()
            }
            .task {
                await viewModel.loadTrades()
            }
            .alert("Error", isPresented: Binding(
                get: { viewModel.hasError },
                set: { newValue in
                    if !newValue {
                        viewModel.clearError()
                    }
                }
            )) {
                Button("OK") {
                    viewModel.clearError()
                }
            } message: {
                Text(viewModel.errorMessage ?? "Unknown error")
            }
        }
    }
}
