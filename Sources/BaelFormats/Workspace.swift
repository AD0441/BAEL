import Foundation
import BaelCore
import CryptoKit

public struct ProjectSummary: Sendable {
    public var name: String
    public var mappings: Int
    public var records: Int
    public var url: URL
    public var reviewDue: Bool
    public var requiresUpgrade: Bool
    public init(name: String, mappings: Int, records: Int, url: URL, reviewDue: Bool = false, requiresUpgrade: Bool = false) {
        self.name = name; self.mappings = mappings; self.records = records; self.url = url; self.reviewDue=reviewDue; self.requiresUpgrade=requiresUpgrade
    }
}
public struct ProtectedResult: Sendable {
    public var text: String?
    public var sheet: Sheet?
    public var date1904: Bool
    public var summary: ProjectSummary
    public var prepared: ProtectedExport
}
public actor Workspace {
    struct Session { var vault: Vault; var key: Data; var url: URL; var fingerprint: Data? = nil; var access: ScopedFileAccess? = nil; var migrationAccess: ScopedFileAccess? = nil }
    var session: Session?
    public init() {}
    public static var directory: URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("Bael/Vaults", isDirectory: true)
    }
    private func summary(_ session: Session) -> ProjectSummary {
        ProjectSummary(name: session.vault.name, mappings: session.vault.mappings.count, records: session.vault.records.count, url: session.url, reviewDue:session.vault.governance.treatment.needsReview(),requiresUpgrade:session.vault.version == 1)
    }
    public func create(name: String, at destination: URL? = nil) throws -> ProjectSummary {
        let name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty, name.count <= 120 else { throw BaelError.invalid("Escribe un nombre de proyecto de hasta 120 caracteres.") }
        return try storeNew(Vault(name: name), at: destination)
    }
    private func storeNew(_ vault: Vault, at destination: URL? = nil) throws -> ProjectSummary {
        if destination == nil { try FileManager.default.createDirectory(at: Self.directory, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700]) }
        var initial=vault; initial.version=2
        if initial.governance.treatment.createdAt == nil {initial.governance.treatment.createdAt=Date()}
        initial.governance.record(.created)
        let url = destination ?? VaultFileNames.availableURL(name: vault.name, directory: Self.directory)
        guard url.isFileURL, url.pathExtension.lowercased() == "bael" else { throw BaelError.invalid("Elige un archivo de bóveda con extensión .bael.") }
        let access = ScopedFileAccess(url)
        guard !FileManager.default.fileExists(atPath: url.path) else { throw BaelError.invalid("La bóveda ya existe.") }
        let key = VaultCipher.key(), encrypted = try VaultCipher.seal(initial, key: key)
        try KeychainStore.save(key, id: vault.id)
        do { try PrivateFiles.create(encrypted, to: url) }
        catch { KeychainStore.delete(id: vault.id); throw error }
        let new = Session(vault: initial, key: key, url: url, fingerprint: Data(SHA256.hash(data: encrypted)), access: access)
        session = new; return summary(new)
    }
    public func open(_ url: URL) throws -> ProjectSummary {
        let access = ScopedFileAccess(url)
        let bytes = try PrivateFiles.read(url, maximum: 48_000_000)
        let id = try VaultCipher.id(in: bytes), key = try KeychainStore.load(id: id)
        let vault = try VaultCipher.open(bytes, key: key)
        let new = Session(vault: vault, key: key, url: url, fingerprint: Data(SHA256.hash(data: bytes)), access: access)
        session = new; return summary(new)
    }
    /// Retain only the explicitly selected parent needed for a visible legacy copy.
    /// This does not convert the vault or change the user's default folder.
    public func authorizeLegacyMigration(in directory: URL) throws {
        var current=try current()
        guard current.vault.version == 1 else {return}
        let access=ScopedFileAccess(directory)
        guard directory.isFileURL,
              directory.resolvingSymlinksInPath().standardizedFileURL == current.url.deletingLastPathComponent().resolvingSymlinksInPath().standardizedFileURL else {
            throw BaelError.invalid("Elige la carpeta que contiene esta bóveda.")
        }
        current.migrationAccess=access
        session=current
    }
    public func relocate(to destination: URL) throws -> ProjectSummary {
        var old = try current()
        guard destination.isFileURL, destination.pathExtension.lowercased() == "bael" else { throw BaelError.invalid("Elige un archivo de bóveda con extensión .bael.") }
        if old.url.standardizedFileURL == destination.standardizedFileURL { return summary(old) }
        let access = ScopedFileAccess(destination)
        guard !FileManager.default.fileExists(atPath: destination.path) else { throw BaelError.invalid("La bóveda ya existe.") }
        if old.vault.version == 1 {
            // Preserve the legacy copy while its explicitly granted parent is still held.
            _ = try commit(old.vault,from:old)
            old = try current()
        }
        let bytes = try PrivateFiles.read(old.url, maximum: 48_000_000)
        guard old.fingerprint == Data(SHA256.hash(data: bytes)) else { throw BaelError.invalid("La bóveda cambió fuera de esta sesión. Bloquéala y vuelve a abrirla antes de continuar.") }
        try Task.checkCancellation()
        try PrivateFiles.create(bytes, to: destination)
        do {
            _ = try VaultCipher.open(PrivateFiles.read(destination, maximum:48_000_000), key:old.key)
            try Task.checkCancellation()
            let source = try PrivateFiles.read(old.url, maximum:48_000_000)
            guard source == bytes else { throw BaelError.invalid("La bóveda cambió fuera de esta sesión. Bloquéala y vuelve a abrirla antes de continuar.") }
            try FileManager.default.removeItem(at: old.url)
        } catch { try? FileManager.default.removeItem(at: destination); throw error }
        let new = Session(vault:old.vault,key:old.key,url:destination,fingerprint:old.fingerprint,access:access)
        session = new; return summary(new)
    }

    /// User-invoked inspection of old private vaults; never switches the active session.
    public func localProjects() -> [ProjectSummary] {
        let files = (try? FileManager.default.contentsOfDirectory(at:Self.directory,includingPropertiesForKeys:[.contentModificationDateKey],options:.skipsHiddenFiles)) ?? []
        return files.filter { $0.pathExtension.lowercased() == "bael" }.sorted { left,right in
            let a = (try? left.resourceValues(forKeys:[.contentModificationDateKey]).contentModificationDate) ?? .distantPast
            let b = (try? right.resourceValues(forKeys:[.contentModificationDateKey]).contentModificationDate) ?? .distantPast
            return a > b
        }.prefix(50).map { url in
            do {
                try Task.checkCancellation()
                let bytes = try PrivateFiles.read(url,maximum:48_000_000), id = try VaultCipher.id(in:bytes)
                let vault = try VaultCipher.open(bytes,key:KeychainStore.load(id:id))
                return ProjectSummary(name:vault.name,mappings:vault.mappings.count,records:vault.records.count,url:url)
            } catch { return ProjectSummary(name:url.deletingPathExtension().lastPathComponent,mappings:0,records:0,url:url) }
        }
    }
    public func lock() { session = nil }
    func current() throws -> Session {
        guard let session else { throw BaelError.invalid("Abre o crea un proyecto para desbloquear su bóveda.") }; return session
    }
    func commit(_ vault: Vault, from old: Session, action: ProjectAction? = nil, count: Int = 0) throws -> ProjectSummary {
        try Task.checkCancellation()
        var payload=vault; payload.version=2
        if let action {payload.governance.record(action,count:count)}
        var originalBytes: Data?
        if let fingerprint = old.fingerprint {
            let bytes = try PrivateFiles.read(old.url, maximum: 48_000_000)
            guard Data(SHA256.hash(data:bytes)) == fingerprint else {throw BaelError.invalid("La bóveda cambió fuera de esta sesión. Bloquéala y vuelve a abrirla antes de continuar.")}
            originalBytes=bytes
        }
        var compatibility: ManagedArtifact?
        do {
            if old.vault.version == 1, let originalBytes {
                let name=old.vault.name + " · antes de 0.7 · " + UUID().uuidString.prefix(8)
                let copy=VaultFileNames.availableURL(name:name,directory:old.url.deletingLastPathComponent())
                try PrivateFiles.create(originalBytes,to:copy)
                do {compatibility=try ManagedFiles.reference(copy,kind:.compatibilityVault)}
                catch {try? FileManager.default.removeItem(at:copy);throw error}
                if let compatibility {payload.governance.artifacts.append(compatibility)}
            }
            let encrypted = try VaultCipher.seal(payload, key: old.key)
            _ = try VaultCipher.open(encrypted, key: old.key)
            try Task.checkCancellation()
            if let originalBytes {
                guard try PrivateFiles.read(old.url,maximum:48_000_000) == originalBytes else {throw BaelError.invalid("La bóveda cambió fuera de esta sesión. Bloquéala y vuelve a abrirla antes de continuar.")}
            }
            try PrivateFiles.write(encrypted, to: old.url)
            let updated = Session(vault:payload,key:old.key,url:old.url,fingerprint:Data(SHA256.hash(data:encrypted)),access:old.access)
            session=updated;return summary(updated)
        } catch {
            if let compatibility {try? ManagedFiles.remove(compatibility)}
            throw error
        }
    }
    public func protectText(_ text: String, rules: [TextRule]) throws -> ProtectedResult {
        let old = try current(); var vault = old.vault
        let result = try TokenEngine.protect(text, rules: rules, vault: &vault)
        let inspection = try ProtectionInspector.text(result)
        let updated = try commit(vault, from: old, action:.protectedData, count:inspection.tokenOccurrences)
        return ProtectedResult(text: result, sheet: nil, date1904: false, summary: updated, prepared:ProtectedExport(bytes:Data(result.utf8),inspection:inspection))
    }
    public func protectSheet(_ sheet: Sheet, rules: [ColumnRule], date1904: Bool) throws -> ProtectedResult {
        let old = try current(); var vault = old.vault
        let result = try TableEngine.protect(sheet, rules: rules, date1904: date1904, vault: &vault)
        let bytes = try XLSX.write(Workbook(sheets: [result], date1904: date1904)) // Freeze the exact inspected export before committing mappings.
        let inspection = try ProtectionInspector.sheet(original:sheet,rules:rules,output:result)
        let updated = try commit(vault, from: old, action:.protectedData, count:inspection.tokenOccurrences)
        return ProtectedResult(text: nil, sheet: result, date1904: date1904, summary: updated, prepared:ProtectedExport(bytes:bytes,inspection:inspection))
    }
    public func restoreText(_ text: String, categories: Set<TokenCategory>) throws -> Restoration {
        let old=try current()
        try verifyUnchanged(old)
        var result=try TokenEngine.restore(text,categories:categories,vault:old.vault)
        result.historyRecorded=try recordRestoration(old,count:result.restored)
        return result
    }
    public func restoreSheet(_ sheet: Sheet, categories: Set<TokenCategory>, date1904: Bool) throws -> TableRestoration {
        let old=try current()
        try verifyUnchanged(old)
        var result=try TableEngine.restore(sheet,categories:categories,date1904:date1904,vault:old.vault)
        result.historyRecorded=try recordRestoration(old,count:max(0,result.sheet.rows.count-1))
        return result
    }
    private func verifyUnchanged(_ old:Session) throws {
        if let fingerprint=old.fingerprint {
            guard Data(SHA256.hash(data:try PrivateFiles.read(old.url,maximum:48_000_000))) == fingerprint else {throw BaelError.invalid("La bóveda cambió fuera de esta sesión. Bloquéala y vuelve a abrirla antes de continuar.")}
        }
        try Task.checkCancellation()
    }
    private func recordRestoration(_ old:Session,count:Int) throws -> Bool {
        guard old.fingerprint != nil else {return false}
        do {_ = try commit(old.vault,from:old,action:.restoredData,count:count);return true}
        catch {
            // Never hide cancellation or an externally changed/blocked vault.
            try Task.checkCancellation()
            try verifyUnchanged(old)
            return false
        }
    }
    public func suggestions(in text: String) -> [TextRule] { TokenEngine.suggestions(in: text) }
    public func readWorkbook(_ url: URL) throws -> Workbook { try XLSX.read(url) }
    public func readText(_ url: URL, restoring: Bool = false) throws -> String {
        let bytes = try PrivateFiles.read(url, maximum: restoring ? 4_000_000 : 2_000_000)
        guard let text = String(data: bytes, encoding: .utf8) else { throw BaelError.invalid("El texto debe estar codificado en UTF-8.") }; return text
    }
    public func exportText(_ text: String, to url: URL) throws { try Task.checkCancellation(); try PrivateFiles.write(Data(text.utf8), to: url); try registerArtifact(url,kind:.restoredFile) }
    public func exportSheet(_ sheet: Sheet, date1904: Bool, to url: URL) throws {
        let data = try XLSX.write(Workbook(sheets: [sheet], date1904: date1904)); try Task.checkCancellation(); try PrivateFiles.write(data, to: url); try registerArtifact(url,kind:.restoredFile)
    }
    public func reportProfile(_ sheet: Sheet, to url: URL) throws {
        let encoder = JSONEncoder(); encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        try PrivateFiles.create(encoder.encode(ReportProfile(vault: current().vault, sheet: sheet)), to: url)
    }
    public func reportPlan(in folder: URL) throws -> ReportBatchPlan {
        let vault = try current().vault
        let plan = try ReportBatch.plan(in:folder)
        if let manifest = plan.manifest, !vault.acceptsManifest(manifest.vaultID) { throw BaelError.invalid("Este lote pertenece a otra bóveda. Abre el proyecto que protegió el Excel.") }
        return plan
    }
    public func prepareReport(_ source: WordReportSource, plan: ReportBatchPlan, in folder: URL) throws -> PreparedReport {
        let vault = try current().vault
        if let manifest = plan.manifest {
            guard vault.acceptsManifest(manifest.vaultID), let reference = manifest.reports.first(where: { $0.id == source.id }) else { throw BaelError.invalid("Este lote pertenece a otra bóveda. Abre el proyecto que protegió el Excel.") }
            return try ReportBatch.prepare(reference,in:folder,vault:vault)
        }
        return try ReportBatch.prepare(source,in:folder,vault:vault)
    }
    /// Convenience for existing callers; UI uses portableBackup to surface partial bookkeeping.
    public func backup(to url: URL) throws -> String {try portableBackup(to:url).recoveryKey}
    public func portableBackup(to url: URL) throws -> PortableBackupDelivery {
        let vault=try current().vault, key=VaultCipher.key(), data=try VaultCipher.seal(vault,key:key)
        _ = try VaultCipher.open(data,key:key);try Task.checkCancellation()
        try PrivateFiles.create(data,to:url)
        guard try PrivateFiles.read(url,maximum:data.count) == data else {throw BaelError.invalid("El respaldo guardado no pasó la verificación. No lo uses para recuperar datos; crea otra copia.")}
        do {
            try registerArtifact(url,kind:.backup,action:.backupCreated)
            return PortableBackupDelivery(recoveryKey:VaultCipher.recoveryString(key),inventoryUpdated:true)
        } catch {
            if Task.isCancelled {
                if (try? PrivateFiles.read(url,maximum:data.count)) == data {try? FileManager.default.removeItem(at:url)}
                throw CancellationError()
            }
            // A full inventory or externally changed source must not destroy a verified recovery copy.
            return PortableBackupDelivery(recoveryKey:VaultCipher.recoveryString(key),inventoryUpdated:false)
        }
    }
    public func recover(_ url: URL, recovery: String, to destination: URL? = nil) throws -> ProjectSummary {
        var vault = try VaultCipher.open(PrivateFiles.read(url, maximum: 48_000_000), key: VaultCipher.recoveryKey(recovery))
        vault.governance.sourceVaultIDs.insert(vault.id)
        vault.governance.artifacts=[] // Recovered projects never own the original project’s files.
        vault.governance.record(.recovered)
        vault.id = UUID(); vault.name += " · recuperado"
        return try storeNew(vault, at: destination)
    }
    public func fixture() throws -> ProjectSummary {
        // Explicit developer UI fixture: synthetic session only, no Keychain or disk writes.
        let vault = Vault(name: "Demostración · datos ficticios")
        let fixture = Session(vault: vault, key: VaultCipher.key(), url: FileManager.default.temporaryDirectory.appendingPathComponent("bael-fixture-\(UUID().uuidString).bael"))
        session = fixture; return summary(fixture)
    }
}

