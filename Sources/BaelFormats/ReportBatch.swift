import Foundation
import CryptoKit
import BaelCore

public enum ReportState: String, Codable, Sendable { case restored, unknown, invalid, pdfFailed, noTokens }
public struct ReportOutcome: Codable, Sendable, Identifiable {
    public var id: String
    public var file: String
    public var state: ReportState
    public var references: Int
    public var unknown: [String]
    public var message: String
    public var pdf: Bool
    public init(id:String,file:String,state:ReportState,references:Int,unknown:[String],message:String,pdf:Bool) {
        self.id=id; self.file=file; self.state=state; self.references=references; self.unknown=unknown; self.message=message; self.pdf=pdf
    }
}
public struct ReportBatchResult: Codable, Sendable {
    public var output: URL
    public var reports: [ReportOutcome]
    public var cancelled: Bool
    public init(output:URL,reports:[ReportOutcome],cancelled:Bool) { self.output=output; self.reports=reports; self.cancelled=cancelled }
    public var restored: Int { reports.filter { $0.state == .restored || $0.state == .pdfFailed }.count }
    public var unknown: Int { reports.reduce(0) { $0 + $1.unknown.count } }
    public var errors: Int { reports.filter { $0.state == .invalid || $0.state == .pdfFailed }.count }
}
public struct PreparedReport: Sendable {
    public let word: WordRestoration
    public let relativeOutput: String
}

