import Foundation
import Testing
import BaelCore
@testable import BaelFormats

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
        let workspace=Workspace();let opened=try await workspace.open(url)
        #expect(opened.requiresUpgrade)
        await #expect(throws:(any Error).self) {try await workspace.authorizeLegacyMigration(in:folder.deletingLastPathComponent())}
        try await workspace.authorizeLegacyMigration(in:folder)
        #expect(try VaultCipher.open(PrivateFiles.read(url,maximum:48_000_000),key:key).version == 1)
        var file=TreatmentFile();file.responsible="Responsable sintético";file.reviewAt=Date(timeIntervalSince1970:1)
        let migrated=try await workspace.updateTreatment(file)
        #expect(!migrated.requiresUpgrade)
        let backup=folder.appendingPathComponent("Copia.baelbackup")
        let recovery=try await workspace.backup(to:backup)
        #expect(try await workspace.management().artifacts.contains(where:{$0.kind == .backup}))
        let compatibility=try #require(await workspace.management().artifacts.first(where:{$0.kind == .compatibilityVault}))
        let previous=try VaultCipher.open(PrivateFiles.read(URL(fileURLWithPath:compatibility.path),maximum:48_000_000),key:key)
        #expect(previous.version == 1 && previous.management == nil)
        await workspace.lock();_ = try await workspace.open(url)
        #expect(try await workspace.restoreText(token,categories:[.person]).text == "Persona de prueba")
        let recovered=try await workspace.recover(backup,recovery:recovery,to:folder.appendingPathComponent("Recuperado.bael"))
        let recoveredID=try VaultCipher.id(in:PrivateFiles.read(recovered.url,maximum:48_000_000))
        defer {KeychainStore.delete(id:recoveredID)}
        #expect(try await workspace.management().treatment.responsible == "Responsable sintético")
        #expect(try await workspace.management().artifacts.isEmpty) // Cannot delete original project's files.
        #expect(try await workspace.restoreText(token,categories:[.person]).text == "Persona de prueba")
    }
    @Test func openingACompatibilityCopyCannotDeleteTheSharedKeyOfTheCurrentVault() async throws {
        let folder=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
        defer {try? FileManager.default.removeItem(at:folder)}
        var legacy=Vault(name:"Clave compartida sintética")
        let token=try TokenEngine.token(for:.text("Persona Sintética"),category:.person,scope:"text",vault:&legacy)
        legacy.version=1;legacy.management=nil
        let key=VaultCipher.key(),file=folder.appendingPathComponent("Actual.bael")
        try KeychainStore.save(key,id:legacy.id);defer {KeychainStore.delete(id:legacy.id)}
        try PrivateFiles.create(VaultCipher.seal(legacy,key:key),to:file)
        let primary=Workspace();_ = try await primary.open(file);_ = try await primary.updateTreatment(TreatmentFile())
        let copy=try #require(await primary.management().artifacts.first(where:{$0.kind == .compatibilityVault}))
        let previous=Workspace();_ = try await previous.open(URL(fileURLWithPath:copy.path))
        await #expect(throws:(any Error).self) {try await previous.previewDeletion(ids:[],includingVault:true,revokingSharedKey:true)}
        #expect(try KeychainStore.load(id:legacy.id) == key)
        let preview=try await primary.previewDeletion(ids:[copy.id],includingVault:false)
        let result=try await primary.delete(preview)
        #expect(result.complete && !result.keyRemoved && result.removed == [copy.id])
        #expect(try await primary.restoreText(token,categories:[.person]).text == "Persona Sintética")
    }
    @Test func deletingAConvertedCompatibilityCopyPreservesTheMainKeyUnlessGloballyRevoked() async throws {
        let folder=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
        defer {try? FileManager.default.removeItem(at:folder)}
        var legacy=Vault(name:"Copia convertida sintética")
        let token=try TokenEngine.token(for:.text("Persona Sintética"),category:.person,scope:"text",vault:&legacy)
        legacy.version=1;legacy.management=nil
        let key=VaultCipher.key(),file=folder.appendingPathComponent("Principal.bael")
        try KeychainStore.save(key,id:legacy.id);defer {KeychainStore.delete(id:legacy.id)}
        try PrivateFiles.create(VaultCipher.seal(legacy,key:key),to:file)
        let primary=Workspace();_ = try await primary.open(file);_ = try await primary.updateTreatment(TreatmentFile())
        let copy=try #require(await primary.management().artifacts.first(where:{$0.kind == .compatibilityVault}))
        let secondary=Workspace();_ = try await secondary.open(URL(fileURLWithPath:copy.path))
        #expect(try await secondary.restoreText(token,categories:[.person]).text == "Persona Sintética")
        await secondary.lock();let converted=try await secondary.open(URL(fileURLWithPath:copy.path));#expect(!converted.requiresUpgrade)
        let preview=try await secondary.previewDeletion(ids:[],includingVault:true)
        #expect(!preview.revokesSharedKey)
        let result=try await secondary.delete(preview)
        #expect(result.complete && result.vaultRemoved && !result.keyRemoved && !result.keyRevocationRequested)
        #expect(try KeychainStore.load(id:legacy.id) == key)
        #expect(try await primary.restoreText(token,categories:[.person]).text == "Persona Sintética")
        let revoked=try await primary.previewDeletion(ids:[],includingVault:true,revokingSharedKey:true)
        #expect(revoked.revokesSharedKey)
        let global=try await primary.delete(revoked)
        #expect(global.complete && global.keyRemoved && global.keyRevocationRequested)
    }
    @Test func relocatingALegacyVaultKeepsItsCompatibleCopyAndProducesAWritableModernSession() async throws {
        let folder=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
        defer {try? FileManager.default.removeItem(at:folder)}
        var legacy=Vault(name:"Traslado anterior sintético");legacy.version=1;legacy.management=nil
        let key=VaultCipher.key(),bytes=try VaultCipher.seal(legacy,key:key)
        try KeychainStore.save(key,id:legacy.id);defer {KeychainStore.delete(id:legacy.id)}
        let source=folder.appendingPathComponent("Anterior.bael"),destination=folder.appendingPathComponent("Nueva ubicación.bael")
        try PrivateFiles.create(bytes,to:source)
        let workspace=Workspace();_ = try await workspace.open(source)
        try await workspace.authorizeLegacyMigration(in:folder)
        let moved=try await workspace.relocate(to:destination)
        #expect(!moved.requiresUpgrade && !FileManager.default.fileExists(atPath:source.path))
        let copy=try #require(await workspace.management().artifacts.first(where:{$0.kind == .compatibilityVault}))
        #expect(try PrivateFiles.read(URL(fileURLWithPath:copy.path),maximum:48_000_000) == bytes)
        #expect(try VaultCipher.open(PrivateFiles.read(destination,maximum:48_000_000),key:key).version == 2)
        let protected=try await workspace.protectText("Traslado Ficticio",rules:[TextRule("Traslado Ficticio",.person)])
        #expect(try await workspace.restoreText(protected.text ?? "",categories:[.person]).text == "Traslado Ficticio")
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
        let preview=try await workspace.previewDeletion(ids:[first.id],includingVault:true,revokingSharedKey:true)
        try PrivateFiles.write(Data("cambio externo".utf8),to:output)
        let partial=try await workspace.delete(preview)
        #expect(!partial.complete && !partial.vaultRemoved && partial.failed.count == 1)
        #expect(FileManager.default.fileExists(atPath:url.path))
        #expect(try KeychainStore.load(id:id).count == 32)
        try await workspace.registerArtifact(output,kind:.restoredFile)
        let fresh=try #require(await workspace.management().artifacts.first)
        let next=try await workspace.previewDeletion(ids:[fresh.id],includingVault:true,revokingSharedKey:true)
        let done=try await workspace.delete(next)
        #expect(done.complete && done.vaultRemoved && done.keyRemoved)
        #expect(!FileManager.default.fileExists(atPath:output.path))
        #expect(throws:(any Error).self) {try KeychainStore.load(id:id)}
        #expect(String(decoding:try PrivateFiles.read(original,maximum:100),as:UTF8.self) == "original ficticio")
        let receipt=String(decoding:try done.receipt(),as:UTF8.self)
        #expect(!receipt.contains("original.txt") && !receipt.contains(folder.path))
    }
}

