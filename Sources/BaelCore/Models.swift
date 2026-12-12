import Foundation

public enum BaelError: Error, LocalizedError, Sendable {
    case invalid(LocalizedMessage)
    public var message: LocalizedMessage { switch self { case .invalid(let message): message } }
    public var errorDescription: String? { message.rendered(language: Locale.current.language.languageCode?.identifier ?? "es") }
}

public enum TokenCategory: String, Codable, CaseIterable, Sendable, Identifiable {
    case person = "PER", rut = "RUT", email = "EMAIL", organization = "ORG", address = "DIR", phone = "TEL", value = "VAL", text = "TXT"
    public var id: String { rawValue }
    public var title: String {
        switch self {
        case .person: "Persona"; case .rut: "RUT"; case .email: "Correo"; case .organization: "Organización"
        case .address: "Dirección"; case .phone: "Teléfono"; case .value: "Valor"; case .text: "Fragmento"
        }
    }
}
public enum Treatment: String, CaseIterable, Codable, Sendable, Identifiable {
    case keep, tokenize, remove
    public var id: String { rawValue }
    public var title: String { switch self { case .keep: "Conservar"; case .tokenize: "Sustituir por token"; case .remove: "Retirar y guardar" } }
}
public enum Cell: Codable, Hashable, Sendable {
    case text(String), number(String), date(String), boolean(Bool), blank
    public static func == (lhs: Cell, rhs: Cell) -> Bool {
        switch (lhs, rhs) {
        case (.text(let a), .text(let b)), (.number(let a), .number(let b)), (.date(let a), .date(let b)): a.utf8.elementsEqual(b.utf8)
        case (.boolean(let a), .boolean(let b)): a == b
        case (.blank, .blank): true
        default: false
        }
    }
    public func hash(into hasher: inout Hasher) {
        switch self {
        case .text(let text): hasher.combine(0); for byte in text.utf8 { hasher.combine(byte) }
        case .number(let text): hasher.combine(1); for byte in text.utf8 { hasher.combine(byte) }
        case .date(let text): hasher.combine(2); for byte in text.utf8 { hasher.combine(byte) }
        case .boolean(let flag): hasher.combine(3); hasher.combine(flag)
        case .blank: hasher.combine(4)
        }
    }
    public var display: String {
        switch self { case .text(let v), .number(let v), .date(let v): v; case .boolean(let b): b ? "TRUE" : "FALSE"; case .blank: "" }
    }
}
public struct Sheet: Codable, Equatable, Sendable, Identifiable {
    public var id: String
    public var name: String
    public var rows: [[Cell]]
    public init(id: String = UUID().uuidString, name: String, rows: [[Cell]]) { self.id = id; self.name = name; self.rows = rows }
    public var width: Int { rows.map(\.count).max() ?? 0 }
}
public struct ColumnRule: Codable, Equatable, Sendable {
    public var treatment: Treatment
    public var category: TokenCategory
    public init(_ treatment: Treatment = .keep, _ category: TokenCategory = .text) { self.treatment = treatment; self.category = category }
}
public struct Mapping: Codable, Sendable, Identifiable {
    public var id: String // Exact token, unique across this vault.
    public var category: TokenCategory
    public var scope: String
    public var original: Cell
}
public struct Record: Codable, Sendable {
    public var id: String
    public var batch: String
    public var removed: [Int: Cell]
    public var emitted: [Int: Cell]
}
public struct Batch: Codable, Sendable {
    public var id: String
    public var headers: [Cell]
    public var rules: [ColumnRule]
    public var date1904: Bool
}
public struct Vault: Codable, Sendable {
    public var version = 2
    public var management: ProjectManagement?
    public var id: UUID
    public var name: String
    public var mappings: [Mapping] = []
    public var records: [Record] = []
    public var batches: [Batch] = []
    public init(name: String, id: UUID = UUID()) { self.name = name; self.id = id }
    public func validate() throws {
        guard (version == 1 || version == 2), (version != 1 || management == nil), !name.isEmpty, mappings.count <= 100_000, records.count <= 100_000,
              Set(mappings.map(\.id)).count == mappings.count, Set(records.map(\.id)).count == records.count,
              Set(batches.map(\.id)).count == batches.count else { throw BaelError.invalid("Bóveda incompatible o dañada.") }
        // Conservative preflight avoids encoding an unbounded expansion of repeated shared strings.
        var budget = 0
        func account(_ size: Int) throws {
            guard size <= 32_000_000 - budget else { throw BaelError.invalid("La bóveda supera su presupuesto de almacenamiento seguro. Divide el proyecto.") }
            budget += size
        }
        for mapping in mappings { try account(256 + 6 * (mapping.id.utf8.count + mapping.scope.utf8.count + mapping.original.display.utf8.count)) }
        for batch in batches { try account(256 + batch.headers.reduce(0) { $0 + 64 + 6 * $1.display.utf8.count }) }
        for record in records {
            guard record.removed.count <= 128, record.emitted.count <= 128 else { throw BaelError.invalid("Registro demasiado grande.") }
            try account(256 + (Array(record.removed.values) + Array(record.emitted.values)).reduce(0) { $0 + 64 + 6 * $1.display.utf8.count })
        }
        if let management { try management.validate(); try account(JSONEncoder().encode(management).count) }
        if let management {
            guard management.blockedRecords.isSubset(of:Set(records.map(\.id))),
                  management.blockedTokens.isSubset(of:Set(mappings.map(\.id))),
                  management.revokedTokens.isDisjoint(with:Set(mappings.map(\.id))) else {throw BaelError.invalid("Los estados de gestión no coinciden con los datos de la bóveda.")}
        }
        let batchIDs = Set(batches.map(\.id))
        for mapping in mappings {
            guard mapping.id.hasPrefix("[[\(mapping.category.rawValue)_"), TokenEngine.isToken(mapping.id) else { throw BaelError.invalid("Correspondencia no válida.") }
        }
        for batch in batches {
            guard batch.headers.count == batch.rules.count, batch.rules.count <= 128 else { throw BaelError.invalid("Esquema de tabla no válido.") }
        }
        for record in records {
            guard batchIDs.contains(record.batch), UUID(uuidString: record.id) != nil else { throw BaelError.invalid("Registro no válido.") }
        }
    }
}
public struct TextRule: Sendable, Identifiable {
    public var id = UUID()
    public var value: String
    public var category: TokenCategory
    public init(_ value: String, _ category: TokenCategory) { self.value = value; self.category = category }
}
public struct Restoration: Sendable {
    public var text: String
    public var restored: Int
    public var unknown: [String]
    public var historyRecorded=false
}
public struct TableRestoration: Sendable {
    public var sheet: Sheet
    public var issues: [String]
    public var historyRecorded=false
}
