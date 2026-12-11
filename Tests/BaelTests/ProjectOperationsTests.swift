import Foundation
import Testing
import BaelCore
import BaelFormats

struct ProjectOperationsTests {
    @Test func realLegacyProjectMigratesAndRecoversItsManagement() async throws {
        let folder=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
        defer {try? FileManager.default.removeItem(at:folder)}
        var legacy=Vault(name:"Sintético anterior")
        let token=try TokenEngine.token(for:.text("Persona de prueba"),category:.person,scope:"text",vault:&legacy)
        legacy.version=1;legacy.management=nil
        let key=VaultCipher.key(), url=folder.appendingPathComponent("Anterior.bael")
        try KeychainStore.save(key,id:legacy.id)
        defer {KeychainStore.delete(id:legacy.id)}
        try PrivateFiles.create(VaultCipher.seal(legacy,key:key),to:url)
        let workspace=Workspace();_ = try await workspace.open(url)
        var file=TreatmentFile();file.responsible="Responsable sintético";file.reviewAt=Date(timeIntervalSince1970:1)
        _ = try await workspace.updateTreatment(file)
        let backup=folder.appendingPathComponent("Copia.baelbackup")
        let recovery=try await workspace.backup(to:backup)
        #expect(try await workspace.management().artifacts.count == 1)
        await workspace.lock();_ = try await workspace.open(url)
        #expect(try await workspace.restoreText(token,categories:[.person]).text == "Persona de prueba")
        let recovered=try await workspace.recover(backup,recovery:recovery,to:folder.appendingPathComponent("Recuperado.bael"))
        let recoveredID=try VaultCipher.id(in:PrivateFiles.read(recovered.url,maximum:48_000_000))
        defer {KeychainStore.delete(id:recoveredID)}
        #expect(try await workspace.management().treatment.responsible == "Responsable sintético")
        #expect(try await workspace.management().artifacts.isEmpty) // Cannot delete original project's files.
        #expect(try await workspace.restoreText(token,categories:[.person]).text == "Persona de prueba")
    }
    @Test func changedOutputPreventsProjectDeletionAndSuccessfulRetryRemovesItsKey() async throws {
        let folder=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
        defer {try? FileManager.default.removeItem(at:folder)}
        let workspace=Workspace(), url=folder.appendingPathComponent("Prueba.bael")
        _ = try await workspace.create(name:"Proyecto sintético",at:url)
        let id=try VaultCipher.id(in:PrivateFiles.read(url,maximum:48_000_000))
        defer {KeychainStore.delete(id:id)}
        let original=folder.appendingPathComponent("original.txt"), output=folder.appendingPathComponent("salida.txt")
        try PrivateFiles.create(Data("original ficticio".utf8),to:original)
        try await workspace.exportText("salida ficticia",to:output)
        let first=try #require(await workspace.management().artifacts.first)
        let preview=try await workspace.previewDeletion(ids:[first.id],includingVault:true)
        try PrivateFiles.write(Data("cambio externo".utf8),to:output)
        let partial=try await workspace.delete(preview)
        #expect(!partial.complete && !partial.vaultRemoved && partial.failed.count == 1)
        #expect(FileManager.default.fileExists(atPath:url.path))
        #expect(try KeychainStore.load(id:id).count == 32)
        try await workspace.registerArtifact(output,kind:.restoredFile)
        let fresh=try #require(await workspace.management().artifacts.first)
        let next=try await workspace.previewDeletion(ids:[fresh.id],includingVault:true)
        let done=try await workspace.delete(next)
        #expect(done.complete && done.vaultRemoved && done.keyRemoved)
        #expect(!FileManager.default.fileExists(atPath:output.path))
        #expect(throws:(any Error).self) {try KeychainStore.load(id:id)}
        #expect(String(decoding:try PrivateFiles.read(original,maximum:100),as:UTF8.self) == "original ficticio")
        let receipt=String(decoding:try done.receipt(),as:UTF8.self)
        #expect(!receipt.contains("original.txt") && !receipt.contains(folder.path))
    }
}
