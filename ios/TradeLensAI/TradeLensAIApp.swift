import SwiftUI

@main
struct TradeLensAIApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView(viewModel: TradeListViewModel())
        }
    }
}
