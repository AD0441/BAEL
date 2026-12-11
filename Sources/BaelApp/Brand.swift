import SwiftUI
import AppKit
import BaelCore

enum Brand {
    static let secondary = Color(nsColor:NSColor(name:nil) {appearance in
        appearance.bestMatch(from:[.darkAqua,.aqua]) == .darkAqua
        ? NSColor(srgbRed:0.68,green:0.72,blue:0.77,alpha:1)
        : NSColor(srgbRed:0.36,green:0.39,blue:0.43,alpha:1)
    })
    static let canvas = Color(nsColor:NSColor(name:nil) {appearance in
        appearance.bestMatch(from:[.darkAqua,.aqua]) == .darkAqua
        ? NSColor(srgbRed:0.075,green:0.085,blue:0.10,alpha:1)
        : NSColor(srgbRed:0.965,green:0.970,blue:0.978,alpha:1)
    })
    static let accent = Color(nsColor: NSColor(name: nil) { appearance in
        appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
        ? NSColor(srgbRed: 0.51, green: 0.71, blue: 0.77, alpha: 1)
        : NSColor(srgbRed: 0.137, green: 0.29, blue: 0.376, alpha: 1)
    })
}
// Original geometric privacy mark: two linked gates and paired terminals.
// Its shared normalized construction is exported by script/make_brand.swift.
struct BaelMark: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        Path(MarkGeometry.path(in: rect))
    }
}
struct BrandFooter: View {
    var compact=false
    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            if !compact { HStack(spacing: 9) { BaelMark().stroke(style: StrokeStyle(lineWidth: 1.3, lineCap: .round, lineJoin: .round)).frame(width: 30, height: 30); Text("BAEL").font(.system(size: 14, weight: .semibold)).tracking(1.2) }.foregroundStyle(Brand.accent) }
            Text(L10n.text("Creado por Sebastián Pastén F.")).font(.system(size: 10)).foregroundStyle(Brand.secondary)
            Link(L10n.text("Apoyar en Ko-fi"), destination: URL(string: "https://ko-fi.com/C0C51WQ1T0")!).font(.system(size: 11))
        }.padding(18).frame(maxWidth: .infinity, alignment: .leading)
    }
}
