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
    case project = "Proyecto", protect = "Proteger", restore = "Restaurar", vault = "Bóveda", reports = "Informes", options = "Opciones"
    var id: String { rawValue }
    var symbol: String { switch self { case .project: "folder"; case .protect: "shield.lefthalf.filled"; case .restore: "arrow.uturn.backward"; case .vault: "lock"; case .reports: "doc.on.doc"; case .options: "gearshape" } }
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
    var protectedExport: ProtectedExport?
    var treatmentReceipt: TreatmentReceipt?
    private var deliveredURL: URL?
    var outputDate1904 = false
    var issues: [String] = []
    var processingMode: Page = .protect
    var status: LocalizedMessage = "Todo se procesa en este Mac."
    var error: LocalizedMessage?
    var reportFolder: URL?
    var reportPlan: ReportBatchPlan?
    var reportResult: ReportBatchResult?
    var reportPDF = true
    var reportConsent = false
    var busy = false
    var projectName = ""
    var showNewProject = false
    var recoveryKey = ""
    var showRecovery = false
    var showStoredProjects = false
    var storedProjects: [ProjectSummary] = []
    var backupKey: String?
    var reviewed = false
    var activeSource: URL?
    let locations: ProjectLocations
    init(locations: ProjectLocations = ProjectLocations()) { self.locations = locations }
    let service = Workspace()
    private var task: Task<Void, Never>?
    private var lockedURL: URL?
    private var revision = 0
    var canDeliver: Bool { reviewed && (page != .protect || protectedExport != nil) }
    var appVersion: String { Bundle.main.object(forInfoDictionaryKey:"CFBundleShortVersionString") as? String ?? "development" }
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
        let batch = reportResult
        summary = nil; clearSensitive(); reportResult = batch; page = batch == nil ? .vault : .reports
        status = "Operación cancelada. Bóveda bloqueada; vuelve a abrir el proyecto para continuar."
    }
    func cancel() { task?.cancel() }
    func invalidate() {
        revision += 1; protectedExport = nil; treatmentReceipt = nil; deliveredURL = nil; outputText = nil; outputSheet = nil; reviewed = false; issues = []
    }
    func clearSensitive() {
        reportFolder = nil; reportPlan = nil; reportResult = nil; reportConsent = false
        storedProjects = []; input = ""; rules = []; newValue = ""; workbook = nil; columns = []; selectedSheet = ""; activeSource = nil; recoveryKey = ""; backupKey = nil; invalidate()
    }
    private func vaultSaveURL(name: String, directory: URL? = nil) -> URL? {
        let panel = NSSavePanel(); panel.title = L10n.text("Guardar bóveda del proyecto")
        panel.allowedContentTypes = [UTType(filenameExtension:"bael") ?? .data]
        panel.nameFieldStringValue = VaultFileNames.fileName(for:name)
        panel.directoryURL = directory ?? locations.folder
        panel.canCreateDirectories = true; panel.isExtensionHidden = false
        return panel.runModal() == .OK ? panel.url : nil
    }
    private func remember(_ url: URL, replacing previous: URL? = nil) {
        do { try locations.remember(url,name:summary?.name,replacing:previous) }
        catch { self.error = "La bóveda está guardada, pero no se pudo añadir a Recientes. Puedes abrir su archivo .bael manualmente." }
    }
    func create() {
        let name = projectName.trimmingCharacters(in:.whitespacesAndNewlines)
        guard !name.isEmpty, let destination = vaultSaveURL(name:name) else { return }
        run {
            let summary = try await self.service.create(name:name,at:destination)
            try Task.checkCancellation(); self.clearSensitive(); self.summary = summary; self.lockedURL = summary.url; self.page = .protect
            self.remember(summary.url)
            self.showNewProject = false; self.projectName = ""; self.status = "Proyecto creado. Bóveda cifrada y clave guardada en Keychain."
        }
    }
    func openProject() {
        let panel = NSOpenPanel(); panel.title = L10n.text("Abrir bóveda local"); panel.allowedContentTypes = [UTType(filenameExtension:"bael") ?? .data]; panel.directoryURL = locations.folder
        guard panel.runModal() == .OK, let url = panel.url else { return }
        openProject(at:url)
    }
    func openProject(at url: URL) {
        run {
            let summary = try await self.service.open(url); try Task.checkCancellation()
            self.clearSensitive(); self.storedProjects = []; self.showStoredProjects = false; self.summary = summary; self.lockedURL = summary.url; self.page = .restore
            self.remember(summary.url); self.status = "Bóveda abierta. Abre el documento con tokens en Restaurar, o cambia a Proteger para preparar otros datos."
        }
    }
    func openRecent(_ record: RecentVault) {
        do { openProject(at:try locations.resolve(record)) }
        catch { self.error = "No se pudo localizar esta bóveda. Usa Abrir bóveda para elegir su ubicación actual." }
    }
    func browseStoredProjects() {
        run {
            self.storedProjects = await self.service.localProjects()
            try Task.checkCancellation(); self.showStoredProjects = true
            self.status = "Proyectos anteriores consultados. Elige uno para abrirlo y cambiar su nombre o ubicación."
        }
    }
    func chooseVaultFolder() {
        let panel = NSOpenPanel(); panel.title = L10n.text("Elegir carpeta de bóvedas")
        panel.canChooseFiles = false; panel.canChooseDirectories = true; panel.canCreateDirectories = true
        panel.directoryURL = locations.folder
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do { try locations.setFolder(url) }
        catch { self.error = "No se pudo recordar la carpeta. Elígela de nuevo desde Opciones." }
    }
    func revealVaultFolder(legacy: Bool = false) {
        let folder = legacy ? Workspace.directory : locations.folder
        if folder == Workspace.directory { try? FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true) }
        NSWorkspace.shared.open(folder)
    }
    func revealVault() {
        guard let url = summary?.url else { return }
        NSWorkspace.shared.activateFileViewerSelecting([url])
    }
    func relocateVault() {
        guard let current = summary, let destination = vaultSaveURL(name:current.name,directory:current.url.deletingLastPathComponent()) else { return }
        run {
            let updated = try await self.service.relocate(to:destination); try Task.checkCancellation()
            self.summary = updated; self.lockedURL = updated.url; self.remember(updated.url,replacing:current.url)
            self.status = "Bóveda trasladada. Sus correspondencias y su clave se conservan."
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
        let instructions = text + "\n\n" + L10n.text("Entrega los informes en Word (.docx), conservando los tokens completos en el texto. Los PDF se generan después de restaurar localmente. No necesitas crear un manifiesto; la bóveda .bael y sus claves se quedan en el Mac del usuario.")
        NSPasteboard.general.clearContents(); NSPasteboard.general.setString(instructions, forType: .string); status = "Instrucciones copiadas. Pégalas junto a los datos protegidos."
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
                    self.protectedExport = result.prepared; self.treatmentReceipt = nil; self.deliveredURL = nil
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
                    self.protectedExport = result.prepared; self.treatmentReceipt = nil; self.deliveredURL = nil
                    self.outputSheet = result.sheet; self.summary = result.summary; self.status = "Correspondencias guardadas. Solo se exportará la hoja seleccionada."
                }
                self.outputDate1904 = date1904
            }
            self.reviewed = false
        }
    }
    func exportOutput() {
        guard hasOutput, canDeliver else { return }
        let panel = NSSavePanel(); panel.title = page == .restore ? L10n.text("Guardar resultado restaurado") : L10n.text("Guardar resultado protegido")
        panel.nameFieldStringValue = outputSheet != nil ? L10n.text("Bael-resultado.xlsx") : L10n.text("Bael-resultado.txt")
        panel.allowedContentTypes = outputSheet != nil ? [UTType(filenameExtension: "xlsx") ?? .data] : [.plainText]
        guard panel.runModal() == .OK, let url = panel.url else { return }
        guard ![activeSource, summary?.url].compactMap({$0}).contains(where: { $0.resolvingSymlinksInPath().standardizedFileURL == url.resolvingSymlinksInPath().standardizedFileURL }), url.pathExtension.lowercased() != "bael" else { error = "Elige un archivo nuevo para conservar el original."; return }
        let sheet = outputSheet, text = outputText, date = outputDate1904, prepared = page == .protect ? protectedExport : nil
        run {
            let scope = url.startAccessingSecurityScopedResource(); defer { if scope { url.stopAccessingSecurityScopedResource() } }
            if let prepared {
                self.treatmentReceipt = try await self.service.exportProtected(prepared,to:url,appVersion:self.appVersion)
                self.deliveredURL = url
            } else if let sheet { try await self.service.exportSheet(sheet, date1904: date, to: url) }
            else if let text { try await self.service.exportText(text, to: url) }
            try Task.checkCancellation(); self.status = "Resultado guardado. El original permanece intacto."
        }
    }
    func copyOutput() {
        guard canDeliver, let outputText else { return }
        NSPasteboard.general.clearContents()
        guard NSPasteboard.general.setString(outputText, forType:.string) else { error = "No se pudo copiar el resultado. Vuelve a intentarlo."; return }
        if page == .protect, let protectedExport {
            treatmentReceipt = protectedExport.receipt(delivery:.clipboardUTF8,appVersion:appVersion); deliveredURL = nil
        }
        status = "Resultado copiado al portapapeles por tu acción."
    }
    func exportTreatmentReceipt() {
        guard let receipt = treatmentReceipt else { return }
        let panel = NSSavePanel(); panel.title = L10n.text("Guardar informe técnico")
        panel.nameFieldStringValue = "Bael-\(receipt.inspection.operationID.uuidString).json"; panel.allowedContentTypes = [.json]
        guard panel.runModal() == .OK, let url = panel.url else { return }
        let target = url.resolvingSymlinksInPath().standardizedFileURL
        guard url.pathExtension.lowercased() == "json", ![activeSource, summary?.url, deliveredURL].compactMap({$0}).contains(where: { $0.resolvingSymlinksInPath().standardizedFileURL == target }) else {
            error = "Elige un archivo JSON nuevo para el informe técnico."; return
        }
        run {
            let access = ScopedFileAccess(url); defer { withExtendedLifetime(access) {} }
            try await self.service.exportReceipt(receipt,to:url)
            self.status = "Informe técnico guardado. No contiene originales ni claves."
        }
    }
    func paste() {
        if let value = NSPasteboard.general.string(forType: .string) {
            guard value.utf8.count <= (page == .restore ? 4_000_000 : 2_000_000) else { error = "El texto supera el límite: 2 MB al proteger y 4 MB al restaurar."; return }
            input = value; rules = []; invalidate()
        }
    }
    func backup() {
        let panel = NSSavePanel(); panel.directoryURL = locations.folder; panel.nameFieldStringValue = summary.map { String(VaultFileNames.fileName(for:$0.name).dropLast(5)) + ".baelbackup" } ?? L10n.text("Bael-respaldo.baelbackup"); panel.allowedContentTypes = [UTType(filenameExtension: "baelbackup") ?? .data]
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
        guard let destination = vaultSaveURL(name:L10n.text("Proyecto recuperado")) else { return }
        run {
            let scope = url.startAccessingSecurityScopedResource(); defer { if scope { url.stopAccessingSecurityScopedResource() } }
            let summary = try await self.service.recover(url, recovery: recovery, to: destination); try Task.checkCancellation()
            self.clearSensitive(); self.summary = summary; self.lockedURL = summary.url; self.showRecovery = false; self.page = .restore; self.remember(summary.url); self.status = "Respaldo recuperado como un proyecto independiente."
        }
    }
    func exportReportProfile() {
        guard let sheet = outputSheet else { return }
        let panel = NSSavePanel(); panel.nameFieldStringValue = "bael-profile.json"; panel.allowedContentTypes = [.json]
        guard panel.runModal() == .OK, let url = panel.url else { return }
        run {
            let access = ScopedFileAccess(url); defer { withExtendedLifetime(access) {} }
            try await self.service.reportProfile(sheet,to:url)
            self.status = "Perfil opcional guardado para el generador docente. Los Word de otras IA no lo necesitan."
        }
    }
    func chooseReportFolder() {
        let panel = NSOpenPanel(); panel.title = L10n.text("Elegir carpeta de informes")
        panel.canChooseDirectories = true; panel.canChooseFiles = false
        guard panel.runModal() == .OK, let url = panel.url else { return }
        reportPlan = nil; reportFolder = nil; reportConsent = false
        run {
            let access = ScopedFileAccess(url); defer { withExtendedLifetime(access) {} }
            let plan = try await self.service.reportPlan(in:url)
            try Task.checkCancellation()
            self.reportFolder = url; self.reportPlan = plan; self.reportResult = nil; self.reportConsent = false
            self.status = "Lote cargado. Revisa el proyecto y el destino antes de restaurar."
        }
    }
    func restoreReports() {
        guard reportConsent, let source = reportFolder, let expected = reportPlan else { return }
        let panel = NSOpenPanel(); panel.title = L10n.text("Elegir carpeta de salida")
        panel.canChooseDirectories = true; panel.canChooseFiles = false; panel.canCreateDirectories = true
        guard panel.runModal() == .OK, let parent = panel.url else { return }
        let pdf = reportPDF
        run {
            let sourceAccess = ScopedFileAccess(source), outputAccess = ScopedFileAccess(parent)
            defer { withExtendedLifetime((sourceAccess,outputAccess)) {} }
            let plan = try await self.service.reportPlan(in:source)
            guard plan.fingerprint == expected.fingerprint else {
                throw BaelError.invalid("El lote cambió. Vuelve a elegir la carpeta antes de restaurar.")
            }
            let output = try ReportBatch.newOutput(in:parent,source:source)
            var result = ReportBatchResult(output:output,reports:[],cancelled:false)
            for reference in plan.sources {
                if Task.isCancelled { result.cancelled = true; break }
                self.status = "Restaurando informe \(result.reports.count + 1) de \(plan.sources.count)…"
                var outcome = ReportOutcome(id:reference.id,file:reference.file,state:.invalid,references:0,unknown:[],message:"No se pudo restaurar este Word. Revisa el archivo y vuelve a intentarlo.",pdf:false)
                do {
                    let prepared = try await self.service.prepareReport(reference,plan:plan,in:source)
                    outcome.references = prepared.word.restored; outcome.unknown = prepared.word.unknown
                    if !prepared.word.unknown.isEmpty {
                        outcome.state = .unknown; outcome.message = "Word sin exportar: contiene referencias sin correspondencia."
                    } else if prepared.word.restored == 0 {
                        outcome.state = .noTokens; outcome.message = "Word sin exportar: no contiene tokens Bael que se puedan restaurar."
                    } else {
                        let destination = try ReportBatch.write(prepared,to:output)
                        outcome.file = prepared.relativeOutput; outcome.state = .restored; outcome.message = "Word restaurado."
                        if pdf {
                            do { try ReportPDF.write(prepared,docx:destination); outcome.pdf = true; outcome.message = "Word y PDF restaurados. Revisa la composición del PDF." }
                            catch is CancellationError { result.cancelled = true }
                            catch { outcome.state = .pdfFailed; outcome.message = (error as? BaelError)?.message.rendered(language:"es") ?? "No se pudo crear el PDF. El Word restaurado se conserva." }
                        }
                    }
                } catch is CancellationError { result.cancelled = true; break }
                catch { outcome.message = (error as? BaelError)?.message.rendered(language:"es") ?? outcome.message }
                result.reports.append(outcome)
                self.reportResult = result
                await Task.yield()
            }
            if Task.isCancelled { result.cancelled = true }
            try ReportBatch.saveSummary(result)
            self.reportResult = result
            self.status = "Lote terminado. Revisa el resumen y los documentos restaurados."
        }
    }
    func revealReportOutput() {
        if let output = reportResult?.output { NSWorkspace.shared.open(output) }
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
