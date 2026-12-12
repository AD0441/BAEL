#if DEBUG
import AppKit
import UniformTypeIdentifiers
import BaelCore
import BaelFormats

/// Synthetic native-grant check. Never accepts a user vault, records a key, or replaces system authorization.
enum NativeClosureCheck {
    private static let defaults=UserDefaults(suiteName:"BaelNativeClosure")!
    private static var directory: URL {
        FileManager.default.urls(for:.applicationSupportDirectory,in:.userDomainMask)[0].appendingPathComponent("Bael/Validation/native-closure")
    }
    private static func report(_ phase:String,_ step:String,_ checks:[String:Bool],error:Error? = nil) {
        try? FileManager.default.createDirectory(at:directory,withIntermediateDirectories:true)
        var value:[String:Any]=["phase":phase,"step":step,"checks":checks,"synthetic":true,"credentialsRecorded":false]
        if let error {let e=error as NSError;value["errorDomain"]=e.domain;value["errorCode"]=e.code;if let known=error as? BaelError {value["failureReason"]=L10n.text(known.message)}}
        try? JSONSerialization.data(withJSONObject:value,options:[.prettyPrinted,.sortedKeys]).write(to:directory.appendingPathComponent(phase+".json"))
    }
    private static func require(_ condition:Bool) throws {
        guard condition else {throw BaelError.invalid("La comprobación sintética no pasó.")}
    }
    private static func temporaryPath(_ url:URL) -> String {
        let path=url.standardizedFileURL.path
        // Powerbox may return /tmp for our known /private/tmp synthetic directory.
        return path.hasPrefix("/tmp/") ? "/private"+path : path
    }
    private static func save(_ root:URL,_ name:String) throws -> URL {
        let expected=root.appendingPathComponent(name)
        let panel=NSSavePanel();panel.title="Bael · comprobación con datos ficticios"
        panel.directoryURL=root;panel.nameFieldStringValue=name;panel.isExtensionHidden=false
        panel.allowedContentTypes=[UTType(filenameExtension:expected.pathExtension) ?? .data]
        guard panel.runModal() == .OK, let url=panel.url else {throw CancellationError()}
        try require(temporaryPath(url) == temporaryPath(expected) && !FileManager.default.fileExists(atPath:url.path))
        return url
    }
    private static func wait(_ model:AppModel) async throws {
        for _ in 0..<1800 {
            if !model.busy {if let error=model.error {throw BaelError.invalid(error)};return}
            try await Task.sleep(for:.milliseconds(100))
        }
        model.cancel();throw CancellationError()
    }
    static func run(_ model:AppModel,phase:String) async {
        var checks:[String:Bool]=[:],step="starting"
        report(phase,step,checks)
        do {
            let path=ProcessInfo.processInfo.arguments.first(where:{$0.hasPrefix("--native-folder=")}).map{String($0.dropFirst("--native-folder=".count))} ?? defaults.string(forKey:"root") ?? ""
            let root=URL(fileURLWithPath:path,isDirectory:true)
            try require(root.deletingLastPathComponent().path == "/private/tmp" && root.lastPathComponent.hasPrefix("bael-native-check-") && !(try root.resourceValues(forKeys:[.isSymbolicLinkKey])).isSymbolicLink.orFalse)
            let original="Cliente Sintético"
            if phase == "create" {
                defaults.removePersistentDomain(forName:"BaelNativeClosure");model.locations.forgetHistory();defaults.set(path,forKey:"root")
                step="choose-new-vault";report(phase,step,checks)
                let url=try save(root,"Proyecto sintético.bael")
                model.summary=try await model.service.create(name:"Comprobación nativa sintética",at:url)
                checks["createdWithSavePanelFileGrant"]=true
                let probe=root.appendingPathComponent(".bael-scope-probe-"+UUID().uuidString)
                do {try PrivateFiles.create(Data(),to:probe);try? FileManager.default.removeItem(at:probe);checks["siblingWriteDenied"]=false}
                catch {checks["siblingWriteDenied"]=true}
                try require(checks["siblingWriteDenied"] == true)
                model.page = .protect;model.kind = .text
                try await Task.sleep(for:.milliseconds(300))
                model.input=original;model.rules=[TextRule(original,.person)]
                // Match an actual click after SwiftUI has handled input changes.
                try await Task.sleep(for:.milliseconds(300))
                step="protecting-with-file-only-grant";report(phase,step,checks)
                model.process();try await wait(model)
                guard let safe=model.outputText,let prepared=model.protectedExport else {throw BaelError.invalid("La comprobación sintética no pasó.")}
                try require(!safe.contains(original));checks["protectedAndCommittedWithFileOnlyGrant"]=true
                step="choose-protected-output";report(phase,step,checks)
                let output=try save(root,"Resultado sintético.txt"),access=ScopedFileAccess(output)
                defer {withExtendedLifetime(access){}}
                _ = try await model.service.exportProtected(prepared,to:output,appVersion:model.appVersion)
                try require(try PrivateFiles.read(output,maximum:100_000) == Data(safe.utf8))
                checks["protectedFileSavedAndInventoried"]=true
                try model.locations.remember(url,name:"Comprobación nativa sintética")
                defaults.set(safe,forKey:"safeText");defaults.set(output.path,forKey:"output")
                checks["fileBookmarkSaved"]=true
            } else if phase == "reopen" {
                guard let recent=model.locations.recent.first,let safe=defaults.string(forKey:"safeText") else {throw BaelError.invalid("La comprobación sintética no pasó.")}
                step="reopening-bookmark";report(phase,step,checks)
                let url=try model.locations.resolve(recent)
                try require(temporaryPath(url.deletingLastPathComponent()) == temporaryPath(root))
                model.summary=try await model.service.open(url);model.noteActivity()
                checks["fileBookmarkReopenedInNewProcess"]=true
                model.page = .restore;model.kind = .text
                try await Task.sleep(for:.milliseconds(300));model.input=safe
                try await Task.sleep(for:.milliseconds(300))
                step="system-authorization-for-restore";report(phase,step,checks)
                model.process();try await wait(model)
                try require(model.outputText == original);checks["realAppModelSystemAuthorizedRestore"]=true
                _ = try await model.service.protectText("Segunda Persona Sintética",rules:[TextRule("Segunda Persona Sintética",.person)])
                checks["newCommitAfterRelaunch"]=true
                step="choose-backup";report(phase,step,checks)
                let backup=try save(root,"Respaldo sintético.baelbackup"),access=ScopedFileAccess(backup)
                defer {withExtendedLifetime(access){}}
                let delivery=try await model.service.portableBackup(to:backup)
                try require(delivery.inventoryUpdated);checks["portableBackupVerifiedAndInventoried"]=true
                step="choose-recovered-vault";report(phase,step,checks)
                let recovered=try save(root,"Recuperado sintético.bael")
                let recoveredSummary=try await model.service.recover(backup,recovery:delivery.recoveryKey,to:recovered)
                let recoveredManagement=try await model.service.management()
                try require(recoveredSummary.url == recovered && recoveredManagement.artifacts.isEmpty)
                try require(try await model.service.restoreText(safe,categories:[.person]).text == original)
                checks["recoveredMappingsAndClearedFileAuthority"]=true
                let recoveredDeletion=try await model.service.previewDeletion(ids:[],includingVault:true,revokingSharedKey:true)
                let recoveredResult=try await model.service.delete(recoveredDeletion)
                try require(recoveredResult.complete && recoveredResult.keyRemoved)
                _ = try await model.service.open(url)
                let artifacts=try await model.service.management().artifacts
                let preview=try await model.service.previewDeletion(ids:Set(artifacts.map(\.id)),includingVault:true,revokingSharedKey:true)
                let result=try await model.service.delete(preview)
                try require(result.complete && result.keyRemoved && result.removed.count == artifacts.count)
                checks["checkedDeletionRemovedOnlySyntheticFilesAndKeys"]=true
                model.locations.forgetHistory()
            } else if phase == "legacy" {
                step="choose-synthetic-legacy-vault";report(phase,step,checks)
                let url=try save(root,"Anterior sintético.bael")
                var legacy=Vault(name:"Bóveda anterior sintética")
                let token=try TokenEngine.token(for:.text(original),category:.person,scope:"text",vault:&legacy)
                legacy.version=1;legacy.management=nil
                let key=VaultCipher.key(),bytes=try VaultCipher.seal(legacy,key:key)
                try KeychainStore.save(key,id:legacy.id)
                let access=ScopedFileAccess(url);defer {withExtendedLifetime(access){}}
                try PrivateFiles.create(bytes,to:url)
                let opened=try await model.service.open(url)
                try require(opened.requiresUpgrade)
                step="authorize-legacy-parent-folder";report(phase,step,checks)
                try await model.authorizeLegacyMigrationIfNeeded(opened)
                try require(try PrivateFiles.read(url,maximum:48_000_000) == bytes)
                checks["nativeFolderGrantDidNotModifyLegacyVault"]=true
                let migrated=try await model.service.protectText("Otra Persona Sintética",rules:[TextRule("Otra Persona Sintética",.person)])
                try require(!migrated.summary.requiresUpgrade)
                let artifacts=try await model.service.management().artifacts
                guard let copy=artifacts.first(where:{$0.kind == .compatibilityVault}) else {throw BaelError.invalid("La comprobación sintética no pasó.")}
                try require(try PrivateFiles.read(URL(fileURLWithPath:copy.path),maximum:48_000_000) == bytes)
                try require(try await model.service.restoreText(token,categories:[.person]).text == original)
                checks["legacyCopyExactAndConvertedMappingsRestorable"]=true
                let preview=try await model.service.previewDeletion(ids:Set(artifacts.map(\.id)),includingVault:true,revokingSharedKey:true)
                let result=try await model.service.delete(preview)
                try require(result.complete && result.keyRemoved)
                checks["legacyFixtureCopyAndKeyRemoved"]=true
            } else {throw CancellationError()}
            await model.service.lock();model.summary=nil
            checks["success"]=true;report(phase,"complete",checks)
            NSApp.terminate(nil)
        } catch {
            await model.service.lock();model.summary=nil
            checks["success"]=false;report(phase,step,checks,error:error)
            model.error="No se pudo completar la comprobación sintética."
        }
    }
}
private extension Optional where Wrapped == Bool {var orFalse:Bool {self ?? false}}
#endif
