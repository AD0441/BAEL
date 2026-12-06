import AppKit
import PDFKit
import ImageIO
import BaelCore
import BaelFormats

/// macOS text-system rendering. DOCX remains the authoritative editable document.
/// It is deliberately independent of a user's Office or Codex installations.
@MainActor enum ReportPDF {
    static func write(_ report: PreparedReport,docx: URL) throws {
        try Task.checkCancellation()
        guard !report.word.pdfNeedsFullConverter else { throw BaelError.invalid("El encabezado o pie necesita un conversor Word completo. El Word restaurado se conserva.") }
        var attributes: NSDictionary?
        let imported = try NSAttributedString(data:report.word.data,options:[.documentType:NSAttributedString.DocumentType.officeOpenXML],documentAttributes:&attributes)
        let content = NSMutableAttributedString(attributedString:imported)
        // Word table shading can be omitted by AppKit while retaining white text.
        content.enumerateAttribute(.foregroundColor,in:NSRange(location:0,length:content.length)) { value,range,_ in
            if let color = (value as? NSColor)?.usingColorSpace(.deviceRGB),
               color.redComponent > 0.85, color.greenComponent > 0.85, color.blueComponent > 0.85 {
                content.addAttribute(.foregroundColor,value:NSColor.black,range:range)
            }
        }
        // Reinsert validated inline DrawingML images at their paragraph anchors.
        var insertions: [(Int,NSAttributedString)] = []
        for picture in try DOCXPictures.read(report.word.data) {
            guard let source = CGImageSourceCreateWithData(picture.data as CFData,nil),
                  let properties = CGImageSourceCopyPropertiesAtIndex(source,0,nil) as? [CFString:Any],
                  let pixelWidth = properties[kCGImagePropertyPixelWidth] as? Int,
                  let pixelHeight = properties[kCGImagePropertyPixelHeight] as? Int,
                  pixelWidth > 0, pixelHeight > 0, pixelWidth <= 10000, pixelHeight <= 10000, pixelWidth*pixelHeight <= 20_000_000,
                  let image = NSImage(data:picture.data) else { throw BaelError.invalid("Imagen Word no admitida para PDF.") }
            let scale = min(1,480/picture.width,500/picture.height)
            image.size = NSSize(width:picture.width*scale,height:picture.height*scale)
            let attachment = NSTextAttachment(); attachment.attachmentCell = NSTextAttachmentCell(imageCell:image)
            let paragraph = NSMutableParagraphStyle(); paragraph.alignment = .center
            let value = NSMutableAttributedString(string:"\n")
            value.append(NSAttributedString(attachment:attachment)); value.append(NSAttributedString(string:"\n"))
            value.addAttribute(.paragraphStyle,value:paragraph,range:NSRange(location:0,length:value.length))
            var position = 0
            if !picture.afterText.isEmpty {
                let text = content.string as NSString
                for _ in 0..<picture.occurrence {
                    let range = text.range(of:picture.afterText,options:[.diacriticInsensitive],range:NSRange(location:position,length:text.length-position))
                    guard range.location != NSNotFound else { throw BaelError.invalid("Imagen Word no admitida para PDF.") }
                    position = NSMaxRange(range)
                }
            }
            insertions.append((position,value))
        }
        for (position,value) in insertions.sorted(by:{$0.0 > $1.0}) { content.insert(value,at:position) }
        guard content.length > 0, content.length <= 2_000_000 else { throw BaelError.invalid("No se pudo componer el PDF de este Word.") }
        let info = NSPrintInfo()
        let paper = attributes?[NSAttributedString.DocumentAttributeKey.paperSize] as? NSSize ?? NSSize(width:612,height:792)
        guard paper.width >= 200, paper.width <= 2000, paper.height >= 200, paper.height <= 2000 else { throw BaelError.invalid("Tamaño de página Word no admitido para PDF.") }
        info.paperSize = paper
        info.leftMargin = 54; info.rightMargin = 54; info.topMargin = 60; info.bottomMargin = 60
        info.isHorizontallyCentered = false; info.isVerticallyCentered = false
        let width = paper.width - info.leftMargin - info.rightMargin
        let view = try PagedReportView(content:content,pageSize:NSSize(width:width,height:paper.height-120))
        let temporary = docx.deletingLastPathComponent().appendingPathComponent(".bael-pdf-\(UUID().uuidString).pdf")
        defer { try? FileManager.default.removeItem(at:temporary) }
        info.jobDisposition = .save
        info.dictionary()[NSPrintInfo.AttributeKey.jobSavingURL] = temporary
        let operation = NSPrintOperation(view:view,printInfo:info)
        operation.showsPrintPanel = false; operation.showsProgressPanel = false
        guard operation.run(), let document = PDFDocument(url:temporary), document.pageCount > 0, document.pageCount <= 1000 else {
            throw BaelError.invalid("macOS no pudo guardar el PDF. El Word restaurado se conserva.")
        }
        try Task.checkCancellation()
        func normalized(_ text:String) -> String {
            text.precomposedStringWithCompatibilityMapping.unicodeScalars.filter { !CharacterSet.whitespacesAndNewlines.contains($0) && $0.value != 0xAD }.map(String.init).joined()
        }
        let rendered = normalized(document.string ?? "")
        guard report.word.body.components(separatedBy:"\n").filter({$0.count > 20}).allSatisfy({rendered.contains(normalized($0))}) else {
            throw BaelError.invalid("El motor PDF omitió contenido del Word. El Word restaurado se conserva; conviértelo con Word o LibreOffice.")
        }
        // AppKit's DOCX importer omits header/footer parts. Render their restored text in the margins.
        for index in 0..<document.pageCount {
            guard let page = document.page(at:index) else { continue }
            let rect = page.bounds(for:.mediaBox)
            for (text,y) in [(report.word.headers,rect.height-48),(report.word.footers,12.0)] where !text.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty {
                guard text.count <= 400, text.components(separatedBy:"\n").count <= 3 else {
                    throw BaelError.invalid("El encabezado o pie necesita un conversor Word completo. El Word restaurado se conserva.")
                }
                let note = PDFAnnotation(bounds:NSRect(x:54,y:y,width:rect.width-108,height:36),forType:.freeText,withProperties:nil)
                note.contents = text; note.font = NSFont.systemFont(ofSize:8); note.fontColor = .black
                note.color = .clear; note.alignment = .center
                page.addAnnotation(note)
            }
        }
        guard let bytes = document.dataRepresentation() else { throw BaelError.invalid("No se pudo componer el PDF de este Word.") }
        try PrivateFiles.create(bytes,to:docx.deletingPathExtension().appendingPathExtension("pdf"))
    }
}

