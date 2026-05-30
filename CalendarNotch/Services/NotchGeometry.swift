import AppKit

struct NotchGeometry {
    let notchWidth: CGFloat
    let hoverExpandedWidth: CGFloat
    let menuBarHeight: CGFloat
    /// Height of the physical camera notch cutout from the top edge.
    let safeAreaTop: CGFloat
    let centerX: CGFloat
    let screenTopY: CGFloat
    let hasNotch: Bool

    static var shared: NotchGeometry = .detect()

    static func detect(from screen: NSScreen? = NSScreen.main) -> NotchGeometry {
        guard let screen else {
            return NotchGeometry(
                notchWidth: 0,
                hoverExpandedWidth: 0,
                menuBarHeight: 0,
                safeAreaTop: 0,
                centerX: 0,
                screenTopY: 0,
                hasNotch: false
            )
        }

        let frame = screen.frame
        let menuBarHeight = max(frame.maxY - screen.visibleFrame.maxY, 32)
        let safeAreaTop = max(screen.safeAreaInsets.top, menuBarHeight > 0 ? menuBarHeight - 6 : 28)
        let hasNotch = screen.safeAreaInsets.top > 0

        let leftArea = screen.auxiliaryTopLeftArea
        let rightArea = screen.auxiliaryTopRightArea

        guard hasNotch,
              let leftArea, let rightArea,
              !leftArea.isEmpty, !rightArea.isEmpty else {
            return NotchGeometry(
                notchWidth: 0,
                hoverExpandedWidth: max(frame.width, 1),
                menuBarHeight: menuBarHeight,
                safeAreaTop: safeAreaTop,
                centerX: frame.midX,
                screenTopY: frame.maxY,
                hasNotch: false
            )
        }

        let width = max(rightArea.minX - leftArea.maxX, 1)
        let hoverWidth = width + (DesignTokens.hoverExpandPadding * 2)
        let notchCenterX = leftArea.maxX + width / 2

        return NotchGeometry(
            notchWidth: width,
            hoverExpandedWidth: hoverWidth,
            menuBarHeight: menuBarHeight,
            safeAreaTop: safeAreaTop,
            centerX: notchCenterX,
            screenTopY: frame.maxY,
            hasNotch: true
        )
    }

    func refresh() -> NotchGeometry {
        Self.detect()
    }

    /// Collapsed width while focus mode is running — wider than hover for Mario + timer.
    var focusCollapsedWidth: CGFloat {
        hoverExpandedWidth + DesignTokens.focusCollapsedExtraWidth
    }
}
