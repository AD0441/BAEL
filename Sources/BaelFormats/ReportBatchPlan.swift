import Foundation
import CryptoKit
import BaelCore

public struct WordReportSource: Codable, Equatable, Sendable, Identifiable {
    public let id: String
    public let file: String
    public let sha256: String?
    public init(id:String,file:String,sha256:String?) { self.id=id; self.file=file; self.sha256=sha256 }
}

/// A local snapshot, created by Bael. External AIs do not need to supply metadata.
public struct ReportBatchPlan: Sendable {
    public let sources: [WordReportSource]
    public let manifest: ReportManifest?
    public let fingerprint: String
    public init(manifest:ReportManifest) throws {
        try self.init(sources:manifest.reports.map { WordReportSource(id:$0.id,file:$0.file,sha256:$0.sha256) },manifest:manifest)
    }
    public init(sources:[WordReportSource]) throws { try self.init(sources:sources,manifest:nil) }
    init(sources:[WordReportSource],manifest:ReportManifest?) throws {
        struct Snapshot: Encodable { let sources:[WordReportSource]; let manifest:ReportManifest? }
        self.sources=sources; self.manifest=manifest
        let encoder=JSONEncoder(); encoder.outputFormatting = [.sortedKeys]
        fingerprint=SHA256.hash(data:try encoder.encode(Snapshot(sources:sources,manifest:manifest))).map {String(format:"%02x",$0)}.joined()
    }
}

extension ReportBatch {
    public static func plan(in folder:URL) throws -> ReportBatchPlan {
        let manifestURL=folder.appendingPathComponent("bael-manifest.json")
        if FileManager.default.fileExists(atPath:manifestURL.path) || (try? manifestURL.resourceValues(forKeys:[.isSymbolicLinkKey]).isSymbolicLink) == true {
            // A present but invalid manifest must never silently bypass its declared checks.
            return try ReportBatchPlan(manifest:manifest(in:folder))
        }
        let base=folder.resolvingSymlinksInPath().standardizedFileURL
        let keys:Set<URLResourceKey>=[.isDirectoryKey,.isRegularFileKey,.isSymbolicLinkKey,.isPackageKey,.fileSizeKey]
        var pending=[(url:base,relative:"",depth:0)], sources=[WordReportSource](), visited=0, total=0
        while let directory=pending.popLast() {
            try Task.checkCancellation()
            for item in try FileManager.default.contentsOfDirectory(at:directory.url,includingPropertiesForKeys:Array(keys),options:.skipsHiddenFiles) {
                try Task.checkCancellation(); visited += 1
                guard visited <= 10_000 else { throw BaelError.invalid("La carpeta contiene demasiados archivos. Elige una carpeta más específica con los informes Word.") }
                if item.lastPathComponent == "bael-manifest.json" { throw BaelError.invalid("Hay un lote con manifiesto en una subcarpeta. Elige esa subcarpeta para conservar sus comprobaciones.") }
                let values=try item.resourceValues(forKeys:keys)
                let relative=directory.relative.isEmpty ? item.lastPathComponent : directory.relative+"/"+item.lastPathComponent
                if values.isSymbolicLink == true {
                    if item.pathExtension.lowercased()=="docx" { throw BaelError.invalid("El lote contiene enlaces simbólicos.") }
                    continue
                }
                if values.isDirectory == true {
                    if values.isPackage == true { continue }
                    let depth=directory.depth+1
                    guard depth < 12 else { throw BaelError.invalid("La carpeta contiene demasiados niveles. Elige una carpeta más específica con los informes Word.") }
                    pending.append((url:item,relative:relative,depth:depth)); continue
                }
                guard item.pathExtension.lowercased()=="docx", !item.lastPathComponent.hasPrefix("~$") else { continue }
                guard sources.count < 1000 else { throw BaelError.invalid("El lote supera 1.000 Word. Divide la carpeta.") }
                let declaredSize=max(0,values.fileSize ?? 0)
                total += declaredSize
                guard total <= 256_000_000 else { throw BaelError.invalid("El lote supera 256 MB de Word comprimidos. Divide la carpeta.") }
                let bytes=try? PrivateFiles.read(sourceURL(relative,in:base),maximum:16_000_000)
                if let bytes, bytes.count > declaredSize {
                    total += bytes.count-declaredSize
                    guard total <= 256_000_000 else { throw BaelError.invalid("El lote supera 256 MB de Word comprimidos. Divide la carpeta.") }
                }
                // Unreadable documents stay visible and fail individually before any export.
                let digest=bytes.map { SHA256.hash(data:$0).map {String(format:"%02x",$0)}.joined() }
                sources.append(WordReportSource(id:relative,file:relative,sha256:digest))
            }
        }
        guard !sources.isEmpty else { throw BaelError.invalid("Elige una carpeta con archivos Word (.docx). Los PDF se generan después de restaurar los Word.") }
        return try ReportBatchPlan(sources:sources.sorted { $0.file < $1.file })
    }

    public static func prepare(_ source:WordReportSource,in folder:URL,vault:Vault) throws -> PreparedReport {
        guard let digest=source.sha256 else { throw BaelError.invalid("No se pudo leer este Word al elegir la carpeta. Revisa sus permisos y vuelve a elegir el lote.") }
        let bytes=try PrivateFiles.read(sourceURL(source.file,in:folder),maximum:16_000_000)
        guard SHA256.hash(data:bytes).map({String(format:"%02x",$0)}).joined()==digest else {
            throw BaelError.invalid("El Word cambió después de elegir la carpeta. Vuelve a elegir el lote.")
        }
        let restorer=try ContentRestorer(vault:vault,categories:Set(TokenCategory.allCases))
        let word=try DOCX.restore(bytes,using:restorer)
        let stem=((source.file as NSString).lastPathComponent as NSString).deletingPathExtension
        let name=try restorer.restore(stem)
        let safeName=String(VaultFileNames.fileName(for:name.text).dropLast(5)).replacingOccurrences(of:"\\",with:"-")
        let suffix=SHA256.hash(data:Data(source.file.utf8)).prefix(8).map {String(format:"%02x",$0)}.joined()
        let parent=(source.file as NSString).deletingLastPathComponent
        let filename="\(safeName)_restaurado-\(suffix).docx"
        let result=WordRestoration(data:word.data,restored:word.restored+name.restored,unknown:Array(Set(word.unknown+name.unknown)).sorted(),body:word.body,headers:word.headers,footers:word.footers,pdfNeedsFullConverter:word.pdfNeedsFullConverter)
        return PreparedReport(word:result,relativeOutput:parent.isEmpty ? filename : parent+"/"+filename)
    }
}
