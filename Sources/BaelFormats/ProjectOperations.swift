import Foundation
import CryptoKit
import BaelCore

/// The recovery key is intentionally not Encodable and never belongs in an event or receipt.
public struct PortableBackupDelivery: Sendable {
    public let recoveryKey: String
    public let inventoryUpdated: Bool
}

public struct DeletionPreview: Sendable {
    public let artifacts: [ManagedArtifact]
    public let vault: ManagedArtifact?
    public let revokesSharedKey: Bool
    let fingerprint: Data?
    let projectID: UUID
}
public struct DeletionResult: Sendable {
    public var removed: Set<UUID> = []
    public var failed: Set<UUID> = []
    public var vaultRemoved = false
    public var keyRemoved = false
    public var keyRevocationRequested = false
    public var vaultFailed = false
    public var historySaved = true
    public var complete: Bool {failed.isEmpty && !vaultFailed && historySaved && (!keyRevocationRequested || keyRemoved)}
    public func receipt() throws -> Data {
        struct Receipt: Encodable {
            let date=Date()
            let removed: Int
            let failed: Int
            let vaultRemoved: Bool
            let keyRemoved: Bool
            let keyRevocationRequested: Bool
            let complete: Bool
        }
        let encoder=JSONEncoder();encoder.dateEncodingStrategy = .iso8601;encoder.outputFormatting=[.prettyPrinted,.sortedKeys]
        return try encoder.encode(Receipt(removed:removed.count,failed:failed.count+(vaultFailed ? 1:0),vaultRemoved:vaultRemoved,keyRemoved:keyRemoved,keyRevocationRequested:keyRevocationRequested,complete:complete))
    }
}

