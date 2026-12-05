import Foundation
import Testing
import BaelCore

struct LocalizationTests {
    @Test func `messages translate while interpolated data stays opaque`() {
        let data = "Persona %@ [[PER_ejemplo]] · Proteger"
        let message: LocalizedMessage = "Tratamiento de \(data)"
        #expect(message.rendered(language: "en") == "Treatment for " + data)
        #expect(message.rendered(language: "es") == "Tratamiento de " + data)
        #expect(CoreLocalization.lookup("Opciones", language: "en") == "Options")
        #expect(CoreLocalization.lookup("Sustituir por token", language: "en") == "Replace with token")
    }
    @Test func `capacity messages explain the true limit in both languages`() {
        let error = BaelError.invalid("La tabla tiene \(129) columnas; el máximo para proteger es \(128).")
        #expect(error.message.rendered(language: "en") == "The table has 129 columns; the protection limit is 128.")
        #expect(error.message.rendered(language: "es") == "La tabla tiene 129 columnas; el máximo para proteger es 128.")
    }
    @Test func `display language does not change persisted aliases or restored values`() throws {
        let sheet = Sheet(name: "Datos sin traducir", rows: [[.text("Nombre")], [.text("Proteger · Options")]])
        var vault = Vault(name: "Prueba bilingüe")
        let safe = try TableEngine.protect(sheet, rules: [ColumnRule(.tokenize, .person)], vault: &vault)
        #expect(CoreLocalization.lookup(TokenCategory.person.title, language: "en") == "Person")
        #expect(safe.rows[0][1] == .text("Campo 1 · Persona"))
        let reopened = try XLSXRoundTrip(safe)
        #expect(try TableEngine.restore(reopened, vault: vault).sheet.rows == sheet.rows)
    }
}

import BaelFormats
private func XLSXRoundTrip(_ sheet: Sheet) throws -> Sheet {
    try XLSX.read(data: XLSX.write(Workbook(sheets: [sheet]))).sheets[0]
}