#if DEBUG
extension Workspace {
    public func useSyntheticReportVault(_ vault: Vault) throws -> ProjectSummary {
        guard vault.name == "Encuesta sintética" else { throw BaelError.invalid("La comprobación requiere datos ficticios.") }
        try vault.validate()
        let fixture = Session(vault:vault,key:VaultCipher.key(),url:FileManager.default.temporaryDirectory.appendingPathComponent("bael-fixture-\(UUID().uuidString).bael"))
        session = fixture; return summary(fixture)
    }
    public func verifyIntegration() throws -> [String: Bool] {
        let previous = session
        var created: [Session] = []
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent("Bael-validation-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer {
            for item in created { try? FileManager.default.removeItem(at: item.url); KeychainStore.delete(id: item.vault.id) }
            try? FileManager.default.removeItem(at: directory); session = previous
        }
        _ = try create(name: "Control sintético de integración")
        created.append(try current())
        let result = try protectText("Persona Sintética, correo@example.invalid", rules: [TextRule("Persona Sintética", .person), TextRule("correo@example.invalid", .email)])
        let safe = result.text ?? ""
        let restored = try restoreText(safe, categories: Set(TokenCategory.allCases))
        let url = try current().url
        lock(); _ = try open(url)
        let reopened = try restoreText(safe, categories: Set(TokenCategory.allCases))
        let backup = directory.appendingPathComponent("synthetic.baelbackup")
        let key = try self.backup(to: backup)
        _ = try recover(backup, recovery: key)
        created.append(try current())
        let recovered = try restoreText(safe, categories: Set(TokenCategory.allCases))
        let invalid: Bool
        do { _ = try VaultCipher.open(PrivateFiles.read(backup, maximum: 48_000_000), key: VaultCipher.key()); invalid = false } catch { invalid = true }
        return ["keychainAndVault": !safe.contains("Persona Sintética"), "restoration": restored.text == "Persona Sintética, correo@example.invalid", "reopen": reopened.text == restored.text, "portableBackup": recovered.text == restored.text, "wrongKeyRejected": invalid]
    }
}
#endif
