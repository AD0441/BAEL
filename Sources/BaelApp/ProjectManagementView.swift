import SwiftUI
import BaelCore
import BaelFormats

enum ManagementSection: String, CaseIterable, Identifiable {
    case treatment="Ficha", files="Archivos", data="Datos", history="Historial", scope="Alcance"
    var id: String {rawValue}
}
struct ProjectManagementView: View {
    @Bindable var model: AppModel
    var body: some View {
        VStack(spacing:0) {
            VStack(alignment:.leading,spacing:16) {
                HStack {
                    PageHeading(title:L10n.text("Gestión del proyecto"),subtitle:model.summary?.name ?? L10n.text("Resultado de eliminación"))
                    HelpButton(topic:.management,selection:$model.helpTopic)
                }
                if model.unlocked {
                    Picker(L10n.text("Apartado"),selection:$model.managementSection) {
                        ForEach(ManagementSection.allCases) {Text(L10n.lookup($0.rawValue)).tag($0)}
                    }.pickerStyle(.segmented)
                }
            }.padding(28)
            Divider()
            ScrollViewReader {proxy in
            ScrollView {
                VStack(alignment:.leading,spacing:20) {
                    if let result=model.deletionResult {deletionSummary(result)}
                    if model.unlocked {
                        switch model.managementSection {
                        case .treatment: treatment
                        case .files: files
                        case .data: ProjectDataView(model:model)
                        case .history: history
                        case .scope: scope
                        }
                    }
                }.padding(28).frame(maxWidth:1000).frame(maxWidth:.infinity,alignment:.top)
            }
            .onChange(of:model.selectedMatch?.id) {_, selection in
                if selection != nil {proxy.scrollTo("selected-project-data",anchor:.top)}
            }
            }
        }.disabled(model.busy)
        .task {model.loadManagement()}
    }
    private var treatment: some View {
        VStack(alignment:.leading,spacing:18) {
            StatusMessage(tone:.caution,text:L10n.text("La organización declara y valida esta información. Bael la guarda cifrada; no determina si existe autorización jurídica."))
            WorkPanel {
                VStack(alignment:.leading,spacing:14) {
                    field("Responsable",text:$model.treatmentDraft.responsible)
                    field("Contacto",text:$model.treatmentDraft.contact)
                    field("Finalidad",text:$model.treatmentDraft.purpose)
                    field("Fundamento jurídico declarado",text:$model.treatmentDraft.legalBasis)
                    field("Destinatarios previstos",text:$model.treatmentDraft.recipients)
                    Divider()
                    Toggle(L10n.text("Establecer fecha de revisión o conservación"),isOn:Binding(get:{model.treatmentDraft.reviewAt != nil},set:{model.treatmentDraft.reviewAt=$0 ? Calendar.current.date(byAdding:.day,value:90,to:Date()) : nil}))
                    if model.treatmentDraft.reviewAt != nil {
                        DatePicker(L10n.text("Revisar el proyecto el"),selection:Binding(get:{model.treatmentDraft.reviewAt ?? Date()},set:{model.treatmentDraft.reviewAt=$0}),displayedComponents:.date)
                    }
                    Text(L10n.text("La fecha corresponde al proyecto y no elimina datos automáticamente. La organización decide el plazo y las excepciones de conservación.")).font(.caption).foregroundStyle(Brand.secondary)
                    HStack {
                        if let date=model.projectManagement?.treatment.createdAt {Text(date,format:.dateTime.day().month().year()).font(.caption).foregroundStyle(Brand.secondary)}
                        Spacer();Button(L10n.text("Guardar ficha"),systemImage:"lock.doc") {model.saveTreatment()}.buttonStyle(.borderedProminent)
                    }
                }.textFieldStyle(.roundedBorder)
            }
            if model.projectManagement?.treatment.needsReview() == true {StatusMessage(tone:.caution,text:L10n.text("Ha llegado la fecha de revisión del proyecto. Comprueba si debes conservar, actualizar o eliminar sus datos."))}
            if model.projectManagement?.treatment.isComplete == false {Text(L10n.text("La ficha tiene campos sin completar. Completarlos no acredita por sí solo cumplimiento legal.")).font(.caption).foregroundStyle(Brand.secondary)}
        }
    }
    private func field(_ title: String, text: Binding<String>) -> some View {
        VStack(alignment:.leading,spacing:5) {
            Text(L10n.lookup(title)).font(.callout)
            TextField(L10n.lookup(title),text:text,axis:.vertical).lineLimit(1...4).accessibilityLabel(L10n.lookup(title))
        }
    }
    private var files: some View {
        VStack(alignment:.leading,spacing:16) {
            HStack {Text(L10n.text("Archivos registrados")).font(.headline);Spacer();Button(L10n.text("Asociar archivo…"),systemImage:"link") {model.associateArtifact()}}
            Text(L10n.text("Solo se muestran salidas y respaldos conocidos. Bael no busca en tu disco y puede haber copias externas. Los originales no se registran automáticamente.")).font(.callout).foregroundStyle(Brand.secondary)
            if let artifacts=model.projectManagement?.artifacts, !artifacts.isEmpty {
                WorkPanel {
                    LazyVStack(spacing:12) {
                        ForEach(artifacts) {artifact in
                            HStack(alignment:.top,spacing:12) {
                                Toggle(isOn:Binding(get:{model.selectedArtifacts.contains(artifact.id)},set:{if $0 {model.selectedArtifacts.insert(artifact.id)} else {model.selectedArtifacts.remove(artifact.id)}})) {
                                    VStack(alignment:.leading,spacing:4) {
                                        Text(URL(fileURLWithPath:artifact.path).lastPathComponent).lineLimit(2).truncationMode(.middle)
                                        Text(artifact.path).font(.caption).foregroundStyle(Brand.secondary).lineLimit(2).truncationMode(.middle).textSelection(.enabled)
                                        Text(L10n.lookup(artifact.kind.rawValue)).font(.caption).foregroundStyle(Brand.secondary)
                                    }
                                }
                                Spacer(minLength:8)
                                Text(L10n.lookup((model.artifactStates[artifact.id] ?? .inaccessible).rawValue)).font(.caption).foregroundStyle(model.artifactStates[artifact.id] == .available ? Brand.secondary : StatusTone.caution.color)
                            }
                            Divider()
                        }
                    }
                }
            } else {Text(L10n.text("Todavía no hay salidas registradas en esta versión del proyecto.")).foregroundStyle(Brand.secondary)}
            if model.projectManagement?.artifacts.contains(where:{$0.kind == .compatibilityVault}) == true {
                StatusMessage(tone:.caution,text:L10n.text("La copia anterior a la actualización usa la misma clave del llavero que esta bóveda. Permite volver a la app anterior, pero no sustituye un respaldo con clave independiente. Eliminar la clave afecta también a esa copia."))
            }
            WorkPanel {
                VStack(alignment:.leading,spacing:12) {
                    Toggle(L10n.text("Incluir el archivo de bóveda"),isOn:$model.deleteVault).onChange(of:model.deleteVault) {_,value in if !value {model.revokeSharedKey=false}}
                    Toggle(L10n.text("Revocar la clave compartida de todas las copias del proyecto"),isOn:$model.revokeSharedKey).disabled(!model.deleteVault || model.summary?.requiresUpgrade == true)
                    Text(L10n.text("Borrar un archivo de bóveda conserva la clave por defecto. Revocarla es una decisión adicional que afecta a todas sus copias.")).font(.caption).foregroundStyle(Brand.secondary)
                    if model.summary?.requiresUpgrade == true {StatusMessage(tone:.caution,text:L10n.text("Una bóveda anterior puede compartir la clave con la bóveda actual. Puedes borrar el archivo conservando la clave; la revocación compartida no está disponible desde este formato."))}
                    StatusMessage(tone:.caution,text:L10n.text("Eliminar archivos es distinto de olvidar Recientes. Eliminar la clave impide restaurar todas las bóvedas y copias que usen esa misma clave, aunque no estén seleccionadas. Los respaldos con clave independiente y los documentos externos pueden permanecer."))
                    HStack {Button(L10n.text("Actualizar inventario"),systemImage:"arrow.clockwise") {model.loadManagement()};Button(L10n.text("Retirar del inventario…")) {model.unlinkSelectedArtifacts()}.disabled(model.selectedArtifacts.isEmpty);Spacer();Button(L10n.text("Revisar eliminación…"),systemImage:"trash",role:.destructive) {model.deleteManagedFiles()}.disabled(model.selectedArtifacts.isEmpty && !model.deleteVault)}
                }
            }
        }
    }
    private var history: some View {
        VStack(alignment:.leading,spacing:16) {
            HStack {Text(L10n.text("Historial técnico local")).font(.headline);Spacer();Button(L10n.text("Exportar historial…"),systemImage:"square.and.arrow.up") {model.exportProjectHistory()}}
            StatusMessage(tone:.caution,text:L10n.text("Registro cifrado y limitado a las últimas 1.000 acciones. Se muestran las últimas 100. No contiene originales, claves, tokens ni rutas; no es una auditoría inalterable. Al eliminar la bóveda también se elimina este historial local."))
            if let events=model.projectManagement?.events {
                ForEach(Array(events.suffix(100).reversed())) {event in
                    HStack(alignment:.top) {
                        Image(systemName:event.succeeded ? "checkmark.circle" : "exclamationmark.triangle").foregroundStyle(event.succeeded ? Brand.secondary : StatusTone.caution.color).accessibilityHidden(true)
                        VStack(alignment:.leading,spacing:4) {Text(L10n.lookup(event.action.rawValue));Text(event.date,format:.dateTime.day().month().year().hour().minute()).font(.caption).foregroundStyle(Brand.secondary)}
                        Spacer();Text(L10n.text("Cantidad: \(event.count)")).font(.caption).monospacedDigit()
                    }
                    Divider()
                }
            }
        }
    }
    private var scope: some View {
        WorkPanel {
            VStack(alignment:.leading,spacing:16) {
                Text(L10n.text("Una herramienta de apoyo")).font(.headline)
                Label(L10n.text("Bael protege y restaura datos localmente, ejecuta las acciones que confirmas y conserva evidencia técnica de su alcance."),systemImage:"shield")
                Label(L10n.text("La organización decide la finalidad y el fundamento jurídico, los plazos, los destinatarios, el proveedor de IA y la respuesta a solicitudes de las personas."),systemImage:"building.2")
                Label(L10n.text("Revisa los informes antes de usarlos o distribuirlos. Comprueba nombres, identificadores, atribuciones y conclusiones. Bael restaura tokens; no verifica la exactitud de lo generado por una IA. Los documentos restaurados contienen datos personales."),systemImage:"person.crop.circle.badge.checkmark")
                Text(L10n.text("La ficha, las advertencias y el historial no certifican por sí solos cumplimiento jurídico.")).font(.caption).foregroundStyle(Brand.secondary)
            }.font(.callout)
        }
    }
    private func deletionSummary(_ result: DeletionResult) -> some View {
        WorkPanel {
            VStack(alignment:.leading,spacing:12) {
                StatusMessage(tone:result.complete ? .success : .critical,text:result.complete ? L10n.text("Selección eliminada. Las copias externas no están incluidas.") : L10n.text("Hay elementos sin eliminar. No des por terminado el borrado."))
                Text(L10n.text("Archivos eliminados: \(result.removed.count) · Fallidos: \(result.failed.count)"))
                Text(result.vaultRemoved ? L10n.text("Bóveda eliminada.") : L10n.text("Bóveda conservada."))
                if !result.historySaved {Text(L10n.text("No se pudo guardar el historial de esta eliminación. Reabre el proyecto y revisa el inventario."))}
                if result.vaultRemoved {Text(result.keyRemoved ? L10n.text("Clave del llavero eliminada.") : result.keyRevocationRequested ? L10n.text("La clave del llavero no se pudo eliminar. Revisa el llavero de macOS.") : L10n.text("Clave conservada. Las otras copias siguen pudiendo abrirse."))}
                Button(L10n.text("Guardar resumen de eliminación…")) {model.saveDeletionReceipt()}
            }
        }
    }
}
