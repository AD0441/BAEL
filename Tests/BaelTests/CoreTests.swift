import Foundation
import Testing
import CryptoKit
import ZIPFoundation
@testable import BaelCore
@testable import BaelFormats

struct TokenTests {
    @Test func `protection uses exact longest matches and stable project tokens`() throws {
        var vault = Vault(name: "Sintético")
        let result = try TokenEngine.protect("Ana María y Ana; Ana María", rules: [TextRule("Ana", .person), TextRule("Ana María", .person)], vault: &vault)
        #expect(!result.contains("Ana"))
        #expect(vault.mappings.count == 2)
        #expect(try TokenEngine.restore(result, vault: vault).text == "Ana María y Ana; Ana María")
        let next = try TokenEngine.protect("Ana", rules: [TextRule("Ana", .person)], vault: &vault)
        #expect(vault.mappings.count == 2)
        #expect(result.contains(next))
    }
    @Test func `selective restoration preserves other categories and unknown tokens`() throws {
        var vault = Vault(name: "Sintético")
        let person = try TokenEngine.token(for: .text("Persona Prueba"), category: .person, scope: "test", vault: &vault)
        let rut = try TokenEngine.token(for: .text("11.111.111-1"), category: .rut, scope: "test", vault: &vault)
        let result = try TokenEngine.restore("\(person) \(rut) [[PER_ALTERADO]]", categories: [.person], vault: vault)
        #expect(result.text == "Persona Prueba \(rut) [[PER_ALTERADO]]")
        #expect(result.restored == 1)
        #expect(result.unknown == ["[[PER_ALTERADO]]"])
    }
    @Test func `restoration never processes a restored original again`() throws {
        var vault = Vault(name: "Sintético")
        let first = try TokenEngine.token(for: .text("Secreto"), category: .text, scope: "test", vault: &vault)
        let second = try TokenEngine.token(for: .text(first), category: .text, scope: "test", vault: &vault)
        #expect(try TokenEngine.restore(second, vault: vault).text == first)
    }
    @Test(arguments: ["Texto [[PER_ya]]", "Texto [[abierto", "Texto cerrado]]"])
    func `reserved delimiters are rejected before protection`(_ text: String) throws {
        var vault = Vault(name: "Sintético")
        #expect(throws: (any Error).self) { try TokenEngine.protect(text, rules: [TextRule("Texto", .text)], vault: &vault) }
        #expect(vault.mappings.isEmpty)
    }
    @Test func `broken token beside a valid token is still an incident`() throws {
        var vault = Vault(name: "Sintético")
        let token = try TokenEngine.token(for: .text("Persona"), category: .person, scope: "test", vault: &vault)
        let result = try TokenEngine.restore("\(token) [[PER_roto", vault: vault)
        #expect(result.text == "Persona [[PER_roto")
        #expect(result.unknown.count == 1)
    }
    @Test func `dictionaries are isolated by category and scope`() throws {
        var v = Vault(name: "A"), w = Vault(name: "B")
        let one = try TokenEngine.token(for: .text("Uno"), category: .person, scope: "a", vault: &v)
        let two = try TokenEngine.token(for: .text("Uno"), category: .person, scope: "b", vault: &v)
        let three = try TokenEngine.token(for: .text("Uno"), category: .person, scope: "a", vault: &w)
        #expect(Set([one,two,three]).count == 3)
        #expect(TokenEngine.isToken(one))
    }
    @Test func `local suggestions do not invent person detection`() {
        let matches = TokenEngine.suggestions(in: "Persona Ejemplo, correo@example.invalid, 11.111.111-1 y +56 9 1234 5678")
        #expect(Set(matches.map(\.category)) == [.email, .rut, .phone])
    }
}
struct TableTests {
    let sheet = Sheet(name: "Original", rows: [[.text("Nombre"), .text("RUT"), .text("Nota")], [.text("Persona A"), .text("RUT-A"), .number("4.2")], [.text("Persona B"), .text("RUT-B"), .number("6.1")]])
    let rules = [ColumnRule(.tokenize, .person), ColumnRule(.remove, .rut), ColumnRule(.keep)]
    @Test func `restores removed fields after reordering rows and adding analysis columns`() throws {
        var vault = Vault(name: "Sintético")
        var safe = try TableEngine.protect(sheet, rules: rules, vault: &vault)
        safe.rows.swapAt(1,2)
        safe.rows[0].append(.text("Riesgo")); safe.rows[1].append(.text("Bajo")); safe.rows[2].append(.text("Alto"))
        let restored = try TableEngine.restore(safe, vault: vault)
        #expect(restored.issues.isEmpty)
        #expect(restored.sheet.rows[1] == [.text("Persona B"), .text("RUT-B"), .number("6.1"), .text("Bajo")])
        #expect(restored.sheet.rows[2][0] == .text("Persona A"))
        let personToken = safe.rows[1][1].display
        #expect(try TokenEngine.restore("Resultado: \(personToken)", vault: vault).text == "Resultado: Persona B")
    }
    @Test func `column reordering follows headers rather than positions`() throws {
        var vault = Vault(name: "Sintético")
        var safe = try TableEngine.protect(sheet, rules: rules, vault: &vault)
        for row in safe.rows.indices { safe.rows[row].swapAt(1,2) }
        #expect(try TableEngine.restore(safe, vault: vault).sheet.rows[1] == sheet.rows[1])
    }
    @Test func `selective table restore keeps removed RUT out of output`() throws {
        var vault = Vault(name: "Sintético")
        let safe = try TableEngine.protect(sheet, rules: rules, vault: &vault)
        let result = try TableEngine.restore(safe, categories: [.person], vault: vault)
        #expect(result.sheet.rows[0] == [.text("Nombre"), .text("Nota")])
        #expect(result.sheet.rows[1] == [.text("Persona A"), .number("4.2")])
    }
    @Test(arguments: ["duplicate", "missing", "foreign"])
    func `ambiguous or unknown record IDs fail closed`(_ kind: String) throws {
        var vault = Vault(name: "Sintético")
        var safe = try TableEngine.protect(sheet, rules: rules, vault: &vault)
        safe.rows[1][0] = kind == "duplicate" ? safe.rows[2][0] : .text(kind == "missing" ? "" : UUID().uuidString)
        #expect(throws: (any Error).self) { try TableEngine.restore(safe, vault: vault) }
    }
    @Test func `known tokens cannot be reassigned to a different record`() throws {
        var vault = Vault(name: "Sintético")
        var safe = try TableEngine.protect(sheet, rules: rules, vault: &vault)
        let a = safe.rows[1][1]; safe.rows[1][1] = safe.rows[2][1]; safe.rows[2][1] = a
        #expect(throws: (any Error).self) { try TableEngine.restore(safe, vault: vault) }
    }
    @Test func `typed cells survive protection and restoration`() throws {
        let cells: [Cell] = [.text("00123"), .number("1.2300"), .date("45000.5"), .boolean(true), .blank, .text("")]
        let sheet = Sheet(name: "Tipos", rows: [cells.indices.map { .text("C\($0)") }, cells])
        var vault = Vault(name: "Tipos")
        let safe = try TableEngine.protect(sheet, rules: cells.map { _ in ColumnRule(.tokenize, .value) }, vault: &vault)
        #expect(try TableEngine.restore(safe, vault: vault).sheet.rows[1] == cells)
    }
}
struct VaultTests {
    @Test func `authenticated ciphertext contains no original plaintext and round trips`() throws {
        var vault = Vault(name: "PROYECTO_SECRETO_SINTETICO")
        _ = try TokenEngine.token(for: .text("MARCADOR_PRIVADO_UNICO"), category: .person, scope: "test", vault: &vault)
        let key = VaultCipher.key(), data = try VaultCipher.seal(vault, key: key)
        #expect(!String(decoding: data, as: UTF8.self).contains("MARCADOR_PRIVADO_UNICO"))
        #expect(!String(decoding: data, as: UTF8.self).contains(vault.name))
        #expect(try VaultCipher.open(data, key: key).mappings.first?.original == .text("MARCADOR_PRIVADO_UNICO"))
        #expect(try VaultCipher.recoveryKey(VaultCipher.recoveryString(key)) == key)
        #expect(throws: (any Error).self) { try VaultCipher.open(data, key: VaultCipher.key()) }
    }
    @Test func `ciphertext tampering and metadata tampering are rejected`() throws {
        let vault = Vault(name: "Sintético"), key = VaultCipher.key(), data = try VaultCipher.seal(vault, key: key)
        var object = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
        object["id"] = UUID().uuidString
        let edited = try JSONSerialization.data(withJSONObject: object)
        #expect(throws: (any Error).self) { try VaultCipher.open(edited, key: key) }
        let encoded = try #require(object["sealed"] as? String)
        var encrypted = try #require(Data(base64Encoded: encoded))
        encrypted[15] ^= 1; object["id"] = vault.id.uuidString; object["sealed"] = encrypted.base64EncodedString()
        let corrupt = try JSONSerialization.data(withJSONObject: object)
        #expect(throws: (any Error).self) { try VaultCipher.open(corrupt, key: key) }
    }
    @Test func `atomic file save reopens and enforces bounded reads`() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let file = directory.appendingPathComponent("test.bael"), key = VaultCipher.key()
        var vault = Vault(name: "Sintético")
        try PrivateFiles.write(VaultCipher.seal(vault, key: key), to: file)
        vault.name = "Revisado"
        try PrivateFiles.write(VaultCipher.seal(vault, key: key), to: file)
        #expect(try VaultCipher.open(PrivateFiles.read(file, maximum: 48_000_000), key: key).name == "Revisado")
        #expect(throws: (any Error).self) { try PrivateFiles.read(file, maximum: 10) }
    }
}
struct FormatTests {
    @Test func `XLSX round trip preserves cell types and date system without active content`() throws {
        let cells: [Cell] = [.text("á & < > \" =SUM(1)"), .number("4.20"), .date("35000"), .boolean(false), .text(""), .blank]
        let book = Workbook(sheets: [Sheet(name: "Datos", rows: [cells,cells])], date1904: true)
        let data = try XLSX.write(book), decoded = try XLSX.read(data: data)
        #expect(decoded.date1904)
        #expect(decoded.sheets[0].rows[0].prefix(5) == cells.prefix(5))
        let archive = try Archive(data: data, accessMode: .read)
        #expect(Set(archive.map(\.path)) == ["[Content_Types].xml", "_rels/.rels", "xl/workbook.xml", "xl/styles.xml", "xl/_rels/workbook.xml.rels", "xl/worksheets/sheet1.xml"])
        #expect(!archive.map(\.path).contains("docProps/core.xml"))
    }
    @Test func `protected export contains no private marker in any ZIP part`() throws {
        var vault = Vault(name: "Sintético")
        let sheet = Sheet(name: "HOJA_PRIVADA", rows: [[.text("NOMBRE_PRIVADO"), .text("RETIRADO_PRIVADO"), .text("Nota")], [.text("PERSONA_PRIVADA_123"), .text("RUT_PRIVADO_456"), .number("6.5")]])
        let safe = try TableEngine.protect(sheet, rules: [ColumnRule(.tokenize,.person), ColumnRule(.remove,.rut), ColumnRule(.keep)], vault: &vault)
        let data = try XLSX.write(Workbook(sheets: [safe]))
        let archive = try Archive(data: data, accessMode: .read)
        for entry in archive {
            var bytes = Data(); _ = try archive.extract(entry) { bytes.append($0) }
            #expect(!String(decoding: bytes, as: UTF8.self).contains("PRIVAD"))
        }
        let decoded = try XLSX.read(data: data)
        #expect(try TableEngine.restore(decoded.sheets[0], vault: vault).sheet.rows == sheet.rows)
    }
    private func mutated(_ name: String, _ transform: (String) -> String) throws -> Data {
        let data = try XLSX.write(Workbook(sheets: [Sheet(name: "Datos", rows: [[.text("Nombre")],[.text("Prueba")]])]))
        let source = try Archive(data: data, accessMode: .read), destination = try Archive(accessMode: .create)
        for entry in source {
            var bytes = Data(); _ = try source.extract(entry) { bytes.append($0) }
            if entry.path == name { bytes = Data(transform(String(decoding: bytes, as: UTF8.self)).utf8) }
            let contents = bytes
            try destination.addEntry(with: entry.path, type: .file, uncompressedSize: Int64(contents.count)) { offset, size in contents.subdata(in: Int(offset)..<(Int(offset)+size)) }
        }
        return try #require(destination.data)
    }
    @Test(arguments: ["formula", "entity", "oversized"])
    func `hostile or unsupported worksheet fails without evaluation`(_ kind: String) throws {
        let data = try mutated("xl/worksheets/sheet1.xml") { xml in
            switch kind {
            case "formula": xml.replacingOccurrences(of: "<is>", with: "<f>HYPERLINK(\"https://example.invalid\")</f><is>")
            case "entity": "<!DOCTYPE worksheet [<!ENTITY xxe SYSTEM 'file:///etc/passwd'>]>" + xml
            default: xml.replacingOccurrences(of: "A2", with: "XFD1048576")
            }
        }
        #expect(throws: (any Error).self) { try XLSX.read(data: data) }
    }
    @Test func `unsafe ZIP paths are rejected`() throws {
        let archive = try Archive(accessMode: .create), bytes = Data("test".utf8)
        try archive.addEntry(with: "../outside", type: .file, uncompressedSize: Int64(bytes.count)) { _,_ in bytes }
        let data = try #require(archive.data)
        #expect(throws: (any Error).self) { try XLSX.read(data: data) }
    }
}

