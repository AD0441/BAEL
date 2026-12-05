import SwiftUI
import AppKit
import UniformTypeIdentifiers
import Observation
import BaelCore
import BaelFormats

struct EditableRule: Identifiable {
    let id: Int
    let title: String
    var rule: ColumnRule
}
enum Page: String, CaseIterable, Identifiable {
    case project = "Proyecto", protect = "Proteger", restore = "Restaurar", vault = "Bóveda", options = "Opciones"
    var id: String { rawValue }
    var symbol: String { switch self { case .project: "folder"; case .protect: "shield.lefthalf.filled"; case .restore: "arrow.uturn.backward"; case .vault: "lock"; case .options: "gearshape" } }
}
enum InputKind: String, CaseIterable, Identifiable { case text = "Texto", excel = "Excel"; var id: String { rawValue } }

@Observable final class AppModel {
    var page: Page = .project
    var kind: InputKind = .text
    var summary: ProjectSummary?
    var input = ""
    var rules: [TextRule] = []
    var newValue = ""
    var newCategory: TokenCategory = .person
    var workbook: Workbook?
    var selectedSheet = ""
    var columns: [EditableRule] = []
    var categories = Set(TokenCategory.allCases)
    var outputText: String?
    var outputSheet: Sheet?
    var outputDate1904 = false
    var issues: [String] = []
    var processingMode: Page = .protect
    var status: LocalizedMessage = "Todo se procesa en este Mac."
    var error: LocalizedMessage?
    var busy = false
    var projectName = ""
    var showNewProject = false
    var recoveryKey = ""
    var showRecovery = false
    var backupKey: String?
    var reviewed = false
    var activeSource: URL?
    let service = Workspace()
    private var task: Task<Void, Never>?
    private var lockedURL: URL?
    private var revision = 0
    var hasOutput: Bool { outputText != nil || outputSheet != nil }
    var sheet: Sheet? { workbook?.sheets.first { $0.id == selectedSheet } }
    var unlocked: Bool { summary != nil }

