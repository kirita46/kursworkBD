import Foundation

struct User: Codable {
    let id: Int
    let username: String
    let fullName: String
    let role: String

    enum CodingKeys: String, CodingKey {
        case id, username, role
        case fullName = "full_name"
    }
}

struct LoginRequest: Codable {
    let username: String
    let password: String
}

struct LoginResponse: Codable {
    let token: String
    let user: User
}

struct EntityMeta: Codable, Identifiable {
    let entity: String
    let title: String
    let group: String?
    let canWrite: Bool
    var id: String { entity }
    enum CodingKeys: String, CodingKey { case entity, title, group; case canWrite = "can_write" }
}

struct MetaResponse: Codable {
    let user: User
    let entities: [EntityMeta]
    let canDocs: Bool
    let canUsers: Bool
    enum CodingKeys: String, CodingKey { case user, entities; case canDocs = "can_docs"; case canUsers = "can_users" }
}

struct EntityListResponse: Codable {
    let entity: String
    let title: String
    let columns: [String]
    let labels: [String: String]
    let editable: [String]
    let required: [String]
    let defaults: [String: JSONValue]
    let rows: [[String: JSONValue]]
    let lookups: [String: String]
}

struct LookupItem: Codable, Identifiable {
    let id: JSONValue
    let label: String
    var idString: String { id.stringValue }
}

struct LookupResponse: Codable { let items: [LookupItem] }

struct PresetDoc: Codable, Identifiable {
    let id: String
    let title: String
    let sql: String
}

struct PresetsResponse: Codable { let items: [PresetDoc] }

struct SQLRunResponse: Codable {
    let columns: [String]
    let rows: [[String: JSONValue]]
}

struct AuditEntry: Codable, Identifiable {
    let id: Int
    let username: String?
    let action: String
    let details: String?
    let createdAt: String

    enum CodingKeys: String, CodingKey {
        case id, username, action, details
        case createdAt = "created_at"
    }
}

struct AuditResponse: Codable {
    let items: [AuditEntry]
}

struct AnalyticsBucket: Codable, Identifiable {
    let label: String
    let value: Double
    var id: String { label }
}

struct AnalyticsTotals: Codable {
    let candidates: Int
    let employers: Int
    let vacancies: Int
    let contracts: Int
}

struct AnalyticsResponse: Codable {
    let totals: AnalyticsTotals
    let vacanciesByType: [AnalyticsBucket]
    let salaryByType: [AnalyticsBucket]
    let candidatesByStatus: [AnalyticsBucket]
    let employersByCity: [AnalyticsBucket]
    let candidatesByMonth: [AnalyticsBucket]

    enum CodingKeys: String, CodingKey {
        case totals
        case vacanciesByType = "vacancies_by_type"
        case salaryByType = "salary_by_type"
        case candidatesByStatus = "candidates_by_status"
        case employersByCity = "employers_by_city"
        case candidatesByMonth = "candidates_by_month"
    }
}

struct APIErrorResponse: Codable { let detail: String }

enum JSONValue: Codable, Hashable {
    case string(String)
    case int(Int)
    case double(Double)
    case bool(Bool)
    case object([String: JSONValue])
    case array([JSONValue])
    case null

    init(from decoder: Decoder) throws {
        let c = try decoder.singleValueContainer()
        if c.decodeNil() { self = .null }
        else if let b = try? c.decode(Bool.self) { self = .bool(b) }
        else if let i = try? c.decode(Int.self) { self = .int(i) }
        else if let d = try? c.decode(Double.self) { self = .double(d) }
        else if let s = try? c.decode(String.self) { self = .string(s) }
        else if let o = try? c.decode([String: JSONValue].self) { self = .object(o) }
        else if let a = try? c.decode([JSONValue].self) { self = .array(a) }
        else { self = .null }
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.singleValueContainer()
        switch self {
        case .string(let v): try c.encode(v)
        case .int(let v): try c.encode(v)
        case .double(let v): try c.encode(v)
        case .bool(let v): try c.encode(v)
        case .object(let v): try c.encode(v)
        case .array(let v): try c.encode(v)
        case .null: try c.encodeNil()
        }
    }

    var stringValue: String {
        switch self {
        case .string(let v): return v
        case .int(let v): return String(v)
        case .double(let v): return String(v)
        case .bool(let v): return v ? "true" : "false"
        case .null: return ""
        case .object, .array:
            if let data = try? JSONEncoder().encode(self), let s = String(data: data, encoding: .utf8) { return s }
            return ""
        }
    }

    var displayValue: String {
        switch self {
        case .bool(let v): return v ? "Да" : "Нет"
        case .null: return ""
        default: return stringValue
        }
    }

    var anyValue: Any {
        switch self {
        case .string(let v): return v
        case .int(let v): return v
        case .double(let v): return v
        case .bool(let v): return v
        case .null: return NSNull()
        case .object(let v): return v.mapValues { $0.anyValue }
        case .array(let v): return v.map { $0.anyValue }
        }
    }
}
