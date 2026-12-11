import SwiftUI
import BaelCore

enum HelpTopic: String, Identifiable {
    case treatments = "Tratamientos de los datos"
    case tokens = "Tokens y _SAFE_ID"
    case inspection = "Qué comprueba la inspección"
    case review = "Qué revisar antes de guardar"
    case restore = "Restauración por categorías"
    case vault = "Dónde están tu proyecto y su clave"
    case recovery = "Respaldo y clave de recuperación"
    case inactivity = "Bloqueo por inactividad"
    case retention = "Revisión de proyectos recientes"
    case management = "Gestión y responsabilidades"
    case reports = "Restaurar una carpeta de Word"
    var id: String { rawValue }
    var title: String { L10n.lookup(rawValue) }
    var explanation: String {
        switch self {
        case .treatments:
            L10n.text("Conservar deja el dato visible en el archivo que compartirás. Sustituir por token lo reemplaza por una referencia reversible. Retirar y guardar quita la columna de la copia y conserva sus valores en la bóveda. Elige también la categoría de los datos sustituidos o retirados. Cambiar un tratamiento invalida el resultado anterior: vuelve a prepararlo.")
        case .tokens:
            L10n.text("Un token sustituye un dato y solo se recupera con la misma bóveda. Pide a la IA conservarlo completo, incluidos los dobles corchetes. _SAFE_ID identifica cada fila del Excel: no lo cambies ni elimines. Conserva también los encabezados generados. La vista previa puede acortar valores; posa el puntero sobre una celda para leerlos completos.")
        case .inspection:
            L10n.text("Se revisa la salida completa buscando patrones de correo, RUT con separadores y móvil chileno. No detecta todos los nombres ni lo que el contexto permite deducir. Rojo pide resolver o revisar una incidencia; amarillo señala una precaución; verde confirma solo la comprobación indicada. Ningún color certifica anonimato.")
        case .review:
            L10n.text("Comprueba qué datos siguen visibles, los tratamientos y las incidencias. Si hace falta corregir algo, abre Entrada original o cambia los tratamientos y prepara de nuevo. Marca la revisión para habilitar Copiar o Guardar resultado. Se crea una copia: conserva el original y tu archivo .bael.")
        case .restore:
            L10n.text("Activa las categorías que quieres recuperar. Las demás referencias se conservan como tokens. Necesitas la misma bóveda y los tokens completos. Una referencia desconocida no se adivina: aparece como incidencia. Revisa también que cada dato corresponda a la persona correcta en el informe.")
        case .vault:
            L10n.text("El proyecto es el archivo .bael que elegiste al crearlo. En Archivo de bóveda puedes verlo en Finder o cambiar su ubicación; Opciones permite elegir la carpeta predeterminada. La clave local se guarda en el Llavero de macOS. Para trasladarlo a otro Mac, crea un respaldo cifrado y guarda su clave de recuperación por separado.")
        case .recovery:
            L10n.text("El archivo .baelbackup usa una clave independiente de 64 caracteres. Guarda el archivo y la clave por separado. Recuperarlo crea una nueva bóveda con los mismos tokens. Bael no puede recuperar una clave perdida. macOS solicita autorización antes de crear o importar el respaldo.")
        case .inactivity:
            L10n.text("Solo cuentan el teclado, los clics y el desplazamiento dentro de Bael. Cuando vence el plazo se bloquea la bóveda y se retiran los datos de la pantalla. Una operación larga puede cancelarse; los archivos ya completados permanecen en su destino. El bloqueo no borra copias exportadas ni el portapapeles.")
        case .retention:
            L10n.text("Este recordatorio usa la última apertura de hasta diez proyectos recientes. No mide la antigüedad de sus datos ni busca todas las bóvedas del Mac. Olvidar el historial quita nombres y accesos de Recientes; no elimina archivos, claves ni respaldos.")
        case .management:
            L10n.text("La ficha documenta declaraciones del responsable, no una autorización jurídica. Archivos muestra solo copias registradas; eliminar exige confirmación y autorización de macOS. Datos permite consultar y gestionar selecciones verificadas dentro de esta bóveda. El historial es técnico y limitado. La organización decide qué tratamientos y peticiones corresponden y gestiona sus copias externas.")
        case .reports:
            L10n.text("Elige la carpeta de Word creados por la IA con los tokens intactos y abre la misma bóveda. No necesitas un manifiesto. Se crea una carpeta nueva; los documentos con tokens desconocidos no se exportan. Los PDF se generan después de restaurar los Word y pueden cambiar su composición. El resumen y las salidas contienen datos sensibles.")
        }
    }
}

/// Anchored native popover; keyboard activation and the accessible name do not depend on a hover tooltip.
struct HelpButton: View {
    let topic: HelpTopic
    @Binding var selection: HelpTopic?
    var body: some View {
        Button { selection = selection == topic ? nil : topic } label: {
            Image(systemName: "questionmark.circle").font(.system(size: 13)).frame(width: 22, height: 22).contentShape(Rectangle())
        }
        .buttonStyle(.borderless).foregroundStyle(Brand.secondary)
        .help(L10n.text("Ayuda: \(topic.title)"))
        .accessibilityLabel(L10n.text("Ayuda: \(topic.title)"))
        .popover(isPresented: Binding(get: { selection == topic }, set: { if !$0 && selection == topic { selection = nil } })) {
            VStack(alignment: .leading, spacing: 12) {
                Text(topic.title).font(.headline)
                Text(topic.explanation).font(.callout).fixedSize(horizontal: false, vertical: true).textSelection(.enabled)
                HStack { Spacer(); Button(L10n.text("Entendido")) { selection = nil }.keyboardShortcut(.cancelAction) }
            }.padding(20).frame(width: 330).background(Color(nsColor: .windowBackgroundColor))
        }
    }
}

enum StatusTone {
    case critical, caution, success
    var symbol: String {
        switch self { case .critical: "exclamationmark.octagon.fill"; case .caution: "exclamationmark.triangle.fill"; case .success: "checkmark.circle.fill" }
    }
    var color: Color {
        let tone = self
        return Color(nsColor: NSColor(name: nil) { appearance in
            let dark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            switch tone {
            case .critical: return dark ? NSColor(srgbRed: 1, green: 0.55, blue: 0.52, alpha: 1) : NSColor(srgbRed: 0.70, green: 0.14, blue: 0.10, alpha: 1)
            case .caution: return dark ? NSColor(srgbRed: 1, green: 0.82, blue: 0.39, alpha: 1) : NSColor(srgbRed: 0.52, green: 0.34, blue: 0.02, alpha: 1)
            case .success: return dark ? NSColor(srgbRed: 0.46, green: 0.85, blue: 0.61, alpha: 1) : NSColor(srgbRed: 0.09, green: 0.42, blue: 0.22, alpha: 1)
            }
        })
    }
}
struct StatusMessage: View {
    let tone: StatusTone
    let text: String
    var body: some View {
        // Keep multiline cautions flexible when the window is resized.
        Label {
            Text(text)
        } icon: {
            Image(systemName: tone.symbol).foregroundStyle(tone.color).accessibilityHidden(true)
        }.font(.caption).padding(10).frame(maxWidth: .infinity, alignment: .leading)
            .background(tone.color.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
    }
}
