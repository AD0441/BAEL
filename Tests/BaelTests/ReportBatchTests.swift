import Foundation
import Testing
import CryptoKit
import ZIPFoundation
import BaelCore
@testable import BaelFormats
@testable import BaelApp
import AppKit
import PDFKit

struct ReportBatchTests {
    func fixture() throws -> (Vault,Sheet) {
        var vault = Vault(name:"Lote sintético")
        let sheet = Sheet(name:"Encuesta",rows:[
            [.text("Rut Docente"),.text("Nombre Docente"),.text("NRC"),.text("Periodo")],
            [.text("FICTICIO-A"),.text("Álex Ejemplo"),.text("SINT-101"),.number("202620")],
            [.text("FICTICIO-A"),.text("Álex Ejemplo"),.text("SINT-102"),.number("202620")],
            [.text("FICTICIO-B"),.text("Álex Ejemplo"),.text("SINT-201"),.number("202620")]
        ])
        let safe = try TableEngine.protect(sheet,rules:[ColumnRule(.tokenize,.rut),ColumnRule(.tokenize,.person),ColumnRule(.tokenize,.value),ColumnRule()],vault:&vault)
        return (vault,safe)
    }
    func package(_ parts: [String:String]) throws -> Data {
        let archive = try Archive(accessMode:.create)
        for (path,value) in parts {
            let data = Data(value.utf8)
            try archive.addEntry(with:path,type:.file,uncompressedSize:Int64(data.count),compressionMethod:.deflate) { position,size in data.subdata(in:Int(position)..<Int(position)+size) }
        }
        return try #require(archive.data)
    }
    func word(_ content:String,header:String = "",footer:String = "",extra:[String:String] = [:]) throws -> Data {
        var parts = extra
        let ns = "http://schemas.openxmlformats.org/wordprocessingml/2006/main"
        parts["[Content_Types].xml"] = "<Types xmlns=\"http://schemas.openxmlformats.org/package/2006/content-types\"/>"
        parts["word/document.xml"] = "<w:document xmlns:w=\"\(ns)\"><w:body>\(content)</w:body></w:document>"
        parts["word/header1.xml"] = "<w:hdr xmlns:w=\"\(ns)\"><w:p><w:r><w:t>\(header)</w:t></w:r></w:p></w:hdr>"
        parts["word/footer1.xml"] = "<w:ftr xmlns:w=\"\(ns)\"><w:p><w:r><w:t>\(footer)</w:t></w:r></w:p></w:ftr>"
        return try package(parts)
    }
    func paragraph(_ text:String) -> String { "<w:p><w:r><w:t>\(text)</w:t></w:r></w:p>" }
    func reference(_ bytes:Data,safe:Sheet) -> ReportReference {
        ReportReference(id:UUID().uuidString,file:"informes/uno.docx",sha256:SHA256.hash(data:bytes).map {String(format:"%02x",$0)}.joined(),person:safe.rows[1][2].display,rut:safe.rows[1][1].display,nrc:[safe.rows[1][3].display],period:"202620")
    }
    @Test func `restores split runs tables headers and footers without replacing styles`() throws {
        let (vault,safe) = try fixture(), token = safe.rows[1][2].display
        let half = token.index(token.startIndex,offsetBy:17)
        let body = "<w:p><w:r><w:rPr><w:b/></w:rPr><w:t>\(token[..<half])</w:t></w:r><w:r><w:t>\(token[half...])</w:t></w:r></w:p><w:tbl><w:tr><w:tc>\(paragraph(safe.rows[1][1].display))</w:tc></w:tr></w:tbl>"
        let bytes = try word(body,header:token,footer:safe.rows[1][3].display)
        let result = try DOCX.restore(bytes,using:ContentRestorer(vault:vault,categories:Set(TokenCategory.allCases)))
        #expect(result.restored == 4)
        #expect(result.unknown.isEmpty)
        #expect(result.body.contains("Álex Ejemplo"))
        #expect(result.body.contains("FICTICIO-A"))
        #expect(result.headers == "Álex Ejemplo")
        #expect(result.footers == "SINT-101")
        let archive = try Archive(data:result.data,accessMode:.read)
        var xml = Data()
        _ = try archive.extract(try #require(archive["word/document.xml"])) { xml.append($0) }
        #expect(String(decoding:xml,as:UTF8.self).contains("w:b"))
    }
    @Test func `unknown and incomplete references are reported`() throws {
        let (vault,_) = try fixture()
        let bytes = try word(paragraph("[[RUT_00000000000000000000000000000000]]") + paragraph("[[PER_broken"))
        let result = try DOCX.restore(bytes,using:ContentRestorer(vault:vault,categories:Set(TokenCategory.allCases)))
        #expect(result.unknown.count == 2)
    }
    @Test func `rejects external links entity declarations and macro packages`() throws {
        let (vault,_) = try fixture(), restorer = try ContentRestorer(vault:vault,categories:Set(TokenCategory.allCases))
        let external = try word(paragraph("Ficticio"),extra:["word/_rels/document.xml.rels":"<Relationships><Relationship TargetMode=\"External\" Target=\"https://example.invalid\"/></Relationships>"])
        #expect(throws:(any Error).self) { try DOCX.restore(external,using:restorer) }
        let entity = try word(paragraph("Ficticio"),extra:["customXml/item.xml":"<!DOCTYPE x [<!ENTITY x SYSTEM 'file:///etc/passwd'>]><x>&x;</x>"])
        #expect(throws:(any Error).self) { try DOCX.restore(entity,using:restorer) }
        let macro = try word(paragraph("Ficticio"),extra:["word/vbaProject.bin":"not executable"])
        #expect(throws:(any Error).self) { try DOCX.restore(macro,using:restorer) }
    }
    @Test func `validates identity hashes and avoids source overwrite`() throws {
        let (vault,safe) = try fixture()
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at:root) }
        let source = root.appendingPathComponent("source")
        try FileManager.default.createDirectory(at:source.appendingPathComponent("informes"),withIntermediateDirectories:true)
        let bytes = try word(paragraph(safe.rows[1][1].display + " " + safe.rows[1][2].display + " " + safe.rows[1][3].display))
        let ref = reference(bytes,safe:safe)
        try bytes.write(to:source.appendingPathComponent(ref.file))
        let prepared = try ReportBatch.prepare(ref,in:source,vault:vault)
        let output = try ReportBatch.newOutput(in:root,source:source)
        let destination = try ReportBatch.write(prepared,to:output)
        #expect(destination.lastPathComponent.contains("Álex Ejemplo"))
        #expect(throws:(any Error).self) { try ReportBatch.write(prepared,to:output) }
        #expect(throws:(any Error).self) { try ReportBatch.newOutput(in:source,source:source) }
        #expect(try Data(contentsOf:source.appendingPathComponent(ref.file)) == bytes)
        try Data("changed".utf8).write(to:source.appendingPathComponent(ref.file))
        #expect(throws:(any Error).self) { try ReportBatch.prepare(ref,in:source,vault:vault) }
    }
    @Test func `rejects swapped teachers and foreign vaults`() throws {
        let (vault,safe) = try fixture()
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at:folder) }
        try FileManager.default.createDirectory(at:folder.appendingPathComponent("informes"),withIntermediateDirectories:true)
        let bytes = try word(paragraph(safe.rows[3][1].display + safe.rows[1][2].display + safe.rows[3][3].display))
        let ref = reference(bytes,safe:safe)
        try bytes.write(to:folder.appendingPathComponent(ref.file))
        #expect(throws:(any Error).self) { try ReportBatch.prepare(ref,in:folder,vault:vault) }
        #expect(throws:(any Error).self) { try ReportBatch.prepare(ref,in:folder,vault:Vault(name:"Otra")) }
    }
    @Test func `unknown tokens block export and cancellation prevents a new output folder`() async throws {
        let (vault,safe) = try fixture()
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at:root) }
        let source = root.appendingPathComponent("source")
        try FileManager.default.createDirectory(at:source.appendingPathComponent("informes"),withIntermediateDirectories:true)
        let bytes = try word(paragraph(safe.rows[1][1].display + safe.rows[1][2].display + safe.rows[1][3].display + "[[TXT_00000000000000000000000000000000]]"))
        let ref = reference(bytes,safe:safe)
        try bytes.write(to:source.appendingPathComponent(ref.file))
        let prepared = try ReportBatch.prepare(ref,in:source,vault:vault)
        #expect(prepared.word.unknown.count == 1)
        let output = try ReportBatch.newOutput(in:root,source:source)
        #expect(throws:(any Error).self) { try ReportBatch.write(prepared,to:output) }
        #expect(try FileManager.default.contentsOfDirectory(at:output,includingPropertiesForKeys:nil).isEmpty)
        let cancelled = Task {
            try? await Task.sleep(for:.seconds(1))
            return try ReportBatch.newOutput(in:root,source:source)
        }
        cancelled.cancel()
        await #expect(throws:CancellationError.self) { try await cancelled.value }
    }
    @Test func `manifest rejects traversal and symbolic links`() throws {
        let (vault,safe) = try fixture()
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at:root) }
        try FileManager.default.createDirectory(at:root,withIntermediateDirectories:true)
        let bytes = try word(paragraph("Ficticio")), ref = reference(bytes,safe:safe)
        let unsafe = ReportReference(id:ref.id,file:"../outside.docx",sha256:ref.sha256,person:ref.person,rut:ref.rut,nrc:ref.nrc,period:ref.period)
        try JSONEncoder().encode(ReportManifest(version:1,vaultID:vault.id,reports:[unsafe])).write(to:root.appendingPathComponent("bael-manifest.json"))
        #expect(throws:(any Error).self) { try ReportBatch.manifest(in:root) }
        try FileManager.default.createDirectory(at:root.appendingPathComponent("informes"),withIntermediateDirectories:true)
        try bytes.write(to:root.appendingPathComponent("actual.docx"))
        try FileManager.default.createSymbolicLink(at:root.appendingPathComponent(ref.file),withDestinationURL:root.appendingPathComponent("actual.docx"))
        try JSONEncoder().encode(ReportManifest(version:1,vaultID:vault.id,reports:[ref])).write(to:root.appendingPathComponent("bael-manifest.json"))
        #expect(throws:(any Error).self) { try ReportBatch.manifest(in:root) }
    }
    @Test func `profile exports schema aliases and no original cell identities`() throws {
        let (vault,safe) = try fixture()
        let data = try JSONEncoder().encode(ReportProfile(vault:vault,sheet:safe))
        let text = String(decoding:data,as:UTF8.self)
        #expect(text.contains("Campo 1"))
        #expect(text.contains("FICTICIO-A") == false)
        #expect(text.contains("Álex Ejemplo") == false)
        #expect(text.contains("SINT-101") == false)
    }
}

