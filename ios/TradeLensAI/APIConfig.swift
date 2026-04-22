import Foundation

/// Central place for environment-specific API settings (local vs staging).
enum APIConfig {
    /// `UserDefaults` override, then `TRADELENS_API_BASE` (Xcode scheme env), then localhost.
    static var baseURL: URL {
        if let s = UserDefaults.standard.string(forKey: "tradelens.apiBaseURL"), let u = URL(string: s) {
            return u
        }
        if let env = ProcessInfo.processInfo.environment["TRADELENS_API_BASE"],
           let u = URL(string: env) {
            return u
        }
        return URL(string: "http://127.0.0.1:8000")!
    }

    /// Matches backend `default_dev_user_id` when not using Supabase Auth yet. Replace with `sub` from JWT later.
    static var userId: String = "00000000-0000-0000-0000-000000000001"

    /// When set, `Authorization: Bearer` is sent (Supabase session JWT).
    static var bearerToken: String?
}
