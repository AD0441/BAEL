import Foundation
import Testing
import PDFKit
import BaelCore
@testable import BaelFormats
@testable import BaelApp

struct AIWordBatchTests {
    private func folder() throws -> URL {
        let url=FileManager.default.temporaryDirectory.appendingPathComponent("Bael-AI-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at:url,withIntermediateDirectories:true)
        return url
    }
    @Test func `restores arbitrary AI Word folders without RUT NRC period or manifest`() throws {
        let root=try folder(); defer { try? FileManager.default.removeItem(at:root) }
        let source=root.appendingPathComponent("AI/clients")
        try FileManager.default.createDirectory(at:source,withIntermediateDirectories:true)
        var vault=Vault(name:"TEST")
        let token=try TokenEngine.token(for:.text("Clara Ficticia"),category:.person,scope:"text",vault:&vault)
        let fixture=ReportBatchTests()
        let one=try fixture.word(fixture.paragraph(token),header:token,footer:"Ficticio")
        let two=try fixture.word("<w:p><w:r><w:t>\(token.prefix(14))</w:t></w:r><w:r><w:t>\(token.dropFirst(14))</w:t></w:r></w:p>")
        try one.write(to:source.appendingPathComponent(token+".docx"))
        try two.write(to:source.appendingPathComponent("segundo.docx"))
        try Data("Word lock".utf8).write(to:source.appendingPathComponent("~$segundo.docx"))
        try Data("ignored PDF".utf8).write(to:source.appendingPathComponent("segundo.pdf"))
        let parent=source.deletingLastPathComponent()
        let plan=try ReportBatch.plan(in:parent)
        #expect(plan.manifest == nil)
        #expect(plan.sources.count == 2)
        #expect(try ReportBatch.plan(in:parent).fingerprint == plan.fingerprint)
        let output=try ReportBatch.newOutput(in:root,source:parent)
        for item in plan.sources {
            let prepared=try ReportBatch.prepare(item,in:parent,vault:vault)
            #expect(prepared.word.unknown.isEmpty)
            #expect(prepared.word.body.contains("Clara Ficticia"))
            #expect(prepared.relativeOutput.hasPrefix("clients/"))
            let url=try ReportBatch.write(prepared,to:output)
            #expect(FileManager.default.fileExists(atPath:url.path))
        }
        #expect(try Data(contentsOf:source.appendingPathComponent(token+".docx")) == one)
    }
    @Test func `reports foreign tokens and refuses documents without tokens`() throws {
        let root=try folder();defer {try? FileManager.default.removeItem(at:root)}
        let source=root.appendingPathComponent("input")
        try FileManager.default.createDirectory(at:source,withIntermediateDirectories:true)
        let fixture=ReportBatchTests(), vault=Vault(name:"Otra bóveda")
        try fixture.word(fixture.paragraph("[[PER_00000000000000000000000000000000]]")).write(to:source.appendingPathComponent("foreign.docx"))
        try fixture.word(fixture.paragraph("Documento sin tokens")).write(to:source.appendingPathComponent("plain.docx"))
        let plan=try ReportBatch.plan(in:source)
        let output=try ReportBatch.newOutput(in:root,source:source)
        for item in plan.sources {
            let prepared=try ReportBatch.prepare(item,in:source,vault:vault)
            if item.file == "foreign.docx" { #expect(prepared.word.unknown.count == 1) }
            else { #expect(prepared.word.restored == 0) }
            #expect(throws:(any Error).self) {try ReportBatch.write(prepared,to:output)}
        }
        #expect(try FileManager.default.contentsOfDirectory(at:output,includingPropertiesForKeys:nil).isEmpty)
    }
    @Test func `detects a changed AI document and never falls back from an invalid manifest`() throws {
        let root=try folder();defer {try? FileManager.default.removeItem(at:root)}
        let file=root.appendingPathComponent("report.docx")
        let fixture=ReportBatchTests()
        try fixture.word(fixture.paragraph("Ficticio")).write(to:file)
        let initial=try ReportBatch.plan(in:root)
        try fixture.word(fixture.paragraph("Cambió")).write(to:file)
        #expect(try ReportBatch.plan(in:root).fingerprint != initial.fingerprint)
        #expect(throws:(any Error).self) {try ReportBatch.prepare(initial.sources[0],in:root,vault:Vault(name:"TEST"))}
        try Data("invalid manifest".utf8).write(to:root.appendingPathComponent("bael-manifest.json"))
        #expect(throws:(any Error).self) {try ReportBatch.plan(in:root)}
    }
    @Test func `requires Word files and refuses symbolic Word links`() throws {
        let root=try folder();defer {try? FileManager.default.removeItem(at:root)}
        try Data("PDF".utf8).write(to:root.appendingPathComponent("only.pdf"))
        #expect(throws:(any Error).self) {try ReportBatch.plan(in:root)}
        try FileManager.default.createSymbolicLink(at:root.appendingPathComponent("link.docx"),withDestinationURL:root.appendingPathComponent("only.pdf"))
        #expect(throws:(any Error).self) {try ReportBatch.plan(in:root)}
    }
    @Test func `does not bypass nested or broken manifest files`() throws {
        let root=try folder();defer {try? FileManager.default.removeItem(at:root)}
        let nested=root.appendingPathComponent("nested")
        try FileManager.default.createDirectory(at:nested,withIntermediateDirectories:true)
        try Data("manifest".utf8).write(to:nested.appendingPathComponent("bael-manifest.json"))
        #expect(throws:(any Error).self) {try ReportBatch.plan(in:root)}
        try FileManager.default.createSymbolicLink(at:root.appendingPathComponent("bael-manifest.json"),withDestinationURL:root.appendingPathComponent("missing.json"))
        #expect(throws:(any Error).self) {try ReportBatch.plan(in:root)}
    }

}

extension AIWordBatchTests {
    @MainActor @Test func generalCustomerWorkbookRestoresWordWithoutAcademicIdentifiersOrManifest() throws {
        let folder=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
        defer {try? FileManager.default.removeItem(at:folder)}
        let sheet=Sheet(name:"Clientes ficticios",rows:[[.text("Cliente"),.text("Contacto"),.text("Factura"),.text("Importe")],[.text("Clara Modelo"),.text("cliente@example.invalid"),.text("FACT-001"),.number("125000")]])
        let original=try XLSX.write(Workbook(sheets:[sheet]))
        let originalURL=folder.appendingPathComponent("Clientes-original.xlsx")
        try PrivateFiles.create(original,to:originalURL)
        let input=try XLSX.read(originalURL).sheets[0]
        var vault=Vault(name:"Proyecto general sintético")
        let protected=try TableEngine.protect(input,rules:[ColumnRule(.tokenize,.person),ColumnRule(.tokenize,.email),ColumnRule(.tokenize,.value),ColumnRule()],vault:&vault)
        let key=VaultCipher.key(), reopened=try VaultCipher.open(VaultCipher.seal(vault,key:key),key:key)
        let fixture=ReportBatchTests()
        let protectedURL=folder.appendingPathComponent("Clientes-protegido.xlsx")
        try PrivateFiles.create(XLSX.write(Workbook(sheets:[protected])),to:protectedURL)
        let shared=try XLSX.read(protectedURL).sheets[0]
        let body=fixture.paragraph("Cliente: \(shared.rows[1][1].display). Contacto: \(shared.rows[1][2].display). Factura: \(shared.rows[1][3].display). Importe: 125000.")
        let reports=folder.appendingPathComponent("Informes-tokenizados")
        try FileManager.default.createDirectory(at:reports,withIntermediateDirectories:true)
        try fixture.word(body).write(to:reports.appendingPathComponent("Resumen-cliente.docx"))
        let plan=try ReportBatch.plan(in:reports)
        #expect(plan.manifest == nil)
        let source=try #require(plan.sources.first)
        let restored=try ReportBatch.prepare(source,in:reports,vault:reopened)
        #expect(restored.word.body.contains("Clara Modelo"))
        #expect(restored.word.body.contains("cliente@example.invalid"))
        #expect(restored.word.body.contains("FACT-001"))
        #expect(restored.word.unknown.isEmpty)
        let output=try ReportBatch.newOutput(in:folder,source:reports)
        let word=try ReportBatch.write(restored,to:output)
        try ReportPDF.write(restored,docx:word)
        let pdf=try #require(PDFDocument(url:word.deletingPathExtension().appendingPathExtension("pdf")))
        #expect(pdf.string?.contains("Clara Modelo") == true)
        #expect(pdf.string?.contains("FACT-001") == true)
        #expect(try PrivateFiles.read(originalURL,maximum:16_000_000) == original)
    }
}
