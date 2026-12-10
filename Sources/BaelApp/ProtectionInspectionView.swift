import SwiftUI
import BaelCore
import BaelFormats

struct ProtectionInspectionView: View {
    let inspection: ProtectionInspection
    let receipt: TreatmentReceipt?
    let onSave: () -> Void
    var body: some View {
        VStack(alignment:.leading,spacing:10) {
            Label(L10n.text("Inspección antes de compartir"),systemImage:"checklist").font(.headline)
            if inspection.format == .xlsx {
                Text(L10n.text("Registros: \(inspection.records) · Valores con token: \(inspection.tokenOccurrences) · Valores retirados: \(inspection.removedValues)"))
                DisclosureGroup(L10n.text("Tratamientos por columna")) {
                    VStack(alignment:.leading,spacing:5) {
                        ForEach(inspection.columns) { column in
                            Text(L10n.text("Columna \(column.column): \(L10n.lookup(column.treatment.title)) · \(L10n.lookup(column.category.title)) · Valores no vacíos: \(column.nonemptyValues)"))
                        }
                    }.font(.caption).padding(.top,4)
                }
                Text(L10n.text("Se crea un Excel nuevo con una hoja de valores. No se trasladan comentarios, objetos, propiedades personales ni otras hojas del archivo original.")).font(.caption).foregroundStyle(.secondary)
            } else {
                Text(L10n.text("Referencias sustituidas por tokens: \(inspection.tokenOccurrences)"))
            }
            if inspection.findings.isEmpty {
                Text(L10n.text("No se encontraron coincidencias con los patrones revisados en la salida completa."))
            } else {
                Label(L10n.text("Posibles identificadores todavía visibles: \(inspection.possibleIdentifiers)"),systemImage:"exclamationmark.triangle")
                ForEach(inspection.findings) { finding in
                    Text(L10n.text("\(L10n.lookup(finding.category.title)): \(finding.occurrences) coincidencias"))
                }.font(.caption)
            }
            Text(L10n.text("Revisa las coincidencias antes de compartir. Se buscan patrones de correo, RUT con separadores y móvil chileno; no se validan identidades ni se clasifican nombres, datos sensibles o identificadores indirectos. Cero coincidencias no garantiza anonimato.")).font(.caption).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
            if let receipt {
                Divider()
                Text(receipt.delivery == .verifiedFile ? L10n.text("Resultado guardado y verificado. Puedes guardar su informe técnico.") : L10n.text("Resultado copiado. El informe describe el texto UTF-8 entregado al portapapeles, sin verificar un archivo."))
                Button(L10n.text("Guardar informe técnico…"),systemImage:"doc.badge.plus",action:onSave)
                Text(L10n.text("Incluye fecha, versión, cantidades y hash de la salida; no incluye originales, claves, nombres de columnas ni rutas. Es un registro técnico sin firma, no una certificación legal o de anonimato.")).font(.caption).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
            } else {
                Text(L10n.text("Tras guardar o copiar el resultado podrás guardar un informe técnico de esta operación.")).font(.caption).foregroundStyle(.secondary)
            }
        }.padding(.vertical,8)
    }
}
