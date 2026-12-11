import Foundation

public enum TokenEngine {
    public static func isToken(_ text: String) -> Bool {
        text.range(of: #"^\[\[(PER|RUT|EMAIL|ORG|DIR|TEL|VAL|TXT)_[A-F0-9]{32}\]\]$"#, options: .regularExpression) != nil
    }
    public static func token(for original: Cell, category: TokenCategory, scope: String, vault: inout Vault) throws -> String {
        var issuer = try TokenIssuer(vault: vault)
        return try issuer.token(for: original, category: category, scope: scope, vault: &vault)
    }
    public static func protect(_ text: String, rules: [TextRule], vault: inout Vault) throws -> String {
        guard text.utf8.count <= 2_000_000, rules.count <= 500 else { throw BaelError.invalid("Texto demasiado grande (máximo 2 MB y 500 reglas).") }
        guard !text.contains("[["), !text.contains("]]") else { throw BaelError.invalid("La entrada contiene delimitadores de tokens. Retíralos antes de proteger para evitar confusiones.") }
        let valid = rules.filter { !$0.value.isEmpty }
        guard !valid.isEmpty else { throw BaelError.invalid("Añade al menos un dato a proteger.") }
        guard Set(valid.map { Data($0.value.utf8) }).count == valid.count else { throw BaelError.invalid("Un mismo fragmento tiene más de una regla. Revisa la selección.") }
        // Longest match at each original position. Single pass: generated tokens never get replaced.
        var issuer = try TokenIssuer(vault: vault)
        let ordered = valid.map { (rule: $0, characters: $0.value.count, bytes: $0.value.utf8.count) }.sorted { $0.bytes > $1.bytes }
        let deadline = ProcessInfo.processInfo.systemUptime + 20
        var result = "", bytes = 0, matched = 0, cursor = text.startIndex
        func append(_ fragment: String) throws {
            bytes += fragment.utf8.count
            guard bytes <= 4_000_000 else { throw BaelError.invalid("La expansión de tokens supera 4 MB. Divide el texto antes de protegerlo.") }
            result += fragment
        }
        while cursor < text.endIndex {
            try Task.checkCancellation()
            guard ProcessInfo.processInfo.systemUptime < deadline else { throw BaelError.invalid("El texto supera el tiempo de protección. Divide el contenido o reduce las reglas.") }
            if let match = ordered.first(where: { text[cursor...].prefix($0.characters).utf8.elementsEqual($0.rule.value.utf8) }) {
                try append(issuer.token(for: .text(match.rule.value), category: match.rule.category, scope: "text", vault: &vault))
                cursor = text.index(cursor, offsetBy: match.characters); matched += 1
            } else { try append(String(text[cursor])); cursor = text.index(after: cursor) }
        }
        guard matched > 0 else { throw BaelError.invalid("Ningún fragmento coincide exactamente. Revisa mayúsculas y selecciona caracteres completos, incluidos acentos o emoji.") }
        return result
    }
    public static func restore(_ text: String, categories: Set<TokenCategory> = Set(TokenCategory.allCases), vault: Vault) throws -> Restoration {
        try ContentRestorer(vault: vault, categories: categories).restore(text)
    }
    public static func suggestions(in text: String) -> [TextRule] {
        let patterns = IdentifierPatterns.values
        var seen = Set<String>(), result: [TextRule] = []
        for (pattern, category) in patterns {
            guard let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive) else { continue }
            for match in regex.matches(in: text, range: NSRange(text.startIndex..., in: text)) {
                guard let range = Range(match.range, in: text) else { continue }
                let value = String(text[range])
                if seen.insert(value).inserted { result.append(TextRule(value, category)) }
                if result.count == 500 { return result }
            }
        }
        return result
    }
}

/// Validated immutable lookup reused for every cell in one restoration operation.
public struct ContentRestorer: Sendable {
    private let map: [String: Mapping]
    private let restricted: Set<String>
    private let categories: Set<TokenCategory>
    public init(vault: Vault, categories: Set<TokenCategory>) throws {
        try vault.validate()
        map = Dictionary(uniqueKeysWithValues: vault.mappings.map { ($0.id, $0) })
        restricted = vault.governance.blockedTokens.union(vault.governance.revokedTokens)
        self.categories = categories
    }
    public func restore(_ text: String) throws -> Restoration {
        guard text.utf8.count <= 4_000_000 else { throw BaelError.invalid("Texto demasiado grande para restaurar (máximo 4 MB).") }
        let regex = try NSRegularExpression(pattern: #"\[\[[^\[\]\r\n]{1,180}\]\]"#)
        var output = "", bytes = 0, cursor = text.startIndex, count = 0, unknown: [String] = []
        func append(_ fragment: String) throws {
            bytes += fragment.utf8.count
            guard bytes <= 4_000_000 else { throw BaelError.invalid("El resultado restaurado supera 4 MB. Divide el texto o reduce las categorías seleccionadas.") }
            output += fragment
        }
        for match in regex.matches(in: text, range: NSRange(text.startIndex..., in: text)) {
            try Task.checkCancellation()
            guard let range = Range(match.range, in: text) else { continue }
            let gap = String(text[cursor..<range.lowerBound])
            if gap.contains("[[") || gap.contains("]]") { unknown.append("Referencia incompleta: revisar delimitadores [[…]].") }
            try append(gap)
            let token = String(text[range])
            guard !restricted.contains(token) else { throw BaelError.invalid("La entrada contiene referencias bloqueadas o suprimidas. Revisa los datos del proyecto.") }
            if let mapping = map[token] {
                if categories.contains(mapping.category) { try append(mapping.original.display); count += 1 }
                else { try append(token) }
            } else { try append(token); unknown.append(token) }
            cursor = range.upperBound
        }
        let tail = String(text[cursor...])
        if tail.contains("[[") || tail.contains("]]") { unknown.append("Referencia incompleta: revisar delimitadores [[…]].") }
        try append(tail)
        return Restoration(text: output, restored: count, unknown: Array(Set(unknown)).sorted())
    }
}

struct TokenIssuer {
    private struct Key: Hashable { var original: Cell; var category: TokenCategory; var scope: String }
    private var lookup: [Key: String] = [:]
    private var used: Set<String> = []
    private let project: UUID
    init(vault: Vault) throws {
        try vault.validate(); project = vault.id
        for mapping in vault.mappings {
            let key = Key(original: mapping.original, category: mapping.category, scope: mapping.scope)
            guard lookup[key] == nil else { throw BaelError.invalid("La bóveda contiene correspondencias ambiguas.") }
            lookup[key] = mapping.id; used.insert(mapping.id)
        }
    }
    mutating func token(for original: Cell, category: TokenCategory, scope: String, vault: inout Vault) throws -> String {
        guard vault.id == project else { throw BaelError.invalid("El proyecto cambió durante la protección.") }
        let key = Key(original: original, category: category, scope: scope)
        if let token = lookup[key] {
            guard !vault.governance.blockedTokens.contains(token) else { throw BaelError.invalid("El dato está bloqueado en este proyecto. Revisa su estado antes de protegerlo.") }
            return token
        }
        guard vault.mappings.count < 100_000 else { throw BaelError.invalid("La bóveda alcanzó el límite de correspondencias.") }
        var token: String
        repeat { token = "[[\(category.rawValue)_\(UUID().uuidString.replacingOccurrences(of: "-", with: ""))]]" } while used.contains(token)
        vault.mappings.append(Mapping(id: token, category: category, scope: scope, original: original))
        lookup[key] = token; used.insert(token); return token
    }
}