    func run(_ action: @escaping @MainActor () async throws -> Void) {
        guard !busy else { return }
        busy = true; error = nil; status = "Procesando…"
        task = Task {
            defer { busy = false; task = nil }
            do { try await action(); if Task.isCancelled { await self.cancelledSession() } }
            catch is CancellationError { await self.cancelledSession() }
            catch { if Task.isCancelled { await self.cancelledSession() } else { self.error = (error as? BaelError)?.message ?? "No se pudo completar la operación. Revisa el archivo y vuelve a intentarlo."; status = "La operación no se completó." } }
        }
    }
    private func cancelledSession() async {
        await service.lock()
        summary = nil; clearSensitive(); page = .vault
        status = "Operación cancelada. Bóveda bloqueada; vuelve a abrir el proyecto para continuar."
    }
    func cancel() { task?.cancel() }
    func invalidate() {
        revision += 1; outputText = nil; outputSheet = nil; reviewed = false; issues = []
    }
    func clearSensitive() {
        input = ""; rules = []; newValue = ""; workbook = nil; columns = []; selectedSheet = ""; activeSource = nil; recoveryKey = ""; backupKey = nil; invalidate()
    }
    func create() {
        let name = projectName
        run {
            let summary = try await self.service.create(name: name)
            try Task.checkCancellation(); self.clearSensitive(); self.summary = summary; self.lockedURL = summary.url; self.page = .protect
            self.showNewProject = false; self.projectName = ""; self.status = "Proyecto creado. Bóveda cifrada y clave guardada en Keychain."
        }
    }
    func openProject() {
        let panel = NSOpenPanel(); panel.title = L10n.text("Abrir bóveda local"); panel.allowedContentTypes = [UTType(filenameExtension: "bael") ?? .data]; panel.directoryURL = Workspace.directory
        guard panel.runModal() == .OK, let url = panel.url else { return }
        run {
            let scope = url.startAccessingSecurityScopedResource(); defer { if scope { url.stopAccessingSecurityScopedResource() } }
            let summary = try await self.service.open(url); try Task.checkCancellation()
            self.clearSensitive(); self.summary = summary; self.lockedURL = summary.url; self.page = .protect; self.status = "Bóveda abierta."
        }
    }
    func unlock() {
        guard let url = lockedURL else { openProject(); return }
        run { let summary = try await self.service.open(url); try Task.checkCancellation(); self.summary = summary; self.status = "Bóveda desbloqueada." }
    }
    func lock() {
        task?.cancel(); summary = nil; clearSensitive(); page = .vault; status = "Bóveda bloqueada."
        Task { await service.lock() }
    }
    func importFile() {
        let panel = NSOpenPanel(); panel.title = kind == .excel ? L10n.text("Abrir Excel") : L10n.text("Abrir texto UTF-8")
        panel.allowedContentTypes = kind == .excel ? [UTType(filenameExtension: "xlsx") ?? .data] : [.plainText]
        guard panel.runModal() == .OK, let url = panel.url else { return }
        let kind = kind, restoring = page == .restore
        run {
            let scope = url.startAccessingSecurityScopedResource(); defer { if scope { url.stopAccessingSecurityScopedResource() } }
            if kind == .excel {
                let book = try await self.service.readWorkbook(url); try Task.checkCancellation()
                self.workbook = book; self.selectedSheet = book.sheets.first?.id ?? ""; self.configureColumns()
            } else { let text = try await self.service.readText(url, restoring: restoring); try Task.checkCancellation(); self.input = text; self.rules = [] }
            self.activeSource = url; self.invalidate(); self.status = "Archivo cargado. Revisa los campos antes de continuar."
        }
    }
    func configureColumns() {
        guard let sheet else { columns = []; return }
        columns = (sheet.rows.first ?? []).enumerated().map { i, cell in
            let name = cell.display.lowercased()
            let category: TokenCategory = name.contains("rut") ? .rut : name.contains("correo") || name.contains("email") ? .email : name.contains("nombre") ? .person : .text
            return EditableRule(id: i, title: cell.display.isEmpty ? L10n.text("Columna \(i+1)") : cell.display, rule: ColumnRule(.keep, category))
        }
        invalidate()
    }
    func addRule() {
        guard !newValue.isEmpty, !rules.contains(where: { $0.value == newValue }) else { return }
        rules.append(TextRule(newValue, newCategory)); newValue = ""; invalidate()
    }
    func detect() {
        let input = input
        run {
            let suggestions = await self.service.suggestions(in: input); try Task.checkCancellation()
            for rule in suggestions where !self.rules.contains(where: { $0.value == rule.value }) { self.rules.append(rule) }
            self.invalidate(); self.status = "Sugerencias añadidas. Revisa su alcance; los nombres requieren selección manual."
        }
    }
    func copyInstructions() {
        let text = L10n.text("Analiza únicamente los datos proporcionados. Conserva exactamente cada token [[TIPO_…]]: no lo traduzcas, modifiques ni inventes otros. Mantén la columna _SAFE_ID al ordenar o filtrar filas, y no reasignes tokens a otro registro. Conserva los encabezados originales. Si produces un informe narrativo, incluye los tokens completos para cada persona o dato citado. No intentes reconstruir identidades ni elimines referencias necesarias para la restauración local.")
        NSPasteboard.general.clearContents(); NSPasteboard.general.setString(text, forType: .string); status = "Instrucciones copiadas. Pégalas junto a los datos protegidos."
    }
    func process() {
        let currentRevision = revision, restoring = page == .restore, input = input, rules = rules, categories = categories, kind = kind, sheet = sheet, columns = columns, date1904 = workbook?.date1904 ?? false
        run {
            if kind == .text {
                if restoring {
                    let result = try await self.service.restoreText(input, categories: categories); try Task.checkCancellation()
                    guard currentRevision == self.revision else { return }
                    self.outputText = result.text; self.issues = result.unknown
                    self.status = "\(result.restored) referencias restauradas · \(result.unknown.count) incidencias."
                } else {
                    let result = try await self.service.protectText(input, rules: rules); try Task.checkCancellation()
                    guard currentRevision == self.revision else { return }
                    self.outputText = result.text; self.summary = result.summary; self.status = "Correspondencias guardadas. Revisa la vista previa antes de exportar."
                }
            } else {
                guard let sheet else { throw BaelError.invalid("Abre un archivo Excel y elige una hoja.") }
                if restoring {
                    let result = try await self.service.restoreSheet(sheet, categories: categories, date1904: date1904); try Task.checkCancellation()
                    guard currentRevision == self.revision else { return }
                    self.outputSheet = result.sheet; self.issues = result.issues; self.status = "Tabla restaurada. Revisa las incidencias antes de exportar."
                } else {
                    let result = try await self.service.protectSheet(sheet, rules: columns.map(\.rule), date1904: date1904); try Task.checkCancellation()
                    guard currentRevision == self.revision else { return }
                    self.outputSheet = result.sheet; self.summary = result.summary; self.status = "Correspondencias guardadas. Solo se exportará la hoja seleccionada."
                }
                self.outputDate1904 = date1904
            }
            self.reviewed = false
        }
    }
    func exportOutput() {
        guard hasOutput, reviewed else { return }
        let panel = NSSavePanel(); panel.title = page == .restore ? L10n.text("Guardar resultado restaurado") : L10n.text("Guardar resultado protegido")
        panel.nameFieldStringValue = outputSheet != nil ? L10n.text("Bael-resultado.xlsx") : L10n.text("Bael-resultado.txt")
        panel.allowedContentTypes = outputSheet != nil ? [UTType(filenameExtension: "xlsx") ?? .data] : [.plainText]
        guard panel.runModal() == .OK, let url = panel.url else { return }
        guard url.standardizedFileURL != activeSource?.standardizedFileURL, url.pathExtension.lowercased() != "bael" else { error = "Elige un archivo nuevo para conservar el original."; return }
        let sheet = outputSheet, text = outputText, date = outputDate1904
        run {
            let scope = url.startAccessingSecurityScopedResource(); defer { if scope { url.stopAccessingSecurityScopedResource() } }
            if let sheet { try await self.service.exportSheet(sheet, date1904: date, to: url) }
            else if let text { try await self.service.exportText(text, to: url) }
            try Task.checkCancellation(); self.status = "Resultado guardado. El original permanece intacto."
        }
    }
    func copyOutput() {
        guard reviewed, let outputText else { return }
        NSPasteboard.general.clearContents(); NSPasteboard.general.setString(outputText, forType: .string); status = "Resultado copiado al portapapeles por tu acción."
    }
    func paste() {
        if let value = NSPasteboard.general.string(forType: .string) {
            guard value.utf8.count <= (page == .restore ? 4_000_000 : 2_000_000) else { error = "El texto supera el límite: 2 MB al proteger y 4 MB al restaurar."; return }
            input = value; rules = []; invalidate()
        }
    }
    func backup() {
        let panel = NSSavePanel(); panel.nameFieldStringValue = L10n.text("Bael-respaldo.baelbackup"); panel.allowedContentTypes = [UTType(filenameExtension: "baelbackup") ?? .data]
        guard panel.runModal() == .OK, let url = panel.url else { return }
        run {
            let scope = url.startAccessingSecurityScopedResource(); defer { if scope { url.stopAccessingSecurityScopedResource() } }
            let key = try await self.service.backup(to: url); try Task.checkCancellation(); self.backupKey = key; self.status = "Respaldo cifrado guardado. Conserva la clave por separado."
        }
    }
    func recover() {
        let panel = NSOpenPanel(); panel.title = L10n.text("Importar respaldo cifrado"); panel.allowedContentTypes = [UTType(filenameExtension: "baelbackup") ?? .data]
        guard panel.runModal() == .OK, let url = panel.url else { return }
        let recovery = recoveryKey
        run {
            let scope = url.startAccessingSecurityScopedResource(); defer { if scope { url.stopAccessingSecurityScopedResource() } }
            let summary = try await self.service.recover(url, recovery: recovery); try Task.checkCancellation()
            self.clearSensitive(); self.summary = summary; self.lockedURL = summary.url; self.showRecovery = false; self.page = .protect; self.status = "Respaldo recuperado como un proyecto independiente."
        }
    }
    func demo() {
        input = "La estudiante Alicia Ejemplo (alicia@example.invalid, RUT 11.111.111-1) tiene promedio 4,2 y asistencia del 65%.\n\nBruno Prueba tiene promedio 6,1 y asistencia del 95%."
        rules = [TextRule("Alicia Ejemplo", .person), TextRule("Bruno Prueba", .person)] + TokenEngine.suggestions(in: input)
        kind = .text; page = .protect; invalidate(); status = "Datos ficticios para explorar el recorrido."
    }
    func prepareFixture() async {
        do { summary = try await service.fixture(); demo() } catch { self.error = "No se pudo cargar el ejemplo." }
    }
}
