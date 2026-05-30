import SwiftUI

struct NotchClipShape: InsettableShape {
    var topCornerRadius: CGFloat
    var bottomCornerRadius: CGFloat
    var insetAmount: CGFloat = 0

    func path(in rect: CGRect) -> Path {
        let insetRect = rect.insetBy(dx: insetAmount, dy: insetAmount)
        let maxTop = min(topCornerRadius - insetAmount, insetRect.width / 2, insetRect.height / 2)
        let maxBottom = min(bottomCornerRadius - insetAmount, insetRect.width / 2, insetRect.height / 2)
        return UnevenRoundedRectangle(
            topLeadingRadius: max(0, maxTop),
            bottomLeadingRadius: max(0, maxBottom),
            bottomTrailingRadius: max(0, maxBottom),
            topTrailingRadius: max(0, maxTop),
            style: .continuous
        ).path(in: insetRect)
    }

    func inset(by amount: CGFloat) -> NotchClipShape {
        var shape = self
        shape.insetAmount += amount
        return shape
    }
}
