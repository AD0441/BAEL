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
                HStack(spacing:10) {
                    BaelMark().stroke(style:StrokeStyle(lineWidth:1.5,lineCap:.round,lineJoin:.round)).frame(width:28,height:28)
                    Text("BAEL").font(.system(size:14,weight:.semibold)).tracking(1.2)
                    Spacer()
                }.foregroundStyle(Brand.accent).padding(.horizontal,20).padding(.vertical,18)
                List(selection: Binding<Page?>(get: { model.page }, set: { if let page = $0 { model.page = page } })) {
                    ForEach([Page.project,.protect,.restore,.reports]) { page in navigationRow(page) }
                    Section {ForEach([Page.vault,.management,.options]) {page in navigationRow(page)}}
                }
                    .id(language).listStyle(.sidebar).disabled(model.busy)
                Divider(); BrandFooter(compact:true).id(language)
            }.frame(minHeight: 0, maxHeight: .infinity).navigationSplitViewColumnWidth(min: 190, ideal: 210, max: 260)
        } detail: {
            VStack(spacing: 0) {
                if model.summary?.reviewDue == true {
                    HStack {
                        StatusMessage(tone:.caution,text:L10n.text("Ha llegado la fecha de revisión del proyecto. Comprueba si debes conservar, actualizar o eliminar sus datos."))
                        Button(L10n.text("Revisar ficha")) {model.managementSection = .treatment;model.page = .management}
                    }.padding(.horizontal,22).padding(.vertical,8)
                    Divider()
                }
                Group {
                    switch model.page {
                    case .project: ProjectView(model: model)
                    case .vault: VaultView(model: model)
                    case .options: OptionsView(model:model)
                    case .management: if model.unlocked || model.deletionResult != nil {ProjectManagementView(model:model)} else {LockedView(model:model)}
                    case .reports: if model.unlocked || model.reportResult != nil { ReportBatchView(model:model) } else { LockedView(model:model) }
                    case .protect, .restore:
                        if model.unlocked { ProcessingView(model: model) }
                        else { LockedView(model: model) }
                    }
                }.id(language).frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
                Divider()
                HStack(spacing: 10) {
                    if model.busy { ProgressView().controlSize(.small); Button(L10n.text("Cancelar")) { model.cancel() }.controlSize(.small) }
                    else { Image(systemName: model.error != nil ? StatusTone.critical.symbol : model.unlocked ? "lock.open" : "lock").foregroundStyle(model.error != nil ? StatusTone.critical.color : Brand.secondary) }
                    Text(L10n.text(model.status)).font(.caption).lineLimit(2)
                    Spacer()
                    Text(L10n.text("Local · Sin conexión")).font(.caption).foregroundStyle(Brand.secondary)
                }.padding(.horizontal, 20).padding(.vertical, 10)
            }.frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity).background(Brand.canvas)
        }
        .frame(minWidth: 940, minHeight: 640)
        .tint(Brand.accent)
        .environment(\.locale, Locale(identifier: language))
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
            model.helpTopic = nil
            if page == .protect || page == .restore {
                if page != model.processingMode { model.invalidate() }
                model.processingMode = page
            }
        }
    }
    private func navigationRow(_ page: Page) -> some View {
        Label {Text(L10n.lookup(page.rawValue))} icon: {Image(systemName:page.symbol).symbolRenderingMode(.monochrome).foregroundStyle(Brand.accent)}
            .tag(page).padding(.vertical,4)
    }
}
private struct ProjectView: View {
    @Bindable var model: AppModel
    var body: some View {
        ScrollView {
            VStack(alignment:.leading,spacing:24) {
                PageHeading(title:L10n.text("Protege los datos.\nRecupera su contexto."),subtitle:L10n.text("Prepara Excel y textos para analizarlos fuera de tu Mac. Las correspondencias permanecen en una bóveda cifrada local."))
                HStack(spacing:10) {
                    Button(L10n.text("Crear proyecto…"),systemImage:"folder.badge.plus") {model.showNewProject=true}.buttonStyle(.borderedProminent)
                    Button(L10n.text("Abrir bóveda…"),systemImage:"folder") {model.openProject()}
                }.controlSize(.large)
                if let summary=model.summary {
                    WorkPanel {
                        HStack(spacing:14) {
                            Image(systemName:"lock.open").foregroundStyle(Brand.accent)
                            VStack(alignment:.leading,spacing:4) {Text(summary.name).font(.headline);Text(L10n.text("Bóveda abierta")).font(.caption).foregroundStyle(Brand.secondary)}
                            Spacer()
                            Button(L10n.text("Gestionar")) {model.page = .management}
                            Button(L10n.text("Continuar")) {model.page = .protect}
                        }
                    }
                }
                if !model.locations.recent.isEmpty {
                    VStack(alignment:.leading,spacing:12) {
                        Text(L10n.text("Proyectos recientes")).font(.headline)
                        WorkPanel {
                            VStack(spacing:0) {
                                ForEach(Array(model.locations.recent.prefix(5).enumerated()),id:\.element.id) {index,record in
                                    if index > 0 {Divider()}
                                    HStack(spacing:12) {
                                        Image(systemName:"lock.doc").foregroundStyle(Brand.accent)
                                        Button(record.title) {model.openRecent(record)}.buttonStyle(.link)
                                        Spacer()
                                        Text(record.opened,format:.dateTime.day().month().year()).font(.caption).foregroundStyle(Brand.secondary)
                                    }.padding(.vertical,10)
                                }
                            }
                        }
                    }
                }
                HStack {
                    Button(L10n.text("Mostrar carpeta de bóvedas")) {model.revealVaultFolder()}.buttonStyle(.link)
                    Spacer()
                    Button(L10n.text("Buscar proyectos anteriores…")) {model.browseStoredProjects()}.buttonStyle(.link)
                }.font(.caption)
                Divider()
                VStack(alignment:.leading,spacing:16) {
                    WorkflowLine(symbol:"slider.horizontal.3",title:L10n.text("Elige qué proteger"),detail:L10n.text("Conserva los datos útiles y sustituye o retira los identificadores."))
                    WorkflowLine(symbol:"checkmark.shield",title:L10n.text("Revisa antes de compartir"),detail:L10n.text("Exporta una copia limpia; el archivo original permanece intacto."))
                    WorkflowLine(symbol:"arrow.uturn.backward",title:L10n.text("Recupera en otro formato"),detail:L10n.text("Los tokens de una tabla también se restauran dentro de un informe de texto."))
                }.font(.callout)
                if model.unlocked {Button(L10n.text("Cargar ejemplo ficticio")) {model.demo()}.buttonStyle(.link).font(.caption)}
            }.padding(32).frame(maxWidth:850,alignment:.leading).frame(maxWidth:.infinity)
        }.disabled(model.busy)
    }
}
private struct WorkflowLine: View {
    let symbol: String, title: String, detail: String
    var body: some View { HStack(alignment: .top, spacing: 14) { Image(systemName: symbol).foregroundStyle(Brand.accent).frame(width: 24); VStack(alignment: .leading, spacing: 4) { Text(title).font(.headline); Text(detail).foregroundStyle(Brand.secondary) } } }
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
struct ProcessingView: View {
    @Bindable var model: AppModel
    @State private var inputExpanded = true
    private var restoring: Bool { model.page == .restore }
    private var canProcess: Bool { model.kind == .text ? !model.input.isEmpty && (restoring || !model.rules.isEmpty) : model.sheet != nil }
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 18) {
                PageHeading(title: restoring ? L10n.text("Restaurar datos") : L10n.text("Proteger datos"), subtitle: model.summary?.name ?? "")
                VStack(alignment: .leading, spacing: 6) {
                    Button(model.kind == .excel ? L10n.text("Abrir Excel…") : L10n.text("Abrir texto…"), systemImage: "doc.badge.plus") { model.importFile() }
                    if let source = model.activeSource {
                        Text(L10n.text("Fuente: \(source.lastPathComponent)"))
                            .font(.caption).foregroundStyle(Brand.secondary).lineLimit(1).truncationMode(.middle).help(source.lastPathComponent)
                    }
                }.frame(maxWidth: 180, alignment: .leading)
                Picker(L10n.text("Entrada"), selection: $model.kind) {
                    ForEach(InputKind.allCases) { Text(L10n.lookup($0.rawValue)).tag($0) }
                }.pickerStyle(.segmented).frame(width: 148)
            }.padding(.horizontal, 22).padding(.vertical, 18)
            Divider()
            GeometryReader { geometry in
                HStack(spacing: 0) {
                    document(height: geometry.size.height)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    Divider()
                    ProcessingInspector(model: model)
                        .frame(width: max(260, geometry.size.width * 0.305))
                        .background(Color(nsColor: .textBackgroundColor).opacity(0.65))
                }
            }.clipped()
            deliveryBar
        }
        .disabled(model.busy)
        .onChange(of: model.kind) { _, _ in model.invalidate() }
        .onAppear { inputExpanded = !model.hasOutput }
        .onChange(of: model.hasOutput) { _, value in inputExpanded = !value }
    }
    private func document(height: CGFloat) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                DisclosureGroup(isExpanded: $inputExpanded) {
                    VStack(alignment: .leading, spacing: 12) {
                        if let source = model.activeSource {
                            Label(source.lastPathComponent, systemImage: "doc").font(.caption).foregroundStyle(Brand.secondary).textSelection(.enabled)
                        }
                        if model.kind == .text {
                            HStack {
                                Button(L10n.text("Pegar"), systemImage: "clipboard") { model.paste() }
                                Spacer()
                                if !restoring { Button(L10n.text("Ejemplo ficticio")) { model.demo() }.buttonStyle(.link) }
                            }
                            TextInputView(model: model, restoring: restoring)
                        } else { ExcelInputView(model: model, height: model.hasOutput ? 160 : max(220, height - 185)) }
                    }.padding(.top, 12)
                } label: {
                    HStack {
                        Text(L10n.text("Entrada original")).font(.headline)
                        Spacer()
                        if model.hasOutput { Text(L10n.text("Editar")).font(.caption).foregroundStyle(Brand.secondary) }
                    }
                }
                Divider()
                if model.hasOutput {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Label(restoring ? L10n.text("Resultado restaurado") : L10n.text("Resultado protegido"), systemImage: "tablecells").font(.headline)
                        HelpButton(topic: .tokens, selection: $model.helpTopic)
                        Spacer(minLength: 4)
                    }
                    if !restoring {
                        Button(L10n.text("Copiar instrucciones para la IA"), systemImage: "doc.on.clipboard") { model.copyInstructions() }.buttonStyle(.link).font(.caption)
                    }
                    if let sheet = model.outputSheet {
                        SheetPreview(sheet: sheet).frame(height: max(220, height - (inputExpanded ? 390 : 145)))
                    }
                    if let text = model.outputText {
                        ScrollView { Text(text).textSelection(.enabled).frame(maxWidth: .infinity, alignment: .leading).padding(14) }
                            .frame(height: max(220, height - (inputExpanded ? 390 : 145)))
                            .background(Color(nsColor: .textBackgroundColor), in: RoundedRectangle(cornerRadius: 8))
                    }
                    if model.outputSheet != nil && !restoring {
                        DisclosureGroup(L10n.text("Herramientas avanzadas")) {
                            Button(L10n.text("Guardar perfil opcional para el generador docente…")) { model.exportReportProfile() }.disabled(!model.canDeliver).padding(.top, 6)
                        }.font(.caption)
                    }
                } else if model.kind == .text && model.input.isEmpty {
                    ContentUnavailableView(L10n.text("Añade el texto que quieres preparar"), systemImage: "doc.text", description: Text(L10n.text("Pega o abre un archivo. Después elige los fragmentos en el inspector de la derecha.")))
                }
            }.padding(20).frame(maxWidth: .infinity, minHeight: height, alignment: .topLeading)
        }
    }
    private var deliveryBar: some View {
        VStack(alignment: .leading, spacing: 12) {
            if model.hasOutput {
                if restoring && model.restorationHistoryWarning {StatusMessage(tone:.caution,text:L10n.text("Los datos se restauraron, pero no se pudo guardar el historial. La bóveda no cambió. Revisa su capacidad y permisos; este resultado no tiene una operación registrada."))}
                StatusMessage(tone:.caution,text:restoring ? ReviewWarnings.human : ReviewWarnings.context)
                HStack(spacing: 8) {
                    Toggle(L10n.text("He revisado el resultado y las incidencias"), isOn: $model.reviewed).toggleStyle(.checkbox)
                    HelpButton(topic: .review, selection: $model.helpTopic)
                    Spacer(minLength: 0)
                }
            }
            HStack(spacing: 10) {
                if model.hasOutput {
                    Label(restoring ? L10n.text("Contiene datos restaurados") : L10n.text("Bóveda guardada"), systemImage: restoring ? "exclamationmark.triangle.fill" : "checkmark.shield.fill")
                        .font(.caption).foregroundStyle(restoring ? StatusTone.caution.color : StatusTone.success.color)
                    Spacer()
                    if model.outputText != nil { Button(L10n.text("Copiar")) { model.copyOutput() }.disabled(!model.canDeliver) }
                    Button(L10n.text("Guardar resultado…"), systemImage: "square.and.arrow.down") { model.exportOutput() }.buttonStyle(.borderedProminent).disabled(!model.canDeliver)
                } else {
                    Text(L10n.text("Elige los tratamientos y prepara una vista previa.")).font(.caption).foregroundStyle(Brand.secondary)
                    Spacer()
                    Button(restoring ? L10n.text("Preparar restauración") : L10n.text("Revisar protección"), systemImage: restoring ? "arrow.uturn.backward" : "checkmark.shield") { model.process() }
                        .buttonStyle(.borderedProminent).disabled(!canProcess)
                }
            }
        }.padding(.horizontal, 22).padding(.vertical, 13).frame(maxWidth: .infinity).background(Color(nsColor: .windowBackgroundColor)).overlay(alignment: .top) { Divider() }
    }
}
private struct ProcessingInspector: View {
    @Bindable var model: AppModel
    private var restoring: Bool { model.page == .restore }
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text(restoring ? L10n.text("Categorías a restaurar") : L10n.text("Tratamientos")).font(.headline)
                    Spacer()
                    HelpButton(topic: restoring ? .restore : .treatments, selection: $model.helpTopic)
                }
                if restoring {
                    ForEach(TokenCategory.allCases) { category in
                        Toggle(L10n.lookup(category.title), isOn: Binding(get: { model.categories.contains(category) }, set: { value in
                            if value { model.categories.insert(category) } else { model.categories.remove(category) }; model.invalidate()
                        }))
                    }
                } else if model.kind == .excel {
                    if model.columns.isEmpty {
                        Text(L10n.text("Abre un Excel para elegir qué conservar, sustituir o retirar.")).font(.callout).foregroundStyle(Brand.secondary)
                    } else {
                        ScrollView {
                            LazyVStack(alignment: .leading, spacing: 14) {
                                ForEach($model.columns) { $column in
                                    VStack(alignment: .leading, spacing: 6) {
                                        Text(column.title).font(.callout.weight(.medium)).lineLimit(2).help(column.title)
                                        Picker(L10n.text("Tratamiento de \(column.title)"), selection: Binding(get: { column.rule.treatment }, set: { column.rule.treatment = $0; model.invalidate() })) {
                                            ForEach(Treatment.allCases) { Text(L10n.lookup($0.title)).tag($0) }
                                        }.labelsHidden()
                                        if column.rule.treatment != .keep {
                                            Picker(L10n.text("Categoría de \(column.title)"), selection: Binding(get: { column.rule.category }, set: { column.rule.category = $0; model.invalidate() })) {
                                                ForEach(TokenCategory.allCases) { Text(L10n.lookup($0.title)).tag($0) }
                                            }.font(.caption)
                                        }
                                    }
                                }
                            }.padding(.trailing, 4)
                        }.frame(maxHeight: model.hasOutput ? 255 : 420)
                    }
                } else { TextRulesView(model: model) }
                Divider()
                if !model.issues.isEmpty {
                    StatusMessage(tone: .critical, text: L10n.text("\(model.issues.count) referencias sin restaurar · revisar"))
                    DisclosureGroup(L10n.text("Ver referencias sin restaurar")) {
                        ForEach(model.issues, id: \.self) { Text(L10n.lookup($0)).font(.caption).textSelection(.enabled) }
                    }.font(.caption)
                }
                if !restoring, let prepared = model.protectedExport {
                    ProtectionInspectionView(inspection: prepared.inspection, receipt: model.treatmentReceipt, onSave: model.exportTreatmentReceipt, helpTopic: $model.helpTopic)
                } else {
                    HStack {
                        Text(L10n.text("Antes de compartir")).font(.headline)
                        Spacer()
                        HelpButton(topic: .inspection, selection: $model.helpTopic)
                    }
                    StatusMessage(tone: .caution, text: restoring ? L10n.text("Los datos restaurados son sensibles. Revisa el resultado antes de compartirlo.") : L10n.text("Revisa también los datos que conservas: el contexto puede permitir identificar a una persona."))
                }
            }.padding(18).frame(maxWidth: .infinity, alignment: .topLeading)
        }.controlSize(.small)
    }
}
private struct TextInputView: View {
    @Bindable var model: AppModel
    @FocusState private var inputFocused: Bool
    let restoring: Bool
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(restoring ? L10n.text("Texto con tokens") : L10n.text("Texto original")).font(.callout.weight(.medium))
            TextEditor(text: $model.input).font(.body).scrollContentBackground(.visible).focused($inputFocused)
                .frame(height: 180).clipShape(RoundedRectangle(cornerRadius: 8))
                .overlay { RoundedRectangle(cornerRadius: 8).strokeBorder(inputFocused ? Brand.accent : Color(nsColor: .separatorColor).opacity(0.6), lineWidth: inputFocused ? 1.5 : 0.5) }
                .accessibilityLabel(L10n.text("Texto de entrada")).onChange(of: model.input) { _, _ in model.invalidate() }
        }
    }
}
private struct TextRulesView: View {
    @Bindable var model: AppModel
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            TextField(L10n.text("Dato o fragmento exacto a proteger"), text: $model.newValue).textFieldStyle(.roundedBorder).onSubmit { model.addRule() }
            HStack {
                Picker(L10n.text("Tipo"), selection: $model.newCategory) { ForEach(TokenCategory.allCases) { Text(L10n.lookup($0.title)).tag($0) } }.labelsHidden()
                Button(L10n.text("Añadir")) { model.addRule() }.disabled(model.newValue.isEmpty)
            }
            Button(L10n.text("Detectar"), systemImage: "sparkle.magnifyingglass") { model.detect() }
            Text(L10n.text("Los nombres requieren selección manual.")).font(.caption).foregroundStyle(Brand.secondary)
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 10) {
                    ForEach(model.rules) { rule in
                        HStack(alignment: .top) {
                            VStack(alignment: .leading, spacing: 3) { Text(rule.value).lineLimit(2); Text(L10n.lookup(rule.category.title)).font(.caption).foregroundStyle(Brand.secondary) }
                            Spacer()
                            Button(L10n.text("Quitar"), systemImage: "xmark.circle") { model.rules.removeAll { $0.id == rule.id }; model.invalidate() }.labelStyle(.iconOnly).buttonStyle(.borderless).help(L10n.text("Quitar regla"))
                        }
                    }
                }
            }.frame(maxHeight: 170)
            if !model.rules.isEmpty { Text(L10n.text("\(model.rules.count) reglas · coincidencia exacta, sensible a mayúsculas. Revisa variantes y otras menciones.")).font(.caption).foregroundStyle(Brand.secondary) }
        }
    }
}
private struct ExcelInputView: View {
    @Bindable var model: AppModel
    let height: CGFloat
    var body: some View {
        if let workbook = model.workbook, let sheet = model.sheet {
            VStack(alignment: .leading, spacing: 10) {
                Picker(L10n.text("Hoja"), selection: Binding(get: { model.selectedSheet }, set: { model.selectedSheet = $0; model.configureColumns() })) {
                    ForEach(workbook.sheets) { Text($0.name).tag($0.id) }
                }.frame(maxWidth: 340)
                Text(L10n.text("\(max(0, sheet.rows.count-1)) registros · \(sheet.width) columnas")).font(.caption).foregroundStyle(Brand.secondary)
                SheetPreview(sheet: sheet).frame(height: height)
                Text(L10n.text("Vista previa: hasta 20 filas y 8 columnas. La primera fila se usa como encabezado. Fechas: seriales Excel conservados con su sistema original.")).font(.caption).foregroundStyle(Brand.secondary)
                DisclosureGroup(L10n.text("Alcance de la exportación")) {
                    VStack(alignment: .leading, spacing: 6) { ForEach(workbook.notices, id: \.self) { Text(L10n.lookup($0)) }; Text(L10n.text("Solo se exporta la hoja seleccionada. Fórmulas, errores y formatos de fecha personalizados se rechazan.")) }.font(.caption).foregroundStyle(Brand.secondary).padding(.top, 5)
                }
            }
        } else {
            ContentUnavailableView(L10n.text("Abre un archivo Excel"), systemImage: "tablecells", description: Text(L10n.text("Libros .xlsx sin contraseña. Elige una hoja y revisa qué tratamiento aplicar a cada columna.")))
        }
    }
}
// Coordinates identify cells in the immutable sheet snapshot; long values remain selectable and available in help.
struct SheetPreview: View {
    let sheet: Sheet
    var body: some View {
        ScrollView([.horizontal, .vertical]) {
            VStack(spacing: 0) {
                ForEach(Array(sheet.rows.prefix(21).enumerated()), id: \.offset) { index, row in
                    HStack(spacing: 0) {
                        ForEach(0..<min(8, sheet.width), id: \.self) { column in
                            let value = column < row.count ? row[column].display : ""
                            Text(value.isEmpty ? "—" : value)
                                .font(.system(size: 12, weight: index == 0 ? .semibold : .regular)).lineLimit(2).help(value).textSelection(.enabled)
                                .frame(width: 150, height: index == 0 ? 34 : 46, alignment: .leading).padding(.horizontal, 10)
                        }
                    }.background(index == 0 ? Color(nsColor: .controlBackgroundColor) : index.isMultiple(of: 2) ? Brand.canvas : Color(nsColor: .textBackgroundColor))
                        .overlay(alignment: .bottom) { Divider().opacity(0.6) }
                }
            }
        }.background(Color(nsColor: .textBackgroundColor))
            .clipShape(RoundedRectangle(cornerRadius: 8)).overlay { RoundedRectangle(cornerRadius: 8).strokeBorder(Color(nsColor: .separatorColor).opacity(0.5), lineWidth: 0.5) }
    }
}
private struct VaultView: View {
    @Bindable var model: AppModel
    var body: some View {
        ScrollView {
            VStack(alignment:.leading,spacing:22) {
                PageHeading(title:L10n.text("Tu bóveda local"),subtitle:L10n.text("Las correspondencias están cifradas en este Mac. El archivo que compartes contiene los tokens; la bóveda conserva los datos para recuperarlos."))
                WorkPanel {
                    VStack(alignment:.leading,spacing:16) {
                        if let summary=model.summary {
                            HStack { Label(summary.name,systemImage:"lock.open").font(.headline); Spacer(); HelpButton(topic: .vault, selection: $model.helpTopic) }
                            HStack {LabeledContent(L10n.text("Correspondencias"),value:"\(summary.mappings)");Spacer(minLength:30);LabeledContent(L10n.text("Registros"),value:"\(summary.records)")}.font(.callout)
                            Divider()
                            HStack {
                                Button(L10n.text("Crear respaldo cifrado…"),systemImage:"externaldrive.badge.plus") {model.backup()}.buttonStyle(.borderedProminent)
                                Button(L10n.text("Bloquear bóveda")) {model.lock()}
                            }
                            HStack(alignment: .top) { StatusMessage(tone: .caution, text: L10n.text("El respaldo usa una clave de recuperación independiente. Guárdala por separado: la clave del llavero de este Mac no se incluye.")); HelpButton(topic: .recovery, selection: $model.helpTopic) }
                            DisclosureGroup(L10n.text("Archivo de bóveda")) {
                                VStack(alignment:.leading,spacing:10) {
                                    Text(summary.url.path).font(.caption).foregroundStyle(Brand.secondary).textSelection(.enabled)
                                    HStack {Button(L10n.text("Mostrar en Finder")) {model.revealVault()};Button(L10n.text("Cambiar nombre o ubicación…")) {model.relocateVault()}}
                                }.padding(.top,8)
                            }
                        } else {
                            Label(L10n.text("Bóveda bloqueada"),systemImage:"lock.fill").font(.headline)
                            HStack {Button(L10n.text("Desbloquear")) {model.unlock()}.buttonStyle(.borderedProminent);Button(L10n.text("Abrir otra bóveda…")) {model.openProject()}}
                        }
                    }
                }
                VStack(alignment:.leading,spacing:10) {
                    Button(L10n.text("Recuperar desde un respaldo…")) {model.showRecovery=true}
                    Text(L10n.text("El proyecto recuperado se guarda como una nueva bóveda local, con sus tokens originales. No elimina ni sustituye otras bóvedas.")).font(.caption).foregroundStyle(Brand.secondary)
                }
                Text(L10n.text("La seudonimización es reversible. Los datos conservados y su contexto todavía pueden permitir identificar a una persona.")).font(.caption).foregroundStyle(Brand.secondary)
            }.padding(28).frame(maxWidth:850).frame(maxWidth:.infinity)
        }.disabled(model.busy)
    }
}
private struct NewProjectView: View {
    @Bindable var model: AppModel
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text(L10n.text("Crear proyecto")).font(.title2).bold()
            Text(L10n.text("Elige el nombre del proyecto. Después podrás elegir la carpeta y el nombre de su archivo .bael. La clave se guarda automáticamente en el Llavero.")).foregroundStyle(Brand.secondary)
            Text(L10n.text("El nombre del archivo será visible en Finder. El contenido de la bóveda seguirá cifrado.")).font(.caption).foregroundStyle(Brand.secondary)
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
            Text(L10n.text("Introduce la clave de 64 caracteres que guardaste con tu respaldo. Después elige el archivo .baelbackup.")).foregroundStyle(Brand.secondary)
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
            if let warning=model.backupWarning {StatusMessage(tone:.caution,text:L10n.text(warning))}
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
            Text(L10n.text("Elige una bóveda para abrirla. Desde Bóveda puedes cambiar su nombre o ubicación sin perder sus correspondencias.")).foregroundStyle(Brand.secondary)
            if model.storedProjects.isEmpty {
                Text(L10n.text("No se encontraron bóvedas en la carpeta privada anterior. Usa Abrir bóveda para buscar en otra ubicación.")).padding(.vertical)
            } else {
                List(model.storedProjects,id:\.url) { project in
                    HStack {
                        VStack(alignment:.leading,spacing:4) {
                            Text(project.name).font(.headline)
                            Text(project.url.lastPathComponent).font(.caption).foregroundStyle(Brand.secondary).lineLimit(1)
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
