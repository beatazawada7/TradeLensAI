import SwiftUI

struct ContentView: View {
    @StateObject var viewModel: TradeListViewModel

    var body: some View {
        TabView {
            TradesView(viewModel: viewModel)
                .tabItem {
                    Label("Trades", systemImage: "list.bullet")
                }

            AnalyticsView(viewModel: viewModel)
                .tabItem {
                    Label("Analytics", systemImage: "chart.bar")
                }

            CoachingView(viewModel: viewModel)
                .tabItem {
                    Label("Coach", systemImage: "brain")
                }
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
