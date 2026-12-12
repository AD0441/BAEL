import SwiftUI
import BaelFormats

struct ReportBatchView: View {
    @Bindable var model: AppModel
    var body: some View {
        VStack(spacing:0) {
            ScrollView {
                VStack(alignment:.leading,spacing:20) {
                    HStack { PageHeading(title:L10n.text("Restaurar informes por lotes"),subtitle:model.summary?.name ?? ""); HelpButton(topic: .reports, selection: $model.helpTopic) }
                    Text(L10n.text("Elige la carpeta con los Word que creó la IA. Bael restaurará sus tokens con la bóveda abierta, sin exigir un manifiesto.")).font(.callout).foregroundStyle(Brand.secondary)
                    WorkPanel {
                        VStack(alignment:.leading,spacing:14) {
                            HStack(spacing:14) {
                                Image(systemName:"folder").font(.title2).foregroundStyle(Brand.accent)
                                VStack(alignment:.leading,spacing:4) {
                                    Text(model.reportFolder?.lastPathComponent ?? L10n.text("Carpeta de informes Word")).font(.headline)
                                    if let plan=model.reportPlan {Text(L10n.text("Informes en el lote: \(plan.sources.count)")).font(.caption).foregroundStyle(Brand.secondary)}
                                }
                                Spacer()
                                Button(L10n.text("Elegir carpeta de informes…")) {model.chooseReportFolder()}
                            }
                            if let plan=model.reportPlan {
                                Divider()
                                Text(plan.manifest == nil ? L10n.text("Sin manifiesto: se restauran coincidencias exactas. Revisa que cada dato pertenezca a la persona correcta en el informe.") : L10n.text("Lote con manifiesto: también se comprobarán la identidad declarada y la integridad del documento.")).font(.caption).foregroundStyle(Brand.secondary)
                                Toggle(L10n.text("Generar PDF después de restaurar los Word"),isOn:$model.reportPDF)
                                StatusMessage(tone: .caution, text: L10n.text("El PDF puede cambiar la composición de Word. Revisa los archivos antes de entregarlos."))
                            }
                        }
                    }
                    if let result=model.reportResult {
                        WorkPanel {
                            VStack(alignment:.leading,spacing:14) {
                                HStack {Text(L10n.text("Resumen del lote")).font(.headline);Spacer();Button(L10n.text("Mostrar carpeta de resultados"),systemImage:"folder") {model.revealReportOutput()}}
                                Text(L10n.text("Word restaurados: \(result.restored) · PDF: \(result.reports.filter(\.pdf).count) · Sin correspondencia: \(result.unknown) · Errores: \(result.errors)")).font(.callout)
                                if result.reports.contains(where:{$0.state == .noTokens}) {Text(L10n.text("Word sin tokens: \(result.reports.filter{$0.state == .noTokens}.count). No se exportaron.")).font(.caption).foregroundStyle(Brand.secondary)}
                                if result.cancelled {StatusMessage(tone: .caution, text: L10n.text("Lote cancelado. Los documentos ya completados y el resumen permanecen en la carpeta de salida."))}
                                if result.errors > 0 || result.unknown > 0 { StatusMessage(tone: .critical, text: L10n.text("Hay documentos con incidencias. Revisa el resumen antes de entregar el lote.")) }
                                ForEach(result.reports) {report in
                                    Divider()
                                    HStack(alignment:.top,spacing:10) {
                                        Image(systemName: report.state == .restored ? StatusTone.success.symbol : report.state == .noTokens || report.state == .pdfFailed ? StatusTone.caution.symbol : StatusTone.critical.symbol).foregroundStyle(report.state == .restored ? StatusTone.success.color : report.state == .noTokens || report.state == .pdfFailed ? StatusTone.caution.color : StatusTone.critical.color)
                                        VStack(alignment:.leading,spacing:5) {
                                            Text(report.file).font(.callout).textSelection(.enabled)
                                            Text(L10n.lookup(report.message)).font(.caption).foregroundStyle(Brand.secondary)
                                            if !report.unknown.isEmpty {Text(report.unknown.joined(separator:"\n")).font(.caption).textSelection(.enabled)}
                                        }
                                    }
                                }
                            }
                        }
                    }
                    DisclosureGroup(L10n.text("Cómo funciona")) {
                        VStack(alignment:.leading,spacing:10) {
                            Text(L10n.text("1. Protege el Excel y conserva tu archivo .bael en este Mac.\n2. Pide a la IA crear los Word conservando los tokens completos del Excel protegido.\n3. Abre aquí la misma bóveda y elige la carpeta de Word."))
                            Text(L10n.text("El PDF usa el motor de macOS. La paginación y algunos elementos pueden diferir de Word; revisa los documentos antes de entregarlos. Los Word conservan su estructura original."))
                        }.font(.caption).foregroundStyle(Brand.secondary).padding(.top,6)
                    }
                    Text(L10n.text("Los Word originales permanecen intactos. Los documentos con tokens desconocidos no se exportan. El resumen se guarda como bael-summary.json en la salida.")).font(.caption).foregroundStyle(Brand.secondary)
                }.padding(28).frame(maxWidth:1050).frame(maxWidth:.infinity)
            }.frame(maxWidth:.infinity,maxHeight:.infinity)
            if model.reportPlan != nil || model.reportResult != nil {
                VStack(alignment:.leading,spacing:12) {
                    StatusMessage(tone:.caution,text:ReviewWarnings.human)
                    Toggle(L10n.text("Confirmo que la carpeta de salida contendrá datos personales restaurados"),isOn:$model.reportConsent)
                    HStack {Spacer();Button(L10n.text("Restaurar lote en una carpeta nueva…"),systemImage:"arrow.uturn.backward") {model.restoreReports()}.buttonStyle(.borderedProminent).disabled(!model.reportConsent || model.reportPlan == nil)}
                }.padding(.horizontal,28).padding(.vertical,14).frame(maxWidth:.infinity).background(Color(nsColor: .windowBackgroundColor)).overlay(alignment:.top) {Divider()}
            }
        }.disabled(model.busy)
    }
}
