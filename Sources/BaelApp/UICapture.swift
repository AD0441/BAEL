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
            let input = Sheet(name: "Ejemplo sintético", rows: [[.text("Nombre"), .text("RUT"), .text("Promedio"), .text("Asistencia")], [.text("Alicia Ejemplo"), .text("RUT-FICTICIO-A"), .number("4.2"), .number("0.65")], [.text("Bruno Prueba"), .text("RUT-FICTICIO-B"), .number("6.1"), .number("0.95")]])
            model.kind = .excel; model.page = .protect; model.workbook = Workbook(sheets: [input]); model.selectedSheet = input.id
            try await pause(); model.configureColumns(); model.columns[0].rule = ColumnRule(.tokenize,.person); model.columns[1].rule = ColumnRule(.remove,.rut)
            try await pause(); model.process(); try await idle(model)
            try snapshot(window, to: directory.appendingPathComponent("excel-protect-light.png"))
            guard let protected = model.outputSheet else { throw BaelError.invalid("No hay resultado de Excel.") }
            model.workbook = Workbook(sheets: [protected]); model.selectedSheet = protected.id; model.page = .restore
            window.setContentSize(NSSize(width:940,height:640)); window.center(); UserDefaults.standard.set("Oscuro", forKey: "appearance")
            try await pause(); model.process(); try await idle(model)
            try snapshot(window, to: directory.appendingPathComponent("excel-restore-minimum-dark.png"))
            let example = URL(fileURLWithPath:"/Ejemplos/Bael/Encuesta docente 2026.bael")
            model.summary = ProjectSummary(name:"Encuesta docente 2026 · ejemplo ficticio",mappings:4,records:2,url:example)
            model.locations.useSyntheticRecents([
                RecentVault(id:UUID(),path:example.path,bookmark:Data(),scoped:false,opened:Date(timeIntervalSince1970:1796439600),displayName:"Encuesta docente 2026 · ejemplo ficticio"),
                RecentVault(id:UUID(),path:"/Ejemplos/Bael/Proyecto de investigación.bael",bookmark:Data(),scoped:false,opened:Date(timeIntervalSince1970:1796353200),displayName:"Proyecto de investigación · ejemplo ficticio")
            ])
            model.page = .options
            UserDefaults.standard.set("Claro", forKey: "appearance"); window.setContentSize(NSSize(width:1280,height:850)); window.center()
            try await pause(); try snapshot(window, to: directory.appendingPathComponent("options-es-light.png"))
            UserDefaults.standard.set("en", forKey: "language"); UserDefaults.standard.set("Oscuro", forKey: "appearance"); window.setContentSize(NSSize(width:940,height:640)); window.center()
            try await pause(); try snapshot(window, to: directory.appendingPathComponent("options-en-minimum-dark.png"))
            model.page = .project
            UserDefaults.standard.set("Claro", forKey: "appearance"); window.setContentSize(NSSize(width:1280,height:850)); window.center()
            try await pause(); try snapshot(window, to: directory.appendingPathComponent("welcome-en-light.png"))
            UserDefaults.standard.set("es", forKey:"language"); try await pause()
            model.showNewProject = true; model.projectName = "Encuesta docente 2026"
            try await Task.sleep(for:.milliseconds(700))
            try snapshot(window.attachedSheet ?? window,to:directory.appendingPathComponent("new-project-es.png"))
            model.showNewProject = false; try await pause()
            model.storedProjects = [ProjectSummary(name:"Encuesta anterior · ejemplo ficticio",mappings:4,records:2,url:URL(fileURLWithPath:"/Ejemplos/Bael/ID-anterior.bael"))]
            model.showStoredProjects = true; try await Task.sleep(for:.milliseconds(700))
            try snapshot(window.attachedSheet ?? window,to:directory.appendingPathComponent("earlier-projects-es.png"))
            model.showStoredProjects = false; model.storedProjects = []
            let summary = ["windowSnapshots":11, "widthMinimum":940, "heightMinimum":640]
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
