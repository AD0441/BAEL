import Foundation
import ZIPFoundation
import BaelCore
import CryptoKit

public struct Workbook: Sendable {
    public var sheets: [Sheet]
    public var date1904: Bool
    public var digest: String
    public var notices: [String]
    public init(sheets: [Sheet], date1904: Bool = false, digest: String = "", notices: [String] = []) {
        self.sheets = sheets; self.date1904 = date1904; self.digest = digest; self.notices = notices
    }
}

private final class XMLNode {
    let name: String, attributes: [String: String]
    var text = "", children: [XMLNode] = []
    init(_ name: String, _ attributes: [String: String]) { self.name = name; self.attributes = attributes }
    func child(_ name: String) -> XMLNode? { children.first { $0.name == name } }
    func descendants(_ name: String) -> [XMLNode] { children.flatMap { ($0.name == name ? [$0] : []) + $0.descendants(name) } }
    var allText: String { text + children.map(\.allText).joined() }
}
private final class XMLTree: NSObject, XMLParserDelegate {
    let deadline = ProcessInfo.processInfo.systemUptime + 10
    var root: XMLNode?, stack: [XMLNode] = [], count = 0, characters = 0, failed = false
    func parser(_ parser: XMLParser, didStartElement elementName: String, namespaceURI: String?, qualifiedName qName: String?, attributes attributeDict: [String: String]) {
        count += 1
        guard stack.count < 32, count <= ProcessingLimits.xmlNodes, ProcessInfo.processInfo.systemUptime < deadline, !Task.isCancelled else { failed = true; parser.abortParsing(); return }
        let node = XMLNode(elementName, attributeDict)
        if let parent = stack.last { parent.children.append(node) } else { root = node }
        stack.append(node)
    }
    func parser(_ parser: XMLParser, foundCharacters string: String) {
        characters += string.utf8.count
        guard characters <= 16_000_000, !Task.isCancelled else { failed = true; parser.abortParsing(); return }
        stack.last?.text += string
    }
    func parser(_ parser: XMLParser, foundCDATA block: Data) {
        guard let text = String(data: block, encoding: .utf8) else { failed = true; parser.abortParsing(); return }
        self.parser(parser, foundCharacters: text)
    }
    func parser(_ parser: XMLParser, didEndElement elementName: String, namespaceURI: String?, qualifiedName qName: String?) { if !stack.isEmpty { stack.removeLast() } }
    static func parse(_ data: Data) throws -> XMLNode {
        guard data.count <= 16_000_000, let source = String(data: data, encoding: .utf8),
              !source.localizedCaseInsensitiveContains("<!DOCTYPE"), !source.localizedCaseInsensitiveContains("<!ENTITY") else { throw BaelError.invalid("XML no admitido: codificación, entidades o tamaño.") }
        let delegate = XMLTree(), parser = XMLParser(data: data)
        parser.shouldProcessNamespaces = true; parser.shouldResolveExternalEntities = false; parser.delegate = delegate
        guard parser.parse(), !delegate.failed, let root = delegate.root else { throw BaelError.invalid("XML dañado, cancelado o demasiado complejo.") }
        return root
    }
}