struct BoundaryTests {
    @Test func `128 input columns remain readable after adding record ID`() throws {
        let headers: [Cell] = (0..<128).map { .text("Columna \($0)") }
        let input = Sheet(name: "Ancho", rows: [headers, headers.map { _ in .number("3") }])
        var vault = Vault(name: "Frontera")
        let safe = try TableEngine.protect(input, rules: headers.map { _ in ColumnRule(.keep) }, vault: &vault)
        let decoded = try XLSX.read(data: XLSX.write(Workbook(sheets: [safe])))
        #expect(decoded.sheets[0].width == 129)
        #expect(try TableEngine.restore(decoded.sheets[0], vault: vault).sheet.rows == input.rows)
    }
    @Test func `record IDs fit when data has nearly 100000 positions`() throws {
        let headers: [Cell] = (0..<6).map { .text("Columna \($0)") }
        let rows: [[Cell]] = [headers] + (0..<15999).map { _ in Array(repeating: Cell.number("5"), count: 6) }
        let input = Sheet(name: "Largo", rows: rows)
        var vault = Vault(name: "Frontera")
        let safe = try TableEngine.protect(input, rules: headers.map { _ in ColumnRule(.keep) }, vault: &vault)
        let decoded = try XLSX.read(data: XLSX.write(Workbook(sheets: [safe])))
        #expect(try TableEngine.restore(decoded.sheets[0], vault: vault).sheet.rows == rows)
    }
    @Test func `generated header collision is rejected before changing vault`() throws {
        let input = Sheet(name: "Colisión", rows: [[.text("Nombre"), .text("Campo 1 · Persona")], [.text("Persona"), .text("Dato")]])
        var vault = Vault(name: "Frontera")
        #expect(throws: (any Error).self) { try TableEngine.protect(input, rules: [ColumnRule(.tokenize,.person),ColumnRule(.keep)], vault: &vault) }
        #expect(vault.batches.isEmpty && vault.mappings.isEmpty && vault.records.isEmpty)
    }
    @Test func `token expansion is bounded to a reloadable result`() throws {
        var vault = Vault(name: "Frontera")
        let safe = try TokenEngine.protect(String(repeating: "A", count: 55000), rules: [TextRule("A",.person)], vault: &vault)
        #expect(safe.utf8.count > 2_000_000)
        #expect(try TokenEngine.restore(safe, vault: vault).text == String(repeating: "A", count: 55000))
        #expect(throws: (any Error).self) { try TokenEngine.protect(String(repeating: "A",count:110000), rules:[TextRule("A",.person)],vault:&vault) }
    }
    @Test func `restored plaintext expansion is bounded too`() throws {
        var vault = Vault(name: "Frontera")
        let token = try TokenEngine.token(for: .text(String(repeating:"X",count:100000)),category:.text,scope:"test",vault:&vault)
        #expect(throws: (any Error).self) { try TokenEngine.restore(String(repeating:token,count:41),vault:vault) }
    }
}

