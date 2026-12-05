import Foundation
import CoreGraphics

/// Single source of geometry for the interface and the exported vector/raster resources.
public enum MarkGeometry {
    public static let svgPath = "M26 24V66Q26 82 42 82Q58 82 58 66V24 M42 76V34Q42 18 58 18Q74 18 74 34V76 M18 44H82 M18 56H82"
    public static func path(in rect: CGRect) -> CGPath {
        let side = min(rect.width, rect.height), scale = side/100
        let x = rect.midX-side/2, y = rect.midY-side/2
        func p(_ a: CGFloat, _ b: CGFloat) -> CGPoint { CGPoint(x:x+a*scale,y:y+b*scale) }
        let path = CGMutablePath()
        path.move(to:p(26,24)); path.addLine(to:p(26,66)); path.addQuadCurve(to:p(42,82),control:p(26,82)); path.addQuadCurve(to:p(58,66),control:p(58,82)); path.addLine(to:p(58,24))
        path.move(to:p(42,76)); path.addLine(to:p(42,34)); path.addQuadCurve(to:p(58,18),control:p(42,18)); path.addQuadCurve(to:p(74,34),control:p(74,18)); path.addLine(to:p(74,76))
        path.move(to:p(18,44));path.addLine(to:p(82,44));path.move(to:p(18,56));path.addLine(to:p(82,56))
        return path
    }
}
