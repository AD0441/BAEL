import SwiftUI
import AppKit

@main struct BaelApp: App {
    @AppStorage("language") private var language = "es"
    @State private var model = AppModel()
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate
    var body: some Scene {
        let _ = language
        Window("Bael", id: "workspace") {
            WorkspaceView(model: model)
                .task {
                    #if DEBUG
                    if ProcessInfo.processInfo.arguments.contains("--capture-ui") { await UICapture.run(model) }
                    else if ProcessInfo.processInfo.arguments.contains("--ui-fixture") { await model.prepareFixture() }
                    #endif
                }
                .onReceive(NSWorkspace.shared.notificationCenter.publisher(for: NSWorkspace.sessionDidResignActiveNotification)) { _ in model.lock() }
                .onReceive(NSWorkspace.shared.notificationCenter.publisher(for: NSWorkspace.screensDidSleepNotification)) { _ in model.lock() }
        }.defaultSize(width: 1280, height: 850)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button(L10n.text("Nuevo proyecto…")) { model.showNewProject = true }.keyboardShortcut("n").disabled(model.busy)
                Button(L10n.text("Abrir bóveda…")) { model.openProject() }.keyboardShortcut("o").disabled(model.busy)
            }
            CommandMenu(L10n.text("Bóveda")) {
                Button(L10n.text("Bloquear")) { model.lock() }.keyboardShortcut("l", modifiers: [.command, .shift]).disabled(!model.unlocked)
                Button(L10n.text("Crear respaldo cifrado…")) { model.backup() }.disabled(!model.unlocked || model.busy)
            }
            CommandGroup(replacing: .help) { Button(L10n.text("Ayuda de Bael")) { delegate.showHelp() } }
        }
        Settings { OptionsView().frame(width: 560, height: 640) }
    }
}
final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular); NSApp.activate(ignoringOtherApps: true)
    }
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
    func showHelp() {
        let alert = NSAlert(); alert.messageText = L10n.text("Proteger y restaurar con Bael")
        alert.informativeText = L10n.text("1. Crea un proyecto o abre su bóveda.\n2. Pega texto y añade los fragmentos exactos, o abre un XLSX y elige tratamientos por columna.\n3. Revisa la protección y guarda una copia.\n4. Pide a la IA conservar los tokens exactamente y la columna _SAFE_ID.\n5. Abre Restaurar con la misma bóveda, revisa el resultado y guárdalo.\n\nExcel → texto: copia el informe con sus tokens en Restaurar → Texto.\n\nSolo se exporta la hoja seleccionada, con la primera fila como encabezado. No se calculan fórmulas. Los datos originales y restaurados son sensibles. Crea un respaldo cifrado y guarda su clave por separado.")
        alert.runModal()
    }
}
