import Foundation
import Testing
import BaelCore
@testable import BaelFormats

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
