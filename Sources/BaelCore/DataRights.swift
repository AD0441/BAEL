import Foundation

public struct DataMatch: Identifiable, Sendable, Equatable {
    public enum Target: Sendable, Equatable { case mapping(String), removed(String, Int), record(String) }
    public let id: String
    public let target: Target
    public let value: Cell
    public let recordIDs: Set<String>
    public let blocked: Bool
    public var shared: Bool { recordIDs.count > 1 }
}
public enum DataDecision: Sendable { case correct(String), block, unblock, suppress }

/// Exact, project-local assistance. A shared token is never treated as a unique person.
public enum DataRights {
    public static func matches(_ query: String, in vault: Vault) throws -> [DataMatch] {
        try vault.validate()
        guard !query.isEmpty, query.utf8.count <= 16_000 else { return [] }
        let selectedRecord = vault.records.first { $0.id == query }
        let liveTokens=Set(vault.mappings.map(\.id))
        let selectedTokens = Set(selectedRecord?.emitted.values.map(\.display).filter {TokenEngine.isToken($0) && liveTokens.contains($0)} ?? [])
        let mappings = vault.mappings.filter { $0.id == query || $0.original.display.utf8.elementsEqual(query.utf8) || selectedTokens.contains($0.id) }
        guard mappings.count <= 200 else { throw BaelError.invalid("Hay demasiadas coincidencias. Busca por _SAFE_ID o por un identificador más específico.") }
        let wanted = Set(mappings.map(\.id))
        var uses: [String: Set<String>] = [:]
        for record in vault.records {
            try Task.checkCancellation()
            for cell in record.emitted.values where wanted.contains(cell.display) { uses[cell.display, default: []].insert(record.id) }
        }
        let governance = vault.governance
        var result = mappings.map { mapping in
            DataMatch(id:mapping.id,target:.mapping(mapping.id),value:mapping.original,recordIDs:uses[mapping.id] ?? [],blocked:governance.blockedTokens.contains(mapping.id))
        }
        for record in vault.records {
            for (column, value) in record.removed.sorted(by: {$0.key < $1.key}) where record.id == query || value.display.utf8.elementsEqual(query.utf8) {
                result.append(DataMatch(id:"\(record.id):\(column)",target:.removed(record.id,column),value:value,recordIDs:[record.id],blocked:governance.blockedRecords.contains(record.id)))
            }
        }
        if let record = selectedRecord {
            let dependencies = Set(vault.records.filter { item in item.id == record.id || item.emitted.values.contains { selectedTokens.contains($0.display) } }.map(\.id))
            result.insert(DataMatch(id:record.id,target:.record(record.id),value:.text(record.id),recordIDs:dependencies,blocked:governance.blockedRecords.contains(record.id)),at:0)
        }
        guard result.count <= 200 else { throw BaelError.invalid("Hay demasiadas coincidencias. Busca por _SAFE_ID o por un identificador más específico.") }
        return result
    }
    public static func apply(_ decision: DataDecision, to match: DataMatch, confirmingSharedUses: Bool = false, vault: inout Vault) throws {
        try vault.validate()
        // Revalidate the complete preview against current values and dependencies.
        let query: String
        switch match.target { case .mapping(let token): query=token; case .removed(let record, _), .record(let record): query=record }
        guard try matches(query,in:vault).contains(match) else { throw BaelError.invalid("La selección cambió. Busca los datos de nuevo antes de continuar.") }
        guard !match.shared || confirmingSharedUses else { throw BaelError.invalid("La referencia afecta a varios registros. Revisa todos sus usos y confirma el alcance antes de continuar.") }
        if case .record = match.target, match.shared {throw BaelError.invalid("El registro comparte referencias con otros registros. Selecciona campos concretos para evitar afectar a terceros.")}
        if case .removed = match.target {
            switch decision {
            case .block, .unblock: throw BaelError.invalid("Para bloquear un campo retirado, busca y selecciona su _SAFE_ID.")
            default: break
            }
        }
        var updated = vault
        var governance = updated.governance
        let tokens: Set<String>
        let record: String?
        switch match.target {
        case .mapping(let token): tokens=[token]; record=nil
        case .removed(let id,_), .record(let id):
            record=id
            let liveTokens=Set(updated.mappings.map(\.id))
            tokens=Set(updated.records.first(where:{$0.id == id})?.emitted.values.map(\.display).filter {TokenEngine.isToken($0) && liveTokens.contains($0)} ?? [])
        }
        switch decision {
        case .correct(let value):
            guard !value.isEmpty, value.utf8.count <= 16_000, !value.contains("[["), !value.contains("]]") else { throw BaelError.invalid("Escribe una corrección de hasta 16.000 bytes sin delimitadores de tokens.") }
            let replacement = try correctedCell(match.value,to:value)
            switch match.target {
            case .mapping(let token):
                guard let index=updated.mappings.firstIndex(where:{$0.id == token}) else { throw BaelError.invalid("La selección cambió. Busca los datos de nuevo antes de continuar.") }
                let previous=updated.mappings[index]
                guard !updated.mappings.contains(where:{$0.id != token && $0.scope == previous.scope && $0.category == previous.category && $0.original == replacement}) else { throw BaelError.invalid("La corrección coincide con otra correspondencia del mismo campo. No se fusionan identidades automáticamente.") }
                updated.mappings[index].original=replacement
            case .removed(let id,let column):
                if let index=updated.records.firstIndex(where:{$0.id == id}) {updated.records[index].removed[column]=replacement}
            case .record: throw BaelError.invalid("Selecciona una correspondencia o un campo concreto para rectificar.")
            }
            governance.record(.corrected,count:1)
        case .block:
            governance.blockedTokens.formUnion(tokens)
            if let record {governance.blockedRecords.insert(record)}
            governance.record(.blocked,count:1)
        case .unblock:
            let remainingBlocked=governance.blockedRecords.subtracting(record.map {[$0]} ?? [])
            guard !updated.records.contains(where:{remainingBlocked.contains($0.id) && $0.emitted.values.contains(where:{tokens.contains($0.display)})}) else {throw BaelError.invalid("Otro registro bloqueado utiliza esta referencia. Revisa sus dependencias antes de desbloquear.")}
            governance.blockedTokens.subtract(tokens)
            if let record {governance.blockedRecords.remove(record)}
            governance.record(.unblocked,count:1)
        case .suppress:
            switch match.target {
            case .removed(let id,let column):
                if let index=updated.records.firstIndex(where:{$0.id == id}) {updated.records[index].removed.removeValue(forKey:column)}
            case .mapping, .record:
                updated.mappings.removeAll {tokens.contains($0.id)}
                governance.revokedTokens.formUnion(tokens); governance.blockedTokens.subtract(tokens)
                if let record {updated.records.removeAll {$0.id == record};governance.blockedRecords.remove(record)}
            }
            governance.record(.suppressed,count:1)
        }
        updated.governance=governance
        try updated.validate()
        vault=updated
    }
    private static func correctedCell(_ original: Cell, to value: String) throws -> Cell {
        switch original {
        case .number, .date:
            guard let number=Double(value), number.isFinite else {throw BaelError.invalid("Este campo requiere un número válido. Conserva su tipo de dato.")}
            if case .date = original {return .date(value)}
            return .number(value)
        case .boolean:
            guard ["TRUE","FALSE"].contains(value.uppercased()) else {throw BaelError.invalid("Este campo requiere TRUE o FALSE.")}
            return .boolean(value.uppercased() == "TRUE")
        case .text, .blank: return .text(value)
        }
    }
}
