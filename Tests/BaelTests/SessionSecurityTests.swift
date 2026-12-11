import Foundation
import Testing
import BaelCore
import BaelFormats
@testable import BaelApp

@MainActor struct SessionSecurityTests {
    private func idle(_ model: AppModel) async throws {
        while model.busy {try await Task.sleep(for:.milliseconds(10))}
    }
    private func prepared(_ model: AppModel) async throws -> (String,URL) {
        await model.prepareFixture()
        let fixture=try #require(model.summary?.url)
        let result=try await model.service.protectText("Clara Ficticia",rules:[TextRule("Clara Ficticia",.person)])
        model.input=try #require(result.text);model.page = .restore;model.kind = .text
        return (model.input,fixture)
    }
    @Test func `restoration requires a fresh authorization and returns originals only after approval`() async throws {
        var requests=0
        let model=AppModel(authorization:DeviceAuthorization(evaluator:{_ in requests += 1;return true}))
        let (_,file)=try await prepared(model);defer {try? FileManager.default.removeItem(at:file)}
        model.process();try await idle(model)
        #expect(requests == 1);#expect(model.outputText == "Clara Ficticia")
        model.process();try await idle(model)
        #expect(requests == 2)
        await model.service.lock()
    }
    @Test func `denied and cancelled authorization cannot leave an older restored preview`() async throws {
        for failure in [AuthorizationFailure.denied,.cancelled,.unavailable] {
            let model=AppModel(authorization:DeviceAuthorization(evaluator:{_ in throw failure}))
            let (_,file)=try await prepared(model);defer {try? FileManager.default.removeItem(at:file)}
            model.outputText="Old restored secret";model.reviewed=true
            model.process();try await idle(model)
            #expect(model.outputText == nil);#expect(!model.reviewed)
            #expect(model.unlocked)
            await model.service.lock()
        }
    }
    @Test func `late successful authorization after a lock cannot restore or reopen the session`() async throws {
        var continuation: CheckedContinuation<Bool,any Error>?
        let model=AppModel(authorization:DeviceAuthorization(evaluator:{_ in
            try await withCheckedThrowingContinuation {continuation=$0}
        }))
        let (_,file)=try await prepared(model);defer {try? FileManager.default.removeItem(at:file)}
        model.process()
        while continuation == nil {await Task.yield()}
        model.lock();continuation?.resume(returning:true)
        try await idle(model)
        #expect(!model.unlocked);#expect(model.outputText == nil);#expect(model.input.isEmpty)
        await #expect(throws:(any Error).self) {try await model.service.restoreText("text",categories:Set(TokenCategory.allCases))}
    }
    @Test func `changing input during authentication invalidates the pending restoration`() async throws {
        var continuation: CheckedContinuation<Bool,any Error>?
        let model=AppModel(authorization:DeviceAuthorization(evaluator:{_ in try await withCheckedThrowingContinuation {continuation=$0}}))
        let (_,file)=try await prepared(model);defer {try? FileManager.default.removeItem(at:file)}
        model.process();while continuation == nil {await Task.yield()}
        model.input="Different input";model.invalidate();continuation?.resume(returning:true)
        try await idle(model)
        #expect(model.outputText == nil);#expect(!model.unlocked)
    }
    @Test func `inactivity uses app activity and clears output at the deadline`() async throws {
        let suite="BaelIdleTest-\(UUID())", defaults=try #require(UserDefaults(suiteName:suite))
        defer {defaults.removePersistentDomain(forName:suite)}
        let security=SecurityPreferences(defaults:defaults),model=AppModel(security:security)
        await model.prepareFixture();model.outputText="Synthetic restored value";model.reviewed=true
        model.noteActivity(at:0);model.checkInactivity(at:299);#expect(model.unlocked)
        model.noteActivity(at:200);model.checkInactivity(at:499);#expect(model.unlocked)
        model.checkInactivity(at:500);#expect(!model.unlocked);#expect(model.outputText == nil)
        #expect(model.status.rendered(language:"es").contains("inactividad"))
        // A subsequent operation must wait for the actor lock, even when started immediately.
        model.run {model.summary=try await model.service.fixture()}
        try await idle(model)
        #expect(model.unlocked)
        _=try await model.service.restoreText("Synthetic",categories:[])
        await model.service.lock()
    }
    @Test func `a batch authorizes once and denied authorization creates no output`() async throws {
        for allowed in [false,true] {
            var requests=0
            let model=AppModel(authorization:DeviceAuthorization(evaluator:{_ in requests += 1;return allowed}))
            let (token,file)=try await prepared(model)
            let root=FileManager.default.temporaryDirectory.appendingPathComponent("BaelAuthorizedBatch-\(UUID())")
            let source=root.appendingPathComponent("source"),output=root.appendingPathComponent("output")
            try FileManager.default.createDirectory(at:source,withIntermediateDirectories:true)
            try FileManager.default.createDirectory(at:output,withIntermediateDirectories:true)
            defer {try? FileManager.default.removeItem(at:root);try? FileManager.default.removeItem(at:file)}
            let fixture=ReportBatchTests()
            for name in ["one.docx","two.docx"] {try fixture.word(fixture.paragraph(token)).write(to:source.appendingPathComponent(name))}
            model.reportFolder=source;model.reportPlan=try await model.service.reportPlan(in:source)
            model.reportConsent=true;model.reportPDF=false
            model.restoreReportBatch(to:output);try await idle(model)
            #expect(requests == 1)
            if allowed {#expect(model.reportResult?.restored == 2)}
            else {#expect(try FileManager.default.contentsOfDirectory(at:output,includingPropertiesForKeys:nil).isEmpty);#expect(model.reportResult == nil)}
            model.lock();#expect(model.reportResult == nil)
        }
    }
    @Test func `backup authorization protects both the encrypted file and its recovery key`() async throws {
        for allowed in [false,true] {
            let model=AppModel(authorization:DeviceAuthorization(evaluator:{_ in allowed}))
            let (_,file)=try await prepared(model)
            let output=FileManager.default.temporaryDirectory.appendingPathComponent("BaelAuthorizedBackup-\(UUID()).baelbackup")
            defer {try? FileManager.default.removeItem(at:file);try? FileManager.default.removeItem(at:output)}
            model.backupKey="Old synthetic key"
            model.createBackup(at:output);try await idle(model)
            #expect(FileManager.default.fileExists(atPath:output.path) == allowed)
            #expect((model.backupKey != nil) == allowed)
            model.lock();#expect(model.backupKey == nil)
        }
    }
    @Test func `security preferences validate and persist safe choices`() throws {
        let suite="BaelPreferencesTest-\(UUID())",defaults=try #require(UserDefaults(suiteName:suite))
        defer {defaults.removePersistentDomain(forName:suite)}
        defaults.set(-1,forKey:"idleLockMinutes")
        let settings=SecurityPreferences(defaults:defaults)
        #expect(settings.idleMinutes == 5);#expect(settings.reviewDays == 90)
        settings.setIdleMinutes(1);settings.setReviewDays(30);settings.setIdleMinutes(0)
        let loaded=SecurityPreferences(defaults:defaults)
        #expect(loaded.idleMinutes == 1);#expect(loaded.reviewDays == 30)
    }
    @Test func `unlocking updates last-opening metadata after the ordered actor lock`() async throws {
        let suite="BaelUnlockTest-\(UUID())",defaults=try #require(UserDefaults(suiteName:suite))
        defer {defaults.removePersistentDomain(forName:suite)}
        let folder=FileManager.default.temporaryDirectory.appendingPathComponent("BaelUnlock-\(UUID())")
        try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
        defer {try? FileManager.default.removeItem(at:folder)}
        let file=folder.appendingPathComponent("Synthetic.bael")
        let model=AppModel(locations:ProjectLocations(defaults:defaults,privateDirectory:folder),security:SecurityPreferences(defaults:defaults))
        _=try await model.service.create(name:"Synthetic",at:file)
        let keyID=try VaultCipher.id(in:Data(contentsOf:file));defer {KeychainStore.delete(id:keyID)}
        model.openProject(at:file);try await idle(model)
        let first=try #require(model.locations.recent.first?.id)
        model.lock();model.unlock();try await idle(model)
        #expect(model.unlocked);#expect(model.locations.recent.count == 1)
        #expect(model.locations.recent.first?.id != first)
        await model.service.lock()
    }
    @Test func `review and forgetting recents preserve the vault file`() throws {
        let suite="BaelHistoryTest-\(UUID())",defaults=try #require(UserDefaults(suiteName:suite))
        defer {defaults.removePersistentDomain(forName:suite)}
        let folder=FileManager.default.temporaryDirectory.appendingPathComponent("BaelHistory-\(UUID())")
        try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
        defer {try? FileManager.default.removeItem(at:folder)}
        let file=folder.appendingPathComponent("Synthetic.bael");let bytes=Data("Synthetic opaque bytes".utf8);try bytes.write(to:file)
        let now=Date(timeIntervalSince1970:2_000_000_000)
        let old=RecentVault(id:UUID(),path:file.path,bookmark:Data(),scoped:false,opened:now.addingTimeInterval(-100*86400),displayName:"Synthetic")
        let recent=RecentVault(id:UUID(),path:file.path+"2",bookmark:Data(),scoped:false,opened:now,displayName:"Recent")
        defaults.set(try JSONEncoder().encode([old,recent]),forKey:"recentVaultBookmarks")
        let locations=ProjectLocations(defaults:defaults,privateDirectory:folder)
        #expect(locations.projectsForReview(days:90,now:now).map(\.id) == [old.id])
        locations.forgetHistory();#expect(locations.recent.isEmpty)
        #expect(defaults.data(forKey:"recentVaultBookmarks") == nil)
        #expect(try Data(contentsOf:file) == bytes)
    }
}
