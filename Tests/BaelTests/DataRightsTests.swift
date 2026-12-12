import Foundation
import Testing
import BaelCore
import BaelFormats

struct DataRightsTests {
    func fixture() throws -> (Vault,Sheet) {
        var vault=Vault(name:"Encuesta sintética")
        let sheet=Sheet(name:"Datos",rows:[[.text("Nombre"),.text("RUT"),.text("Nota")],[.text("Persona Ejemplo"),.text("FICTICIO-A"),.number("5")],[.text("Persona Ejemplo"),.text("FICTICIO-B"),.number("6")]])
        let safe=try TableEngine.protect(sheet,rules:[ColumnRule(.tokenize,.person),ColumnRule(.tokenize,.rut),ColumnRule(.remove,.value)],vault:&vault)
        return (vault,safe)
    }
    @Test func blankTokenizedCellsDoNotLinkIndependentRecords() throws {
        var vault=Vault(name:"Vacíos sintéticos")
        let original=Sheet(name:"Datos",rows:[[.text("Nombre"),.text("Dato opcional"),.text("Retirado")],[.text("Persona Uno"),.blank,.text("Campo A")],[.text("Persona Dos"),.blank,.text("Campo B")]])
        let safe=try TableEngine.protect(original,rules:[ColumnRule(.tokenize,.person),ColumnRule(.tokenize,.value),ColumnRule(.remove,.value)],vault:&vault)
        let id=try #require(vault.records.first?.id)
        let match=try #require(DataRights.matches(id,in:vault).first(where:{if case .record=$0.target {return true};return false}))
        #expect(!match.shared && match.recordIDs == [id])
        try DataRights.apply(.block,to:match,vault:&vault)
        #expect(vault.governance.blockedRecords == [id])
        let other=Sheet(name:safe.name,rows:[safe.rows[0],safe.rows[2]])
        #expect(try TableEngine.restore(other,vault:vault).sheet.rows == [original.rows[0],original.rows[2]])
        let fresh=try #require(DataRights.matches(id,in:vault).first(where:{if case .record=$0.target {return true};return false}))
        try DataRights.apply(.suppress,to:fresh,vault:&vault)
        #expect(vault.records.count == 1)
        #expect(try TableEngine.restore(other,vault:vault).sheet.rows == [original.rows[0],original.rows[2]])
    }
    @Test func suppressingASharedFieldDoesNotPreventLaterBlockingOneRecord() throws {
        var (vault,_)=try fixture()
        let name=try #require(DataRights.matches("Persona Ejemplo",in:vault).first)
        try DataRights.apply(.suppress,to:name,confirmingSharedUses:true,vault:&vault)
        let id=try #require(vault.records.first?.id)
        let record=try #require(DataRights.matches(id,in:vault).first(where:{if case .record=$0.target {return true};return false}))
        #expect(!record.shared)
        try DataRights.apply(.block,to:record,vault:&vault)
        #expect(vault.governance.blockedRecords == [id])
        #expect(vault.governance.blockedTokens.isDisjoint(with:vault.governance.revokedTokens))
    }
    @Test func sharedNamesRequireExplicitScopeAndDoNotMergePeople() throws {
        var (vault,safe)=try fixture()
        let match=try #require(DataRights.matches("Persona Ejemplo",in:vault).first)
        #expect(match.recordIDs.count == 2)
        #expect(throws:(any Error).self) {try DataRights.apply(.correct("Persona corregida"),to:match,vault:&vault)}
        #expect(try TableEngine.restore(safe,vault:vault).sheet.rows[1][0] == .text("Persona Ejemplo"))
        try DataRights.apply(.block,to:match,confirmingSharedUses:true,vault:&vault)
        #expect(throws:(any Error).self) {try TableEngine.restore(safe,vault:vault)}
        #expect(throws:(any Error).self) {try TokenEngine.restore(match.id,vault:vault)}
        let fresh=try #require(DataRights.matches(match.id,in:vault).first)
        try DataRights.apply(.unblock,to:fresh,confirmingSharedUses:true,vault:&vault)
        #expect(try TableEngine.restore(safe,vault:vault).sheet.rows.count == 3)
    }
    @Test func correctionAndSuppressionPreserveOtherIdentifiersAndPersist() throws {
        var (vault,safe)=try fixture()
        let match=try #require(DataRights.matches("FICTICIO-A",in:vault).first)
        try DataRights.apply(.correct("FICTICIO-C"),to:match,vault:&vault)
        let reopened=try VaultCipher.open(VaultCipher.seal(vault,key:Data(repeating:7,count:32)),key:Data(repeating:7,count:32))
        let restored=try TableEngine.restore(safe,vault:reopened).sheet
        #expect(restored.rows[1][1] == .text("FICTICIO-C"))
        #expect(restored.rows[2][1] == .text("FICTICIO-B"))
        #expect(throws:(any Error).self) {try DataRights.apply(.suppress,to:match,vault:&vault)} // stale preview
        let fresh=try #require(DataRights.matches("FICTICIO-C",in:vault).first)
        try DataRights.apply(.suppress,to:fresh,vault:&vault)
        #expect(throws:(any Error).self) {try TokenEngine.restore(fresh.id,vault:vault)}
        #expect(try DataRights.matches("FICTICIO-B",in:vault).count == 1)
        #expect(!String(decoding:try JSONEncoder().encode(vault.governance.events),as:UTF8.self).contains("FICTICIO"))
    }
    @Test func removingOneStoredFieldDoesNotDeleteTheRecordOrSharedName() throws {
        var (vault,safe)=try fixture()
        let match=try #require(DataRights.matches("5",in:vault).first)
        try DataRights.apply(.suppress,to:match,vault:&vault)
        let output=try TableEngine.restore(safe,vault:vault).sheet
        #expect(output.rows[1][2] == .blank)
        #expect(output.rows[2][2] == .number("6"))
        #expect(vault.records.count == 2)
    }
}

extension DataRightsTests {
    @Test func blockedReferencesAlsoPreventWordRestoration() throws {
        var (vault,_)=try fixture()
        let match=try #require(DataRights.matches("FICTICIO-A",in:vault).first)
        try DataRights.apply(.block,to:match,vault:&vault)
        let fixture=ReportBatchTests()
        let bytes=try fixture.word(fixture.paragraph(match.id))
        #expect(throws:(any Error).self) {try BaelFormats.DOCX.restore(bytes,using:ContentRestorer(vault:vault,categories:Set(TokenCategory.allCases)))}
        let rowID=vault.records[0].id
        let record=try #require(DataRights.matches(rowID,in:vault).first(where:{$0.id == rowID}))
        #expect(throws:(any Error).self) {try DataRights.apply(.suppress,to:record,confirmingSharedUses:true,vault:&vault)}
        #expect(vault.records.count == 2)
    }
}
