import SwiftUI
import BaelFormats

struct ReportBatchView: View {
    @Bindable var model: AppModel
    var body: some View {
        ScrollView {
            VStack(alignment:.leading,spacing:20) {
                Text(L10n.text("Restaurar informes por lotes")).font(.system(size:26,weight:.semibold))
                Text(model.summary?.name ?? "").foregroundStyle(.secondary)
                Text(L10n.text("Elige la carpeta con los Word que creó la IA. Bael restaurará sus tokens con la bóveda abierta, sin exigir un manifiesto.")).fixedSize(horizontal:false,vertical:true)
                Text(L10n.text("1. Protege el Excel y conserva tu archivo .bael en este Mac.\n2. Pide a la IA crear los Word conservando los tokens completos del Excel protegido.\n3. Abre aquí la misma bóveda y elige la carpeta de Word.")).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
                Button(L10n.text("Elegir carpeta de informes…"),systemImage:"folder.badge.plus") { model.chooseReportFolder() }
                if let plan = model.reportPlan {
                    GroupBox {
                        VStack(alignment:.leading,spacing:12) {
                            Text(L10n.text("Informes en el lote: \(plan.sources.count)")).font(.headline)
                            Text(model.reportFolder?.lastPathComponent ?? "").textSelection(.enabled)
                            Text(plan.manifest == nil ? L10n.text("Sin manifiesto: se restauran coincidencias exactas. Revisa que cada dato pertenezca a la persona correcta en el informe.") : L10n.text("Lote con manifiesto: también se comprobarán la identidad declarada y la integridad del documento.")).font(.caption).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
                            Toggle(L10n.text("Generar PDF después de restaurar los Word"),isOn:$model.reportPDF)
                            Text(L10n.text("El PDF usa el motor de macOS. La paginación y algunos elementos pueden diferir de Word; revisa los documentos antes de entregarlos. Los Word conservan su estructura original.")).font(.caption).foregroundStyle(.secondary)
                            Toggle(L10n.text("Confirmo que la carpeta de salida contendrá datos personales restaurados"),isOn:$model.reportConsent)
                            Button(L10n.text("Restaurar lote en una carpeta nueva…"),systemImage:"arrow.uturn.backward") { model.restoreReports() }
                                .buttonStyle(.borderedProminent).disabled(!model.reportConsent)
                        }.frame(maxWidth:.infinity,alignment:.leading).padding(8)
                    }
                }
                if let result = model.reportResult {
                    Divider()
                    Text(L10n.text("Resumen del lote")).font(.title2.bold())
                    Text(L10n.text("Word restaurados: \(result.restored) · PDF: \(result.reports.filter(\.pdf).count) · Sin correspondencia: \(result.unknown) · Errores: \(result.errors)"))
                    if result.reports.contains(where: { $0.state == .noTokens }) {
                        Text(L10n.text("Word sin tokens: \(result.reports.filter { $0.state == .noTokens }.count). No se exportaron."))
                    }
                    if result.cancelled { Text(L10n.text("Lote cancelado. Los documentos ya completados y el resumen permanecen en la carpeta de salida.")) }
                    Button(L10n.text("Mostrar carpeta de resultados"),systemImage:"folder") { model.revealReportOutput() }
                    ForEach(result.reports) { report in
                        VStack(alignment:.leading,spacing:4) {
                            HStack { Image(systemName:report.state == .restored ? "checkmark.circle" : report.state == .noTokens ? "minus.circle" : "exclamationmark.triangle"); Text(report.file).textSelection(.enabled) }
                            Text(L10n.lookup(report.message)).font(.caption).foregroundStyle(.secondary)
                            if !report.unknown.isEmpty { Text(report.unknown.joined(separator:"\n")).font(.caption).textSelection(.enabled) }
                        }
                        Divider()
                    }
                }
                Text(L10n.text("Los Word originales permanecen intactos. Los documentos con tokens desconocidos no se exportan. El resumen se guarda como bael-summary.json en la salida.")).font(.caption).foregroundStyle(.secondary)
            }.padding(24).frame(maxWidth:900,alignment:.leading).frame(maxWidth:.infinity,alignment:.center)
        }.disabled(model.busy)
    }
}
