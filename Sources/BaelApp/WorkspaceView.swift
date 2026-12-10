import SwiftUI
import BaelCore
import BaelFormats

struct WorkspaceView: View {
    @Bindable var model: AppModel
    @AppStorage("language") private var language = "es"
    @AppStorage("appearance") private var appearance = "Sistema"
    var body: some View {
        NavigationSplitView {
            VStack(spacing: 0) {
                List(Page.allCases, selection: Binding<Page?>(get: { model.page }, set: { if let page = $0 { model.page = page } })) { page in Label { Text(L10n.lookup(page.rawValue)) } icon: { Image(systemName: page.symbol).symbolRenderingMode(.monochrome).foregroundStyle(Brand.accent) }.tag(page).padding(.vertical, 3) }
                    .listStyle(.sidebar).disabled(model.busy)
                Divider(); BrandFooter()
            }.navigationSplitViewColumnWidth(min: 195, ideal: 225, max: 290)
        } detail: {
            VStack(spacing: 0) {
                Group {
                    switch model.page {
                    case .project: ProjectView(model: model)
                    case .vault: VaultView(model: model)
                    case .options: OptionsView(model:model)
                    case .reports: if model.unlocked || model.reportResult != nil { ReportBatchView(model:model) } else { LockedView(model:model) }
                    case .protect, .restore:
                        if model.unlocked { ProcessingView(model: model) }
                        else { LockedView(model: model) }
                    }
                }.frame(maxWidth: .infinity, maxHeight: .infinity)
                Divider()
                HStack(spacing: 10) {
                    if model.busy { ProgressView().controlSize(.small); Button(L10n.text("Cancelar")) { model.cancel() }.controlSize(.small) }
                    else { Image(systemName: model.unlocked ? "lock.open" : "lock").foregroundStyle(.secondary) }
                    Text(L10n.text(model.status)).font(.caption).lineLimit(2)
                    Spacer()
                    Text(L10n.text("Local · Sin conexión")).font(.caption).foregroundStyle(.secondary)
                }.padding(.horizontal, 20).padding(.vertical, 10)
            }.background(Color(nsColor: .windowBackgroundColor))
        }
        .frame(minWidth: 940, minHeight: 640)
        .tint(Brand.accent)
        .environment(\.locale, Locale(identifier: language))
        .id(language)
        .preferredColorScheme(appearance == "Claro" ? .light : appearance == "Oscuro" ? .dark : nil)
        .navigationTitle("Bael")
        .toolbar {
            ToolbarItemGroup {
                Button(L10n.text("Nuevo proyecto"), systemImage: "folder.badge.plus") { model.showNewProject = true }.help(L10n.text("Crear proyecto")).disabled(model.busy)
                Button(L10n.text("Abrir bóveda"), systemImage: "folder") { model.openProject() }.help(L10n.text("Abrir bóveda")).disabled(model.busy)
                if model.unlocked { Button(L10n.text("Bloquear"), systemImage: "lock") { model.lock() }.help(L10n.text("Bloquear y retirar los datos de la vista")) }
            }
        }
        .toolbarRole(.editor)
        .sheet(isPresented: $model.showNewProject) { NewProjectView(model: model) }
        .sheet(isPresented: $model.showStoredProjects) { StoredProjectsView(model:model) }
        .sheet(isPresented: $model.showRecovery) { RecoveryView(model: model) }
        .sheet(isPresented: Binding(get: { model.backupKey != nil }, set: { if !$0 { model.backupKey = nil } })) { BackupKeyView(model: model) }
        .alert(L10n.text("No se pudo completar"), isPresented: Binding(get: { model.error != nil }, set: { if !$0 { model.error = nil } })) { Button(L10n.text("Aceptar")) { model.error = nil } } message: { Text(L10n.text(model.error ?? "")) }
        .onChange(of: model.page) { _, page in
            if page == .protect || page == .restore {
                if page != model.processingMode { model.invalidate() }
                model.processingMode = page
            }
        }
    }
}
private struct ProjectView: View {
    @Bindable var model: AppModel
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 26) {
                BaelMark().stroke(style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round)).foregroundStyle(Brand.accent).frame(width: 82, height: 82)
                VStack(alignment: .leading, spacing: 12) {
                    Text(L10n.text("Protege los datos.\nRecupera su contexto.")).font(.system(size: 32, weight: .semibold))
                    Text(L10n.text("Prepara Excel y textos para analizarlos fuera de tu Mac. Las correspondencias permanecen en una bóveda cifrada local.")).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                }
                HStack {
                    Button(L10n.text("Crear proyecto…")) { model.showNewProject = true }.buttonStyle(.borderedProminent)
                    Button(L10n.text("Abrir bóveda…")) { model.openProject() }
                }
                if !model.locations.recent.isEmpty {
                    Divider()
                    Text(L10n.text("Proyectos recientes")).font(.headline)
                    ForEach(model.locations.recent.prefix(5)) { record in
                        HStack(alignment:.top) {
                            Image(systemName:"lock.doc").foregroundStyle(Brand.accent)
                            VStack(alignment:.leading,spacing:4) {
                                Button(record.title) { model.openRecent(record) }.buttonStyle(.link)
                                Text(record.opened,format:.dateTime.day().month().year()).font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                        }
                    }
                }
                HStack {
                    Button(L10n.text("Mostrar carpeta de bóvedas")) { model.revealVaultFolder() }.buttonStyle(.link)
                    Button(L10n.text("Buscar proyectos anteriores…")) { model.browseStoredProjects() }.buttonStyle(.link)
                }
                Divider()
                VStack(alignment: .leading, spacing: 18) {
                    WorkflowLine(symbol: "slider.horizontal.3", title: L10n.text("Elige qué proteger"), detail: L10n.text("Conserva los datos útiles y sustituye o retira los identificadores."))
                    WorkflowLine(symbol: "checkmark.shield", title: L10n.text("Revisa antes de compartir"), detail: L10n.text("Exporta una copia limpia; el archivo original permanece intacto."))
                    WorkflowLine(symbol: "arrow.uturn.backward", title: L10n.text("Recupera en otro formato"), detail: L10n.text("Los tokens de una tabla también se restauran dentro de un informe de texto."))
                }
                if let summary = model.summary {
                    Divider()
                    HStack { Label(summary.name, systemImage: "lock.open").font(.headline); Spacer(); Button(L10n.text("Continuar")) { model.page = .protect } }
                    Button(L10n.text("Cargar ejemplo ficticio")) { model.demo() }
                }
                Text(L10n.text("Simplicidad con impacto. Concéntrate en lo que vale la pena.")).font(.caption).foregroundStyle(.secondary)
            }.padding(40).frame(maxWidth: 780, alignment: .leading).frame(maxWidth: .infinity, alignment: .center)
        }.disabled(model.busy)
    }
}
private struct WorkflowLine: View {
    let symbol: String, title: String, detail: String
    var body: some View { HStack(alignment: .top, spacing: 14) { Image(systemName: symbol).foregroundStyle(Brand.accent).frame(width: 24); VStack(alignment: .leading, spacing: 4) { Text(title).font(.headline); Text(detail).foregroundStyle(.secondary) } } }
}
private struct LockedView: View {
    @Bindable var model: AppModel
    var body: some View {
        ContentUnavailableView {
            Label(L10n.text("Abre tu bóveda"), systemImage: "lock")
        } description: { Text(L10n.text("Las correspondencias solo están disponibles con el proyecto desbloqueado.")) }
        actions: { Button(L10n.text("Desbloquear")) { model.unlock() }.buttonStyle(.borderedProminent); Button(L10n.text("Crear proyecto…")) { model.showNewProject = true } }
    }
}
private struct ProcessingView: View {
    @Bindable var model: AppModel
    private var restoring: Bool { model.page == .restore }
    var body: some View {
        ScrollView {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(restoring ? L10n.text("Restaurar datos") : L10n.text("Proteger datos")).font(.system(size: 26, weight: .semibold))
                    Text(model.summary?.name ?? "").foregroundStyle(.secondary)
                }
                Spacer()
                Picker(L10n.text("Entrada"), selection: $model.kind) { ForEach(InputKind.allCases) { Text(L10n.lookup($0.rawValue)).tag($0) } }.pickerStyle(.segmented).frame(width: 170)
            }
            HStack {
                Button(model.kind == .excel ? L10n.text("Abrir Excel…") : L10n.text("Abrir texto…"), systemImage: "doc.badge.plus") { model.importFile() }
                if model.kind == .text { Button(L10n.text("Pegar"), systemImage: "clipboard") { model.paste() } }
                Spacer()
                if !restoring && model.kind == .text { Button(L10n.text("Ejemplo ficticio")) { model.demo() } }
            }
            if restoring {
                DisclosureGroup(L10n.text("Categorías a restaurar · \(model.categories.count) de \(TokenCategory.allCases.count)")) {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 130))], alignment: .leading) {
                        ForEach(TokenCategory.allCases) { category in
                            Toggle(L10n.lookup(category.title), isOn: Binding(get: { model.categories.contains(category) }, set: { value in
                                if value { model.categories.insert(category) } else { model.categories.remove(category) }; model.invalidate()
                            }))
                        }
                    }.padding(.vertical, 8)
                }
            }
            if model.kind == .text { TextInputView(model: model, restoring: restoring) }
            else { ExcelInputView(model: model, restoring: restoring) }
            HStack(alignment: .center) {
                Text(restoring ? L10n.text("Los tokens alterados se conservarán como incidencias. Revisa el resultado antes de compartirlo.") : L10n.text("Revisa también los datos que conservas: el contexto puede permitir identificar a una persona."))
                    .font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 16)
                Button(restoring ? L10n.text("Preparar restauración") : L10n.text("Revisar protección")) { model.process() }
                    .buttonStyle(.borderedProminent).disabled(model.busy || (model.kind == .text ? model.input.isEmpty || (!restoring && model.rules.isEmpty) : model.sheet == nil))
            }
            if model.hasOutput { OutputView(model: model) }
        }
        .padding(24)
        }
        .disabled(model.busy)
        .onChange(of: model.kind) { _, _ in model.invalidate() }
    }
}
private struct TextInputView: View {
    @Bindable var model: AppModel
    let restoring: Bool
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(restoring ? L10n.text("Texto con tokens") : L10n.text("Texto original")).font(.headline)
            TextEditor(text: $model.input).font(.body).scrollContentBackground(.visible)
                .frame(height: model.hasOutput ? 150 : 210).border(Color(nsColor: .separatorColor)).accessibilityLabel(L10n.text("Texto de entrada"))
                .onChange(of: model.input) { _, _ in model.invalidate() }
            if !restoring {
                HStack {
                    TextField(L10n.text("Dato o fragmento exacto a proteger"), text: $model.newValue).textFieldStyle(.roundedBorder).onSubmit { model.addRule() }
                    Picker(L10n.text("Tipo"), selection: $model.newCategory) { ForEach(TokenCategory.allCases) { Text(L10n.lookup($0.title)).tag($0) } }.labelsHidden().frame(width: 125)
                    Button(L10n.text("Añadir")) { model.addRule() }.disabled(model.newValue.isEmpty)
                    Button(L10n.text("Detectar")) { model.detect() }.help(L10n.text("Sugerir correos, RUT y móviles chilenos. Los nombres requieren selección manual."))
                }
                if !model.rules.isEmpty {
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 6) {
                            ForEach(model.rules) { rule in
                                HStack { Text(rule.value).lineLimit(1); Spacer(); Text(L10n.lookup(rule.category.title)).font(.caption).foregroundStyle(.secondary)
                                    Button(L10n.text("Quitar"), systemImage: "xmark.circle") { model.rules.removeAll { $0.id == rule.id }; model.invalidate() }.labelStyle(.iconOnly).buttonStyle(.plain).help(L10n.text("Quitar regla"))
                                }.padding(.vertical, 3)
                            }
                        }
                    }.frame(maxHeight: 104)
                    Text(L10n.text("\(model.rules.count) reglas · coincidencia exacta, sensible a mayúsculas. Revisa variantes y otras menciones.")).font(.caption).foregroundStyle(.secondary)
                }
            }
        }
    }
}
private struct ExcelInputView: View {
    @Bindable var model: AppModel
    let restoring: Bool
    var body: some View {
        if let workbook = model.workbook, let sheet = model.sheet {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Picker(L10n.text("Hoja"), selection: $model.selectedSheet) { ForEach(workbook.sheets) { Text($0.name).tag($0.id) } }.frame(maxWidth: 380)
                        .onChange(of: model.selectedSheet) { _, _ in model.configureColumns() }
                    Spacer()
                    Text(L10n.text("\(max(0,sheet.rows.count-1)) registros · \(sheet.width) columnas")).font(.caption).foregroundStyle(.secondary)
                }
                if !restoring {
                    List($model.columns) { $column in
                        HStack { Text(column.title).frame(maxWidth: .infinity, alignment: .leading).lineLimit(1)
                            Picker(L10n.text("Tratamiento de \(column.title)"), selection: $column.rule.treatment) { ForEach(Treatment.allCases) { Text(L10n.lookup($0.title)).tag($0) } }.labelsHidden().frame(width: 180)
                            Picker(L10n.text("Categoría de \(column.title)"), selection: $column.rule.category) { ForEach(TokenCategory.allCases) { Text(L10n.lookup($0.title)).tag($0) } }.labelsHidden().frame(width: 125).disabled(column.rule.treatment == .keep)
                        }.padding(.vertical, 3)
                    }.frame(minHeight: 110, maxHeight: 180).onChange(of: model.columns.map(\.rule)) { _, _ in model.invalidate() }
                }
                SheetPreview(sheet: sheet).frame(height: 160)
                Text(L10n.text("Vista previa: hasta 20 filas y 8 columnas. La primera fila se usa como encabezado. Fechas: seriales Excel conservados con su sistema original.")).font(.caption).foregroundStyle(.secondary)
                DisclosureGroup(L10n.text("Alcance de la exportación")) {
                    VStack(alignment: .leading, spacing: 6) { ForEach(workbook.notices, id: \.self) { Text(L10n.lookup($0)) }; Text(L10n.text("Solo se exporta la hoja seleccionada. Fórmulas, errores y formatos de fecha personalizados se rechazan.")) }.font(.caption).foregroundStyle(.secondary).padding(.top, 5)
                }
            }
        } else {
            ContentUnavailableView(L10n.text("Abre un archivo Excel"), systemImage: "tablecells", description: Text(L10n.text("Libros .xlsx sin contraseña. Elige una hoja y revisa qué tratamiento aplicar a cada columna.")))
        }
    }
}
// Preview IDs represent fixed coordinates in an immutable sheet snapshot. New results get a new sheet ID.
struct SheetPreview: View {
    private struct PreviewCell: Identifiable { let id: String; let text: String }
    private struct PreviewRow: Identifiable { let id: String; let header: Bool; let cells: [PreviewCell] }
    let sheet: Sheet
    private var rows: [PreviewRow] {
        sheet.rows.prefix(21).enumerated().map { r, row in
            PreviewRow(id: "\(sheet.id):\(r)", header: r == 0, cells: row.prefix(8).enumerated().map { c, cell in PreviewCell(id: "\(sheet.id):\(r):\(c)", text: cell.display) })
        }
    }
    var body: some View {
        ScrollView([.horizontal, .vertical]) {
            Grid(alignment: .leading, horizontalSpacing: 0, verticalSpacing: 0) {
                ForEach(rows) { row in
                    GridRow {
                        ForEach(row.cells) { cell in
                            Text(cell.text.isEmpty ? "—" : cell.text).font(row.header ? .system(size: 12, weight: .semibold) : .system(size: 12))
                                .lineLimit(2).frame(width: 160, alignment: .leading).padding(8)
                                .background(row.header ? Color(nsColor: .controlBackgroundColor) : Color(nsColor: .textBackgroundColor))
                                .overlay(alignment: .bottom) { Divider() }
                        }
                    }
                }
            }
        }.border(Color(nsColor: .separatorColor))
    }
}
private struct OutputView: View {
    @Bindable var model: AppModel
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Divider()
            HStack { Label(L10n.text("Vista previa del resultado"), systemImage: "doc.text.magnifyingglass").font(.headline); Spacer(); Text(model.page == .restore ? L10n.text("Contiene datos restaurados") : L10n.text("Bóveda guardada")).font(.caption).foregroundStyle(.secondary) }
            if model.page == .protect { Button(L10n.text("Copiar instrucciones para la IA")) { model.copyInstructions() }.buttonStyle(.link).font(.caption) }
            if let text = model.outputText {
                ScrollView { Text(text).textSelection(.enabled).frame(maxWidth: .infinity, alignment: .leading).padding(10) }.frame(minHeight: 70, maxHeight: 130).background(Color(nsColor: .textBackgroundColor)).border(Color(nsColor: .separatorColor))
            }
            if let sheet = model.outputSheet { SheetPreview(sheet: sheet).frame(height: 120) }
            if model.page == .protect, let prepared = model.protectedExport {
                ProtectionInspectionView(inspection:prepared.inspection,receipt:model.treatmentReceipt,onSave:model.exportTreatmentReceipt)
            }
            if model.outputSheet != nil && model.page == .protect {
                Button(L10n.text("Guardar perfil opcional para el generador docente…")) { model.exportReportProfile() }.disabled(!model.canDeliver)
            }
            if !model.issues.isEmpty {
                DisclosureGroup(L10n.text("\(model.issues.count) referencias sin restaurar · revisar")) {
                    ScrollView { VStack(alignment: .leading) { ForEach(model.issues, id: \.self) { Text(L10n.lookup($0)).font(.caption).textSelection(.enabled) } } }.frame(maxHeight: 80)
                }.foregroundStyle(.orange)
            }
            HStack {
                Toggle(L10n.text("He revisado el resultado y las incidencias"), isOn: $model.reviewed).toggleStyle(.checkbox)
                Spacer()
                if model.outputText != nil { Button(L10n.text("Copiar")) { model.copyOutput() }.disabled(!model.canDeliver) }
                Button(L10n.text("Guardar resultado…")) { model.exportOutput() }.disabled(!model.canDeliver)
            }
        }
    }
}
private struct VaultView: View {
    @Bindable var model: AppModel
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Text(L10n.text("Tu bóveda local")).font(.system(size: 26, weight: .semibold))
                Text(L10n.text("Las correspondencias están cifradas en este Mac. El archivo que compartes contiene los tokens; la bóveda conserva los datos para recuperarlos.")).foregroundStyle(.secondary)
                if let summary = model.summary {
                    LabeledContent(L10n.text("Proyecto"), value: summary.name)
                    LabeledContent(L10n.text("Estado"), value: L10n.text("Desbloqueada"))
                    LabeledContent(L10n.text("Correspondencias"), value: "\(summary.mappings)")
                    LabeledContent(L10n.text("Registros"), value: "\(summary.records)")
                    Divider()
                    HStack { Button(L10n.text("Crear respaldo cifrado…")) { model.backup() }.buttonStyle(.borderedProminent); Button(L10n.text("Bloquear bóveda")) { model.lock() } }
                    Text(L10n.text("El respaldo usa una clave de recuperación independiente. Guárdala por separado: la clave del llavero de este Mac no se incluye.")).font(.caption).foregroundStyle(.secondary)
                    LabeledContent(L10n.text("Archivo de bóveda"),value:summary.url.lastPathComponent)
                    Text(summary.url.deletingLastPathComponent().path).font(.caption).foregroundStyle(.secondary).textSelection(.enabled)
                    HStack {
                        Button(L10n.text("Mostrar en Finder")) { model.revealVault() }
                        Button(L10n.text("Cambiar nombre o ubicación…")) { model.relocateVault() }
                    }
                    Text(L10n.text("La clave se guarda automáticamente en el Llavero de este Mac. La clave de recuperación solo se necesita al importar un respaldo cifrado.")).font(.caption).foregroundStyle(.secondary)
                } else {
                    Label(L10n.text("Bóveda bloqueada"), systemImage: "lock.fill").font(.headline)
                    HStack { Button(L10n.text("Desbloquear")) { model.unlock() }.buttonStyle(.borderedProminent); Button(L10n.text("Abrir otra bóveda…")) { model.openProject() } }
                }
                Divider()
                Button(L10n.text("Recuperar desde un respaldo…")) { model.showRecovery = true }
                Text(L10n.text("El proyecto recuperado se guarda como una nueva bóveda local, con sus tokens originales. No elimina ni sustituye otras bóvedas.")).font(.caption).foregroundStyle(.secondary)
                Divider()
                Text(L10n.text("La seudonimización es reversible. Los datos conservados y su contexto todavía pueden permitir identificar a una persona.")).foregroundStyle(.secondary)
            }.padding(32).frame(maxWidth: 760, alignment: .leading).frame(maxWidth: .infinity)
        }.disabled(model.busy)
    }
}
private struct NewProjectView: View {
    @Bindable var model: AppModel
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text(L10n.text("Crear proyecto")).font(.title2).bold()
            Text(L10n.text("Elige el nombre del proyecto. Después podrás elegir la carpeta y el nombre de su archivo .bael. La clave se guarda automáticamente en el Llavero.")).foregroundStyle(.secondary)
            Text(L10n.text("El nombre del archivo será visible en Finder. El contenido de la bóveda seguirá cifrado.")).font(.caption).foregroundStyle(.secondary)
            TextField(L10n.text("Nombre del proyecto"), text: $model.projectName).textFieldStyle(.roundedBorder).onSubmit { if !model.projectName.isEmpty { model.create() } }
            HStack { Spacer(); Button(L10n.text("Cancelar")) { model.showNewProject = false }.keyboardShortcut(.cancelAction); Button(L10n.text("Elegir ubicación…")) { model.create() }.keyboardShortcut(.defaultAction).disabled(model.projectName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty) }
        }.padding(28).frame(width: 450).background(Color(nsColor:.windowBackgroundColor)).disabled(model.busy)
    }
}
private struct RecoveryView: View {
    @Bindable var model: AppModel
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text(L10n.text("Recuperar una bóveda")).font(.title2).bold()
            Text(L10n.text("Introduce la clave de 64 caracteres que guardaste con tu respaldo. Después elige el archivo .baelbackup.")).foregroundStyle(.secondary)
            SecureField(L10n.text("Clave de recuperación"), text: $model.recoveryKey).textFieldStyle(.roundedBorder)
            HStack { Spacer(); Button(L10n.text("Cancelar")) { model.recoveryKey = ""; model.showRecovery = false }.keyboardShortcut(.cancelAction); Button(L10n.text("Elegir respaldo…")) { model.recover() }.disabled(model.recoveryKey.count != 64) }
        }.padding(28).frame(width: 480).disabled(model.busy)
    }
}
private struct BackupKeyView: View {
    @Bindable var model: AppModel
    @State private var saved = false
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Label(L10n.text("Guarda tu clave de recuperación"), systemImage: "key").font(.title2).bold()
            Text(L10n.text("Esta clave abre el respaldo que acabas de guardar. Consérvala en un gestor de contraseñas, separada del archivo. Bael no puede recuperarla si la pierdes."))
            Text(model.backupKey ?? "").font(.system(.body, design: .monospaced)).textSelection(.enabled).padding(14).frame(maxWidth: .infinity).background(Color(nsColor: .textBackgroundColor))
            Toggle(L10n.text("He guardado esta clave por separado"), isOn: $saved)
            HStack { Spacer(); Button(L10n.text("Cerrar")) { model.backupKey = nil }.disabled(!saved) }
        }.padding(28).frame(width: 540).interactiveDismissDisabled(!saved)
    }
}

