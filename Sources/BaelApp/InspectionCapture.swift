#if DEBUG
import SwiftUI
import AppKit
import BaelCore
import BaelFormats

/// Explicit developer-only validation. All input is synthetic; no user vault or key is opened.
enum InspectionCapture {
    static func run(_ model: AppModel, interactive: Bool = false) async {
        let directory=FileManager.default.urls(for:.applicationSupportDirectory,in:.userDomainMask)[0].appendingPathComponent("Bael/Validation/inspection-0.5")
        let oldLanguage=UserDefaults.standard.object(forKey:"language"), oldAppearance=UserDefaults.standard.object(forKey:"appearance")
        defer {
            if let oldLanguage { UserDefaults.standard.set(oldLanguage,forKey:"language") } else { UserDefaults.standard.removeObject(forKey:"language") }
            if let oldAppearance { UserDefaults.standard.set(oldAppearance,forKey:"appearance") } else { UserDefaults.standard.removeObject(forKey:"appearance") }
        }
        var fixtureURL: URL?
        do {
            try FileManager.default.createDirectory(at:directory,withIntermediateDirectories:true)
            try? FileManager.default.removeItem(at:directory.appendingPathComponent("failure.txt"))
            await model.prepareFixture(); fixtureURL=model.summary?.url
            model.page = .protect; model.kind = .text
            model.input="Clara Modelo (clara@example.invalid), cliente ficticia de Bruma Comercial. RUT ficticio 11.111.111-1."
            model.rules=[TextRule("Clara Modelo",.person)]
            model.invalidate(); model.process(); try await idle(model)
            guard let window=NSApp.windows.first(where:{$0.contentView != nil && $0.isVisible}) else { return }
            UserDefaults.standard.set("es",forKey:"language"); UserDefaults.standard.set("Claro",forKey:"appearance")
            window.appearance=NSAppearance(named:.aqua);window.setContentSize(NSSize(width:1280,height:850))
            try await capture(window,to:directory.appendingPathComponent("text-findings-es-light.png"))
            if interactive {
                model.reviewed=true;model.exportOutput();try await idle(model)
                model.exportTreatmentReceipt();try await idle(model)
                let checks=["fileVerified":model.treatmentReceipt?.delivery == .verifiedFile,"twoResidualPatterns":model.treatmentReceipt?.inspection.possibleIdentifiers == 2,"outputStillAvailable":model.hasOutput]
                try JSONSerialization.data(withJSONObject:checks,options:[.prettyPrinted,.sortedKeys]).write(to:directory.appendingPathComponent("sandbox.json"))
            }
            model.rules += [TextRule("clara@example.invalid",.email),TextRule("11.111.111-1",.rut)]
            model.invalidate();model.process();try await idle(model)
            UserDefaults.standard.set("en",forKey:"language");UserDefaults.standard.set("Oscuro",forKey:"appearance")
            window.appearance=NSAppearance(named:.darkAqua);window.setContentSize(NSSize(width:940,height:640))
            try await capture(window,to:directory.appendingPathComponent("text-clear-en-dark.png"))
            model.kind = .excel
            let sheet=Sheet(name:"Clientes ficticios",rows:[ [.text("Cliente"),.text("Correo"),.text("Pedido"),.text("Retirar")], [.text("Clara Modelo"),.text("clara@example.invalid"),.text("FICT-001"),.text("Nota ficticia")], [.text("Tomás Ejemplo"),.text("tomas@example.invalid"),.text("FICT-002"),.blank] ])
            model.workbook=Workbook(sheets:[sheet]);model.selectedSheet=sheet.id
            try await Task.sleep(for:.milliseconds(350));model.configureColumns()
            model.columns[0].rule=ColumnRule(.tokenize,.person);model.columns[1].rule=ColumnRule(.tokenize,.email);model.columns[3].rule=ColumnRule(.remove)
            try await Task.sleep(for:.milliseconds(450)) // Let native picker observation invalidate its previous output first.
            model.invalidate();model.process();try await idle(model)
            UserDefaults.standard.set("es",forKey:"language");UserDefaults.standard.set("Claro",forKey:"appearance")
            window.appearance=NSAppearance(named:.aqua);window.setContentSize(NSSize(width:1280,height:850))
            try await capture(window,to:directory.appendingPathComponent("excel-inspection-es-light.png"))
            guard let prepared=model.protectedExport else { throw BaelError.invalid("No hay resultado de Excel.") }
            let target=directory.appendingPathComponent("synthetic-protected.xlsx")
            model.reviewed=true
            model.treatmentReceipt=try await model.service.exportProtected(prepared,to:target,appVersion:model.appVersion)
            try model.treatmentReceipt?.encoded().write(to:directory.appendingPathComponent("synthetic-receipt.json"))
            UserDefaults.standard.set("en",forKey:"language");UserDefaults.standard.set("Oscuro",forKey:"appearance")
            window.appearance=NSAppearance(named:.darkAqua);window.setContentSize(NSSize(width:940,height:640))
            try await capture(window,to:directory.appendingPathComponent("receipt-en-dark.png"))
            try? FileManager.default.removeItem(at:target)
            await model.service.lock();if let fixtureURL {try? FileManager.default.removeItem(at:fixtureURL)}
        } catch {
            try? Data("Synthetic inspection capture did not complete.".utf8).write(to:directory.appendingPathComponent("failure.txt"))
            await model.service.lock();if let fixtureURL {try? FileManager.default.removeItem(at:fixtureURL)}
        }
    }
    private static func idle(_ model: AppModel) async throws {
        while model.busy {try await Task.sleep(for:.milliseconds(40))}
        if model.error != nil {throw BaelError.invalid("No hay resultado de Excel.")}
        try await Task.sleep(for:.milliseconds(400))
    }
    private static func capture(_ window: NSWindow,to url: URL) async throws {
        try await Task.sleep(for:.milliseconds(500))
        guard let view=window.contentView else {return}
        view.layoutSubtreeIfNeeded()
        func scrolls(_ view: NSView) -> [NSScrollView] { (view as? NSScrollView).map {[$0]} ?? view.subviews.flatMap(scrolls) }
        if let scroll=scrolls(view).filter({$0.frame.width > 500}).max(by:{$0.frame.height < $1.frame.height}), let doc=scroll.documentView {
            let y=doc.isFlipped ? max(0,doc.bounds.height-scroll.contentView.bounds.height) : 0
            scroll.contentView.scroll(to:NSPoint(x:0,y:y));scroll.reflectScrolledClipView(scroll.contentView)
        }
        try await Task.sleep(for:.milliseconds(300));view.layoutSubtreeIfNeeded();window.displayIfNeeded()
        guard let rep=view.bitmapImageRepForCachingDisplay(in:view.bounds) else {return}
        view.cacheDisplay(in:view.bounds,to:rep)
        if let data=rep.representation(using:.png,properties:[:]) {try data.write(to:url)}
    }
}
#endif
