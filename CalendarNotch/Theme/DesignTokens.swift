import QuartzCore
import SwiftUI

enum DesignTokens {
    static let background = Color(hex: "#050505")
    static let surface = Color(hex: "#0C0C0C")
    static let border = Color(hex: "#1E1E1E")
    static let textPrimary = Color(hex: "#FFFFFF")
    static let textSecondary = Color(hex: "#8A8A8A")
    static let textMuted = Color(hex: "#5C5C5C")
    static let accent = Color(hex: "#FF8A00")
    static let hoverBackground = Color(hex: "#141414")
    static let hoverBorder = Color(hex: "#2A2A2A")
    static let selectedBackground = Color(hex: "#161616")
    static let dotColor = Color.white.opacity(0.045)

    // Layout system
    static let panelPadding: CGFloat = 16
    static let sectionGap: CGFloat = 12
    static let rowGap: CGFloat = 8
    static let musicColumnRatio: CGFloat = 0.20

    static let hoverExpandPadding: CGFloat = 40
    static let collapsedContentBottomInset: CGFloat = 5
    static let calendarNavigationHeight: CGFloat = 28

    /// Expanded content starts below the physical notch cutout.
    static var expandedContentTopInset: CGFloat {
        max(NotchGeometry.shared.safeAreaTop, 28)
    }
    static let heroCollapseTopExtension: CGFloat = 12
    static let liveActivityWidthBump: CGFloat = 4
    static let liveActivityArtSize: CGFloat = 18
    static let collapsedTopFlare: CGFloat = 5
    static let collapsedBottomRadius: CGFloat = 14
    static let expandedTopFlare: CGFloat = 15
    static let expandedBottomRadiusRatio: CGFloat = 0.12
    static let expandedBottomRadiusMax: CGFloat = 40
    static let notchExpandedWidth: CGFloat = 680
    static let calendarRowCount: Int = 6
    static let calendarGridSpacing: CGFloat = 2
    static let expandedBottomPadding: CGFloat = 8
    static let expandedHeaderBandHeight: CGFloat = 32
    static let calendarNavRowHeight: CGFloat = 22

    static let cellSize: CGFloat = 20
    static let musicArtSize: CGFloat = 68
    static let focusMarioCollapsedSize: CGFloat = 20
    static let focusMarioExpandedSize: CGFloat = 44
    static let focusEnvironmentStripHeight: CGFloat = 52
    static let focusEnvironmentCollapsedHeight: CGFloat = 18
    static let focusEnvironmentCollapsedWidth: CGFloat = 44
    static let focusDigitFontSize: CGFloat = 16
    /// Extra width beyond hover-expanded when focus timer is active in collapsed state.
    static let focusCollapsedExtraWidth: CGFloat = 56
    static let musicPlayerGradientTop = Color(hex: "#FF8A00").opacity(0.16)
    static let musicPlayerGradientBottom = Color(hex: "#1A0E00").opacity(0.35)

    static let notchSpringDuration: TimeInterval = 0.55
    static let notchCollapseDuration: TimeInterval = 0.42
    static let hoverMotionDuration: TimeInterval = 0.32

    static let notchSpring = NotchAnimations.islandExpand
    static let notchCollapseSpring = NotchAnimations.islandCollapse
    static let hoverAnimation = NotchAnimations.hoverLift
    static let contentFade = NotchAnimations.contentReveal
    static let monthTransition = NotchAnimations.monthSlide

    static func geistMono(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        let name: String
        switch weight {
        case .medium, .semibold, .bold, .heavy, .black:
            name = "GeistMono-Medium"
        default:
            name = "GeistMono-Regular"
        }
        return .custom(name, size: size)
    }

    static func geistPixel(_ size: CGFloat) -> Font {
        .custom("GeistPixel-Square", size: size)
    }

    static func mono(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        geistMono(size, weight: weight)
    }

    static func musicColumnWidth(for totalWidth: CGFloat) -> CGFloat {
        totalWidth * musicColumnRatio
    }

    /// Height of one month grid (weekday row + 6 date rows).
    static var calendarGridHeight: CGFloat {
        let weekdayRow: CGFloat = 12
        let rows = CGFloat(calendarRowCount)
        let interRowGaps = calendarGridSpacing * (rows - 1)
        return weekdayRow + calendarGridSpacing + cellSize * rows + interRowGaps
    }

    /// Expanded pill height sized to content — no dead space below the calendar.
    static var notchExpandedHeight: CGFloat {
        expandedContentTopInset
            + expandedHeaderBandHeight
            + calendarNavRowHeight
            + 6
            + calendarGridHeight
            + expandedBottomPadding
    }

    static func notchNookTopFlare(progress: CGFloat) -> CGFloat {
        collapsedTopFlare + (expandedTopFlare - collapsedTopFlare) * progress
    }

    static func notchNookBottomRadius(height: CGFloat, progress: CGFloat) -> CGFloat {
        let collapsed = collapsedBottomRadius
        let expanded = min(height * expandedBottomRadiusRatio, expandedBottomRadiusMax)
        return collapsed + (expanded - collapsed) * progress
    }
}