@MainActor struct TeacherReportEndToEndTests {
    @Test(.enabled(if:ProcessInfo.processInfo.environment["BAEL_E2E_PYTHON"] != nil),.timeLimit(.minutes(2)))
    func `original Excel through existing teacher generator to restored Word and PDF`() throws {
        let env = ProcessInfo.processInfo.environment
        let python = try #require(env["BAEL_E2E_PYTHON"]), generator = try #require(env["BAEL_E2E_GENERATOR"])
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("Bael-E2E-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at:root,withIntermediateDirectories:true)
        defer { try? FileManager.default.removeItem(at:root) }
        let headers = ["Periodo","Rut Docente","Nombre Docente","Campus","Unidad","NRC","Nombre Curso","Código Pregunta","Cantidad Eval. 1","Cantidad Eval. 2","Cantidad Eval. 3","Cantidad Eval. 4","Cantidad Eval. 5","Cantidad Total Respuestas","Inscritos","N°Encuestas"]
        var rows = [headers.map(Cell.text)]
        for teacher in 1...2 {
            for nrc in 1...2 {
                for question in 1...7 {
                    rows.append([.number("202620"),.text("FICTICIO-\(teacher)"),.text("Álex Ejemplo"),.text("Campus Sintético"),.text("Unidad Sintética"),.text("SINT-\(teacher)-\(nrc)"),.text("Curso Sintético \(nrc)"),.text("P\(question)"),.number("0"),.number("1"),.number("1"),.number("3"),.number("5"),.number("10"),.number("12"),.number("10")])
                }
            }
        }
        let original = Sheet(name:"Datos",rows:rows)
        let originalBytes = try XLSX.write(Workbook(sheets:[original]))
        let originalURL = root.appendingPathComponent("original.xlsx")
        try originalBytes.write(to:originalURL)
        var vault = Vault(name:"Encuesta sintética")
        var rules = headers.map { _ in ColumnRule() }
        rules[1] = ColumnRule(.tokenize,.rut); rules[2] = ColumnRule(.tokenize,.person); rules[5] = ColumnRule(.tokenize,.value)
        let safe = try TableEngine.protect(original,rules:rules,vault:&vault)
        let protected = root.appendingPathComponent("protected.xlsx"), profile = root.appendingPathComponent("bael-profile.json")
        try XLSX.write(Workbook(sheets:[safe])).write(to:protected)
        try JSONEncoder().encode(ReportProfile(vault:vault,sheet:safe)).write(to:profile)
        let process = Process(), log = root.appendingPathComponent("generator.log")
        FileManager.default.createFile(atPath:log.path,contents:nil)
        let handle = try FileHandle(forWritingTo:log); defer { try? handle.close() }
        process.executableURL = URL(fileURLWithPath:python)
        process.arguments = [generator,"--input",protected.path,"--sheet",safe.name,"--bael-profile",profile.path,"--output",root.appendingPathComponent("generated").path,"--signature-name","Dirección Ficticia","--signature-role","Dirección"]
        process.standardOutput = handle; process.standardError = handle
        try process.run(); process.waitUntilExit()
        let generatorLog = String(decoding:try Data(contentsOf:log),as:UTF8.self)
        try #require(process.terminationStatus == 0, "\(generatorLog)")
        let source = root.appendingPathComponent("generated/informes_docentes")
        let manifest = try ReportBatch.manifest(in:source)
        #expect(manifest.reports.count == 2) // homonyms remain distinct by RUT.
        #expect(manifest.vaultID == vault.id)
        let output = try ReportBatch.newOutput(in:root,source:source)
        _ = NSApplication.shared
        for report in manifest.reports {
            let prepared = try ReportBatch.prepare(report,in:source,vault:vault)
            #expect(prepared.word.unknown.isEmpty)
            #expect(prepared.word.body.contains("Álex Ejemplo"))
            #expect(prepared.word.body.contains("[[") == false)
            #expect(prepared.word.body.contains("70,0")) // (8 promoters - 1 detractor) / 10
            let destination = try ReportBatch.write(prepared,to:output)
            let pictures = try DOCXPictures.read(prepared.word.data)
            #expect(pictures.count == 2)

            try ReportPDF.write(prepared,docx:destination)
            let pdf = try #require(PDFDocument(url:destination.deletingPathExtension().appendingPathExtension("pdf")))
            #expect(pdf.pageCount >= 1)
            let text = (pdf.string ?? "").precomposedStringWithCanonicalMapping
            #expect(text.contains("Álex Ejemplo"))
            #expect(text.contains("FICTICIO-"))
            #expect(text.contains("Dirección Ficticia"))
            #expect(text.contains("Propuesta de mejora"))
            #expect(text.contains("[[") == false)
            let retainedInput = try Data(contentsOf:source.appendingPathComponent(report.file))
            #expect(SHA256.hash(data:retainedInput).map {String(format:"%02x",$0)}.joined() == report.sha256)
        }
        // Simulate an external AI returning only Word files, with no Bael manifest.
        try FileManager.default.removeItem(at:source.appendingPathComponent("bael-manifest.json"))
        let general = try ReportBatch.plan(in:source)
        #expect(general.manifest == nil)
        #expect(general.sources.count == 2)
        let generalOutput = try ReportBatch.newOutput(in:root,source:source)
        for file in general.sources {
            let prepared = try ReportBatch.prepare(file,in:source,vault:vault)
            #expect(prepared.word.unknown.isEmpty)
            #expect(prepared.word.body.contains("[[") == false)
            let destination = try ReportBatch.write(prepared,to:generalOutput)
            try ReportPDF.write(prepared,docx:destination)
            let document = try #require(PDFDocument(url:destination.deletingPathExtension().appendingPathExtension("pdf")))
            #expect(document.string?.precomposedStringWithCanonicalMapping.contains("Álex Ejemplo") == true)
        }
        #expect(try Data(contentsOf:originalURL) == originalBytes)
        if let evidence = env["BAEL_E2E_EVIDENCE"] {
            let folder = URL(fileURLWithPath:evidence)
            try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
            try FileManager.default.copyItem(at:output,to:folder.appendingPathComponent("synthetic-restored"))
            try FileManager.default.copyItem(at:source,to:folder.appendingPathComponent("source"))
            try JSONEncoder().encode(manifest).write(to:folder.appendingPathComponent("teacher-manifest.synthetic.json"))
            try JSONEncoder().encode(vault).write(to:folder.appendingPathComponent("vault.synthetic.json"))
            try Data("{\"teachers\":2,\"reports\":2,\"pdf\":2,\"homonymsSeparated\":true,\"originalUnchanged\":true}".utf8).write(to:folder.appendingPathComponent("batch-e2e.json"))
        }
    }
}
