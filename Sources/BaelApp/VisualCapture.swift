#if DEBUG
import AppKit
import BaelCore
import BaelFormats

/// Native visual evidence only, using synthetic values. Functional authorization is tested separately.
enum VisualCapture {
    static func run(_ model: AppModel) async {
        let folder=FileManager.default.urls(for:.applicationSupportDirectory,in:.userDomainMask)[0].appendingPathComponent("Bael/Validation/design-a-0.6")
        let language=UserDefaults.standard.object(forKey:"language"),appearance=UserDefaults.standard.object(forKey:"appearance")
        defer {
            if let language {UserDefaults.standard.set(language,forKey:"language")} else {UserDefaults.standard.removeObject(forKey:"language")}
            if let appearance {UserDefaults.standard.set(appearance,forKey:"appearance")} else {UserDefaults.standard.removeObject(forKey:"appearance")}
        }
        var fixture: URL?
        do {
            try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
            await model.prepareFixture();fixture=model.summary?.url
            guard let window=NSApp.windows.first(where:{$0.contentView != nil && $0.isVisible}) else {return}
            func theme(_ code:String,_ dark:Bool,_ minimum:Bool) {
                UserDefaults.standard.set(code,forKey:"language");UserDefaults.standard.set(dark ? "Oscuro":"Claro",forKey:"appearance")
                window.appearance=NSAppearance(named:dark ? .darkAqua:.aqua)
                window.setContentSize(NSSize(width:minimum ? 940:1280,height:minimum ? 640:850))
            }
            let example=URL(fileURLWithPath:"/Ejemplos/Bael/Clientes - Bruma Comercial.bael")
            model.summary=ProjectSummary(name:"Clientes · Bruma Comercial",mappings:4,records:2,url:example)
            model.locations.useSyntheticRecents([RecentVault(id:UUID(),path:example.path,bookmark:Data(),scoped:false,opened:Date(),displayName:"Clientes - Bruma Comercial · ejemplo ficticio")])
            theme("es",false,false);model.page = .project
            try await capture(window,to:folder.appendingPathComponent("project-es-light.png"))
            model.page = .protect;model.kind = .text
            try await pause()
            model.input="Clara Modelo (clara@example.invalid), cliente ficticia de Bruma Comercial, tiene un pedido por $125.000.\nTomás Ejemplo tiene un pedido por $89.000."
            model.rules=[TextRule("Clara Modelo",.person),TextRule("Tomás Ejemplo",.person),TextRule("Bruma Comercial",.organization)]
            model.invalidate();try await pause()
            try await capture(window,to:folder.appendingPathComponent("input-es-light.png"))
            model.process();try await idle(model)
            try await capture(window,to:folder.appendingPathComponent("result-es-light.png"))
            let protected=try requireText(model.outputText)
            model.page = .restore;try await pause();model.input=protected;try await pause()
            let restored=try await model.service.restoreText(protected,categories:Set(TokenCategory.allCases))
            model.outputText=restored.text;model.reviewed=false
            theme("en",true,true)
            try await capture(window,to:folder.appendingPathComponent("restore-en-dark.png"))
            model.page = .protect;model.kind = .excel
            let sheet=Sheet(name:"Clientes ficticios",rows:[[.text("Nombre"),.text("Correo"),.text("RUT"),.text("Pedido")],[.text("Clara Modelo"),.text("clara@example.invalid"),.text("11.111.111-1"),.text("FICT-001")],[.text("Tomás Ejemplo"),.text("tomas@example.invalid"),.blank,.text("FICT-002")]])
            model.workbook=Workbook(sheets:[sheet]);model.selectedSheet=sheet.id
            try await pause();model.configureColumns();model.columns[0].rule=ColumnRule(.tokenize,.person);model.columns[1].rule=ColumnRule(.tokenize,.email);model.columns[2].rule=ColumnRule(.remove,.rut);model.activeSource=URL(fileURLWithPath:"/Ejemplos/Clientes.xlsx")
            try await pause();model.process();try await idle(model)
            theme("es",false,false)
            try await capture(window,to:folder.appendingPathComponent("excel-es-light.png"))
            theme("es",false,true)
            try await capture(window,to:folder.appendingPathComponent("excel-es-minimum.png"))
            theme("en",true,false)
            try await capture(window,to:folder.appendingPathComponent("excel-en-dark.png"))
            model.helpTopic = .tokens
            try await pause()
            if let popover=NSApp.windows.first(where:{$0.isVisible && $0 !== window && String(describing:type(of:$0)).contains("Popover")}) {
                try await capture(popover,to:folder.appendingPathComponent("help-tokens-en.png"))
            }
            model.helpTopic=nil
            theme("es",false,false)
            model.page = .options;model.optionsSection = .general
            try await capture(window,to:folder.appendingPathComponent("options-es-light.png"))
            theme("en",true,true);model.optionsSection = .security
            try await capture(window,to:folder.appendingPathComponent("security-en-dark.png"))
            model.optionsSection = .retention
            try await capture(window,to:folder.appendingPathComponent("retention-en-dark.png"))
            model.page = .reports
            model.reportPlan=try ReportBatchPlan(sources:[WordReportSource(id:"one",file:"informe.docx",sha256:"synthetic"),WordReportSource(id:"two",file:"informe-2.docx",sha256:"synthetic")])
            model.reportFolder=URL(fileURLWithPath:"/Ejemplos/Informes protegidos")
            model.reportConsent=false
            try await capture(window,to:folder.appendingPathComponent("reports-en-dark.png"))
            theme("es",false,false)
            model.reportPlan=try ReportBatchPlan(sources:[WordReportSource(id:"one",file:"Clara-Modelo.docx",sha256:"synthetic"),WordReportSource(id:"two",file:"Informe-ajeno.docx",sha256:"synthetic"),WordReportSource(id:"three",file:"Tomas-Ejemplo.docx",sha256:"synthetic")])
            model.reportResult=ReportBatchResult(output:URL(fileURLWithPath:"/Ejemplos/Resultados ficticios"), reports:[
                ReportOutcome(id:"one",file:"Clara-Modelo.docx",state:.restored,references:2,unknown:[],message:"Documento restaurado.",pdf:true),
                ReportOutcome(id:"two",file:"Informe-ajeno.docx",state:.unknown,references:0,unknown:["[[PER_00000000000000000000000000000000]]"],message:"Tokens sin correspondencia.",pdf:false),
                ReportOutcome(id:"three",file:"Tomas-Ejemplo.docx",state:.pdfFailed,references:2,unknown:[],message:"Word restaurado. No se pudo crear su PDF.",pdf:false)],cancelled:false)
            try await capture(window,to:folder.appendingPathComponent("reports-summary-es-light.png"))
            model.reportResult=nil
            theme("en",true,true)
            model.page = .vault
            try await capture(window,to:folder.appendingPathComponent("vault-en-dark.png"))
            await model.service.lock();if let fixture {try? FileManager.default.removeItem(at:fixture)}
        } catch {
            await model.service.lock();if let fixture {try? FileManager.default.removeItem(at:fixture)}
            try? Data("Synthetic visual capture failed.".utf8).write(to:folder.appendingPathComponent("failure.txt"))
        }
    }
    static func optionsOnly(_ model: AppModel) async {
        let folder=FileManager.default.urls(for:.applicationSupportDirectory,in:.userDomainMask)[0].appendingPathComponent("Bael/Validation/design-a-0.6")
        model.page = .options;model.optionsSection = .general
        try? await Task.sleep(for:.seconds(1))
        guard let window=NSApp.windows.first(where:{$0.contentView != nil && $0.isVisible}) else {return}
        window.setContentSize(NSSize(width:1280,height:850));window.appearance=NSAppearance(named:.aqua)
        NSApp.activate(ignoringOtherApps:true);window.makeKeyAndOrderFront(nil)
        try? await Task.sleep(for:.seconds(1))
        let state:[String:Any]=["windowID":window.windowNumber,"language":UserDefaults.standard.string(forKey:"language") ?? "missing","appActive":NSApp.isActive,"windowKey":window.isKeyWindow]
        try? JSONSerialization.data(withJSONObject:state,options:[.sortedKeys]).write(to:folder.appendingPathComponent("options-window.json"))
    }
    private static func requireText(_ value:String?) throws ->String {
        guard let value else {throw BaelError.invalid("No hay resultado de Excel.")};return value
    }
    private static func pause() async throws {try await Task.sleep(for:.milliseconds(500))}
    private static func idle(_ model:AppModel) async throws {
        while model.busy {try await Task.sleep(for:.milliseconds(40))}
        if var summary=model.summary {summary.name="Clientes · Bruma Comercial";model.summary=summary}
        try await pause()
    }
    static func capture(_ window:NSWindow,to url:URL) async throws {
        if !String(describing:type(of:window)).contains("Popover") {
            NSApp.activate(ignoringOtherApps:true);window.makeKeyAndOrderFront(nil)
        }
        try await pause()
        guard let view=window.contentView else {return}
        view.layoutSubtreeIfNeeded();window.displayIfNeeded()
        func geometry(_ node:NSView,_ depth:Int=0) -> [[String:Any]] {
            guard depth<5 else {return []}
            var rows:[[String:Any]]=[["type":String(describing:type(of:node)),"frame":[node.frame.origin.x,node.frame.origin.y,node.frame.width,node.frame.height],"safeArea":[node.safeAreaInsets.top,node.safeAreaInsets.bottom]]]
            for child in node.subviews.prefix(8) {rows += geometry(child,depth+1)}
            return rows
        }
        let captureID=UUID().uuidString
        let state:[String:Any]=["captureID":captureID,"appActive":NSApp.isActive,"windowKey":window.isKeyWindow,"visible":window.isVisible,"windowID":window.windowNumber,"windowSize":[window.frame.width,window.frame.height],"contentSize":[view.bounds.width,view.bounds.height],"layoutSize":[window.contentLayoutRect.width,window.contentLayoutRect.height],"viewGeometry":geometry(view)]
        try JSONSerialization.data(withJSONObject:state,options:[.sortedKeys]).write(to:url.deletingPathExtension().appendingPathExtension("state.json"))
        if ProcessInfo.processInfo.arguments.contains("--capture-windowserver"), !String(describing:type(of:window)).contains("Popover") {
            // Hold this state until the external collector finishes this exact capture.
            let receipt=url.deletingPathExtension().appendingPathExtension("captured")
            for _ in 0..<600 {
                if (try? String(contentsOf:receipt,encoding:.utf8)) == captureID {return}
                try await Task.sleep(for:.milliseconds(50))
            }
            throw BaelError.invalid("La captura nativa no se confirmó a tiempo.")
        }
        guard let rep=view.bitmapImageRepForCachingDisplay(in:view.bounds) else {return}
        view.effectiveAppearance.performAsCurrentDrawingAppearance { view.cacheDisplay(in:view.bounds,to:rep) }
        if let data=rep.representation(using:.png,properties:[:]) {try data.write(to:url)}
    }
}
#endif