extension Workspace {
    public func artifactStates() -> [UUID:ManagedFileState] {
        guard let session else {return [:]}
        var states: [UUID:ManagedFileState]=[:]
        for artifact in session.vault.governance.artifacts {
            if Task.isCancelled {break}
            states[artifact.id]=ManagedFiles.state(artifact)
        }
        return states
    }
    public func management() throws -> ProjectManagement {try current().vault.governance}
    public func updateTreatment(_ file: TreatmentFile) throws -> ProjectSummary {
        let old=try current(); var vault=old.vault
        vault.governance.treatment=file
        return try commit(vault,from:old,action:.policyUpdated)
    }
    public func findData(_ query: String) throws -> [DataMatch] {try DataRights.matches(query,in:current().vault)}
    public func applyDecision(_ decision: DataDecision, to match: DataMatch, confirmingSharedUses: Bool) throws -> ProjectSummary {
        let old=try current();var vault=old.vault
        try DataRights.apply(decision,to:match,confirmingSharedUses:confirmingSharedUses,vault:&vault)
        return try commit(vault,from:old)
    }
    public func registerArtifact(_ url: URL, kind: ArtifactKind, action: ProjectAction = .exported) throws {
        guard let old=session, old.fingerprint != nil else {return} // In-memory developer fixtures never persist.
        guard url.pathExtension.lowercased() != "bael", url.resolvingSymlinksInPath() != old.url.resolvingSymlinksInPath() else {throw BaelError.invalid("Elige un archivo nuevo para conservar el original.")}
        let reference=try ManagedFiles.reference(url,kind:kind)
        var vault=old.vault
        vault.governance.artifacts.removeAll {$0.path == reference.path}
        vault.governance.artifacts.append(reference)
        do {_ = try commit(vault,from:old,action:action,count:1)}
        catch {throw BaelError.invalid("El archivo se guardó, pero no se pudo actualizar su inventario e historial. Reabre el proyecto y asócialo antes de dar la operación por terminada.")}
    }
    public func recordClipboardDelivery() throws {
        let old=try current()
        if old.fingerprint != nil {_ = try commit(old.vault,from:old,action:.copied,count:1)}
    }
    public func exportMatch(_ match: DataMatch, to url: URL) throws {
        let old=try current()
        let query: String
        switch match.target {case .mapping(let id):query=id;case .record(let id),.removed(let id,_):query=id}
        guard try DataRights.matches(query,in:old.vault).contains(match) else {throw BaelError.invalid("La selección cambió. Busca los datos de nuevo antes de continuar.")}
        struct Field: Encodable {let field: String;let value: Cell}
        struct Extract: Encodable {let date=Date();let fields: [Field];let blocked: Bool}
        var fields: [Field]=[]
        if case .record(let id)=match.target, let record=old.vault.records.first(where:{$0.id == id}), let batch=old.vault.batches.first(where:{$0.id == record.batch}) {
            let mappings=Dictionary(uniqueKeysWithValues:old.vault.mappings.map {($0.id,$0.original)})
            for column in batch.rules.indices {
                if let removed=record.removed[column] {fields.append(Field(field:batch.headers[column].display,value:removed))}
                else if let token=record.emitted[column]?.display, let value=mappings[token] {fields.append(Field(field:batch.headers[column].display,value:value))}
            }
        } else {fields=[Field(field:"selected_value",value:match.value)]}
        let encoder=JSONEncoder();encoder.outputFormatting=[.prettyPrinted,.sortedKeys];encoder.dateEncodingStrategy = .iso8601
        let bytes=try encoder.encode(Extract(fields:fields,blocked:match.blocked))
        try Task.checkCancellation()
        try PrivateFiles.create(bytes,to:url)
        try registerArtifact(url,kind:.subjectExtract,action:.subjectExtracted)
    }
    public func exportHistory(to url: URL) throws {
        let history=try current().vault.governance.events
        let encoder=JSONEncoder();encoder.outputFormatting=[.prettyPrinted,.sortedKeys];encoder.dateEncodingStrategy = .iso8601
        try Task.checkCancellation()
        try PrivateFiles.create(encoder.encode(history),to:url)
        try registerArtifact(url,kind:.technicalRecord)
    }
    public func unlinkArtifacts(_ ids: Set<UUID>) throws {
        let old=try current();var vault=old.vault
        guard !ids.isEmpty, ids.isSubset(of:Set(vault.governance.artifacts.map(\.id))) else {throw BaelError.invalid("Selecciona archivos registrados o la bóveda para revisar su eliminación.")}
        vault.governance.artifacts.removeAll {ids.contains($0.id)}
        _ = try commit(vault,from:old,action:.filesUnlinked,count:ids.count)
    }
    public func previewDeletion(ids: Set<UUID>, includingVault: Bool, revokingSharedKey: Bool = false) throws -> DeletionPreview {
        let old=try current()
        guard !revokingSharedKey || (includingVault && old.vault.version != 1) else {throw BaelError.invalid("Esta bóveda anterior puede compartir su clave con otras copias. Elimina la copia como archivo registrado desde la bóveda actual; no se permite borrar la clave desde este formato anterior.")}
        let references=old.vault.governance.artifacts.filter {ids.contains($0.id)}
        guard references.count == ids.count, !ids.isEmpty || includingVault else {throw BaelError.invalid("Selecciona archivos registrados o la bóveda para revisar su eliminación.")}
        let vault=includingVault ? try ManagedFiles.reference(old.url,kind:.technicalRecord) : nil
        guard vault == nil || vault?.sha256 == old.fingerprint else {throw BaelError.invalid("La bóveda cambió fuera de esta sesión. Bloquéala y vuelve a abrirla antes de continuar.")}
        return DeletionPreview(artifacts:references,vault:vault,revokesSharedKey:revokingSharedKey,fingerprint:old.fingerprint,projectID:old.vault.id)
    }
    public func delete(_ preview: DeletionPreview) throws -> DeletionResult {
        let old=try current()
        guard !preview.revokesSharedKey || (preview.vault != nil && old.vault.version != 1) else {throw BaelError.invalid("Esta bóveda anterior puede compartir su clave con otras copias. Elimina la copia como archivo registrado desde la bóveda actual; no se permite borrar la clave desde este formato anterior.")}
        guard old.vault.id == preview.projectID, old.fingerprint == preview.fingerprint,
              preview.artifacts.allSatisfy({old.vault.governance.artifacts.contains($0)}) else {throw BaelError.invalid("La selección cambió. Busca los datos de nuevo antes de continuar.")}
        // Verify the live vault before deleting any associated output.
        guard old.fingerprint == Data(SHA256.hash(data:try PrivateFiles.read(old.url,maximum:48_000_000))) else {throw BaelError.invalid("La bóveda cambió fuera de esta sesión. Bloquéala y vuelve a abrirla antes de continuar.")}
        var result=DeletionResult()
        result.keyRevocationRequested=preview.revokesSharedKey
        for artifact in preview.artifacts {
            if Task.isCancelled {result.failed.formUnion(preview.artifacts.map(\.id).filter {!result.removed.contains($0)});break}
            do {try ManagedFiles.remove(artifact);result.removed.insert(artifact.id)}
            catch {result.failed.insert(artifact.id)}
        }
        if let vault=preview.vault, result.failed.isEmpty, !Task.isCancelled {
            do {
                try ManagedFiles.remove(vault);result.vaultRemoved=true;session=nil
                if preview.revokesSharedKey {
                    do {try KeychainStore.deleteChecked(id:old.vault.id);result.keyRemoved=true}
                    catch {result.vaultFailed=true}
                }
            } catch {result.vaultFailed=true}
        } else if preview.vault != nil {result.vaultFailed=true}
        if !result.vaultRemoved {
            var vault=old.vault
            vault.governance.artifacts.removeAll {result.removed.contains($0.id)}
            vault.governance.record(.filesDeleted,count:result.removed.count,succeeded:result.complete)
            do {_ = try commit(vault,from:old)}
            catch {result.historySaved=false}
        }
        return result
    }
}
