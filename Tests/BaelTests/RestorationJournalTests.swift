import Foundation
import Darwin
import Testing
import BaelCore
import BaelFormats

struct RestorationJournalTests {
    @Test func aValidFullLegacyVaultStillRestoresTextAndTablesWithoutChangingItsBytes() async throws {
        let folder=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
        defer {try? FileManager.default.removeItem(at:folder)}
        var vault=Vault(name:"Límite anterior sintético")
        let original=Sheet(name:"Prueba",rows:[[.text("Nombre")],[.text("Persona Sintética")]])
        let safe=try TableEngine.protect(original,rules:[ColumnRule(.tokenize,.person)],vault:&vault)
        let filler=try TokenEngine.token(for:.text("Relleno"),category:.value,scope:"text",vault:&vault)
        let index=try #require(vault.mappings.firstIndex(where:{$0.id == filler}))
        vault.version=1;vault.management=nil
        // Find the largest valid fixture without duplicating the storage-budget formula.
        var low=0,high=6_000_000
        while low+1<high {
            let middle=(low+high)/2;vault.mappings[index].original = .text(String(repeating:"X",count:middle))
            if (try? vault.validate()) != nil {low=middle} else {high=middle}
        }
        vault.mappings[index].original = .text(String(repeating:"X",count:low));try vault.validate()
        let key=VaultCipher.key(),bytes=try VaultCipher.seal(vault,key:key)
        try KeychainStore.save(key,id:vault.id);defer {KeychainStore.delete(id:vault.id)}
        let file=folder.appendingPathComponent("Anterior.bael");try PrivateFiles.create(bytes,to:file)
        let workspace=Workspace();_ = try await workspace.open(file)
        let text=try await workspace.restoreText(safe.rows[1][1].display,categories:[.person])
        #expect(text.text == "Persona Sintética" && !text.historyRecorded)
        let table=try await workspace.restoreSheet(safe,categories:[.person],date1904:false)
        #expect(table.sheet.rows == original.rows && !table.historyRecorded)
        #expect(try PrivateFiles.read(file,maximum:48_000_000) == bytes)
        #expect(try FileManager.default.contentsOfDirectory(at:folder,includingPropertiesForKeys:nil).count == 1)
    }
    @Test(.enabled(if:getuid() != 0)) func readOnlyStorageDoesNotPreventRestorationButExternalChangesStillDo() async throws {
        let folder=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
        defer {try? FileManager.default.setAttributes([.posixPermissions:0o700],ofItemAtPath:folder.path);try? FileManager.default.removeItem(at:folder)}
        let workspace=Workspace(),file=folder.appendingPathComponent("Proyecto.bael")
        _ = try await workspace.create(name:"Lectura sintética",at:file)
        let id=try VaultCipher.id(in:PrivateFiles.read(file,maximum:48_000_000));defer {KeychainStore.delete(id:id)}
        let safe=try await workspace.protectText("Persona Sintética",rules:[TextRule("Persona Sintética",.person)])
        let bytes=try PrivateFiles.read(file,maximum:48_000_000)
        try FileManager.default.setAttributes([.posixPermissions:0o500],ofItemAtPath:folder.path)
        let restored=try await workspace.restoreText(safe.text ?? "",categories:[.person])
        #expect(restored.text == "Persona Sintética" && !restored.historyRecorded)
        #expect(try PrivateFiles.read(file,maximum:48_000_000) == bytes)
        try FileManager.default.setAttributes([.posixPermissions:0o700],ofItemAtPath:folder.path)
        try PrivateFiles.write(Data("Cambio externo sintético".utf8),to:file)
        await #expect(throws:(any Error).self) {try await workspace.restoreText(safe.text ?? "",categories:[.person])}
    }
}
