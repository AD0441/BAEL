import SwiftUI
import BaelCore

struct ProjectDataView: View {
    @Bindable var model: AppModel
    var body: some View {
        VStack(alignment:.leading,spacing:18) {
            Text(L10n.text("Localizar datos del proyecto")).font(.headline)
            Text(L10n.text("Busca un valor exacto, un token o un _SAFE_ID. Los nombres iguales no identifican por sí solos a una persona. La bóveda conserva correspondencias y campos retirados, no todas las columnas del documento original.")).font(.callout).foregroundStyle(Brand.secondary)
            HStack {
                TextField(L10n.text("Valor exacto, token o _SAFE_ID"),text:$model.dataQuery).textFieldStyle(.roundedBorder).onSubmit {model.findData()}
                Button(L10n.text("Buscar"),systemImage:"magnifyingglass") {model.findData()}.disabled(model.dataQuery.isEmpty)
            }
            if !model.dataMatches.isEmpty {
                WorkPanel {
                    VStack(alignment:.leading,spacing:10) {
                        ForEach(model.dataMatches) {match in
                            Button {model.chooseMatch(match)} label: {
                                HStack {
                                    Image(systemName:model.selectedMatch?.id == match.id ? "checkmark.circle.fill" : "circle").foregroundStyle(Brand.accent)
                                    VStack(alignment:.leading,spacing:4) {
                                        Text(match.value.display).lineLimit(2).textSelection(.enabled)
                                        Text(match.id).font(.caption).lineLimit(1).truncationMode(.middle).foregroundStyle(Brand.secondary)
                                    }
                                    Spacer();Text(L10n.text("Registros: \(match.recordIDs.count)")).font(.caption)
                                }.frame(maxWidth:.infinity,alignment:.leading).contentShape(Rectangle())
                            }.buttonStyle(.plain).accessibilityLabel(L10n.text("Seleccionar dato: \(match.value.display)"))
                            Divider()
                        }
                    }
                }
            }
            if let match=model.selectedMatch {selection(match)}
            StatusMessage(tone:.caution,text:L10n.text("La organización comprueba la identidad y decide si corresponde atender la petición. Estas acciones afectan esta bóveda; no modifican documentos entregados, respaldos anteriores ni otras copias."))
        }
    }
    private func selection(_ match: DataMatch) -> some View {
        WorkPanel {
            VStack(alignment:.leading,spacing:14) {
                Text(L10n.text("Selección y alcance")).font(.headline)
                Text(match.value.display).textSelection(.enabled)
                Text(match.blocked ? L10n.text("Dato bloqueado para el procesamiento ordinario.") : L10n.text("Dato disponible en este proyecto.")).font(.caption).foregroundStyle(Brand.secondary)
                DisclosureGroup(L10n.text("Registros afectados: \(match.recordIDs.count)")) {
                    ScrollView {
                        LazyVStack(alignment:.leading,spacing:4) {
                            ForEach(match.recordIDs.sorted(),id:\.self) {id in Text(id).font(.caption.monospaced()).textSelection(.enabled)}
                        }.frame(maxWidth:.infinity,alignment:.leading)
                    }.frame(height:min(180,CGFloat(match.recordIDs.count)*20+8))
                }
                if match.shared {
                    StatusMessage(tone:.caution,text:L10n.text("Esta referencia se comparte entre varios registros. Una acción sobre el token afecta a todos sus usos, aunque dos personas tengan el mismo nombre. No se aplicará una decisión sin confirmar ese alcance."))
                    Toggle(L10n.text("He comprobado todos los registros afectados y confirmo ese alcance"),isOn:$model.sharedUsesConfirmed)
                }
                TextField(L10n.text("Valor corregido"),text:$model.correctedValue,axis:.vertical).textFieldStyle(.roundedBorder).lineLimit(1...4)
                HStack {
                    Button(L10n.text("Rectificar…")) {model.decideData(.correct(model.correctedValue))}.disabled(isRecord(match))
                    Button(match.blocked ? L10n.text("Desbloquear…") : L10n.text("Bloquear…")) {model.decideData(match.blocked ? .unblock : .block)}.disabled(isRemoved(match))
                    Button(L10n.text("Suprimir…"),role:.destructive) {model.decideData(.suppress)}
                }.disabled(match.shared && (!model.sharedUsesConfirmed || isRecord(match)))
                Button(L10n.text("Exportar selección…"),systemImage:"square.and.arrow.up") {model.exportDataMatch()}
                Text(L10n.text("El extracto contiene datos originales y requiere revisión antes de entregarlo. Los datos bloqueados siguen disponibles para esta consulta autorizada; no se restauran en el flujo ordinario.")).font(.caption).foregroundStyle(Brand.secondary)
            }
        }.id("selected-project-data")
    }
    private func isRecord(_ match: DataMatch) -> Bool {if case .record = match.target {return true};return false}
    private func isRemoved(_ match: DataMatch) -> Bool {if case .removed = match.target {return true};return false}
}
