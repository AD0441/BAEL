import Foundation
import Testing
import BaelCore
import BaelFormats
@testable import BaelApp

@MainActor struct LegacyOpeningTests {
    @Test func unlockingAnUnconvertedVaultRequestsItsParentAgainBeforeWriting() async throws {
        let folder=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
        defer {try? FileManager.default.removeItem(at:folder)}
        var legacy=Vault(name:"Desbloqueo anterior sintético");legacy.version=1;legacy.management=nil
        let key=VaultCipher.key();try KeychainStore.save(key,id:legacy.id);defer {KeychainStore.delete(id:legacy.id)}
        let file=folder.appendingPathComponent("Anterior.bael");try PrivateFiles.create(VaultCipher.seal(legacy,key:key),to:file)
        let suite="BaelLegacyUnlock-"+UUID().uuidString,defaults=try #require(UserDefaults(suiteName:suite))
        defer {defaults.removePersistentDomain(forName:suite)}
        var requests=0
        let model=AppModel(locations:ProjectLocations(defaults:defaults),legacyFolderPicker:{_ in requests += 1;return folder})
        model.openProject(at:file);while model.busy {try await Task.sleep(for:.milliseconds(10))}
        #expect(requests == 1 && model.summary?.requiresUpgrade == true)
        model.lock();model.unlock();while model.busy {try await Task.sleep(for:.milliseconds(10))}
        #expect(requests == 2 && model.unlocked)
        _ = try await model.service.protectText("Persona Sintética",rules:[TextRule("Persona Sintética",.person)])
        #expect(try await model.service.management().artifacts.contains(where:{$0.kind == .compatibilityVault}))
    }
    @Test func cancelledOrMismatchedFolderClosesTheNewSessionAndClearsOldPreparedData() async throws {
        for cancel in [true,false] {
            let folder=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
            try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
            defer {try? FileManager.default.removeItem(at:folder)}
            var legacy=Vault(name:"Anterior sintético")
            legacy.version=1;legacy.management=nil
            let key=VaultCipher.key(),bytes=try VaultCipher.seal(legacy,key:key)
            try KeychainStore.save(key,id:legacy.id)
            defer {KeychainStore.delete(id:legacy.id)}
            let file=folder.appendingPathComponent("Anterior.bael")
            try PrivateFiles.create(bytes,to:file)
            let suite="BaelLegacyOpeningTest-"+UUID().uuidString
            let defaults=try #require(UserDefaults(suiteName:suite))
            defer {defaults.removePersistentDomain(forName:suite)}
            let model=AppModel(locations:ProjectLocations(defaults:defaults),legacyFolderPicker:{_ in cancel ? nil : folder.deletingLastPathComponent()})
            let previous=folder.appendingPathComponent("Otro proyecto.bael")
            model.summary=ProjectSummary(name:"Otro proyecto sintético",mappings:0,records:0,url:previous)
            model.lockedURL=previous;model.input="Entrada anterior sintética";model.outputText="Salida anterior sintética";model.reviewed=true
            model.openProject(at:file)
            while model.busy {try await Task.sleep(for:.milliseconds(10))}
            #expect(model.summary == nil && model.lockedURL == nil)
            #expect(model.input.isEmpty && model.outputText == nil && !model.reviewed)
            #expect(model.page == .vault)
            #expect(cancel ? model.error == nil : model.error != nil)
            await #expect(throws:(any Error).self) {try await model.service.management()}
            #expect(try PrivateFiles.read(file,maximum:48_000_000) == bytes)
        }
    }
}
