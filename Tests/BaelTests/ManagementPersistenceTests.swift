import Foundation
import Testing
import BaelCore

struct ManagementPersistenceTests {
    @Test func legacyPayloadOpensWithoutInventingDeclarations() throws {
        let old = "{\"version\":1,\"id\":\"00000000-0000-4000-8000-000000000001\",\"name\":\"Proyecto sintético anterior\",\"mappings\":[],\"records\":[],\"batches\":[]}"
        var vault = try JSONDecoder().decode(Vault.self,from:Data(old.utf8))
        try vault.validate()
        #expect(vault.version == 1)
        #expect(vault.governance.treatment.createdAt == nil)
        #expect(!vault.governance.treatment.isComplete)
        let token = try TokenEngine.token(for:.text("Persona ficticia"),category:.person,scope:"text",vault:&vault)
        vault.governance.treatment.responsible="Responsable ficticio"
        let key=VaultCipher.key(), encrypted=try VaultCipher.seal(vault,key:key)
        #expect(!String(decoding:encrypted,as:UTF8.self).contains("Responsable ficticio"))
        let reopened=try VaultCipher.open(encrypted,key:key)
        #expect(reopened.version == 2)
        #expect(try TokenEngine.restore(token,vault:reopened).text == "Persona ficticia")
        #expect(reopened.governance.treatment.responsible == "Responsable ficticio")
    }
    @Test func oldPayloadVersionCannotSilentlyCarryNewControls() throws {
        var vault=Vault(name:"Sintético"); vault.governance.record(.blocked); vault.version=1
        #expect(throws:(any Error).self) { try vault.validate() }
    }
    @Test func retentionAndHistoryHaveExplicitBounds() throws {
        var project=ProjectManagement()
        project.treatment.reviewAt=Date(timeIntervalSince1970:100)
        #expect(project.treatment.needsReview(at:Date(timeIntervalSince1970:101)))
        #expect(!project.treatment.needsReview(at:Date(timeIntervalSince1970:99)))
        for _ in 0..<1005 {project.record(.restoredData,count:1)}
        #expect(project.events.count == 1000)
        try project.validate()
        project.treatment.purpose=String(repeating:"a",count:16_001)
        #expect(throws:(any Error).self) {try project.validate()}
    }
}