public enum XLSX {
    public static let maximumCells = ProcessingLimits.outputPositions
    public static func read(_ url: URL) throws -> Workbook {
        guard url.pathExtension.lowercased() == "xlsx" else { throw BaelError.invalid("Esta versión admite libros .xlsx sin contraseña y texto .txt.") }
        let bytes = try PrivateFiles.read(url, maximum: 16_000_000)
        return try read(data: bytes)
    }
    public static func read(data: Data) throws -> Workbook {
        guard data.count <= 16_000_000 else { throw BaelError.invalid("El XLSX supera 16 MB comprimidos.") }
        let archive: Archive
        do { archive = try Archive(data: data, accessMode: .read) }
        catch { throw BaelError.invalid("No se puede leer el XLSX. Puede estar cifrado o dañado.") }
        var paths = Set<String>(), size: UInt64 = 0, entries = 0
        for entry in archive {
            try Task.checkCancellation(); entries += 1; size += entry.uncompressedSize
            let path = entry.path
            guard entries <= 1024, size <= 64_000_000, entry.uncompressedSize <= 16_000_000,
                  !path.hasPrefix("/"), !path.contains("\\"), !path.split(separator: "/").contains(".."),
                  !path.contains(":"), entry.type != .symlink, paths.insert(path).inserted,
                  !path.lowercased().contains("vbaproject") else { throw BaelError.invalid("Contenedor XLSX inseguro o fuera de límites.") }
        }
        func part(_ path: String) throws -> XMLNode {
            guard let entry = archive[path], entry.type == .file else { throw BaelError.invalid("Falta una parte necesaria del libro.") }
            var bytes = Data()
            let crc = try archive.extract(entry, bufferSize: 32_768) { chunk in
                try Task.checkCancellation()
                guard bytes.count + chunk.count <= 16_000_000 else { throw BaelError.invalid("Parte XLSX demasiado grande.") }
                bytes.append(chunk)
            }
            guard crc == entry.checksum else { throw BaelError.invalid("La integridad ZIP no coincide.") }
            return try XMLTree.parse(bytes)
        }
        func relationships(_ path: String) throws -> [String: String] {
            let root = try part(path)
            var result: [String: String] = [:]
            for relation in root.children where relation.name == "Relationship" {
                if relation.attributes["TargetMode"] == "External" { continue }
                if let id = relation.attributes["Id"], let target = relation.attributes["Target"] {
                    guard result[id] == nil else { throw BaelError.invalid("Relaciones duplicadas.") }
                    result[id] = target
                }
            }
            return result
        }
        let rootRels = try part("_rels/.rels")
        guard let office = rootRels.children.first(where: { $0.attributes["Type"]?.hasSuffix("/officeDocument") == true && $0.attributes["TargetMode"] != "External" }),
              let target = office.attributes["Target"] else { throw BaelError.invalid("No se encontró un libro OOXML compatible.") }
        let workbookPath = try resolve(target, relativeTo: "")
        let workbook = try part(workbookPath), directory = (workbookPath as NSString).deletingLastPathComponent
        let relPath = directory + "/_rels/" + (workbookPath as NSString).lastPathComponent + ".rels"
        let rels = try relationships(relPath)
        let rawRels = try part(relPath)
        func related(_ suffix: String) throws -> String? {
            guard let node = rawRels.children.first(where: { $0.attributes["Type"]?.hasSuffix(suffix) == true && $0.attributes["TargetMode"] != "External" }), let t = node.attributes["Target"] else { return nil }
            return try resolve(t, relativeTo: directory)
        }
        var strings: [String] = []
        if let path = try related("/sharedStrings") {
            strings = try part(path).children.filter { $0.name == "si" }.map { $0.descendants("t").map(\.allText).joined() }
        }
        var dateStyles = Set<Int>()
        if let path = try related("/styles") {
            let styles = try part(path)
            let customPairs = (styles.child("numFmts")?.children ?? []).compactMap { node -> (Int, String)? in
                guard let n = node.attributes["numFmtId"].flatMap(Int.init), let f = node.attributes["formatCode"] else { return nil }; return (n, f)
            }
            guard Set(customPairs.map { $0.0 }).count == customPairs.count else { throw BaelError.invalid("Formatos duplicados en el libro.") }
            let custom = Dictionary(uniqueKeysWithValues: customPairs)
            for (i, xf) in (styles.child("cellXfs")?.children ?? []).enumerated() {
                let n = xf.attributes["numFmtId"].flatMap(Int.init) ?? 0
                if (14...22).contains(n) || (45...47).contains(n) { dateStyles.insert(i) }
                else if let format = custom[n], format.range(of: #"[ymdhs]"#, options: .caseInsensitive) != nil {
                    // Custom formats can be ambiguous. Avoid silently changing their representation.
                    throw BaelError.invalid("El libro usa formatos personalizados de fecha/hora. Convierte esas columnas a texto antes de importarlas.")
                }
            }
        }
        let date1904 = ["1", "true"].contains(workbook.child("workbookPr")?.attributes["date1904"] ?? "0")
        var sheets: [Sheet] = [], count = 0, notices = ["Se exportarán solo los datos elegidos. Se descartarán metadatos, comentarios, objetos, estilos y relaciones del archivo original."]
        for node in workbook.child("sheets")?.children ?? [] where node.name == "sheet" {
            if node.attributes["state"] == "hidden" || node.attributes["state"] == "veryHidden" { notices.append("Hay hojas ocultas que no se incorporan."); continue }
            guard sheets.count < 20, let id = node.attributes["r:id"] ?? node.attributes["id"], let target = rels[id] else { throw BaelError.invalid("Hojas o relaciones no compatibles (máximo 20 hojas visibles).") }
            let path = try resolve(target, relativeTo: directory), xml = try part(path)
            var sparse: [Int: [Int: Cell]] = [:], maxColumn = 0, maxRow = 0
            guard !(xml.child("cols")?.children.contains(where: { $0.attributes["hidden"] == "1" || $0.attributes["hidden"] == "true" }) ?? false) else { throw BaelError.invalid("La hoja contiene columnas ocultas. Prepara una copia con los datos visibles revisados.") }
            for row in xml.child("sheetData")?.children ?? [] where row.name == "row" {
                guard row.attributes["hidden"] != "1", row.attributes["hidden"] != "true" else { throw BaelError.invalid("La hoja contiene filas ocultas. Prepara una copia con los datos visibles revisados.") }
                try Task.checkCancellation()
                for cell in row.children where cell.name == "c" {
                    count += 1
                    guard count <= maximumCells, let ref = cell.attributes["r"], let (r,c) = address(ref), r < ProcessingLimits.rows, c < ProcessingLimits.outputColumns,
                          sparse[r]?[c] == nil else { throw BaelError.invalid("Celdas ambiguas o fuera de límites: 220.000 posiciones, 20.000 filas y 129 columnas (incluido _SAFE_ID).") }
                    guard cell.child("f") == nil else { throw BaelError.invalid("El libro contiene fórmulas. Crea una copia con valores revisados o texto antes de importarla; Bael no calcula fórmulas.") }
                    let raw = cell.child("v")?.allText ?? "", type = cell.attributes["t"] ?? "n", value: Cell
                    switch type {
                    case "s":
                        guard let index = Int(raw), strings.indices.contains(index) else { throw BaelError.invalid("Cadena compartida no válida.") }; value = .text(strings[index])
                    case "inlineStr": value = .text(cell.child("is")?.descendants("t").map(\.allText).joined() ?? "")
                    case "str", "d": value = .text(raw)
                    case "b": guard raw == "0" || raw == "1" else { throw BaelError.invalid("Booleano no válido.") }; value = .boolean(raw == "1")
                    case "n":
                        if raw.isEmpty { value = .blank }
                        else {
                            guard let number = Double(raw), number.isFinite else { throw BaelError.invalid("Valor numérico no válido.") }
                            value = dateStyles.contains(cell.attributes["s"].flatMap(Int.init) ?? 0) ? .date(raw) : .number(raw)
                        }
                    case "e": throw BaelError.invalid("El libro contiene errores de Excel. Revisa esas celdas antes de importarlo.")
                    default: throw BaelError.invalid("Tipo de celda no soportado.")
                    }
                    guard value.display.utf16.count <= 32_767 else { throw BaelError.invalid("Una celda supera el límite de texto de Excel.") }
                    sparse[r, default: [:]][c] = value; maxColumn = max(maxColumn, c+1); maxRow = max(maxRow, r+1)
                }
            }
            guard maxColumn * maxRow <= maximumCells else { throw BaelError.invalid("La expansión de celdas dispersas supera 220.000 posiciones.") }
            if maxRow == 0 { continue }
            let rows = (0..<maxRow).map { r in (0..<maxColumn).map { c in sparse[r]?[c] ?? .blank } }
            sheets.append(Sheet(name: node.attributes["name"] ?? "Hoja", rows: rows))
        }
        guard !sheets.isEmpty else { throw BaelError.invalid("No hay hojas visibles con datos.") }
        return Workbook(sheets: sheets, date1904: date1904, digest: SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined(), notices: notices)
    }
    private static func resolve(_ target: String, relativeTo directory: String) throws -> String {
        guard !target.contains(":"), !target.contains("\\"), !target.contains("%"), !target.contains("\0") else { throw BaelError.invalid("Relación no compatible.") }
        var parts = target.hasPrefix("/") ? [] : directory.split(separator: "/").map(String.init)
        for component in target.split(separator: "/").map(String.init) {
            if component == "." { continue }
            if component == ".." { guard !parts.isEmpty else { throw BaelError.invalid("Relación fuera del contenedor.") }; parts.removeLast() }
            else { parts.append(component) }
        }
        return parts.joined(separator: "/")
    }
    private static func address(_ text: String) -> (Int, Int)? {
        let letters = text.prefix { $0.isASCII && $0 >= "A" && $0 <= "Z" }, digits = text.dropFirst(letters.count)
        guard !letters.isEmpty, letters.count <= 3, !digits.isEmpty, digits.allSatisfy(\.isNumber), let r = Int(digits), r > 0 else { return nil }
        let c = letters.utf8.reduce(0) { $0 * 26 + Int($1 - 64) }
        return (r-1, c-1)
    }
    private static func column(_ index: Int) -> String {
        var n = index+1, text = ""
        while n > 0 { n -= 1; text = String(UnicodeScalar(65 + n % 26)!) + text; n /= 26 }
        return text
    }
    private static func escape(_ text: String) throws -> String {
        guard text.unicodeScalars.allSatisfy({ $0.value == 9 || $0.value == 10 || $0.value == 13 || ($0.value >= 32 && $0.value != 0xFFFE && $0.value != 0xFFFF) }), text.utf16.count <= 32_767 else { throw BaelError.invalid("El texto contiene caracteres no válidos para Excel.") }
        return text.replacingOccurrences(of: "&", with: "&amp;").replacingOccurrences(of: "<", with: "&lt;").replacingOccurrences(of: ">", with: "&gt;").replacingOccurrences(of: "\"", with: "&quot;")
    }
    public static func write(_ workbook: Workbook) throws -> Data {
        guard workbook.sheets.count == 1, let sheet = workbook.sheets.first, sheet.rows.count <= ProcessingLimits.rows,
              sheet.width <= ProcessingLimits.outputColumns, sheet.rows.count * sheet.width <= maximumCells else { throw BaelError.invalid("La exportación admite una hoja y hasta 220.000 posiciones, incluida la columna de identificadores.") }
        let archive = try Archive(accessMode: .create)
        var xml = "<?xml version=\"1.0\" encoding=\"UTF-8\"?><worksheet xmlns=\"http://schemas.openxmlformats.org/spreadsheetml/2006/main\"><sheetData>"
        for (r,row) in sheet.rows.enumerated() {
            try Task.checkCancellation(); xml += "<row r=\"\(r+1)\">"
            for (c,cell) in row.enumerated() {
                let ref = column(c) + String(r+1)
                switch cell {
                case .blank: break
                case .text(let text):
                    let preserve = text.first?.isWhitespace == true || text.last?.isWhitespace == true
                    let space = preserve ? " xml:space=\"preserve\"" : ""
                    xml += "<c r=\"\(ref)\" t=\"inlineStr\"><is><t\(space)>\(try escape(text))</t></is></c>"
                case .number(let raw), .date(let raw):
                    guard let value = Double(raw), value.isFinite else { throw BaelError.invalid("Número no válido.") }
                    let style: String = if case .date = cell { " s=\"1\"" } else { "" }
                    xml += "<c r=\"\(ref)\"\(style)><v>\(try escape(raw))</v></c>"
                case .boolean(let value): xml += "<c r=\"\(ref)\" t=\"b\"><v>\(value ? 1 : 0)</v></c>"
                }
            }
            xml += "</row>"
            guard xml.utf8.count <= 16_000_000 else { throw BaelError.invalid("La hoja exportada supera 16 MB XML.") }
        }
        xml += "</sheetData></worksheet>"
        guard xml.utf8.count <= 16_000_000 else { throw BaelError.invalid("La hoja exportada supera 16 MB XML.") }
        let files = [
            "[Content_Types].xml": "<Types xmlns=\"http://schemas.openxmlformats.org/package/2006/content-types\"><Default Extension=\"rels\" ContentType=\"application/vnd.openxmlformats-package.relationships+xml\"/><Default Extension=\"xml\" ContentType=\"application/xml\"/><Override PartName=\"/xl/workbook.xml\" ContentType=\"application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml\"/><Override PartName=\"/xl/worksheets/sheet1.xml\" ContentType=\"application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml\"/><Override PartName=\"/xl/styles.xml\" ContentType=\"application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml\"/></Types>",
            "_rels/.rels": "<Relationships xmlns=\"http://schemas.openxmlformats.org/package/2006/relationships\"><Relationship Id=\"rId1\" Type=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument\" Target=\"xl/workbook.xml\"/></Relationships>",
            "xl/workbook.xml": "<workbook xmlns=\"http://schemas.openxmlformats.org/spreadsheetml/2006/main\" xmlns:r=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships\"><workbookPr date1904=\"\(workbook.date1904 ? 1 : 0)\"/><sheets><sheet name=\"\(try escape(sheet.name))\" sheetId=\"1\" r:id=\"rId1\"/></sheets></workbook>",
            "xl/_rels/workbook.xml.rels": "<Relationships xmlns=\"http://schemas.openxmlformats.org/package/2006/relationships\"><Relationship Id=\"rId1\" Type=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet\" Target=\"worksheets/sheet1.xml\"/><Relationship Id=\"rId2\" Type=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles\" Target=\"styles.xml\"/></Relationships>",
            "xl/styles.xml": "<styleSheet xmlns=\"http://schemas.openxmlformats.org/spreadsheetml/2006/main\"><fonts count=\"1\"><font><sz val=\"11\"/><name val=\"Calibri\"/></font></fonts><fills count=\"2\"><fill><patternFill patternType=\"none\"/></fill><fill><patternFill patternType=\"gray125\"/></fill></fills><borders count=\"1\"><border/></borders><cellStyleXfs count=\"1\"><xf numFmtId=\"0\" fontId=\"0\" fillId=\"0\" borderId=\"0\"/></cellStyleXfs><cellXfs count=\"2\"><xf numFmtId=\"0\" fontId=\"0\" fillId=\"0\" borderId=\"0\" xfId=\"0\"/><xf numFmtId=\"14\" fontId=\"0\" fillId=\"0\" borderId=\"0\" xfId=\"0\" applyNumberFormat=\"1\"/></cellXfs></styleSheet>",
            "xl/worksheets/sheet1.xml": xml
        ]
        for (path,string) in files.sorted(by: { $0.key < $1.key }) {
            let bytes = Data(string.utf8)
            try archive.addEntry(with: path, type: .file, uncompressedSize: Int64(bytes.count), compressionMethod: .deflate) { position, size in bytes.subdata(in: Int(position)..<(Int(position)+size)) }
        }
        guard let data = archive.data else { throw BaelError.invalid("No se pudo construir el archivo.") }
        guard data.count <= 16_000_000 else { throw BaelError.invalid("El XLSX supera 16 MB comprimidos.") }
        return data
    }
}
