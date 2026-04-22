import Foundation

@MainActor
final class TradeListViewModel: ObservableObject {
    @Published var trades: [Trade] = []
    @Published var errorMessage: String?
    @Published var isSubmitting = false
    @Published var analyticsSummary: AnalyticsSummary?
    @Published var coachingSummary: CoachingSummary?
    @Published var selectedWindow: InsightsWindow = .session
    @Published var isLoadingInsights = false

    private let api = APIClient()
    private let isoFormatter: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()

    func loadTrades() async {
        do {
            trades = try await api.fetchTrades()
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func createTrade(
        ticker: String,
        entryPrice: Double,
        exitPrice: Double,
        quantity: Int,
        enteredAt: Date,
        exitedAt: Date,
        notes: String,
        setupTag: String,
        confidence: Int?,
        emotion: TradeEmotion?
    ) async -> Bool {
        isSubmitting = true
        defer { isSubmitting = false }

        let request = TradeCreateRequest(
            ticker: ticker,
            entryPrice: entryPrice,
            exitPrice: exitPrice,
            quantity: quantity,
            enteredAt: isoFormatter.string(from: enteredAt),
            exitedAt: isoFormatter.string(from: exitedAt),
            notes: notes.isEmpty ? nil : notes,
            setupTag: setupTag.isEmpty ? nil : setupTag,
            confidence: confidence,
            emotion: emotion?.rawValue
        )

        do {
            _ = try await api.createTrade(request)
            await loadTrades()
            errorMessage = nil
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    func refreshTrade(_ trade: Trade) async -> Trade {
        do {
            return try await api.fetchTrade(id: trade.id)
        } catch {
            errorMessage = error.localizedDescription
            return trade
        }
    }

    func loadAnalytics() async {
        isLoadingInsights = true
        defer { isLoadingInsights = false }
        do {
            analyticsSummary = try await api.fetchAnalytics(window: selectedWindow)
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func loadCoaching() async {
        isLoadingInsights = true
        defer { isLoadingInsights = false }
        do {
            coachingSummary = try await api.fetchCoaching(window: selectedWindow)
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    var hasError: Bool {
        errorMessage != nil
    }

    func clearError() {
        errorMessage = nil
    }
}
