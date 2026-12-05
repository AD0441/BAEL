#if DEBUG
import Foundation
import AppKit
import BaelCore
import BaelFormats

/// Explicit developer check. Uses one user-selected directory and a dedicated synthetic preferences domain.
enum ExternalProjectCheck {
    private static let defaults = UserDefaults(suiteName:"BaelExternalValidation")!
    private static var output: URL {
        FileManager.default.urls(for:.applicationSupportDirectory,in:.userDomainMask)[0].appendingPathComponent("Bael/Validation/external-project-cycle.json")
    }
    private static func report(_ data: [String:Bool]) {
        try? FileManager.default.createDirectory(at:output.deletingLastPathComponent(),withIntermediateDirectories:true)
        if let bytes = try? JSONSerialization.data(withJSONObject:data,options:[.prettyPrinted,.sortedKeys]) { try? bytes.write(to:output) }
    }
    static func create(_ model: AppModel) async {
        do {
            model.chooseVaultFolder()
            guard let folder = model.locations.customFolder else { report(["folderSelected":false]); return }
            let url = folder.appendingPathComponent("Bael synthetic validation-" + UUID().uuidString + ".bael")
            _ = try await model.service.create(name:"Synthetic external project",at:url)
            defaults.set(url.path,forKey:"validationCreatedPath")
            let id = try VaultCipher.id(in:PrivateFiles.read(url,maximum:48_000_000))
            defaults.set(id.uuidString,forKey:"validationCreatedID")
            let safe = try await model.service.protectText("Synthetic external person",rules:[TextRule("Synthetic external person",.person)])
            try model.locations.remember(url,name:"Synthetic external project")
            defaults.set(safe.text,forKey:"validationSafeText")
            await model.service.lock()
            report(["createdInChosenFolder":FileManager.default.fileExists(atPath:url.path),"bookmarkSaved":!model.locations.recent.isEmpty])
        } catch { report(["createSucceeded":false]); model.error = "No se pudo completar la comprobación de ubicación externa." }
    }
    static func reopen(_ model: AppModel) async {
        do {
            guard let record = model.locations.recent.first, let text = defaults.string(forKey:"validationSafeText") else { report(["savedBookmarkFound":false]); return }
            let url = try model.locations.resolve(record)
            _ = try await model.service.open(url)
            let restored = try await model.service.restoreText(text,categories:Set(TokenCategory.allCases))
            let second = try await model.service.protectText("Second synthetic person",rules:[TextRule("Second synthetic person",.person)])
            let renamed = url.deletingLastPathComponent().appendingPathComponent("Renamed-" + url.lastPathComponent)
            _ = try await model.service.relocate(to:renamed)
            let id = try VaultCipher.id(in:PrivateFiles.read(renamed,maximum:48_000_000))
            defaults.set(renamed.path,forKey:"validationCreatedPath")
            await model.service.lock()
            _ = try await model.service.open(renamed)
            let secondRestored = try await model.service.restoreText(second.text ?? "",categories:Set(TokenCategory.allCases))
            await model.service.lock()
            try FileManager.default.removeItem(at:renamed)
            KeychainStore.delete(id:id)
            defaults.removePersistentDomain(forName:"BaelExternalValidation")
            report(["bookmarkResolvedAfterRelaunch":true,"restoration":restored.text == "Synthetic external person","commitAfterRelaunch":secondRestored.text == "Second synthetic person","renamedAndReopened":true,"syntheticFilesAndKeyRemoved":!FileManager.default.fileExists(atPath:renamed.path)])
        } catch { report(["reopenSucceeded":false]); model.error = "No se pudo completar la comprobación de ubicación externa." }
    }
}
#endif