extension ProjectOperationsTests {
    @Test func backupRecoveryAcceptsOnlyItsOriginalManifestAndBlockedWordCannotEscape() async throws {
        let fixture=ReportBatchTests();let (vault,safe)=try fixture.fixture()
        let folder=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at:folder.appendingPathComponent("informes"),withIntermediateDirectories:true)
        defer {try? FileManager.default.removeItem(at:folder)}
        let key=VaultCipher.key(), url=folder.appendingPathComponent("Sintético.bael")
        try KeychainStore.save(key,id:vault.id);defer {KeychainStore.delete(id:vault.id)}
        try PrivateFiles.create(VaultCipher.seal(vault,key:key),to:url)
        let bytes=try fixture.word(fixture.paragraph([safe.rows[1][1].display,safe.rows[1][2].display,safe.rows[1][3].display].joined(separator:" ")))
        let reference=fixture.reference(bytes,safe:safe)
        try PrivateFiles.create(bytes,to:folder.appendingPathComponent(reference.file))
        let manifest=ReportManifest(version:1,vaultID:vault.id,reports:[reference])
        try PrivateFiles.create(JSONEncoder().encode(manifest),to:folder.appendingPathComponent("bael-manifest.json"))
        let workspace=Workspace();_ = try await workspace.open(url)
        let backup=folder.appendingPathComponent("Portátil.baelbackup")
        let recovery=try await workspace.backup(to:backup)
        let recovered=try await workspace.recover(backup,recovery:recovery,to:folder.appendingPathComponent("Recuperado.bael"))
        let recoveredID=try VaultCipher.id(in:PrivateFiles.read(recovered.url,maximum:48_000_000));defer {KeychainStore.delete(id:recoveredID)}
        let plan=try await workspace.reportPlan(in:folder)
        let source=try #require(plan.sources.first)
        let prepared=try await workspace.prepareReport(source,plan:plan,in:folder)
        #expect(prepared.word.body.contains("FICTICIO-A"))
        let match=try #require(await workspace.findData("FICTICIO-A").first)
        _ = try await workspace.applyDecision(.block,to:match,confirmingSharedUses:true)
        await #expect(throws:(any Error).self) {try await workspace.prepareReport(source,plan:plan,in:folder)}
        let alien=ReportManifest(version:1,vaultID:UUID(),reports:[reference])
        try PrivateFiles.write(JSONEncoder().encode(alien),to:folder.appendingPathComponent("bael-manifest.json"))
        await #expect(throws:(any Error).self) {try await workspace.reportPlan(in:folder)}
    }
    @Test func extractIsScopedAndBookkeepingFailureCannotLoseTheRecoveryKey() async throws {
        let folder=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
        defer {try? FileManager.default.removeItem(at:folder)}
        let workspace=Workspace(), url=folder.appendingPathComponent("Sintético.bael")
        _ = try await workspace.create(name:"Sintético",at:url)
        let id=try VaultCipher.id(in:PrivateFiles.read(url,maximum:48_000_000));defer {KeychainStore.delete(id:id)}
        let sheet=Sheet(name:"Datos",rows:[[.text("Nombre"),.text("RUT")],[.text("Persona A"),.text("FICTICIO-A")],[.text("Persona B"),.text("FICTICIO-B")]])
        let protected=try await workspace.protectSheet(sheet,rules:[ColumnRule(.tokenize,.person),ColumnRule(.tokenize,.rut)],date1904:false)
        let recordID=try #require(protected.sheet?.rows[1].first?.display)
        let match=try #require(await workspace.findData(recordID).first(where:{$0.id == recordID}))
        let output=folder.appendingPathComponent("Extracto.json")
        try await workspace.exportMatch(match,to:output)
        let extract=String(decoding:try PrivateFiles.read(output,maximum:100_000),as:UTF8.self)
        #expect(extract.contains("FICTICIO-A") && extract.contains("Persona A"))
        #expect(!extract.contains("FICTICIO-B") && !extract.contains("Persona B"))
        // External replacement invalidates the session after a backup file is created.
        try PrivateFiles.write(Data("archivo alterado sintético".utf8),to:url)
        let backup=folder.appendingPathComponent("Fallido.baelbackup")
        let delivery=try await workspace.portableBackup(to:backup)
        #expect(!delivery.inventoryUpdated)
        let recovered=try VaultCipher.open(PrivateFiles.read(backup,maximum:48_000_000),key:VaultCipher.recoveryKey(delivery.recoveryKey))
        #expect(try DataRights.matches("FICTICIO-A",in:recovered).count == 1)
    }
}

extension ProjectOperationsTests {
    @Test func removingInventoryReferencesNeverDeletesTheUnderlyingFile() async throws {
        let folder=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
        defer {try? FileManager.default.removeItem(at:folder)}
        let workspace=Workspace(),url=folder.appendingPathComponent("Sintético.bael"),output=folder.appendingPathComponent("Salida.txt")
        _ = try await workspace.create(name:"Sintético",at:url)
        let id=try VaultCipher.id(in:PrivateFiles.read(url,maximum:48_000_000));defer {KeychainStore.delete(id:id)}
        try await workspace.exportText("Salida ficticia",to:output)
        let reference=try #require(await workspace.management().artifacts.first)
        try await workspace.unlinkArtifacts([reference.id])
        #expect(try await workspace.management().artifacts.isEmpty)
        #expect(try await workspace.management().events.last?.action == .filesUnlinked)
        #expect(FileManager.default.fileExists(atPath:output.path))
    }
}