struct StoredProjectsView: View {
    @Bindable var model: AppModel
    var body: some View {
        VStack(alignment:.leading,spacing:16) {
            Text(L10n.text("Proyectos anteriores")).font(.title2).bold()
            Text(L10n.text("Elige una bóveda para abrirla. Desde Bóveda puedes cambiar su nombre o ubicación sin perder sus correspondencias.")).foregroundStyle(.secondary)
            if model.storedProjects.isEmpty {
                Text(L10n.text("No se encontraron bóvedas en la carpeta privada anterior. Usa Abrir bóveda para buscar en otra ubicación.")).padding(.vertical)
            } else {
                List(model.storedProjects,id:\.url) { project in
                    HStack {
                        VStack(alignment:.leading,spacing:4) {
                            Text(project.name).font(.headline)
                            Text(project.url.lastPathComponent).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                        }
                        Spacer()
                        Button(L10n.text("Abrir")) { model.showStoredProjects = false; model.openProject(at:project.url) }
                    }.padding(.vertical,6)
                }.frame(height:260)
            }
            HStack { Button(L10n.text("Mostrar carpeta")) { model.revealVaultFolder(legacy:true) }; Spacer(); Button(L10n.text("Cerrar")) { model.showStoredProjects = false; model.storedProjects = [] }.keyboardShortcut(.cancelAction) }
        }.padding(28).frame(width:600).background(Color(nsColor:.windowBackgroundColor))
    }
}