struct FileIntegrityTests {
    @Test func `file import and new exports keep original bytes intact`() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let original = folder.appendingPathComponent("original.xlsx")
        let source = try XLSX.write(Workbook(sheets:[Sheet(name:"Sintético",rows:[[.text("Nombre"),.text("Nota")],[.text("Persona Ficticia"),.number("6")]])]))
        try source.write(to: original)
        let book = try XLSX.read(original)
        var vault = Vault(name:"Integridad")
        let protected = try TableEngine.protect(book.sheets[0],rules:[ColumnRule(.tokenize,.person),ColumnRule(.keep)],vault:&vault)
        let output = folder.appendingPathComponent("protegido.xlsx")
        try PrivateFiles.write(XLSX.write(Workbook(sheets:[protected])),to:output)
        let reloaded = try XLSX.read(output)
        let restored = try TableEngine.restore(reloaded.sheets[0],vault:vault)
        try PrivateFiles.write(XLSX.write(Workbook(sheets:[restored.sheet])),to:folder.appendingPathComponent("restaurado.xlsx"))
        #expect(try Data(contentsOf: original) == source)
        #expect(book.digest == SHA256.hash(data:source).map { String(format:"%02x",$0) }.joined())
    }
}

struct UnicodeTests {
    @Test func `canonically equivalent spellings keep their original UTF8 bytes`() throws {
        let composed = "Caf\u{00E9}", decomposed = "Cafe\u{0301}"
        let original = composed + " / " + decomposed
        var vault = Vault(name:"Unicode")
        let safe = try TokenEngine.protect(original,rules:[TextRule(composed,.person),TextRule(decomposed,.person)],vault:&vault)
        #expect(vault.mappings.count == 2)
        let restored = try TokenEngine.restore(safe,vault:vault)
        #expect(Data(restored.text.utf8) == Data(original.utf8))
        #expect(Cell.text(composed) != Cell.text(decomposed))
    }
}

