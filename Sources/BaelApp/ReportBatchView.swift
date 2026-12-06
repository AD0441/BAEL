import SwiftUI
import BaelFormats

struct ReportBatchView: View {
    @Bindable var model: AppModel
    var body: some View {
        ScrollView {
            VStack(alignment:.leading,spacing:20) {
                Text(L10n.text("Restaurar informes por lotes")).font(.system(size:26,weight:.semibold))
                Text(model.summary?.name ?? "").foregroundStyle(.secondary)
                Text(L10n.text("Elige la carpeta que contiene bael-manifest.json y los Word generados desde tu Excel protegido. Se comprobarán la bóveda, las identidades y la integridad de cada archivo.")).fixedSize(horizontal:false,vertical:true)
                Text(L10n.text("1. En Proteger, guarda el Excel y su perfil para informes.\n2. Genera los Word con la skill de informes docentes y ese perfil.\n3. Vuelve aquí con la misma bóveda y elige la carpeta del lote.")).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
                Button(L10n.text("Elegir carpeta de informes…"),systemImage:"folder.badge.plus") { model.chooseReportFolder() }
                if let manifest = model.reportManifest {
                    GroupBox {
                        VStack(alignment:.leading,spacing:12) {
                            Text(L10n.text("Informes en el lote: \(manifest.reports.count)")).font(.headline)
                            Text(model.reportFolder?.lastPathComponent ?? "").textSelection(.enabled)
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
                    if result.cancelled { Text(L10n.text("Lote cancelado. Los documentos ya completados y el resumen permanecen en la carpeta de salida.")) }
                    Button(L10n.text("Mostrar carpeta de resultados"),systemImage:"folder") { model.revealReportOutput() }
                    ForEach(result.reports) { report in
                        VStack(alignment:.leading,spacing:4) {
                            HStack { Image(systemName:report.state == .restored ? "checkmark.circle" : "exclamationmark.triangle"); Text(report.file).textSelection(.enabled) }
                            Text(L10n.lookup(report.message)).font(.caption).foregroundStyle(.secondary)
                            if !report.unknown.isEmpty { Text(report.unknown.joined(separator:"\n")).font(.caption).textSelection(.enabled) }
                        }
                        Divider()
                    }
                }
                Text(L10n.text("Los archivos de entrada permanecen intactos. Un Word con tokens desconocidos o identidad incompatible no se exporta. El resumen se guarda como bael-summary.json en la salida.")).font(.caption).foregroundStyle(.secondary)
            }.padding(24).frame(maxWidth:900,alignment:.leading).frame(maxWidth:.infinity,alignment:.center)
        }.disabled(model.busy)
    }
}
