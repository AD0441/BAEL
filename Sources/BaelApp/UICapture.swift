#if DEBUG
import SwiftUI
import AppKit
import BaelCore
import BaelFormats

/// Developer-only capture of actual window content, using synthetic data. Does not drive keyboard events.
enum UICapture {
    static func run(_ model: AppModel) async {
        let directory = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("Bael/Validation")
        let oldLanguage = UserDefaults.standard.object(forKey: "language")
        let oldAppearance = UserDefaults.standard.object(forKey: "appearance")
        defer {
            if let oldLanguage { UserDefaults.standard.set(oldLanguage, forKey: "language") }
            else { UserDefaults.standard.removeObject(forKey: "language") }
            if let oldAppearance { UserDefaults.standard.set(oldAppearance, forKey: "appearance") }
            else { UserDefaults.standard.removeObject(forKey: "appearance") }
        }
        do {
            UserDefaults.standard.set("es", forKey: "language")
            UserDefaults.standard.set("Claro", forKey: "appearance")
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            var result: [String: Bool] = [:]
            do { result = try await model.service.verifyIntegration() }
            catch { try Data("Integration check: \(error.localizedDescription)".utf8).write(to: directory.appendingPathComponent("integration-error.txt")) }
            try JSONSerialization.data(withJSONObject: result, options: [.prettyPrinted, .sortedKeys]).write(to: directory.appendingPathComponent("integration.json"))
            await model.prepareFixture()
            model.input = "Clara Modelo (clara@example.invalid), cliente de Bruma Comercial (empresa ficticia), tiene un pedido por $125.000.\n\nTomás Ejemplo tiene un pedido por $89.000.\n\nDatos de clientes completamente ficticios."
            model.rules = [TextRule("Clara Modelo",.person),TextRule("Tomás Ejemplo",.person),TextRule("clara@example.invalid",.email),TextRule("Bruma Comercial",.organization)]
            model.invalidate()
            guard let window = NSApp.windows.first(where: { $0.contentView != nil && $0.isVisible }) else { return }
            model.page = .project; window.appearance = NSAppearance(named: .aqua); window.setContentSize(NSSize(width: 1280, height: 850)); window.center()
            try await pause(); try snapshot(window, to: directory.appendingPathComponent("welcome-light.png"))
            model.page = .protect; try await pause(); model.process(); try await idle(model)
            try snapshot(window, to: directory.appendingPathComponent("protect-light.png"))
            UserDefaults.standard.set("Oscuro", forKey: "appearance"); window.appearance = NSAppearance(named: .darkAqua); window.setContentSize(NSSize(width: 940, height: 640)); window.center(); try await pause()
            try snapshot(window, to: directory.appendingPathComponent("protect-minimum-dark.png"))
            let safe = model.outputText ?? ""; model.page = .restore; model.input = "Informe sintético:\n" + safe
            try await pause(); model.process(); try await idle(model)
            try snapshot(window, to: directory.appendingPathComponent("restore-minimum-dark.png"))
            window.setContentSize(NSSize(width: 1280, height: 850)); window.center(); UserDefaults.standard.set("Claro", forKey: "appearance")
            let input = Sheet(name: "Ejemplo sintético", rows: [[.text("Cliente"), .text("Correo"), .text("Pedido"), .text("Importe")], [.text("Clara Modelo"), .text("clara@example.invalid"), .text("FICT-001"), .number("125000")], [.text("Tomás Ejemplo"), .text("tomas@example.invalid"), .text("FICT-002"), .number("89000")]])
            model.kind = .excel; model.page = .protect; model.workbook = Workbook(sheets: [input]); model.selectedSheet = input.id
            try await pause(); model.configureColumns(); model.columns[0].rule = ColumnRule(.tokenize,.person); model.columns[1].rule = ColumnRule(.remove,.email)
            try await pause(); model.process(); try await idle(model)
            try snapshot(window, to: directory.appendingPathComponent("excel-protect-light.png"))
            guard let protected = model.outputSheet else { throw BaelError.invalid("No hay resultado de Excel.") }
            model.workbook = Workbook(sheets: [protected]); model.selectedSheet = protected.id; model.page = .restore
            window.setContentSize(NSSize(width:940,height:640)); window.center(); UserDefaults.standard.set("Oscuro", forKey: "appearance")
            try await pause(); model.process(); try await idle(model)
            try snapshot(window, to: directory.appendingPathComponent("excel-restore-minimum-dark.png"))
            let example = URL(fileURLWithPath:"/Ejemplos/Bael/Clientes - Bruma Comercial.bael")
            model.summary = ProjectSummary(name:"Clientes - Bruma Comercial · ejemplo ficticio",mappings:4,records:2,url:example)
            model.locations.useSyntheticRecents([
                RecentVault(id:UUID(),path:example.path,bookmark:Data(),scoped:false,opened:Date(timeIntervalSince1970:1796439600),displayName:"Clientes - Bruma Comercial · ejemplo ficticio"),
                RecentVault(id:UUID(),path:"/Ejemplos/Bael/Proveedores de ejemplo.bael",bookmark:Data(),scoped:false,opened:Date(timeIntervalSince1970:1796353200),displayName:"Proveedores de ejemplo · ejemplo ficticio")
            ])
            model.page = .options
            UserDefaults.standard.set("Claro", forKey: "appearance"); window.setContentSize(NSSize(width:1280,height:850)); window.center()
            try await pause(); try snapshot(window, to: directory.appendingPathComponent("options-es-light.png"))
            model.page = .project; model.status = "Todo se procesa en este Mac."
            try await pause(); try snapshot(window,to:directory.appendingPathComponent("projects-es-light.png"))
            model.page = .options
            UserDefaults.standard.set("en", forKey: "language"); UserDefaults.standard.set("Oscuro", forKey: "appearance"); window.setContentSize(NSSize(width:940,height:640)); window.center()
            try await pause(); try snapshot(window, to: directory.appendingPathComponent("options-en-minimum-dark.png"))
            model.page = .project
            UserDefaults.standard.set("Claro", forKey: "appearance"); window.setContentSize(NSSize(width:1280,height:850)); window.center()
            try await pause(); try snapshot(window, to: directory.appendingPathComponent("welcome-en-light.png"))
            UserDefaults.standard.set("es", forKey:"language"); try await pause()
            model.showNewProject = true; model.projectName = "Clientes - Bruma Comercial"
            try await Task.sleep(for:.milliseconds(700))
            try snapshot(window.attachedSheet ?? window,to:directory.appendingPathComponent("new-project-es.png"))
            model.showNewProject = false; try await pause()
            model.storedProjects = [ProjectSummary(name:"Clientes anteriores · ejemplo ficticio",mappings:4,records:2,url:URL(fileURLWithPath:"/Ejemplos/Bael/ID-anterior.bael"))]
            model.showStoredProjects = true; try await Task.sleep(for:.milliseconds(700))
            try snapshot(window.attachedSheet ?? window,to:directory.appendingPathComponent("earlier-projects-es.png"))
            model.showStoredProjects = false; model.storedProjects = []
            model.page = .reports
            UserDefaults.standard.set("es",forKey:"language"); UserDefaults.standard.set("Claro",forKey:"appearance")
            window.setContentSize(NSSize(width:1280,height:850))
            model.reportPlan = try ReportBatchPlan(sources:[WordReportSource(id:"synthetic-success",file:"informes/ejemplo.docx",sha256:"synthetic"),WordReportSource(id:"synthetic-issue",file:"informes/ejemplo-con-incidencia.docx",sha256:"synthetic"),WordReportSource(id:"synthetic-plain",file:"informes/sin-tokens.docx",sha256:"synthetic")])
            model.reportFolder = URL(fileURLWithPath:"/Ejemplos/Bael/Informes protegidos")
            model.status = "Lote cargado. Revisa el proyecto y el destino antes de restaurar."
            try await pause(); try snapshot(window,to:directory.appendingPathComponent("reports-es-light.png"))
            model.reportResult = ReportBatchResult(output:URL(fileURLWithPath:"/Ejemplos/Bael/Informes restaurados"),reports:[ReportOutcome(id:"synthetic-success",file:"informes/Informe_Clara Modelo_2026.docx",state:.restored,references:8,unknown:[],message:"Word y PDF restaurados. Revisa la composición del PDF.",pdf:true),ReportOutcome(id:"synthetic-issue",file:"informes/ejemplo-con-incidencia.docx",state:.unknown,references:4,unknown:["[[TXT_00000000000000000000000000000000]]"],message:"Word sin exportar: contiene referencias sin correspondencia.",pdf:false),ReportOutcome(id:"synthetic-plain",file:"informes/sin-tokens.docx",state:.noTokens,references:0,unknown:[],message:"Word sin exportar: no contiene tokens Bael que se puedan restaurar.",pdf:false)],cancelled:false)
            model.status = "Lote terminado. Revisa el resumen y los documentos restaurados."
            try await pause(); try snapshot(window,to:directory.appendingPathComponent("reports-summary-es-light.png"))
            model.reportResult = nil; model.status = "Lote cargado. Revisa el proyecto y el destino antes de restaurar."
            UserDefaults.standard.set("en",forKey:"language"); UserDefaults.standard.set("Oscuro",forKey:"appearance")
            window.setContentSize(NSSize(width:940,height:640))
            try await pause(); try snapshot(window,to:directory.appendingPathComponent("reports-loaded-en-minimum-dark.png"))
            model.reportPlan = nil; model.reportResult = nil; model.status = "Todo se procesa en este Mac."
            UserDefaults.standard.set("en",forKey:"language"); UserDefaults.standard.set("Oscuro",forKey:"appearance")
            window.setContentSize(NSSize(width:940,height:640))
            try await pause(); try snapshot(window,to:directory.appendingPathComponent("reports-en-minimum-dark.png"))
            let summary = ["windowSnapshots":16, "widthMinimum":940, "heightMinimum":640]
            try JSONSerialization.data(withJSONObject: summary, options: [.prettyPrinted]).write(to: directory.appendingPathComponent("ui-capture.json"))
        } catch { model.error = "La captura sintética no se completó: \(error.localizedDescription)" }
    }
    private static func pause() async throws { try await Task.sleep(for: .milliseconds(350)) }
    private static func idle(_ model: AppModel) async throws {
        while model.busy { try await Task.sleep(for: .milliseconds(50)) }; try await pause()
    }
    private static func snapshot(_ window: NSWindow, to url: URL) throws {
        guard let view = window.contentView else { throw BaelError.invalid("No hay ventana.") }
        view.layoutSubtreeIfNeeded(); window.displayIfNeeded()
        guard let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds) else { throw BaelError.invalid("No se pudo capturar.") }
        view.cacheDisplay(in: view.bounds, to: rep)
        guard let data = rep.representation(using: .png, properties: [:]) else { throw BaelError.invalid("PNG no disponible.") }
        try data.write(to: url)
    }
}
#endif
