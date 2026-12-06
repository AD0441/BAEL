import Foundation
import ZIPFoundation
import BaelCore

public struct WordRestoration: Sendable {
    public let data: Data
    public let restored: Int
    public let unknown: [String]
    public let body: String
    public let headers: String
    public let footers: String
    public let pdfNeedsFullConverter: Bool
}

/// Edits only text nodes. Run, paragraph, table, section and image markup stays in the package.
public enum DOCX {
    private static let word = "http://schemas.openxmlformats.org/wordprocessingml/2006/main"
    private static let strictWord = "http://purl.oclc.org/ooxml/wordprocessingml/main"
    private static func elements(_ element: XMLElement, named name: String) -> [XMLElement] {
        (element.children ?? []).flatMap { node -> [XMLElement] in
            guard let child = node as? XMLElement else { return [] }
            return (child.localName == name && [word, strictWord].contains(child.uri ?? "") ? [child] : []) + elements(child, named: name)
        }
    }
    private static func xml(_ data: Data) throws -> XMLDocument {
        guard let source = String(data: data, encoding: .utf8),
              !source.localizedCaseInsensitiveContains("<!DOCTYPE"), !source.localizedCaseInsensitiveContains("<!ENTITY") else {
            throw BaelError.invalid("XML Word no admitido.")
        }
        // Bound depth/node count before building Foundation's editable DOM.
        let validator = WordXMLBudget(), parser = XMLParser(data: data)
        parser.delegate = validator; parser.shouldResolveExternalEntities = false
        guard parser.parse(), !validator.failed else { throw BaelError.invalid("Word dañado o demasiado complejo.") }
        return try XMLDocument(data: data, options: [.nodePreserveAll, .nodeLoadExternalEntitiesNever])
    }
    public static func restore(_ data: Data, using restorer: ContentRestorer) throws -> WordRestoration {
        guard data.count <= 16_000_000 else { throw BaelError.invalid("El Word supera 16 MB comprimidos.") }
        let source = try Archive(data: data, accessMode: .read)
        var paths = Set<String>(), size: UInt64 = 0, entries = 0
        for entry in source {
            entries += 1; size += entry.uncompressedSize
            let path = entry.path, lower = path.lowercased()
            guard entries <= 1024, size <= 64_000_000, entry.uncompressedSize <= 16_000_000,
                  entry.type == .file || entry.type == .directory,
                  !path.hasPrefix("/"), !path.contains("\\"), !path.contains(":"),
                  !path.split(separator:"/").contains(".."), paths.insert(path).inserted,
                  !lower.contains("vbaproject"), !lower.hasPrefix("word/embeddings/"), !lower.hasPrefix("_xmlsignatures/") else {
                throw BaelError.invalid("Contenedor Word inseguro o fuera de límites.")
            }
        }
        guard source["word/document.xml"] != nil, source["[Content_Types].xml"] != nil else {
            throw BaelError.invalid("El archivo no es un Word DOCX compatible.")
        }
        let target = try Archive(accessMode: .create)
        var count = 0, unknown = Set<String>(), body = "", headers: [String] = [], footers: [String] = []
        var pdfNeedsFullConverter = false, expandedOutput = 0
        for entry in source {
            try Task.checkCancellation()
            if entry.type == .directory { continue }
            var bytes = Data()
            let crc = try source.extract(entry, bufferSize: 32768) { chunk in
                try Task.checkCancellation()
                guard bytes.count + chunk.count <= 16_000_000 else { throw BaelError.invalid("Parte Word demasiado grande.") }
                bytes.append(chunk)
            }
            guard crc == entry.checksum else { throw BaelError.invalid("La integridad del Word no coincide.") }
            if entry.path.hasSuffix(".xml") || entry.path.hasSuffix(".rels") {
                let doc = try xml(bytes)
                guard let root = doc.rootElement() else { throw BaelError.invalid("Word sin contenido XML.") }
                if entry.path.hasSuffix(".rels") {
                    guard !(root.children ?? []).contains(where: { node in
                        guard let relation = node as? XMLElement else { return false }
                        let target = relation.attribute(forName:"Target")?.stringValue ?? ""
                        return relation.attribute(forName:"TargetMode")?.stringValue?.lowercased() == "external" || target.contains(":") || target.hasPrefix("/") || target.contains("\\")
                    }) else {
                        throw BaelError.invalid("El Word contiene vínculos externos. Retíralos antes de restaurar el lote.")
                    }
                }
                if entry.path.hasPrefix("word/") {
                    guard elements(root, named:"altChunk").isEmpty, elements(root, named:"delText").isEmpty,
                          elements(root,named:"instrText").allSatisfy({ !(($0.stringValue ?? "").contains("[[")) }) else {
                        throw BaelError.invalid("El Word contiene cambios o campos con referencias no admitidas.")
                    }
                    for paragraph in elements(root, named:"p") {
                        // Textboxes may contain nested paragraphs: each text node belongs to its nearest paragraph.
                        let nodes = elements(paragraph,named:"t").filter { node in
                            var ancestor = node.parent
                            while let current = ancestor {
                                if current === paragraph { return true }
                                if (current as? XMLElement)?.localName == "p" { return false }
                                ancestor = current.parent
                            }
                            return false
                        }
                        let originals = nodes.map { $0.stringValue ?? "" }, joined = originals.joined()
                        let result = try restorer.restore(joined)
                        count += result.restored; unknown.formUnion(result.unknown)
                        if result.text != joined {
                            let regex = try NSRegularExpression(pattern:#"\[\[[^\[\]\r\n]{1,180}\]\]"#)
                            var offsets = [Int](), offset = 0
                            for text in originals { offsets.append(offset); offset += (text as NSString).length }
                            // Work backwards so replacements cannot shift remaining original ranges.
                            for match in regex.matches(in:joined,range:NSRange(location:0,length:(joined as NSString).length)).reversed() {
                                let token = (joined as NSString).substring(with:match.range)
                                let replacement = try restorer.restore(token)
                                guard replacement.restored > 0,
                                      let first = originals.indices.first(where:{ offsets[$0] + (originals[$0] as NSString).length > match.range.location }),
                                      let last = originals.indices.last(where:{ offsets[$0] < NSMaxRange(match.range) }) else { continue }
                                for i in first...last {
                                    let value = nodes[i].stringValue ?? ""
                                    let lower = max(0,match.range.location-offsets[i])
                                    let upper = min((originals[i] as NSString).length,NSMaxRange(match.range)-offsets[i])
                                    nodes[i].stringValue = (value as NSString).replacingCharacters(in:NSRange(location:lower,length:upper-lower),with:i == first ? replacement.text : "")
                                    if nodes[i].attribute(forName:"xml:space") == nil { nodes[i].addAttribute(XMLNode.attribute(withName:"xml:space",stringValue:"preserve") as! XMLNode) }
                                }
                            }
                        }
                    }
                    let text = elements(root,named:"p").map { elements($0,named:"t").map { $0.stringValue ?? "" }.joined() }.joined(separator:"\n")
                    if entry.path == "word/document.xml" { body = text }
                    if entry.path.hasPrefix("word/header") || entry.path.hasPrefix("word/footer") {
                        if !elements(root,named:"drawing").isEmpty || !elements(root,named:"pict").isEmpty || !elements(root,named:"instrText").isEmpty { pdfNeedsFullConverter = true }
                    }
                    if entry.path.hasPrefix("word/header") { headers.append(text) }
                    if entry.path.hasPrefix("word/footer") { footers.append(text) }
                    for attribute in try doc.nodes(forXPath:"//@*") where (attribute.stringValue ?? "").contains("[[") || (attribute.stringValue ?? "").contains("]]") {
                        unknown.insert("Referencia fuera de texto Word compatible.")
                    }
                    // Tokens outside supported text nodes are never silently delivered.
                    for textNode in try doc.nodes(forXPath:"//text()") where (textNode.stringValue ?? "").contains("[[") {
                        unknown.formUnion(try restorer.restore(textNode.stringValue ?? "").unknown)
                        if (try restorer.restore(textNode.stringValue ?? "")).restored > 0 { unknown.insert("Referencia fuera de texto Word compatible.") }
                    }
                    bytes = doc.xmlData(options: [.nodePreserveAll])
                } else if let text = String(data:bytes,encoding:.utf8), text.contains("[[") {
                    throw BaelError.invalid("El Word contiene referencias fuera del contenido restaurable.")
                }
            }
            expandedOutput += bytes.count
            guard expandedOutput <= 64_000_000, bytes.count <= 16_000_000 else { throw BaelError.invalid("El Word restaurado supera sus límites.") }
            let content = bytes
            try target.addEntry(with:entry.path,type:.file,uncompressedSize:Int64(content.count),compressionMethod:.deflate) { position,size in
                content.subdata(in:Int(position)..<Int(position)+size)
            }
        }
        guard let data = target.data, data.count <= 32_000_000 else { throw BaelError.invalid("No se pudo preparar el Word restaurado.") }
        return WordRestoration(data:data,restored:count,unknown:unknown.sorted(),body:body,headers:headers.filter { !$0.isEmpty }.joined(separator:"\n"),footers:footers.filter { !$0.isEmpty }.joined(separator:"\n"),pdfNeedsFullConverter:pdfNeedsFullConverter || Set(headers.filter { !$0.isEmpty }).count > 1 || Set(footers.filter { !$0.isEmpty }).count > 1)
    }
}
private final class WordXMLBudget: NSObject, XMLParserDelegate {
    var count = 0, depth = 0, failed = false
    let deadline = ProcessInfo.processInfo.systemUptime + 10
    func parser(_ parser: XMLParser,didStartElement elementName:String,namespaceURI:String?,qualifiedName qName:String?,attributes attributeDict:[String:String]) {
        count += 1; depth += 1
        if count > 250_000 || depth > 64 || Task.isCancelled || ProcessInfo.processInfo.systemUptime > deadline { failed = true; parser.abortParsing() }
    }
    func parser(_ parser: XMLParser,didEndElement elementName:String,namespaceURI:String?,qualifiedName qName:String?) { depth -= 1 }
}
