import SwiftUI

/// Dynamic Island silhouette — top-left/right flare outward (concave shoulders), rounded bottom.
struct NotchClipShape: InsettableShape {
    var topFlare: CGFloat
    var bottomCornerRadius: CGFloat
    var insetAmount: CGFloat = 0

    func path(in rect: CGRect) -> Path {
        let r = rect.insetBy(dx: insetAmount, dy: insetAmount)
        let flare = min(
            max(0, topFlare - insetAmount),
            r.width * 0.09,
            max(r.height * 0.22, 4)
        )
        let bottomR = min(
            max(0, bottomCornerRadius - insetAmount),
            r.width / 2,
            r.height / 2
        )
        let wingControl = flare * 0.72

        var path = Path()

        path.move(to: CGPoint(x: r.minX + bottomR, y: r.maxY))

        path.addLine(to: CGPoint(x: r.maxX - bottomR, y: r.maxY))
        path.addQuadCurve(
            to: CGPoint(x: r.maxX, y: r.maxY - bottomR),
            control: CGPoint(x: r.maxX, y: r.maxY)
        )

        path.addLine(to: CGPoint(x: r.maxX, y: r.minY + flare))

        path.addQuadCurve(
            to: CGPoint(x: r.maxX - flare, y: r.minY),
            control: CGPoint(x: r.maxX + wingControl, y: r.minY - wingControl)
        )

        path.addLine(to: CGPoint(x: r.minX + flare, y: r.minY))

        path.addQuadCurve(
            to: CGPoint(x: r.minX, y: r.minY + flare),
            control: CGPoint(x: r.minX - wingControl, y: r.minY - wingControl)
        )

        path.addLine(to: CGPoint(x: r.minX, y: r.maxY - bottomR))
        path.addQuadCurve(
            to: CGPoint(x: r.minX + bottomR, y: r.maxY),
            control: CGPoint(x: r.minX, y: r.maxY)
        )

        path.closeSubpath()
        return path
    }

    func inset(by amount: CGFloat) -> NotchClipShape {
        var shape = self
        shape.insetAmount += amount
        return shape
    }
}
