import Foundation
import BaelCore

/// Shareable schema. No original cell values or cryptographic key are exported.
public struct ReportProfile: Codable, Sendable {
    public let version: Int
    public let vaultID: UUID
    public let columns: [String: String]
    public let treatments: [String: String]
    public init(vault: Vault, sheet: Sheet) throws {
        let ids = Set(sheet.rows.dropFirst().compactMap { $0.first?.display })
        let records = vault.records.filter { ids.contains($0.id) }
        let batches = Set(records.map(\.batch))
        guard records.count == ids.count, batches.count == 1,
              let batch = vault.batches.first(where: { batches.contains($0.id) }) else {
            throw BaelError.invalid("La tabla no corresponde a una única exportación de esta bóveda.")
        }
        version = 1; vaultID = vault.id
        var names: [String: String] = [:], rules: [String: String] = [:]
        for i in batch.headers.indices {
            let name = batch.headers[i].display, rule = batch.rules[i]
            rules[name] = rule.treatment.rawValue
            if rule.treatment != .remove {
                names[name] = rule.treatment == .tokenize ? "Campo \(i + 1) · \(rule.category.title)" : name
            }
        }
        columns = names; treatments = rules
    }
}

public struct ReportManifest: Codable, Sendable {
    public let version: Int
    public let vaultID: UUID
    public let reports: [ReportReference]
}
public struct ReportReference: Codable, Sendable, Identifiable {
    public let id: String
    public let file: String
    public let sha256: String
    public let person: String
    public let rut: String
    public let nrc: [String]
    public let period: String
}
