#if DEBUG
import AppKit
import BaelCore
import BaelFormats

/// Prepared synthetic view states, not proof of interactive authorization or legal compliance.
enum ClosureCapture {
    static func run(_ model: AppModel) async {
        let directory=FileManager.default.urls(for:.applicationSupportDirectory,in:.userDomainMask)[0].appendingPathComponent("Bael/Validation/closure-0.7-round3")
        let language=UserDefaults.standard.object(forKey:"language"), appearance=UserDefaults.standard.object(forKey:"appearance")
        var fixture: URL?
        defer {
            if let language {UserDefaults.standard.set(language,forKey:"language")} else {UserDefaults.standard.removeObject(forKey:"language")}
            if let appearance {UserDefaults.standard.set(appearance,forKey:"appearance")} else {UserDefaults.standard.removeObject(forKey:"appearance")}
            if let fixture {try? FileManager.default.removeItem(at:fixture)}
        }
        do {
            try FileManager.default.createDirectory(at:directory,withIntermediateDirectories:true)
            var vault=Vault(name:"Encuesta sintética")
            vault.governance.treatment.responsible="Administración · Bruma Comercial (ficticia)"
            vault.governance.treatment.contact="privacidad@example.invalid"
            vault.governance.treatment.purpose="Preparar informes comerciales de ejemplo"
            vault.governance.treatment.legalBasis="Declaración ficticia del responsable"
            vault.governance.treatment.recipients="Equipo de análisis · ejemplo ficticio"
            vault.governance.treatment.createdAt=Date(timeIntervalSince1970:1_795_000_000)
            vault.governance.treatment.reviewAt=Date(timeIntervalSince1970:1_800_000_000)
            vault.governance.record(.policyUpdated)
            model.summary=try await model.service.useSyntheticReportVault(vault)
            fixture=model.summary?.url
            let sheet=Sheet(name:"Clientes ficticios",rows:[[.text("Nombre"),.text("Identificador"),.text("Correo"),.text("Pedido")],[.text("Clara Modelo"),.text("FICTICIO-A"),.text("clara@example.invalid"),.text("FICT-001")],[.text("Clara Modelo"),.text("FICTICIO-B"),.text("otra@example.invalid"),.text("FICT-002")]])
            let result=try await model.service.protectSheet(sheet,rules:[ColumnRule(.tokenize,.person),ColumnRule(.tokenize,.value),ColumnRule(.remove,.email),ColumnRule()],date1904:false)
            model.summary=result.summary;model.summary?.name="Clientes · Bruma Comercial · ejemplo ficticio"
            guard let window=NSApp.windows.first(where:{$0.contentView != nil && $0.isVisible}) else {return}
            func theme(_ code: String, dark: Bool, minimum: Bool = false) {
                UserDefaults.standard.set(code,forKey:"language");UserDefaults.standard.set(dark ? "Oscuro" : "Claro",forKey:"appearance")
                window.appearance=NSAppearance(named:dark ? .darkAqua : .aqua)
                window.setContentSize(NSSize(width:minimum ? 940:1280,height:minimum ? 640:850))
            }
            theme("es",dark:false);model.page = .management;model.managementSection = .treatment
            try await settle(model)
            try await VisualCapture.capture(window,to:directory.appendingPathComponent("treatment-es-light.png"))
            model.managementSection = .files
            // One illustrative inventory entry. No source document or real bookmark is used.
            model.projectManagement?.artifacts=[ManagedArtifact(kind:.restoredFile,path:"/Ejemplos/Bael/Informe-Clara-Modelo.docx",bookmark:Data(),sha256:Data(repeating:0,count:32),fileNumber:0,volume:0,bytes:1024)]
            if let id=model.projectManagement?.artifacts.first?.id {model.artifactStates[id] = .changed}
            try await VisualCapture.capture(window,to:directory.appendingPathComponent("files-es-light.png"))
            model.summary?.requiresUpgrade=true;model.deleteVault=true;model.revokeSharedKey=false
            try await VisualCapture.capture(window,to:directory.appendingPathComponent("legacy-key-guard-es-light.png"))
            model.summary?.requiresUpgrade=false;model.deleteVault=false
            model.managementSection = .data
            model.dataQuery="Clara Modelo";model.dataMatches=try await model.service.findData(model.dataQuery)
            if let match=model.dataMatches.first {model.chooseMatch(match)}
            try await VisualCapture.capture(window,to:directory.appendingPathComponent("data-es-light.png"))
            theme("en",dark:true,minimum:true);try await settle(model)
            try await VisualCapture.capture(window,to:directory.appendingPathComponent("data-en-minimum-dark.png"))
            theme("en",dark:true);model.managementSection = .history;try await settle(model)
            try await VisualCapture.capture(window,to:directory.appendingPathComponent("history-en-dark.png"))
            theme("es",dark:true,minimum:true);model.managementSection = .scope;try await settle(model)
            try await VisualCapture.capture(window,to:directory.appendingPathComponent("scope-es-minimum-dark.png"))
            theme("es",dark:false);model.page = .protect;model.kind = .excel;try await settle(model)
            model.outputSheet=result.sheet;model.protectedExport=result.prepared;model.reviewed=false
            try await VisualCapture.capture(window,to:directory.appendingPathComponent("context-review-es-light.png"))
            theme("en",dark:true,minimum:true);try await settle(model)
            model.outputSheet=result.sheet;model.protectedExport=result.prepared;model.reviewed=false
            try await VisualCapture.capture(window,to:directory.appendingPathComponent("context-review-en-minimum-dark.png"))
            theme("en",dark:true);model.page = .restore;try await settle(model)
            model.outputSheet=try await model.service.restoreSheet(try requireSheet(result.sheet),categories:Set(TokenCategory.allCases),date1904:false).sheet
            model.reviewed=false
            try await VisualCapture.capture(window,to:directory.appendingPathComponent("human-review-en-dark.png"))
            theme("en",dark:true,minimum:true);try await settle(model)
            model.restorationHistoryWarning=true
            try await VisualCapture.capture(window,to:directory.appendingPathComponent("history-warning-en-minimum-dark.png"))
            model.restorationHistoryWarning=false
            theme("es",dark:false,minimum:true);model.page = .reports;try await settle(model)
            model.reportResult=ReportBatchResult(output:URL(fileURLWithPath:"/Ejemplos/Bael/Resultados ficticios"),reports:[ReportOutcome(id:"synthetic",file:"Informe-Clara-Modelo.docx",state:.restored,references:2,unknown:[],message:"Word y PDF restaurados. Revisa la composición del PDF.",pdf:true)],cancelled:false)
            try await VisualCapture.capture(window,to:directory.appendingPathComponent("batch-human-review-es-minimum.png"))
            theme("es",dark:false);model.page = .management;model.managementSection = .treatment;try await settle(model)
            model.helpTopic = .management
            try await Task.sleep(for:.milliseconds(500))
            if let popover=NSApp.windows.first(where:{$0.isVisible && $0 !== window && String(describing:type(of:$0)).contains("Popover")}) {try await VisualCapture.capture(popover,to:directory.appendingPathComponent("management-help-es.png"))}
            model.helpTopic=nil
            await model.service.lock()
            try Data("Synthetic native view states; functional and authorization tests are separate.\n".utf8).write(to:directory.appendingPathComponent("capture-scope.txt"))
        } catch {
            await model.service.lock()
            try? Data("Closure capture failed.\n".utf8).write(to:directory.appendingPathComponent("failure.txt"))
        }
    }
    private static func requireSheet(_ sheet: Sheet?) throws -> Sheet {
        guard let sheet else {throw BaelError.invalid("No hay resultado de Excel.")};return sheet
    }
    private static func settle(_ model: AppModel) async throws {
        try await Task.sleep(for:.milliseconds(600))
        while model.busy {try await Task.sleep(for:.milliseconds(30))}
    }
}
#endif