struct IndependentFixtureTests {
    @Test func `independent OOXML fixture resolves relationships and omits hidden data`() throws {
        let url = try #require(Bundle.module.url(forResource:"Registro-sintetico",withExtension:"xlsx",subdirectory:"Fixtures"))
        let book = try XLSX.read(url)
        #expect(book.sheets.count == 1)
        #expect(book.sheets[0].rows[1] == [.text("Alicia Ejemplo"),.text("RUT-FICTICIO-A"),.number("4.2"),.number("0.65")])
        #expect(book.notices.contains { $0.contains("ocultas") })
        var vault = Vault(name:"Fixture independiente")
        let protected = try TableEngine.protect(book.sheets[0],rules:[ColumnRule(.tokenize,.person),ColumnRule(.remove,.rut),ColumnRule(.keep),ColumnRule(.keep)],vault:&vault)
        let archive = try Archive(data:XLSX.write(Workbook(sheets:[protected])),accessMode:.read)
        for entry in archive {
            var bytes = Data(); _ = try archive.extract(entry) { bytes.append($0) }
            #expect(!String(decoding:bytes,as:UTF8.self).contains("MARCADOR_"))
            #expect(!String(decoding:bytes,as:UTF8.self).contains("Alicia Ejemplo"))
        }
    }
}

