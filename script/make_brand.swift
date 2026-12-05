import AppKit
import Foundation

// Compiled together with Sources/BaelCore/MarkGeometry.swift by make_brand.sh.
@main struct BrandGenerator {
    static func main() throws {
        let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
        let brand = root.appendingPathComponent("Resources/Brand"), iconset = root.appendingPathComponent("Resources/AppIcon.iconset")
        try FileManager.default.createDirectory(at: brand, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: iconset, withIntermediateDirectories: true)
        for (name, ink) in [("light", "#234A60"), ("dark", "#E8E6D9")] {
            let svg = "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 100 100\"><path d=\"\(MarkGeometry.svgPath)\" fill=\"none\" stroke=\"\(ink)\" stroke-width=\"3.4\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/></svg>"
            try Data(svg.utf8).write(to: brand.appendingPathComponent("symbol-\(name).svg"))
            try render(size: 1024, tile: false, dark: name == "dark").write(to: brand.appendingPathComponent("symbol-\(name).png"))
        }
        let svg = "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 1024 1024\"><rect x=\"75\" y=\"75\" width=\"874\" height=\"874\" rx=\"194\" fill=\"#111B26\"/><g transform=\"translate(92 92) scale(8.4)\"><path d=\"\(MarkGeometry.svgPath)\" fill=\"none\" stroke=\"#E8E6D9\" stroke-width=\"3.4\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/></g></svg>"
        try Data(svg.utf8).write(to: brand.appendingPathComponent("app-icon.svg"))
        for size in [16,32,64,128,256,512,1024] {
            let data = try render(size: size, tile: true, dark: true)
            try data.write(to: brand.appendingPathComponent("icon-\(size).png"))
            if size == 1024 { try data.write(to: brand.appendingPathComponent("app-icon.png")) }
        }
        for points in [16,32,128,256,512] {
            for scale in [1,2] {
                let bytes = try Data(contentsOf: brand.appendingPathComponent("icon-\(points*scale).png"))
                try bytes.write(to: iconset.appendingPathComponent("icon_\(points)x\(points)\(scale == 2 ? "@2x" : "").png"))
            }
        }
    }
    static func render(size: Int, tile: Bool, dark: Bool) throws -> Data {
        guard let rep = NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:size,pixelsHigh:size,bitsPerSample:8,samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,bytesPerRow:0,bitsPerPixel:0), let graphics = NSGraphicsContext(bitmapImageRep:rep) else { throw NSError(domain:"BaelBrand",code:1) }
        NSGraphicsContext.saveGraphicsState(); NSGraphicsContext.current = graphics; defer { NSGraphicsContext.restoreGraphicsState() }
        let context = graphics.cgContext, s = CGFloat(size)
        context.translateBy(x:0,y:s); context.scaleBy(x:1,y:-1)
        if tile {
            context.setFillColor(NSColor(srgbRed:17/255,green:27/255,blue:38/255,alpha:1).cgColor)
            context.addPath(CGPath(roundedRect:CGRect(x:s*75/1024,y:s*75/1024,width:s*874/1024,height:s*874/1024),cornerWidth:s*194/1024,cornerHeight:s*194/1024,transform:nil));context.fillPath()
        }
        let ink = dark ? NSColor(srgbRed:232/255,green:230/255,blue:217/255,alpha:1) : NSColor(srgbRed:35/255,green:74/255,blue:96/255,alpha:1)
        context.setStrokeColor(ink.cgColor);context.setLineCap(.round);context.setLineJoin(.round)
        let stroke: CGFloat = size <= 16 ? 6.2 : size <= 32 ? 4.5 : size <= 64 ? 3.8 : 3.4
        context.setLineWidth(s*0.84*stroke/100)
        context.addPath(MarkGeometry.path(in:CGRect(x:s*92/1024,y:s*92/1024,width:s*840/1024,height:s*840/1024)));context.strokePath()
        guard let data = rep.representation(using:.png,properties:[:]) else { throw NSError(domain:"BaelBrand",code:2) };return data
    }
}
