import Foundation
import CryptoKit
import BaelCore

/// Frozen inspected bytes. Only successful protection creates this value.
public struct ProtectedExport: Sendable {
    public let inspection: ProtectionInspection
    let bytes: Data
    init(bytes: Data, inspection: ProtectionInspection) { self.bytes=bytes; self.inspection=inspection }
    public func receipt(delivery: TreatmentReceipt.Delivery, appVersion: String) -> TreatmentReceipt {
        TreatmentReceipt(inspection:inspection,delivery:delivery,appVersion:appVersion,bytes:bytes)
    }
}

/// A descriptive, unsigned record. No originals, paths, filenames or keys.
public struct TreatmentReceipt: Codable, Equatable, Sendable {
    public enum Delivery: String, Codable, Sendable { case verifiedFile, clipboardUTF8 }
    public let schemaVersion: Int
    public let appVersion: String
    public let deliveredAt: Date
    public let delivery: Delivery
    public let inspection: ProtectionInspection
    public let outputBytes: Int
    public let outputSHA256: String
    public let method: String
    public let processing: String
    public let userReviewed: Bool
    public let assurance: String
    public let detectionScope: [String]
    init(inspection: ProtectionInspection, delivery: Delivery, appVersion: String, bytes: Data) {
        schemaVersion=1; self.inspection=inspection; self.delivery=delivery; self.appVersion=appVersion
        deliveredAt=Date(); outputBytes=bytes.count
        outputSHA256=SHA256.hash(data:bytes).map { String(format:"%02x",$0) }.joined()
        method="reversible_pseudonymization"; processing="local"; userReviewed=true
        assurance="unsigned_technical_record_not_anonymity_or_legal_certification"
        detectionScope=["email_pattern","formatted_chilean_rut_pattern","chilean_mobile_pattern","no_names_sensitive_data_or_indirect_identifier_classification"]
    }
    public func encoded() throws -> Data {
        let encoder=JSONEncoder(); encoder.outputFormatting=[.prettyPrinted,.sortedKeys]; encoder.dateEncodingStrategy = .iso8601
        return try encoder.encode(self)
    }
}

extension Workspace {
    public func exportProtected(_ prepared: ProtectedExport, to url: URL, appVersion: String) throws -> TreatmentReceipt {
        try Task.checkCancellation()
        try PrivateFiles.write(prepared.bytes,to:url)
        let written=try PrivateFiles.read(url,maximum:prepared.bytes.count)
        guard written == prepared.bytes else { throw BaelError.invalid("No se pudo verificar el archivo guardado. Vuelve a guardar el resultado.") }
        try Task.checkCancellation()
        try registerArtifact(url,kind:.protectedFile)
        return prepared.receipt(delivery:.verifiedFile,appVersion:appVersion)
    }
    public func exportReceipt(_ receipt: TreatmentReceipt, to url: URL) throws {
        try Task.checkCancellation()
        try PrivateFiles.write(receipt.encoded(),to:url)
        try registerArtifact(url,kind:.technicalRecord)
    }
}
