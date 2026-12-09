import Foundation

enum APIConfig {
    // Адрес backend по умолчанию. Для iPhone укажите IP Mac в локальной сети:
    // Настройки → Wi-Fi → Details → TCP/IP, либо команда `ipconfig getifaddr en0`.
    static let defaultBaseURL = "http://127.0.0.1:8000"

    static var baseURL: String {
        let saved = (UserDefaults.standard.string(forKey: "apiBaseURL") ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard !saved.isEmpty else { return defaultBaseURL }
        return saved.hasSuffix("/") ? String(saved.dropLast()) : saved
    }
}

enum APIError: LocalizedError {
    case message(String)
    case unauthorized
    var errorDescription: String? {
        switch self {
        case .message(let m): return m
        case .unauthorized: return "Сессия истекла. Войдите снова."
        }
    }
}

final class APIClient {
    nonisolated(unsafe) static let shared = APIClient()
    private init() {}

    func request<T: Decodable>(_ path: String, method: String = "GET", token: String? = nil, body: Data? = nil, query: [URLQueryItem] = []) async throws -> T {
        var comps = URLComponents(string: APIConfig.baseURL + path)!
        if !query.isEmpty { comps.queryItems = query }
        var req = URLRequest(url: comps.url!)
        req.httpMethod = method
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let token { req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization") }
        req.httpBody = body
        let (data, resp) = try await URLSession.shared.data(for: req)
        let status = (resp as? HTTPURLResponse)?.statusCode ?? 500
        if status == 401 { throw APIError.unauthorized }
        if !(200...299).contains(status) {
            if let err = try? JSONDecoder().decode(APIErrorResponse.self, from: data) {
                throw APIError.message(err.detail)
            }
            throw APIError.message("Ошибка сервера (\(status))")
        }
        return try JSONDecoder().decode(T.self, from: data)
    }

    func requestVoid(_ path: String, method: String = "POST", token: String? = nil, body: Data? = nil) async throws {
        var req = URLRequest(url: URL(string: APIConfig.baseURL + path)!)
        req.httpMethod = method
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let token { req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization") }
        req.httpBody = body
        let (data, resp) = try await URLSession.shared.data(for: req)
        let status = (resp as? HTTPURLResponse)?.statusCode ?? 500
        if status == 401 { throw APIError.unauthorized }
        if !(200...299).contains(status) {
            if let err = try? JSONDecoder().decode(APIErrorResponse.self, from: data) { throw APIError.message(err.detail) }
            throw APIError.message("Ошибка сервера (\(status))")
        }
    }

    func exportCSV(sql: String, token: String) async throws -> Data {
        var req = URLRequest(url: URL(string: APIConfig.baseURL + "/api/docs/export")!)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        req.httpBody = try JSONEncoder().encode(["sql": sql])
        let (data, resp) = try await URLSession.shared.data(for: req)
        let status = (resp as? HTTPURLResponse)?.statusCode ?? 500
        if status == 401 { throw APIError.unauthorized }
        if !(200...299).contains(status) {
            if let err = try? JSONDecoder().decode(APIErrorResponse.self, from: data) { throw APIError.message(err.detail) }
            throw APIError.message("Ошибка экспорта (\(status))")
        }
        return data
    }
}

@MainActor
final class SessionStore: ObservableObject {
    @Published var token: String?
    @Published var user: User?
    @Published var meta: MetaResponse?
    @Published var error: String?

    var isLoggedIn: Bool { token != nil && user != nil }

    func login(username: String, password: String) async {
        do {
            let body = try JSONEncoder().encode(LoginRequest(username: username, password: password))
            let res: LoginResponse = try await APIClient.shared.request("/api/login", method: "POST", body: body)
            token = res.token
            // Пользователь и права должны быть загружены до переключения
            // интерфейса, иначе первые экраны получают пустые права.
            try await loadMeta()
            user = res.user
        } catch {
            self.error = error.localizedDescription
        }
    }

    func loadMeta() async throws {
        guard let token else { return }
        let m: MetaResponse = try await APIClient.shared.request("/api/meta", token: token)
        meta = m
        user = m.user
    }

    func logout() {
        token = nil; user = nil; meta = nil
    }
}