public enum ReportBatch {
    public static func manifest(in folder: URL) throws -> ReportManifest {
        try Task.checkCancellation()
        let manifestURL = folder.appendingPathComponent("bael-manifest.json")
        guard FileManager.default.fileExists(atPath:manifestURL.path) else { throw BaelError.invalid("No se encontró bael-manifest.json. Elige la carpeta informes_docentes creada con el perfil Bael.") }
        let manifestValues = try manifestURL.resourceValues(forKeys:[.isSymbolicLinkKey,.isRegularFileKey])
        guard manifestValues.isSymbolicLink != true, manifestValues.isRegularFile == true else { throw BaelError.invalid("El lote contiene enlaces simbólicos.") }
        let data = try PrivateFiles.read(manifestURL,maximum:2_000_000)
        let manifest = try JSONDecoder().decode(ReportManifest.self,from:data)
        guard manifest.version == 1, !manifest.reports.isEmpty, manifest.reports.count <= 1000,
              Set(manifest.reports.map(\.id)).count == manifest.reports.count,
              Set(manifest.reports.map { $0.file.lowercased() }).count == manifest.reports.count else {
            throw BaelError.invalid("El manifiesto del lote es incompatible, está vacío o contiene duplicados.")
        }
        var compressedTotal = 0
        for report in manifest.reports {
            guard UUID(uuidString:report.id) != nil, report.sha256.range(of:#"^[a-f0-9]{64}$"#,options:.regularExpression) != nil,
                  TokenEngine.isToken(report.rut), TokenEngine.isToken(report.person),
                  !report.nrc.isEmpty, report.nrc.count <= 1000, report.nrc.allSatisfy(TokenEngine.isToken),
                  report.period.range(of:#"^[0-9]{6}$"#,options:.regularExpression) != nil else {
                throw BaelError.invalid("El manifiesto contiene una identidad o periodo no válido.")
            }
            let item = try sourceURL(report.file,in:folder)
            compressedTotal += (try? item.resourceValues(forKeys:[.fileSizeKey]).fileSize) ?? 0
            guard compressedTotal <= 256_000_000 else { throw BaelError.invalid("El lote supera 256 MB de Word comprimidos. Divide la carpeta.") }
        }
        return manifest
    }
    static func sourceURL(_ relative: String,in folder: URL) throws -> URL {
        let components = relative.split(separator:"/",omittingEmptySubsequences:false)
        guard relative.utf8.count <= 800, !relative.hasPrefix("/"), !relative.contains("\\"), !relative.contains(":"),
              components.count <= 12, components.allSatisfy({ !$0.isEmpty && $0 != "." && $0 != ".." }),
              relative.lowercased().hasSuffix(".docx") else { throw BaelError.invalid("El manifiesto contiene una ruta de archivo insegura.") }
        let base = folder.resolvingSymlinksInPath().standardizedFileURL
        var item = base
        for component in components {
            item.appendPathComponent(String(component))
            let values = try? item.resourceValues(forKeys:[.isSymbolicLinkKey])
            guard values?.isSymbolicLink != true else { throw BaelError.invalid("El lote contiene enlaces simbólicos.") }
        }
        guard item.resolvingSymlinksInPath().path.hasPrefix(base.path + "/") else { throw BaelError.invalid("El archivo está fuera de la carpeta elegida.") }
        if FileManager.default.fileExists(atPath:item.path) {
            let values = try item.resourceValues(forKeys:[.isRegularFileKey,.fileSizeKey])
            guard values.isRegularFile == true, (values.fileSize ?? 16_000_001) <= 16_000_000 else { throw BaelError.invalid("El archivo Word no es regular o supera 16 MB.") }
        }
        return item
    }
    public static func prepare(_ report: ReportReference,in folder: URL,vault: Vault) throws -> PreparedReport {
        let bytes = try PrivateFiles.read(sourceURL(report.file,in:folder),maximum:16_000_000)
        guard SHA256.hash(data:bytes).map({String(format:"%02x",$0)}).joined() == report.sha256 else {
            throw BaelError.invalid("El Word cambió después de generar el manifiesto. Vuelve a generar el lote.")
        }
        try vault.validate()
        let map = Dictionary(uniqueKeysWithValues:vault.mappings.map { ($0.id,$0) })
        guard map[report.rut]?.category == .rut, map[report.person]?.category == .person else {
            throw BaelError.invalid("La identidad declarada no pertenece a esta bóveda.")
        }
        let matchingRecords = vault.records.filter { record in
            let tokens = Set(record.emitted.values.map(\.display))
            return tokens.contains(report.rut) && tokens.contains(report.person)
        }
        guard !matchingRecords.isEmpty, report.nrc.allSatisfy({ token in matchingRecords.contains { $0.emitted.values.contains(.text(token)) } }) else {
            throw BaelError.invalid("El docente, RUT y NRC del manifiesto no corresponden a los mismos registros.")
        }
        let safe = try DOCX.restore(bytes,using:ContentRestorer(vault:vault,categories:[]))
        let identity = try NSRegularExpression(pattern:#"\[\[(PER|RUT)_[A-F0-9]{32}\]\]"#)
        let tokens = Set(identity.matches(in:safe.body,range:NSRange(safe.body.startIndex...,in:safe.body)).map { (safe.body as NSString).substring(with:$0.range) })
        guard tokens.contains(report.rut), tokens.contains(report.person),
              tokens.filter({$0.hasPrefix("[[RUT_")}) == [report.rut],
              report.nrc.allSatisfy({safe.body.contains($0)}) else {
            throw BaelError.invalid("La identidad o los NRC del Word no coinciden con su manifiesto.")
        }
        guard tokens.filter({ map[$0]?.scope == map[report.person]?.scope }) == [report.person] else {
            throw BaelError.invalid("La identidad o los NRC del Word no coinciden con su manifiesto.")
        }
        let result = try DOCX.restore(bytes,using:ContentRestorer(vault:vault,categories:Set(TokenCategory.allCases)))
        let originalName = map[report.person]?.original.display ?? "Informe"
        let stem = String(VaultFileNames.fileName(for:originalName).dropLast(5))
        let subfolder = (report.file as NSString).deletingLastPathComponent
        // Keep opaque folder names and a UUID suffix; homonyms cannot overwrite each other.
        let file = "Informe_\(stem)_\(report.period)_\(report.id).docx"
        return PreparedReport(word:result,relativeOutput:subfolder.isEmpty ? file : subfolder + "/" + file)
    }
    public static func newOutput(in parent: URL,source: URL) throws -> URL {
        try Task.checkCancellation()
        let parentPath = parent.resolvingSymlinksInPath().standardizedFileURL.path
        let sourcePath = source.resolvingSymlinksInPath().standardizedFileURL.path
        guard parentPath != sourcePath, !parentPath.hasPrefix(sourcePath + "/") else {
            throw BaelError.invalid("Elige una carpeta de salida fuera de la carpeta de entrada.")
        }
        let output = parent.appendingPathComponent("Bael-restaurado-\(UUID().uuidString)",isDirectory:true)
        try FileManager.default.createDirectory(at:output,withIntermediateDirectories:false,attributes:[.posixPermissions:0o700])
        return output
    }
    public static func write(_ report: PreparedReport,to output: URL) throws -> URL {
        guard report.word.unknown.isEmpty else { throw BaelError.invalid("El Word contiene referencias sin correspondencia y no se exportará.") }
        guard report.word.restored > 0 else { throw BaelError.invalid("Word sin exportar: no contiene tokens Bael que se puedan restaurar.") }
        try Task.checkCancellation()
        let destination = output.appendingPathComponent(report.relativeOutput)
        try FileManager.default.createDirectory(at:destination.deletingLastPathComponent(),withIntermediateDirectories:true,attributes:[.posixPermissions:0o700])
        try PrivateFiles.create(report.word.data,to:destination)
        return destination
    }
    public static func saveSummary(_ result: ReportBatchResult) throws {
        let encoder = JSONEncoder(); encoder.outputFormatting = [.prettyPrinted,.sortedKeys]
        try PrivateFiles.create(encoder.encode(result),to:result.output.appendingPathComponent("bael-summary.json"))
    }
}
