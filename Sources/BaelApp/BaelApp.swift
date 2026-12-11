import SwiftUI
import AppKit

@main struct BaelApp: App {
    @AppStorage("language") private var language = "es"
    @State private var model = Self.makeModel()
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate
    private static func makeModel() -> AppModel {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains(where:{$0.hasPrefix("--verify-native-closure-")}),let defaults=UserDefaults(suiteName:"BaelNativeClosure") {
            return AppModel(locations:ProjectLocations(defaults:defaults),security:SecurityPreferences(defaults:defaults))
        }
        if ProcessInfo.processInfo.arguments.contains("--validation-ui"), let defaults=UserDefaults(suiteName:"BaelNativeValidation") {
            return AppModel(locations:ProjectLocations(defaults:defaults),security:SecurityPreferences(defaults:defaults))
        }
        if ProcessInfo.processInfo.arguments.contains(where: { ["--capture-closure","--capture-ui","--verify-report-batch","--capture-inspection","--verify-inspection","--capture-session-security","--verify-session-security","--capture-visual","--capture-options-only"].contains($0) }), let defaults = UserDefaults(suiteName:"BaelUICapture") {
            defaults.removePersistentDomain(forName:"BaelUICapture")
            return AppModel(locations:ProjectLocations(defaults:defaults),security:SecurityPreferences(defaults:defaults))
        }
        if ProcessInfo.processInfo.arguments.contains(where:{ $0.hasPrefix("--verify-external-project-") }), let defaults = UserDefaults(suiteName:"BaelExternalValidation") {
            return AppModel(locations:ProjectLocations(defaults:defaults))
        }
        #endif
        return AppModel()
    }
    var body: some Scene {
        let _ = language
        Window("Bael", id: "workspace") {
            WorkspaceView(model: model)
                .task {
                    delegate.startSessionMonitor(model)
                    #if DEBUG
                    if let command=ProcessInfo.processInfo.arguments.first(where:{$0.hasPrefix("--verify-native-closure-")}) {await NativeClosureCheck.run(model,phase:String(command.dropFirst("--verify-native-closure-".count)))}
                    else if ProcessInfo.processInfo.arguments.contains("--capture-closure") {await ClosureCapture.run(model)}
                    else if ProcessInfo.processInfo.arguments.contains("--capture-options-only") { await VisualCapture.optionsOnly(model) }
                    else if ProcessInfo.processInfo.arguments.contains("--capture-visual") { await VisualCapture.run(model) }
                    else if ProcessInfo.processInfo.arguments.contains("--capture-session-security") { await SecurityCapture.run(model) }
                    else if ProcessInfo.processInfo.arguments.contains("--verify-session-security") { await SecurityCapture.run(model,verifySystem:true) }
                    else if ProcessInfo.processInfo.arguments.contains("--capture-inspection") { await InspectionCapture.run(model) }
                    else if ProcessInfo.processInfo.arguments.contains("--verify-inspection") { await InspectionCapture.run(model,interactive:true) }
                    else if ProcessInfo.processInfo.arguments.contains("--verify-report-batch") { await BatchSandboxCheck.run(model) }
                    else if ProcessInfo.processInfo.arguments.contains("--verify-external-project-create") { await ExternalProjectCheck.create(model) }
                    else if ProcessInfo.processInfo.arguments.contains("--verify-external-project-reopen") { await ExternalProjectCheck.reopen(model) }
                    else if ProcessInfo.processInfo.arguments.contains("--capture-ui") { await UICapture.run(model) }
                    else if ProcessInfo.processInfo.arguments.contains("--ui-fixture") { await model.prepareFixture() }
                    #endif
                }
                .onOpenURL { url in if url.pathExtension.lowercased() == "bael" { model.openProject(at:url) } }
                .onReceive(NSWorkspace.shared.notificationCenter.publisher(for: NSWorkspace.sessionDidResignActiveNotification)) { _ in model.lock(message:"Bóveda bloqueada al suspender o cerrar la sesión de macOS.") }
                .onReceive(NSWorkspace.shared.notificationCenter.publisher(for: NSWorkspace.screensDidSleepNotification)) { _ in model.lock(message:"Bóveda bloqueada al suspender o cerrar la sesión de macOS.") }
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
        Settings { OptionsView(model:model).frame(width: 560, height: 640) }
    }
}
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var sessionMonitor: SessionActivityMonitor?
    func startSessionMonitor(_ model: AppModel) {
        guard sessionMonitor == nil else {return}
        sessionMonitor=SessionActivityMonitor(model:model)
    }
    func applicationWillTerminate(_ notification: Notification) {sessionMonitor?.stop();sessionMonitor=nil}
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