struct StorageBudgetTests {
    @Test func `repeated removed shared strings are bounded before JSON encoding`() throws {
        let shared = Cell.text(String(repeating:"X",count:32767))
        let sheet = Sheet(name:"Presupuesto",rows:[[.text("Privado")]] + (0..<1000).map { _ in [shared] })
        var vault = Vault(name:"Presupuesto")
        _ = try TableEngine.protect(sheet,rules:[ColumnRule(.remove,.text)],vault:&vault)
        #expect(throws: (any Error).self) { try VaultCipher.seal(vault,key:VaultCipher.key()) }
    }
}

struct GraphemeTests {
    @Test(arguments:["A\u{0301}","👍🏽","👩‍💻"])
    func `a fragment cannot consume only part of a grapheme`(_ cluster: String) throws {
        let scalar = try #require(cluster.unicodeScalars.first)
        let fragment = String(scalar), original = cluster + " Persona"
        var vault = Vault(name:"Grafemas")
        let safe = try TokenEngine.protect(original,rules:[TextRule(fragment,.text),TextRule("Persona",.person)],vault:&vault)
        let restored = try TokenEngine.restore(safe,vault:vault)
        #expect(Data(restored.text.utf8) == Data(original.utf8))
        #expect(vault.mappings.count == 1)
        #expect(safe.hasPrefix(cluster))
    }
    @Test func `no exact matches cannot be presented as protected text`() throws {
        var vault = Vault(name:"Grafemas")
        #expect(throws: (any Error).self) { try TokenEngine.protect("A\u{0301}",rules:[TextRule("A",.text)],vault:&vault) }
        #expect(vault.mappings.isEmpty)
    }
}

