import SwiftUI
import BaelCore

struct OptionsView: View {
    @Bindable var model: AppModel
    @AppStorage("language") private var language = "es"
    @AppStorage("appearance") private var appearance = "Sistema"
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text(L10n.text("Opciones")).font(.system(size:26, weight:.semibold))
                Form {
                    Section(L10n.text("Idioma y apariencia")) {
                        Picker(L10n.text("Idioma"), selection: $language) {
                            Text("Español").tag("es")
                            Text("English").tag("en")
                        }
                        Picker(L10n.text("Apariencia"), selection: $appearance) {
                            ForEach(["Sistema","Claro","Oscuro"],id:\.self) { Text(L10n.lookup($0)).tag($0) }
                        }
                        Text(L10n.text("El idioma cambia los controles, la ayuda y los avisos. Los datos, tokens e identificadores de tus archivos se conservan.")).font(.caption).foregroundStyle(.secondary)
                    }
                    Section(L10n.text("Proyectos y bóvedas")) {
                        Text(L10n.text("Carpeta predeterminada")).font(.headline)
                        Text(model.locations.customFolder?.path ?? L10n.text("Carpeta privada de Bael")).textSelection(.enabled).font(.caption)
                        HStack {
                            Button(L10n.text("Elegir carpeta…")) { model.chooseVaultFolder() }
                            Button(L10n.text("Mostrar en Finder")) { model.revealVaultFolder() }
                        }
                        Text(L10n.text("Esta carpeta se abre al crear o buscar una bóveda. Puedes elegir otro destino para cada proyecto. Cambiarla no mueve tus archivos existentes.")).font(.caption).foregroundStyle(.secondary)
                        Button(L10n.text("Buscar proyectos anteriores…")) { model.browseStoredProjects() }
                        Text(L10n.text("Esta consulta lee sus nombres con el Llavero y no mueve las bóvedas. Puede solicitar autorización de macOS.")).font(.caption).foregroundStyle(.secondary)
                        if let summary = model.summary {
                            Divider()
                            LabeledContent(L10n.text("Bóveda abierta"),value:summary.url.lastPathComponent)
                            HStack {
                                Button(L10n.text("Mostrar bóveda")) { model.revealVault() }
                                Button(L10n.text("Cambiar nombre o ubicación…")) { model.relocateVault() }
                            }
                        }
                        Text(L10n.text("La clave se guarda automáticamente en el Llavero de este Mac. La clave de recuperación solo se necesita al importar un respaldo cifrado.")).font(.caption).foregroundStyle(.secondary)
                    }
                    Section(L10n.text("Capacidad de archivos")) {
                        LabeledContent(L10n.text("Posiciones de entrada"), value: ProcessingLimits.inputPositions.formatted(.number.locale(Locale(identifier: language))))
                        LabeledContent(L10n.text("Columnas de entrada"), value: ProcessingLimits.inputColumns.formatted(.number.locale(Locale(identifier: language))))
                        LabeledContent(L10n.text("Filas, incluidos encabezados"), value: ProcessingLimits.rows.formatted(.number.locale(Locale(identifier: language))))
                        Text(L10n.text("Se cuentan encabezados y celdas vacías. La salida reserva espacio adicional para _SAFE_ID. Estos límites protegen la memoria del Mac.")).font(.caption).foregroundStyle(.secondary)
                    }
                    Section(L10n.text("Privacidad")) {
                        Label(L10n.text("Procesamiento local, sin conexión"),systemImage:"lock.shield")
                        Text(L10n.text("Bael no envía datos a servicios externos. El portapapeles se utiliza solo al pulsar Pegar o Copiar. Crea respaldos desde Bóveda y guarda su clave por separado.")).font(.caption).foregroundStyle(.secondary)
                    }
                    Section(L10n.text("Acerca de Bael")) {
                        LabeledContent(L10n.text("Versión"),value:L10n.text("0.3.0 · preliminar"))
                        Text(L10n.text("Simplicidad con impacto. Concéntrate en lo que vale la pena.")).foregroundStyle(.secondary)
                        BrandFooter()
                    }
                }.formStyle(.grouped)
            }.padding(24).frame(maxWidth:800,alignment:.leading).frame(maxWidth:.infinity)
        }
        .environment(\.locale,Locale(identifier:language))
        .preferredColorScheme(appearance == "Claro" ? .light : appearance == "Oscuro" ? .dark : nil)
        .disabled(model.busy)
        .id(language)
    }
}
