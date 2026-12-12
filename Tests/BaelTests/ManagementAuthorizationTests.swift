import Foundation
import Testing
import BaelCore
import BaelFormats
@testable import BaelApp

@MainActor struct ManagementAuthorizationTests {
    @Test(arguments:[false,true]) func decisionsRequireFreshAuthorization(_ allowed: Bool) async throws {
        var requests=0
        let model=AppModel(authorization:DeviceAuthorization(evaluator:{_ in requests += 1;return allowed}))
        let folder=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
        defer {try? FileManager.default.removeItem(at:folder)}
        let url=folder.appendingPathComponent("Sintético.bael")
        model.summary=try await model.service.create(name:"Sintético",at:url)
        let id=try VaultCipher.id(in:PrivateFiles.read(url,maximum:48_000_000))
        defer {KeychainStore.delete(id:id)}
        _ = try await model.service.protectText("Persona ficticia",rules:[TextRule("Persona ficticia",.person)])
        let match=try #require(await model.service.findData("Persona ficticia").first)
        if allowed {
            _ = try await model.applyConfirmedDecision(.correct("Persona corregida"),to:match,confirmingSharedUses:false,expectedRevision:model.revision)
            #expect(try await model.service.findData("Persona corregida").count == 1)
        } else {
            await #expect(throws:(any Error).self) {_ = try await model.applyConfirmedDecision(.suppress,to:match,confirmingSharedUses:false,expectedRevision:model.revision)}
            #expect(try await model.service.findData("Persona ficticia").count == 1)
        }
        #expect(requests == 1)
    }
    @Test func deniedOrLateAuthorizationCannotDeleteVaultOrKey() async throws {
        var continuation: CheckedContinuation<Bool,any Error>?
        let model=AppModel(authorization:DeviceAuthorization(evaluator:{_ in try await withCheckedThrowingContinuation {continuation=$0}}))
        let folder=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
        defer {try? FileManager.default.removeItem(at:folder)}
        let url=folder.appendingPathComponent("Sintético.bael")
        model.summary=try await model.service.create(name:"Sintético",at:url)
        let id=try VaultCipher.id(in:PrivateFiles.read(url,maximum:48_000_000))
        defer {KeychainStore.delete(id:id)}
        let preview=try await model.service.previewDeletion(ids:[],includingVault:true,revokingSharedKey:true)
        let revision=model.revision
        let operation=Task {try await model.performConfirmedDeletion(preview,expectedRevision:revision)}
        while continuation == nil {await Task.yield()}
        model.lock();continuation?.resume(returning:true)
        await #expect(throws:(any Error).self) {try await operation.value}
        #expect(FileManager.default.fileExists(atPath:url.path))
        #expect(try KeychainStore.load(id:id).count == 32)
    }
}

extension ManagementAuthorizationTests {
    @Test(arguments:[AuthorizationFailure.denied,.cancelled,.unavailable])
    func refusedDeletionLeavesTheFileAndKeyAvailable(_ failure: AuthorizationFailure) async throws {
        let model=AppModel(authorization:DeviceAuthorization(evaluator:{_ in throw failure}))
        let folder=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
        defer {try? FileManager.default.removeItem(at:folder)}
        let url=folder.appendingPathComponent("Sintético.bael")
        model.summary=try await model.service.create(name:"Sintético",at:url)
        let id=try VaultCipher.id(in:PrivateFiles.read(url,maximum:48_000_000));defer {KeychainStore.delete(id:id)}
        let preview=try await model.service.previewDeletion(ids:[],includingVault:true,revokingSharedKey:true)
        await #expect(throws:(any Error).self) {try await model.performConfirmedDeletion(preview,expectedRevision:model.revision)}
        #expect(FileManager.default.fileExists(atPath:url.path))
        #expect(try KeychainStore.load(id:id).count == 32)
    }
}
