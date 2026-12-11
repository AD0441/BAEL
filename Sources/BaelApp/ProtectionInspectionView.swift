import SwiftUI
import BaelCore
import BaelFormats

struct ProtectionInspectionView: View {
    let inspection: ProtectionInspection
    let receipt: TreatmentReceipt?
    let onSave: () -> Void
    @Binding var helpTopic: HelpTopic?
    var body: some View {
        VStack(alignment:.leading,spacing:12) {
            HStack { Label(L10n.text("Inspección"), systemImage: "checklist").font(.headline); Spacer(); HelpButton(topic: .inspection, selection: $helpTopic) }
            if inspection.format == .xlsx {
                Text(L10n.text("Registros: \(inspection.records) · Valores con token: \(inspection.tokenOccurrences) · Valores retirados: \(inspection.removedValues)"))
                    .font(.callout).monospacedDigit()
                DisclosureGroup(L10n.text("Tratamientos por columna")) {
                    VStack(alignment:.leading,spacing:6) {
                        ForEach(inspection.columns) {column in Text(L10n.text("Columna \(column.column): \(L10n.lookup(column.treatment.title)) · \(L10n.lookup(column.category.title)) · Valores no vacíos: \(column.nonemptyValues)"))}
                    }.font(.caption).padding(.top,6)
                }.font(.callout)
            } else {Text(L10n.text("Referencias sustituidas por tokens: \(inspection.tokenOccurrences)")).font(.callout).monospacedDigit()}
            if inspection.findings.isEmpty {
                StatusMessage(tone: .success, text: L10n.text("No se encontraron coincidencias con los patrones revisados en la salida completa."))
            } else {
                StatusMessage(tone: .critical, text: L10n.text("Posibles identificadores todavía visibles: \(inspection.possibleIdentifiers)"))
                VStack(alignment: .leading, spacing: 5) {ForEach(inspection.findings) {finding in Text(L10n.text("\(L10n.lookup(finding.category.title)): \(finding.occurrences)"))}}.font(.caption).foregroundStyle(Brand.secondary)
            }
            StatusMessage(tone: .caution, text: L10n.text("Cero coincidencias no garantiza anonimato. Revisa también los datos conservados."))
            DisclosureGroup(L10n.text("Revisión del contexto")) {
                Text(L10n.text("Comprueba nombres y referencias en texto libre; revisa grupos pequeños y combinaciones de organización, ubicación, cargo, fechas y comentarios. Conserva solo lo necesario. La inspección por patrones no determina si esa combinación permite identificar a alguien.")).font(.caption).foregroundStyle(Brand.secondary).padding(.top,6)
            }
            DisclosureGroup(L10n.text("Alcance de la inspección")) {
                VStack(alignment:.leading,spacing:8) {
                    Text(L10n.text("Revisa las coincidencias antes de compartir. Se buscan patrones de correo, RUT con separadores y móvil chileno; no se validan identidades ni se clasifican nombres, datos sensibles o identificadores indirectos. Cero coincidencias no garantiza anonimato."))
                    if inspection.format == .xlsx {Text(L10n.text("Se crea un Excel nuevo con una hoja de valores. No se trasladan comentarios, objetos, propiedades personales ni otras hojas del archivo original."))}
                }.font(.caption).foregroundStyle(Brand.secondary).padding(.top,6)
            }.font(.caption)
            if let receipt {
                Divider()
                Label(receipt.delivery == .verifiedFile ? L10n.text("Resultado guardado y verificado. Puedes guardar su informe técnico.") : L10n.text("Resultado copiado. El informe describe el texto UTF-8 entregado al portapapeles, sin verificar un archivo."), systemImage: "checkmark.circle.fill").font(.callout).foregroundStyle(StatusTone.success.color)
                Button(L10n.text("Guardar informe técnico…"),systemImage:"doc.badge.plus",action:onSave)
                Text(L10n.text("Incluye fecha, versión, cantidades y hash de la salida; no incluye originales, claves, nombres de columnas ni rutas. Es un registro técnico sin firma, no una certificación legal o de anonimato.")).font(.caption).foregroundStyle(Brand.secondary)
            }
        }.fixedSize(horizontal:false,vertical:true)
    }
}
