import Foundation

final class APIClient {
    private let decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.keyDecodingStrategy = .convertFromSnakeCase
        d.dateDecodingStrategy = .iso8601
        return d
    }()

    private let encoder: JSONEncoder = {
        let e = JSONEncoder()
        return e
    }()

    private func applyAuth(to r: inout URLRequest) {
        r.setValue(APIConfig.userId, forHTTPHeaderField: "X-User-Id")
        if let t = APIConfig.bearerToken {
            r.setValue("Bearer \(t)", forHTTPHeaderField: "Authorization")
        }
    }

    private func baseRequest(path: String, method: String = "GET", body: Data? = nil) -> URLRequest {
        var r = URLRequest(url: APIConfig.baseURL.appendingPathComponent(path))
        r.httpMethod = method
        applyAuth(to: &r)
        if body != nil {
            r.setValue("application/json", forHTTPHeaderField: "Content-Type")
            r.httpBody = body
        }
        return r
    }

    func fetchTrades() async throws -> [Trade] {
        let (data, response) = try await URLSession.shared.data(for: baseRequest(path: "trades"))
        try ensureSuccess(response: response, data: data)
        return try decoder.decode([Trade].self, from: data)
    }

    func fetchTrade(id: Int) async throws -> Trade {
        let (data, response) = try await URLSession.shared.data(
            for: baseRequest(path: "trades/\(id)")
        )
        try ensureSuccess(response: response, data: data)
        return try decoder.decode(Trade.self, from: data)
    }

    func createTrade(_ request: TradeCreateRequest) async throws -> Trade {
        let body = try encoder.encode(request)
        let (data, response) = try await URLSession.shared.data(
            for: baseRequest(path: "trades", method: "POST", body: body)
        )
        try ensureSuccess(response: response, data: data)
        return try decoder.decode(Trade.self, from: data)
    }

    func fetchAnalytics(window: InsightsWindow) async throws -> AnalyticsSummary {
        var components = URLComponents(
            url: APIConfig.baseURL.appendingPathComponent("analytics/summary"),
            resolvingAgainstBaseURL: false
        )
        components?.queryItems = [URLQueryItem(name: "window", value: window.rawValue)]
        guard let url = components?.url else {
            throw URLError(.badURL)
        }
        var r = URLRequest(url: url)
        r.httpMethod = "GET"
        applyAuth(to: &r)
        let (data, response) = try await URLSession.shared.data(for: r)
        try ensureSuccess(response: response, data: data)
        return try decoder.decode(AnalyticsSummary.self, from: data)
    }

    func fetchCoaching(window: InsightsWindow) async throws -> CoachingSummary {
        let body = try encoder.encode(CoachingRequest(window: window.rawValue))
        var r = baseRequest(path: "coaching/summary", method: "POST", body: body)
        let (data, response) = try await URLSession.shared.data(for: r)
        try ensureSuccess(response: response, data: data)
        return try decoder.decode(CoachingSummary.self, from: data)
    }

    private func ensureSuccess(response: URLResponse, data: Data) throws {
        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }

        guard 200..<300 ~= httpResponse.statusCode else {
            let message = String(data: data, encoding: .utf8) ?? "Unexpected API error"
            throw NSError(
                domain: "TradeLensAPI",
                code: httpResponse.statusCode,
                userInfo: [NSLocalizedDescriptionKey: message]
            )
        }
    }
}
