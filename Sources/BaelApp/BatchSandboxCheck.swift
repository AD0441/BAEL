#if DEBUG
import AppKit
import BaelCore
import BaelFormats

/// Explicit developer flow with synthetic input, native file permissions and the production batch action.
enum BatchSandboxCheck {
    static func run(_ model: AppModel) async {
        let report = FileManager.default.urls(for:.applicationSupportDirectory,in:.userDomainMask)[0].appendingPathComponent("Bael/Validation/report-batch.json")
        var checks = [String:Bool](), phase = "selection", failure = ""
        do {
            let panel = NSOpenPanel(); panel.title = "Bael synthetic batch check"
            panel.canChooseDirectories = true; panel.canChooseFiles = false
            guard panel.runModal() == .OK, let folder = panel.url else { return }
            let access = ScopedFileAccess(folder); defer { withExtendedLifetime(access) {} }
            phase = "fixture"
            let vault = try JSONDecoder().decode(Vault.self,from:PrivateFiles.read(folder.appendingPathComponent("vault.synthetic.json"),maximum:2_000_000))
            phase = "session"
            model.summary = try await model.service.useSyntheticReportVault(vault)
            let source = folder.appendingPathComponent("source")
            phase = "manifest"
            model.reportFolder = source; model.reportManifest = try await model.service.reportManifest(in:source)
            model.reportConsent = true; model.page = .reports
            phase = "restore"
            model.restoreReports()
            while model.busy { try await Task.sleep(for:.milliseconds(50)) }
            let result = model.reportResult
            checks = ["restoredTwoWord":result?.restored == 2,"generatedTwoPDF":result?.reports.filter(\.pdf).count == 2,"noUnknownTokens":result?.unknown == 0,"noErrors":result?.errors == 0,"savedSummary":result.map { FileManager.default.fileExists(atPath:$0.output.appendingPathComponent("bael-summary.json").path) } ?? false]
            if let result { try? FileManager.default.removeItem(at:result.output) }
            await model.service.lock()
        } catch { checks = ["completed":false]; failure = error.localizedDescription }
        try? FileManager.default.createDirectory(at:report.deletingLastPathComponent(),withIntermediateDirectories:true)
        let payload: [String:Any] = ["checks":checks,"phase":phase,"failure":failure]
        if let data = try? JSONSerialization.data(withJSONObject:payload,options:[.prettyPrinted,.sortedKeys]) { try? data.write(to:report) }
    }
}
#endif
