import Foundation

enum ReviewWarnings {
    static var context: String {L10n.text("El archivo está seudonimizado. Los campos conservados y el texto libre pueden permitir identificar a una persona por contexto. Revisa qué información necesitas compartir. La inspección no detecta todos los datos personales.")}
    static var human: String {L10n.text("Revisa los informes antes de usarlos o distribuirlos. Comprueba nombres, identificadores, atribuciones y conclusiones. Bael restaura tokens; no verifica la exactitud de lo generado por una IA. Los documentos restaurados contienen datos personales.")}
}
