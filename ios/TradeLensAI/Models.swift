import Foundation

struct Trade: Codable, Identifiable {
    let id: Int
    let ticker: String
    let entryPrice: Double
    let exitPrice: Double
    let quantity: Int
    let enteredAt: Date
    let exitedAt: Date
    let notes: String?
    let setupTag: String?
    let confidence: Int?
    let emotion: String?
    let pnl: Double
    let pnlPercent: Double
    let holdMinutes: Double
    let behaviorTags: [String]
}

struct TradeCreateRequest: Codable {
    let ticker: String
    let entryPrice: Double
    let exitPrice: Double
    let quantity: Int
    let enteredAt: String
    let exitedAt: String
    let notes: String?
    let setupTag: String?
    let confidence: Int?
    let emotion: String?

    enum CodingKeys: String, CodingKey {
        case ticker
        case entryPrice = "entry_price"
        case exitPrice = "exit_price"
        case quantity
        case enteredAt = "entered_at"
        case exitedAt = "exited_at"
        case notes
        case setupTag = "setup_tag"
        case confidence
        case emotion
    }
}

enum TradeEmotion: String, CaseIterable, Identifiable {
    case calm
    case neutral
    case anxious
    case fearful
    case overconfident

    var id: String { rawValue }
}

enum InsightsWindow: String, CaseIterable, Identifiable {
    case daily
    case session

    var id: String { rawValue }

    var title: String {
        rawValue.capitalized
    }
}

struct AnalyticsSummary: Codable {
    let totalTrades: Int
    let winRate: Double
    let totalPnl: Double
    let avgPnl: Double
    let avgHoldMinutes: Double
    let behaviorCounts: [String: Int]
}

struct CoachingRequest: Codable {
    let window: String
}

struct CoachingSummary: Codable {
    let summary: String
    let strengths: [String]
    let weaknesses: [String]
    let actions: [String]
    // `metadata` from API (nested) is ignored by Codable; extend when the app surfaces it
}
