import Foundation
import CryptoKit
import Security
import Darwin

public enum VaultCipher {
    private struct Envelope: Codable { var format: String; var version: Int; var id: UUID; var sealed: Data }
    public static func key() -> Data { SymmetricKey(size: .bits256).withUnsafeBytes { Data($0) } }
    public static func seal(_ vault: Vault, key: Data) throws -> Data {
        try vault.validate()
        guard key.count == 32 else { throw BaelError.invalid("La clave debe tener 256 bits.") }
        let aad = Data("BAEL:1:\(vault.id.uuidString)".utf8)
        let plaintext = try JSONEncoder().encode(vault)
        guard plaintext.count <= 32_000_000 else { throw BaelError.invalid("La bóveda supera 32 MB. Divide el trabajo en proyectos.") }
        let box = try AES.GCM.seal(plaintext, using: SymmetricKey(data: key), authenticating: aad)
        guard let combined = box.combined else { throw BaelError.invalid("No se pudo cifrar la bóveda.") }
        return try JSONEncoder().encode(Envelope(format: "BAEL", version: 1, id: vault.id, sealed: combined))
    }
    public static func id(in data: Data) throws -> UUID { try envelope(data).id }
    private static func envelope(_ data: Data) throws -> Envelope {
        guard data.count <= 48_000_000 else { throw BaelError.invalid("Bóveda demasiado grande.") }
        let envelope = try JSONDecoder().decode(Envelope.self, from: data)
        guard envelope.format == "BAEL", envelope.version == 1 else { throw BaelError.invalid("Formato de bóveda no compatible.") }
        return envelope
    }
    public static func open(_ data: Data, key: Data) throws -> Vault {
        let envelope = try envelope(data)
        guard key.count == 32 else { throw BaelError.invalid("Clave de recuperación no válida.") }
        do {
            let plain = try AES.GCM.open(AES.GCM.SealedBox(combined: envelope.sealed), using: SymmetricKey(data: key), authenticating: Data("BAEL:1:\(envelope.id.uuidString)".utf8))
            let vault = try JSONDecoder().decode(Vault.self, from: plain)
            guard vault.id == envelope.id else { throw BaelError.invalid("Identidad de bóveda incompatible.") }
            try vault.validate()
            return vault
        } catch { throw BaelError.invalid("No se pudo abrir la bóveda: clave incorrecta, archivo alterado o formato incompatible.") }
    }
    public static func recoveryString(_ key: Data) -> String { key.map { String(format: "%02X", $0) }.joined() }
    public static func recoveryKey(_ text: String) throws -> Data {
        let hex = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard hex.count == 64, hex.allSatisfy({ $0.isHexDigit && $0.isASCII }) else { throw BaelError.invalid("Introduce los 64 caracteres de la clave de recuperación.") }
        var bytes = Data(), index = hex.startIndex
        while index < hex.endIndex {
            let end = hex.index(index, offsetBy: 2)
            guard let byte = UInt8(hex[index..<end], radix: 16) else { throw BaelError.invalid("Clave no válida.") }
            bytes.append(byte); index = end
        }
        return bytes
    }
}

public enum KeychainStore {
    private static func query(_ id: UUID) -> [String: Any] {
        [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: "cl.sebastian.Bael.vault.v1", kSecAttrAccount as String: id.uuidString, kSecAttrSynchronizable as String: false]
    }
    public static func save(_ key: Data, id: UUID) throws {
        var query = query(id)
        query[kSecValueData as String] = key
        // Login keychain on macOS: supports ad-hoc distribution without a team access group.
        // Its lock policy is not the Data Protection keychain's ThisDeviceOnly policy.
        query[kSecAttrLabel as String] = "Bael · clave de bóveda"
        let result = SecItemAdd(query as CFDictionary, nil)
        guard result == errSecSuccess else { throw BaelError.invalid("Keychain no pudo guardar la clave (\(result)). Desbloquea el llavero e inténtalo de nuevo.") }
    }
    public static func load(id: UUID) throws -> Data {
        var query = query(id); query[kSecReturnData as String] = true; query[kSecMatchLimit as String] = kSecMatchLimitOne
        var result: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess, let data = result as? Data, data.count == 32 else { throw BaelError.invalid("No está disponible la clave de esta bóveda (\(status)). Usa su respaldo y clave de recuperación.") }
        return data
    }
    public static func delete(id: UUID) { SecItemDelete(query(id) as CFDictionary) }
    public static func deleteChecked(id: UUID) throws {
        let result=SecItemDelete(query(id) as CFDictionary)
        guard result == errSecSuccess || result == errSecItemNotFound else {throw BaelError.invalid("No se pudo eliminar la clave del llavero. Revisa el resultado antes de dar el proyecto por eliminado.")}
    }
}

public enum PrivateFiles {
    public static func read(_ url: URL, maximum: Int) throws -> Data {
        let before = try FileManager.default.attributesOfItem(atPath: url.path)
        let handle = try FileHandle(forReadingFrom: url); defer { try? handle.close() }
        let data = try handle.read(upToCount: maximum + 1) ?? Data()
        guard data.count <= maximum else { throw BaelError.invalid("El archivo supera el límite permitido.") }
        let after = try FileManager.default.attributesOfItem(atPath: url.path)
        guard (before[.size] as? NSNumber) == (after[.size] as? NSNumber),
              (before[.modificationDate] as? Date) == (after[.modificationDate] as? Date),
              (before[.systemFileNumber] as? NSNumber) == (after[.systemFileNumber] as? NSNumber),
              (after[.size] as? NSNumber)?.intValue == data.count else { throw BaelError.invalid("La fuente cambió durante la lectura. Vuelve a abrir una copia estable.") }
        return data
    }
    /// Creates a private file exclusively: an existing destination is never replaced.
    public static func create(_ data: Data, to url: URL) throws {
        let descriptor = Darwin.open(url.path, O_WRONLY | O_CREAT | O_EXCL | O_NOFOLLOW, S_IRUSR | S_IWUSR)
        guard descriptor >= 0 else { throw NSError(domain: NSPOSIXErrorDomain, code: Int(errno)) }
        let handle = FileHandle(fileDescriptor: descriptor, closeOnDealloc: true)
        do { try handle.write(contentsOf: data); try handle.synchronize(); try handle.close() }
        catch { try? handle.close(); try? FileManager.default.removeItem(at: url); throw error }
    }
    public static func write(_ data: Data, to url: URL) throws {
        let manager=FileManager.default
        let attributes=try? manager.attributesOfItem(atPath:url.path)
        if let attributes, attributes[.type] as? FileAttributeType != .typeRegular {
            throw BaelError.invalid("El destino no es un archivo normal. Elige otro archivo.")
        }
        // A user-selected file does not grant access to arbitrary sibling files.
        // Foundation supplies a private replacement directory on the same volume.
        let directory=try manager.url(for:.itemReplacementDirectory,in:.userDomainMask,appropriateFor:url,create:true)
        defer {try? manager.removeItem(at:directory)}
        let temporary=directory.appendingPathComponent(UUID().uuidString)
        try create(data,to:temporary)
        if attributes != nil {
            _ = try manager.replaceItemAt(url,withItemAt:temporary,options:.usingNewMetadataOnly)
        } else {
            try manager.moveItem(at:temporary,to:url)
        }
    }
}