extension FormatTests {
    @Test func `CDATA cell text is preserved instead of silently discarded`() throws {
        let data = try mutated("xl/worksheets/sheet1.xml") { $0.replacingOccurrences(of:"Prueba",with:"<![CDATA[Prueba & <texto>]]>") }
        let decoded = try XLSX.read(data:data)
        #expect(decoded.sheets[0].rows[1][0] == .text("Prueba & <texto>"))
    }
}

struct CapacityTests {
    @Test func `large workbook with a new ID column remains reloadable`() throws {
        let columns = 21, rows = 5566
        let headers: [Cell] = (0..<columns).map { .text("Campo sintético \($0)") }
        let data: [[Cell]] = [headers] + (1..<rows).map { r in (0..<columns).map { .text("Sintético-\(r)-\($0)") } }
        let input = Sheet(name:"Capacidad sintética", rows:data)
        var vault = Vault(name:"Capacidad")
        let safe = try TableEngine.protect(input,rules:headers.map { _ in ColumnRule(.keep) },vault:&vault)
        #expect(safe.rows.count * safe.width == 122452)
        let reloaded = try XLSX.read(data:XLSX.write(Workbook(sheets:[safe])))
        let restored = try TableEngine.restore(reloaded.sheets[0],vault:vault)
        #expect(restored.sheet.rows == input.rows)
    }
    @Test func `capacity errors identify the actual cause`() throws {
        let sheet = Sheet(name:"Límite",rows:Array(repeating:[.text("A"),.text("B")],count:ProcessingLimits.rows + 1))
        var vault = Vault(name:"Límite")
        do { _ = try TableEngine.protect(sheet,rules:[ColumnRule(),ColumnRule()],vault:&vault); Issue.record("Se aceptó exceso de filas") }
        catch let error as BaelError { #expect(error.message.key.contains("filas")); #expect(!error.message.key.contains("_SAFE_ID")) }
        #expect(vault.batches.isEmpty)
    }
}

extension CapacityTests {
    @Test func `maximum text positions including record IDs fit the XML parser budget`() throws {
        let headers: [Cell] = (0..<10).map { .text("Campo \($0)") }
        let input = Sheet(name: "Máximo sintético", rows: [headers] + Array(repeating: Array(repeating: Cell.text("S"), count: 10), count: ProcessingLimits.rows - 1))
        #expect(input.rows.count * input.width == ProcessingLimits.inputPositions)
        var vault = Vault(name: "Máximo")
        let safe = try TableEngine.protect(input, rules: headers.map { _ in ColumnRule(.keep) }, vault: &vault)
        #expect(safe.rows.count * safe.width == ProcessingLimits.outputPositions)
        let reopened = try XLSX.read(data: XLSX.write(Workbook(sheets: [safe])))
        #expect(try TableEngine.restore(reopened.sheets[0], vault: vault).sheet.rows == input.rows)
    }
    @Test func `input positions over budget fail before creating records`() throws {
        let headers: [Cell] = (0..<21).map { .text("Campo \($0)") }
        let input = Sheet(name: "Exceso sintético", rows: [headers] + Array(repeating: Array(repeating: Cell.text("S"), count: 21), count: 9523))
        var vault = Vault(name: "Exceso")
        do {
            _ = try TableEngine.protect(input, rules: headers.map { _ in ColumnRule(.keep) }, vault: &vault)
            Issue.record("Input above the position budget was accepted")
        } catch let error as BaelError {
            #expect(error.message.rendered(language: "en").contains("200004 positions"))
        }
        #expect(vault.records.isEmpty && vault.batches.isEmpty && vault.mappings.isEmpty)
    }
}

extension FormatTests {
    @Test func `boundary whitespace survives compact XLSX text emission`() throws {
        let cells: [Cell] = [.text(" leading"), .text("trailing "), .text("\nline\n"), .text("inner space"), .text("\ttab\t"), .text("")]
        let reopened = try XLSX.read(data:XLSX.write(Workbook(sheets:[Sheet(name:"Whitespace",rows:[cells])])))
        #expect(reopened.sheets[0].rows[0] == cells)
    }
}
