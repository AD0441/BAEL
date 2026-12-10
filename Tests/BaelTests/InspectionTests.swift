import Foundation
import CryptoKit
import Testing
import BaelCore
@testable import BaelFormats
@testable import BaelApp

struct InspectionTests {
    @Test func `rejects an unrecognized first column rather than silently skipping user data`() throws {
        let original=Sheet(name:"Synthetic",rows:[[.text("Contact")],[.text("clara@example.invalid")]])
        let rules=[ColumnRule(.keep)]
        #expect(throws:(any Error).self) { try ProtectionInspector.sheet(original:original,rules:rules,output:original) }
        #expect(throws:(any Error).self) { try ProtectionInspector.text(String(repeating:"x",count:4_000_001)) }
    }
    @Test func `counts every residual pattern and excludes complete tokens`() throws {
        let token="[[PER_0123456789ABCDEF0123456789ABCDEF]]"
        let inspection=try ProtectionInspector.text("\(token) clara@example.invalid clara@example.invalid 11.111.111-1 +56 9 1234 5678")
        #expect(inspection.tokenOccurrences == 1)
        #expect(inspection.findings.first { $0.category == .email }?.occurrences == 2)
        #expect(inspection.findings.first { $0.category == .rut }?.occurrences == 1)
        #expect(inspection.findings.first { $0.category == .phone }?.occurrences == 1)
        #expect(inspection.possibleIdentifiers == 4)
        #expect(try ProtectionInspector.text("Clara Ficticia 58 Rector").findings.isEmpty) // Not a name or indirect-identifier classifier.
    }
    @Test func `inspects complete output including retained headers and more than 500 repetitions`() throws {
        let inspection=try ProtectionInspector.text(String(repeating:"clara@example.invalid ",count:650))
        #expect(inspection.possibleIdentifiers == 650)
        var vault=Vault(name:"Synthetic")
        let original=Sheet(name:"Private title",rows:[ [.text("email@example.invalid"),.text("Nombre"),.text("Retirar")], [.text("Conservar"),.text("Clara Ficticia"),.text("retirado@example.invalid")], [.blank,.blank,.blank] ])
        let rules=[ColumnRule(.keep),ColumnRule(.tokenize,.person),ColumnRule(.remove,.email)]
        let output=try TableEngine.protect(original,rules:rules,vault:&vault)
        let report=try ProtectionInspector.sheet(original:original,rules:rules,output:output)
        #expect(report.records == 2)
        #expect(report.columns.map(\.nonemptyValues) == [1,1,1])
        #expect(report.tokenOccurrences == 1)
        #expect(report.removedValues == 1)
        #expect(report.possibleIdentifiers == 1) // Header is visible; removed email is not.
        #expect(report.inspectedValues == 6)
    }
    @Test func `inspected frozen bytes are saved and receipt contains only descriptive metadata`() async throws {
        let service=Workspace(), root=FileManager.default.temporaryDirectory.appendingPathComponent("Bael-inspection-\(UUID())")
        try FileManager.default.createDirectory(at:root,withIntermediateDirectories:true)
        let fixture=try await service.fixture()
        defer { try? FileManager.default.removeItem(at:root); try? FileManager.default.removeItem(at:fixture.url) }
        let result=try await service.protectText("Clara Ficticia 11.111.111-1",rules:[TextRule("Clara Ficticia",.person)])
        let target=root.appendingPathComponent("private-client.txt")
        let receipt=try await service.exportProtected(result.prepared,to:target,appVersion:"0.5.0")
        let data=try Data(contentsOf:target)
        #expect(data == Data(try #require(result.text).utf8))
        #expect(receipt.outputSHA256 == SHA256.hash(data:data).map {String(format:"%02x",$0)}.joined())
        #expect(receipt.delivery == .verifiedFile)
        #expect(receipt.inspection == result.prepared.inspection)
        let json=String(decoding:try receipt.encoded(),as:UTF8.self)
        for secret in ["Clara Ficticia","11.111.111-1","private-client",root.path,"[[PER_",fixture.name] { #expect(!json.contains(secret)) }
        let clipboard=result.prepared.receipt(delivery:.clipboardUTF8,appVersion:"0.5.0")
        #expect(clipboard.delivery == .clipboardUTF8)
        #expect(clipboard.outputSHA256 == receipt.outputSHA256)
        await service.lock()
    }
    @Test func `failed destination cannot return a completed receipt`() async throws {
        let service=Workspace(), fixture=try await service.fixture()
        defer {try? FileManager.default.removeItem(at:fixture.url)}
        let result=try await service.protectText("Clara Ficticia",rules:[TextRule("Clara Ficticia",.person)])
        let invalid=FileManager.default.temporaryDirectory.appendingPathComponent("Bael-missing-\(UUID())/no/file.txt")
        await #expect(throws:(any Error).self) { try await service.exportProtected(result.prepared,to:invalid,appVersion:"0.5.0") }
        await service.lock()
    }
    @Test func `XLSX receipt hashes the actual package and omits all original labels`() async throws {
        let service=Workspace(), fixture=try await service.fixture()
        let root=FileManager.default.temporaryDirectory.appendingPathComponent("Bael-xlsx-inspection-\(UUID())")
        try FileManager.default.createDirectory(at:root,withIntermediateDirectories:true)
        defer {try? FileManager.default.removeItem(at:root);try? FileManager.default.removeItem(at:fixture.url)}
        let sheet=Sheet(name:"Secret sheet",rows:[[.text("Private label")],[.text("Clara Ficticia")]])
        let result=try await service.protectSheet(sheet,rules:[ColumnRule(.tokenize,.person)],date1904:false)
        let target=root.appendingPathComponent("protected.xlsx")
        let receipt=try await service.exportProtected(result.prepared,to:target,appVersion:"0.5.0")
        #expect(receipt.inspection.format == .xlsx)
        #expect(try XLSX.read(target).sheets.first?.rows == result.sheet?.rows)
        #expect(receipt.outputSHA256 == SHA256.hash(data:try Data(contentsOf:target)).map{String(format:"%02x",$0)}.joined())
        let json=String(decoding:try receipt.encoded(),as:UTF8.self)
        #expect(!json.contains("Private label")); #expect(!json.contains("Clara Ficticia"))
        await service.lock()
    }
    @Test @MainActor func `input invalidation clears delivery evidence and blocks export`() throws {
        let model=AppModel(); model.page = .protect
        let prepared=ProtectedExport(bytes:Data("safe".utf8),inspection:try ProtectionInspector.text("safe"))
        model.outputText="safe";model.protectedExport=prepared;model.reviewed=true
        model.treatmentReceipt=prepared.receipt(delivery:.clipboardUTF8,appVersion:"0.5.0")
        #expect(model.canDeliver)
        model.invalidate()
        #expect(model.protectedExport == nil);#expect(model.treatmentReceipt == nil);#expect(!model.canDeliver)
        model.outputText="result";model.reviewed=true
        #expect(!model.canDeliver) // A preview alone is not a completed inspection.
    }
}
