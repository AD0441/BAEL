import SwiftUI
import BaelCore

struct OptionsView: View {
    @Bindable var model: AppModel
    @AppStorage("language") private var language="es"
    @AppStorage("appearance") private var appearance="Sistema"
    var body: some View {
        VStack(alignment:.leading,spacing:20) {
            PageHeading(title:L10n.text("Opciones"))
            Picker(L10n.text("Apartado de opciones"),selection:$model.optionsSection) {
                ForEach(OptionsSection.allCases) {Text(L10n.lookup($0.rawValue)).tag($0)}
            }.pickerStyle(.segmented).labelsHidden()
            ScrollView {
                VStack(alignment:.leading,spacing:18) {
                    switch model.optionsSection {
                    case .general: general
                    case .projects: projects
                    case .security: security
                    case .retention: retention
                    case .about: about
                    }
                }.frame(maxWidth:.infinity,alignment:.leading).padding(.vertical,2)
            }
        }.padding(28).frame(maxWidth:850,alignment:.topLeading).frame(maxWidth:.infinity,maxHeight:.infinity,alignment:.top)
            .environment(\.locale,Locale(identifier:language))
            .preferredColorScheme(appearance == "Claro" ? .light : appearance == "Oscuro" ? .dark : nil)
            .disabled(model.busy)
    }
    private var general: some View {
        WorkPanel {
            VStack(alignment:.leading,spacing:16) {
                Text(L10n.text("Idioma y apariencia")).font(.headline)
                SettingLine(title:L10n.text("Idioma")) {
                    Picker(L10n.text("Idioma"),selection:$language) {Text("Español").tag("es");Text("English").tag("en")}.labelsHidden().frame(width:180)
                }
                Divider()
                SettingLine(title:L10n.text("Apariencia")) {
                    Picker(L10n.text("Apariencia"),selection:$appearance) {
                        ForEach(["Sistema","Claro","Oscuro"],id:\.self) {Text(L10n.lookup($0)).tag($0)}
                    }.pickerStyle(.segmented).labelsHidden().frame(width:240)
                }
                Text(L10n.text("El idioma cambia los controles, la ayuda y los avisos. Los datos, tokens e identificadores de tus archivos se conservan.")).font(.caption).foregroundStyle(Brand.secondary)
            }
        }
    }
    private var projects: some View {
        WorkPanel {
            VStack(alignment:.leading,spacing:14) {
                Label(L10n.text("Carpeta predeterminada"),systemImage:"folder").font(.headline)
                Text(model.locations.customFolder?.path ?? L10n.text("Carpeta privada de Bael")).font(.callout).foregroundStyle(Brand.secondary).textSelection(.enabled)
                HStack {Button(L10n.text("Elegir carpeta…")) {model.chooseVaultFolder()};Button(L10n.text("Mostrar en Finder")) {model.revealVaultFolder()}}
                Text(L10n.text("Esta carpeta se abre al crear o buscar una bóveda. Puedes elegir otro destino para cada proyecto. Cambiarla no mueve tus archivos existentes.")).font(.caption).foregroundStyle(Brand.secondary)
                if let summary=model.summary {
                    Divider()
                    LabeledContent(L10n.text("Bóveda abierta"),value:summary.url.lastPathComponent)
                    HStack {Button(L10n.text("Mostrar bóveda")) {model.revealVault()};Button(L10n.text("Cambiar nombre o ubicación…")) {model.relocateVault()}}
                }
                Divider()
                Button(L10n.text("Buscar proyectos anteriores…")) {model.browseStoredProjects()}
                Text(L10n.text("Esta consulta lee sus nombres con el Llavero y no mueve las bóvedas. Puede solicitar autorización de macOS.")).font(.caption).foregroundStyle(Brand.secondary)
            }
        }
    }
    private var security: some View {
        WorkPanel {
            VStack(alignment:.leading,spacing:16) {
                HStack { Label(L10n.text("Seguridad de la sesión"),systemImage:"lock.shield").font(.headline); Spacer(); HelpButton(topic: .inactivity, selection: $model.helpTopic) }
                SettingLine(title:L10n.text("Bloquear por inactividad")) {
                    Picker(L10n.text("Bloquear por inactividad"),selection:Binding(get:{model.security.idleMinutes},set:{model.security.setIdleMinutes($0)})) {
                        ForEach(SecurityPreferences.idleChoices,id:\.self) {Text(L10n.text("\($0) min")).tag($0)}
                    }.labelsHidden().frame(width:120)
                }
                Text(L10n.text("Se cuenta la actividad de teclado, clic y desplazamiento dentro de Bael. Al vencer el plazo se bloquea la bóveda y se retira su contenido de la pantalla. Una operación larga puede cancelarse; los archivos ya guardados permanecen en su destino.")).font(.caption).foregroundStyle(Brand.secondary).fixedSize(horizontal:false,vertical:true)
                Divider()
                Label(L10n.text("Autorización de macOS antes de restaurar"),systemImage:"person.badge.key").font(.subheadline.weight(.medium))
                Text(L10n.text("Cada restauración, lote, creación o importación de respaldo requiere Touch ID, Apple Watch o la contraseña de tu usuario, según lo que ofrezca macOS. Bael no recibe esa contraseña. Un lote pide una autorización para todos sus Word.")).font(.callout).foregroundStyle(Brand.secondary).fixedSize(horizontal:false,vertical:true)
            }
        }
    }
    private var retention: some View {
        WorkPanel {
            VStack(alignment:.leading,spacing:16) {
                HStack { Text(L10n.text("Conservación y recientes")).font(.headline); Spacer(); HelpButton(topic: .retention, selection: $model.helpTopic) }
                SettingLine(title:L10n.text("Revisar proyectos sin abrir durante")) {
                    Picker(L10n.text("Revisar proyectos sin abrir durante"),selection:Binding(get:{model.security.reviewDays},set:{model.security.setReviewDays($0)})) {
                        ForEach(SecurityPreferences.reviewChoices,id:\.self) {Text(L10n.text("\($0) días")).tag($0)}
                    }.labelsHidden().frame(width:120)
                }
                let pending=model.locations.projectsForReview(days:model.security.reviewDays)
                Text(L10n.text("Proyectos recientes para revisar: \(pending.count)"))
                if !pending.isEmpty {DisclosureGroup(L10n.text("Ver proyectos para revisar")) {ForEach(pending) {Text($0.title).textSelection(.enabled)}}}
                Text(L10n.text("El aviso usa la última apertura de los diez proyectos recientes, no la edad de sus datos. Revisa sus bóvedas y copias desde Finder según tu política de conservación; Bael no las elimina automáticamente.")).font(.caption).foregroundStyle(Brand.secondary).fixedSize(horizontal:false,vertical:true)
                Divider()
                Button(L10n.text("Olvidar historial de recientes…")) {model.forgetRecentHistory()}.disabled(model.locations.recent.isEmpty)
            }
        }
    }
    private var about: some View {
        VStack(alignment:.leading,spacing:18) {
            WorkPanel {
                VStack(alignment:.leading,spacing:14) {
                    LabeledContent(L10n.text("Versión"),value:L10n.text("\(model.appVersion) · preliminar"))
                    Label(L10n.text("Procesamiento local, sin conexión"),systemImage:"checkmark.shield.fill").foregroundStyle(StatusTone.success.color)
                    Text(L10n.text("Bael no envía datos a servicios externos. El portapapeles se utiliza solo al pulsar Pegar o Copiar. Crea respaldos desde Bóveda y guarda su clave por separado.")).font(.callout).foregroundStyle(Brand.secondary)
                    Divider()
                    LabeledContent(L10n.text("Posiciones de entrada"),value:ProcessingLimits.inputPositions.formatted(.number.locale(Locale(identifier:language))))
                    LabeledContent(L10n.text("Columnas de entrada"),value:ProcessingLimits.inputColumns.formatted(.number.locale(Locale(identifier:language))))
                    LabeledContent(L10n.text("Filas, incluidos encabezados"),value:ProcessingLimits.rows.formatted(.number.locale(Locale(identifier:language))))
                    Text(L10n.text("Se cuentan encabezados y celdas vacías. La salida reserva espacio adicional para _SAFE_ID. Estos límites protegen la memoria del Mac.")).font(.caption).foregroundStyle(Brand.secondary)
                }
            }
            BrandFooter()
        }
    }
}
