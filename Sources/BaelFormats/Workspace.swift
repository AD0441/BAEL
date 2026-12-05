import Foundation
import BaelCore
import CryptoKit

public struct ProjectSummary: Sendable {
    public var name: String
    public var mappings: Int
    public var records: Int
    public var url: URL
}
public struct ProtectedResult: Sendable {
    public var text: String?
    public var sheet: Sheet?
    public var date1904: Bool
    public var summary: ProjectSummary
}
public actor Workspace {
    private struct Session { var vault: Vault; var key: Data; var url: URL; var fingerprint: Data? = nil }
    private var session: Session?
    public init() {}
    public static var directory: URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("Bael/Vaults", isDirectory: true)
    }
    private func summary(_ session: Session) -> ProjectSummary {
        ProjectSummary(name: session.vault.name, mappings: session.vault.mappings.count, records: session.vault.records.count, url: session.url)
    }
    public func create(name: String) throws -> ProjectSummary {
        let name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty, name.count <= 120 else { throw BaelError.invalid("Escribe un nombre de proyecto de hasta 120 caracteres.") }
        return try storeNew(Vault(name: name))
    }
    private func storeNew(_ vault: Vault) throws -> ProjectSummary {
        try FileManager.default.createDirectory(at: Self.directory, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
        let key = VaultCipher.key(), url = Self.directory.appendingPathComponent(vault.id.uuidString + ".bael")
        guard !FileManager.default.fileExists(atPath: url.path) else { throw BaelError.invalid("La bóveda ya existe.") }
        try KeychainStore.save(key, id: vault.id)
        let encrypted = try VaultCipher.seal(vault, key: key)
        do { try PrivateFiles.write(encrypted, to: url) }
        catch { KeychainStore.delete(id: vault.id); throw error }
        let new = Session(vault: vault, key: key, url: url, fingerprint: Data(SHA256.hash(data: encrypted)))
        session = new; return summary(new)
    }
    public func open(_ url: URL) throws -> ProjectSummary {
        let bytes = try PrivateFiles.read(url, maximum: 48_000_000)
        let id = try VaultCipher.id(in: bytes), key = try KeychainStore.load(id: id)
        let vault = try VaultCipher.open(bytes, key: key)
        // Operate on a private local copy; opening a backup never modifies that source.
        let local = Self.directory.appendingPathComponent(id.uuidString + ".bael")
        if url.standardizedFileURL != local.standardizedFileURL {
            guard !FileManager.default.fileExists(atPath: local.path) else { throw BaelError.invalid("Ya existe una copia local de esta bóveda. Abre la copia local o importa un respaldo como proyecto nuevo.") }
            try FileManager.default.createDirectory(at: Self.directory, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
            try PrivateFiles.write(bytes, to: local)
        }
        let new = Session(vault: vault, key: key, url: local, fingerprint: Data(SHA256.hash(data: bytes))); session = new; return summary(new)
    }
    public func lock() { session = nil }
    private func current() throws -> Session {
        guard let session else { throw BaelError.invalid("Abre o crea un proyecto para desbloquear su bóveda.") }; return session
    }
    private func commit(_ vault: Vault, from old: Session) throws -> ProjectSummary {
        try Task.checkCancellation()
        let encrypted = try VaultCipher.seal(vault, key: old.key)
        _ = try VaultCipher.open(encrypted, key: old.key)
        try Task.checkCancellation()
        if let fingerprint = old.fingerprint {
            let currentBytes = try PrivateFiles.read(old.url, maximum: 48_000_000)
            guard Data(SHA256.hash(data: currentBytes)) == fingerprint else { throw BaelError.invalid("La bóveda cambió fuera de esta sesión. Bloquéala y vuelve a abrirla antes de continuar.") }
        }
        try PrivateFiles.write(encrypted, to: old.url)
        let updated = Session(vault: vault, key: old.key, url: old.url, fingerprint: Data(SHA256.hash(data: encrypted)))
        session = updated; return summary(updated)
    }
    public func protectText(_ text: String, rules: [TextRule]) throws -> ProtectedResult {
        let old = try current(); var vault = old.vault
        let result = try TokenEngine.protect(text, rules: rules, vault: &vault)
        let updated = try commit(vault, from: old)
        return ProtectedResult(text: result, sheet: nil, date1904: false, summary: updated)
    }
    public func protectSheet(_ sheet: Sheet, rules: [ColumnRule], date1904: Bool) throws -> ProtectedResult {
        let old = try current(); var vault = old.vault
        let result = try TableEngine.protect(sheet, rules: rules, date1904: date1904, vault: &vault)
        _ = try XLSX.write(Workbook(sheets: [result], date1904: date1904)) // Validate export before committing mappings.
        let updated = try commit(vault, from: old)
        return ProtectedResult(text: nil, sheet: result, date1904: date1904, summary: updated)
    }
    public func restoreText(_ text: String, categories: Set<TokenCategory>) throws -> Restoration {
        try TokenEngine.restore(text, categories: categories, vault: current().vault)
    }
    public func restoreSheet(_ sheet: Sheet, categories: Set<TokenCategory>, date1904: Bool) throws -> TableRestoration {
        try TableEngine.restore(sheet, categories: categories, date1904: date1904, vault: current().vault)
    }
    public func suggestions(in text: String) -> [TextRule] { TokenEngine.suggestions(in: text) }
    public func readWorkbook(_ url: URL) throws -> Workbook { try XLSX.read(url) }
    public func readText(_ url: URL, restoring: Bool = false) throws -> String {
        let bytes = try PrivateFiles.read(url, maximum: restoring ? 4_000_000 : 2_000_000)
        guard let text = String(data: bytes, encoding: .utf8) else { throw BaelError.invalid("El texto debe estar codificado en UTF-8.") }; return text
    }
    public func exportText(_ text: String, to url: URL) throws { try Task.checkCancellation(); try PrivateFiles.write(Data(text.utf8), to: url) }
    public func exportSheet(_ sheet: Sheet, date1904: Bool, to url: URL) throws {
        let data = try XLSX.write(Workbook(sheets: [sheet], date1904: date1904)); try Task.checkCancellation(); try PrivateFiles.write(data, to: url)
    }
    public func backup(to url: URL) throws -> String {
        let vault = try current().vault, key = VaultCipher.key(), data = try VaultCipher.seal(vault, key: key)
        _ = try VaultCipher.open(data, key: key); try Task.checkCancellation(); try PrivateFiles.write(data, to: url)
        return VaultCipher.recoveryString(key)
    }
    public func recover(_ url: URL, recovery: String) throws -> ProjectSummary {
        var vault = try VaultCipher.open(PrivateFiles.read(url, maximum: 48_000_000), key: VaultCipher.recoveryKey(recovery))
        vault.id = UUID(); vault.name += " · recuperado"
        return try storeNew(vault)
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