/// One TextKit container per page honors Word form feeds and prevents truncated or empty trailing pages.
@MainActor private final class PagedReportView: NSView {
    private let storage: NSTextStorage
    private let layout = NSLayoutManager()
    private var containers: [NSTextContainer] = []
    private let pageSize: NSSize
    override var isFlipped: Bool { true }
    init(content:NSAttributedString,pageSize:NSSize) throws {
        storage = NSTextStorage(attributedString:content); self.pageSize = pageSize
        super.init(frame:.zero)
        storage.addLayoutManager(layout)
        var previous = -1
        while containers.count < 1000 {
            try Task.checkCancellation()
            let container = NSTextContainer(containerSize:pageSize)
            container.lineFragmentPadding = 0
            layout.addTextContainer(container); containers.append(container)
            layout.ensureLayout(for:container)
            let end = NSMaxRange(layout.glyphRange(for:container))
            if end >= layout.numberOfGlyphs { break }
            guard end > previous else { throw BaelError.invalid("No se pudo componer el PDF de este Word.") }
            previous = end
        }
        guard let last = containers.last, NSMaxRange(layout.glyphRange(for:last)) >= layout.numberOfGlyphs else { throw BaelError.invalid("El PDF supera el límite de páginas.") }
        frame = NSRect(x:0,y:0,width:pageSize.width,height:pageSize.height*Double(containers.count))
    }
    required init?(coder:NSCoder) { nil }
    override func knowsPageRange(_ range:NSRangePointer) -> Bool {
        range.pointee = NSRange(location:1,length:containers.count); return true
    }
    override func rectForPage(_ page:Int) -> NSRect {
        NSRect(x:0,y:Double(page-1)*pageSize.height,width:pageSize.width,height:pageSize.height)
    }
    override func draw(_ dirtyRect:NSRect) {
        NSColor.white.setFill(); dirtyRect.fill()
        for (index,container) in containers.enumerated() where rectForPage(index+1).intersects(dirtyRect) {
            let range = layout.glyphRange(for:container), point = NSPoint(x:0,y:Double(index)*pageSize.height)
            layout.drawBackground(forGlyphRange:range,at:point)
            layout.drawGlyphs(forGlyphRange:range,at:point)
        }
    }
}
