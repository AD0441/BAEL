import Foundation

public struct ColumnTreatmentSummary: Codable, Equatable, Sendable, Identifiable {
    public let column: Int
    public let treatment: Treatment
    public let category: TokenCategory
    public let nonemptyValues: Int
    public var id: Int { column }
}
public struct IdentifierFinding: Codable, Equatable, Sendable, Identifiable {
    public let category: TokenCategory
    public let occurrences: Int
    public var id: String { category.rawValue }
}
/// Contains counts only: no cell values, column names, tokens or vault identity.
public struct ProtectionInspection: Codable, Equatable, Sendable {
    public enum Format: String, Codable, Sendable { case textUTF8, xlsx }
    public let operationID: UUID
    public let format: Format
    public let records: Int
    public let columns: [ColumnTreatmentSummary]
    public let tokenOccurrences: Int
    public let removedValues: Int
    public let inspectedValues: Int
    public let findings: [IdentifierFinding]
    public var possibleIdentifiers: Int { findings.reduce(0) { $0 + $1.occurrences } }
}

public enum ProtectionInspector {
    public static func text(_ output: String) throws -> ProtectionInspection {
        guard output.utf8.count <= 4_000_000 else { throw BaelError.invalid("La salida supera el límite de inspección de 4 MB.") }
        var scanner = try Scanner()
        try scanner.inspect(output)
        return scanner.result(format:.textUTF8,records:0,columns:[],removed:0)
    }
    public static func sheet(original: Sheet, rules: [ColumnRule], output: Sheet) throws -> ProtectionInspection {
        guard original.width == rules.count, output.rows.count == original.rows.count,
              output.rows.first?.first?.display == "_SAFE_ID",
              output.width == rules.filter({ $0.treatment != .remove }).count + 1 else {
            throw BaelError.invalid("La inspección no coincide con el resultado. Vuelve a preparar la protección.")
        }
        var columns = [ColumnTreatmentSummary](), removed = 0
        for index in rules.indices {
            try Task.checkCancellation()
            let count = original.rows.dropFirst().reduce(0) { $0 + (index < $1.count && !$1[index].display.isEmpty ? 1 : 0) }
            columns.append(ColumnTreatmentSummary(column:index+1,treatment:rules[index].treatment,category:rules[index].category,nonemptyValues:count))
            if rules[index].treatment == .remove { removed += count }
        }
        var scanner = try Scanner()
        // The first column is Bael's generated record ID, not original content.
        for row in output.rows { for cell in row.dropFirst() { try scanner.inspect(cell.display) } }
        return scanner.result(format:.xlsx,records:max(0,original.rows.count-1),columns:columns,removed:removed)
    }
    private struct Scanner {
        let patterns: [(TokenCategory, NSRegularExpression)]
        let tokens: NSRegularExpression
        let deadline = ProcessInfo.processInfo.systemUptime + 15
        var counts = [TokenCategory:Int](), tokenCount = 0, values = 0
        init() throws {
            patterns = try IdentifierPatterns.values.map { ($0.1, try NSRegularExpression(pattern:$0.0,options:.caseInsensitive)) }
            tokens = try NSRegularExpression(pattern:#"\[\[(?:PER|RUT|EMAIL|ORG|DIR|TEL|VAL|TXT)_[A-Fa-f0-9]{32}\]\]"#)
        }
        mutating func inspect(_ value: String) throws {
            try Task.checkCancellation()
            guard ProcessInfo.processInfo.systemUptime < deadline else { throw BaelError.invalid("La inspección agotó su tiempo. Divide el contenido y vuelve a protegerlo.") }
            values += 1
            let range = NSRange(value.startIndex...,in:value)
            tokenCount += tokens.numberOfMatches(in:value,range:range)
            let visible = tokens.stringByReplacingMatches(in:value,range:range,withTemplate:" ")
            for (category, regex) in patterns {
                var count = 0, interrupted = false
                regex.enumerateMatches(in:visible,options:.reportProgress,range:NSRange(visible.startIndex...,in:visible)) { match, _, stop in
                    if Task.isCancelled || ProcessInfo.processInfo.systemUptime >= deadline { interrupted = true; stop.pointee = true }
                    else if match != nil { count += 1 }
                }
                try Task.checkCancellation()
                guard !interrupted else { throw BaelError.invalid("La inspección agotó su tiempo. Divide el contenido y vuelve a protegerlo.") }
                counts[category,default:0] += count
            }
        }
        func result(format: ProtectionInspection.Format, records: Int, columns: [ColumnTreatmentSummary], removed: Int) -> ProtectionInspection {
            ProtectionInspection(operationID:UUID(),format:format,records:records,columns:columns,tokenOccurrences:tokenCount,removedValues:removed,inspectedValues:values,findings:TokenCategory.allCases.compactMap { category in
                guard let count = counts[category], count > 0 else { return nil }
                return IdentifierFinding(category:category,occurrences:count)
            })
        }
    }
}

/// Shared with suggestions so the inspector does not invent different detection coverage.
enum IdentifierPatterns {
    static let values: [(String,TokenCategory)] = [
        (#"\b[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}\b"#,.email),
        (#"\b\d{1,2}\.\d{3}\.\d{3}-[\dKk]\b|\b\d{7,8}-[\dKk]\b"#,.rut),
        (#"(?<!\d)\+56[ -]?9(?:[ -]?\d){8}(?!\d)"#,.phone)
    ]
}
