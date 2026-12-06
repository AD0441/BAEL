import Foundation
import ZIPFoundation
import BaelCore

public struct WordPicture: Sendable {
    public let data: Data
    public let afterText: String
    public let occurrence: Int
    public let width: Double
    public let height: Double
}

/// Extracts inline PNG/JPEG pictures for the native PDF renderer, which omits DrawingML.
/// Called only after DOCX.restore has validated the entire package.
public enum DOCXPictures {
    public static func read(_ validated: Data) throws -> [WordPicture] {
        let archive = try Archive(data:validated,accessMode:.read)
        func part(_ path:String) throws -> Data {
            guard let entry = archive[path], entry.type == .file, entry.uncompressedSize <= 16_000_000 else { throw BaelError.invalid("Imagen Word no admitida para PDF.") }
            var bytes = Data()
            let crc = try archive.extract(entry) { bytes.append($0) }
            guard crc == entry.checksum else { throw BaelError.invalid("La integridad del Word no coincide.") }
            return bytes
        }
        let doc = try XMLDocument(data:part("word/document.xml"),options:.nodeLoadExternalEntitiesNever)
        func descendants(_ node:XMLNode,names:Set<String>) -> [XMLElement] {
            (node.children ?? []).flatMap { child -> [XMLElement] in
                guard let element = child as? XMLElement else { return [] }
                return (names.contains(element.localName ?? "") ? [element] : []) + descendants(element,names:names)
            }
        }
        let paragraphs = descendants(doc,names:["p"])
        let hasPictures = !descendants(doc,names:["drawing","pict"]).isEmpty
        guard hasPictures else { return [] }
        let rels = try XMLDocument(data:part("word/_rels/document.xml.rels"),options:.nodeLoadExternalEntitiesNever)
        var targets = [String:String]()
        for case let item as XMLElement in rels.rootElement()?.children ?? [] {
            if let id = item.attribute(forName:"Id")?.stringValue, let target = item.attribute(forName:"Target")?.stringValue,
               item.attribute(forName:"Type")?.stringValue?.hasSuffix("/image") == true { targets[id] = target }
        }
        var pictures = [WordPicture](), previous = "", occurrence = 0, counts = [String:Int]()
        for paragraph in paragraphs {
            try Task.checkCancellation()
            let text = descendants(paragraph,names:["t"]).map { $0.stringValue ?? "" }.joined()
            let drawings = descendants(paragraph,names:["drawing","pict"])
            for drawing in drawings {
                // Floating art, VML and text wrapping need a complete Word layout engine.
                guard descendants(drawing,names:["anchor"]).isEmpty,
                      let blip = descendants(drawing,names:["blip"]).first,
                      let id = blip.attributes?.first(where:{$0.localName == "embed"})?.stringValue,
                      let target = targets[id], !target.contains(".."), !target.hasPrefix("/"), !target.contains(":"), !target.contains("\\"),
                      let extent = descendants(drawing,names:["extent"]).first,
                      let cx = Double(extent.attribute(forName:"cx")?.stringValue ?? ""),
                      let cy = Double(extent.attribute(forName:"cy")?.stringValue ?? ""), cx > 0, cy > 0, cx < 100_000_000, cy < 100_000_000,
                      ["png","jpg","jpeg"].contains((target as NSString).pathExtension.lowercased()), text.isEmpty else {
                    throw BaelError.invalid("Imagen Word no admitida para PDF.")
                }
                pictures.append(WordPicture(data:try part("word/" + target),afterText:previous,occurrence:occurrence,width:cx/12700,height:cy/12700))
                guard pictures.count <= 100 else { throw BaelError.invalid("Imagen Word no admitida para PDF.") }
            }
            if !text.isEmpty { counts[text,default:0] += 1; previous = text; occurrence = counts[text] ?? 1 }
        }
        return pictures
    }
}
