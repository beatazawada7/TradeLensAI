import Foundation

final class APIClient {
    private let baseURL = URL(string: "http://127.0.0.1:8000")!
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

    func fetchTrades() async throws -> [Trade] {
        let (data, response) = try await URLSession.shared.data(from: baseURL.appendingPathComponent("trades"))
        try ensureSuccess(response: response, data: data)
        return try decoder.decode([Trade].self, from: data)
    }

    func fetchTrade(id: Int) async throws -> Trade {
        let (data, response) = try await URLSession.shared.data(from: baseURL.appendingPathComponent("trades/\(id)"))
        try ensureSuccess(response: response, data: data)
        return try decoder.decode(Trade.self, from: data)
    }

    func createTrade(_ request: TradeCreateRequest) async throws -> Trade {
        var urlRequest = URLRequest(url: baseURL.appendingPathComponent("trades"))
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.httpBody = try encoder.encode(request)

        let (data, response) = try await URLSession.shared.data(for: urlRequest)
        try ensureSuccess(response: response, data: data)
        return try decoder.decode(Trade.self, from: data)
    }

    private func ensureSuccess(response: URLResponse, data: Data) throws {
        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }

        guard 200..<300 ~= httpResponse.statusCode else {
            let message = String(data: data, encoding: .utf8) ?? "Unexpected API error"
            throw NSError(domain: "TradeLensAPI", code: httpResponse.statusCode, userInfo: [NSLocalizedDescriptionKey: message])
        }
    }
}
