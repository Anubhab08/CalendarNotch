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

    static let hoverExpandPadding: CGFloat = 40
    static let notchContentTopInset: CGFloat = 8
    static let heroCollapseTopExtension: CGFloat = 12
    static let liveActivityWidthBump: CGFloat = 4
    static let liveActivityArtSize: CGFloat = 18
    static let collapsedTopRadius: CGFloat = 6
    static let collapsedBottomRadius: CGFloat = 14
    static let expandedTopRadius: CGFloat = 19
    static let expandedBottomRadiusRatio: CGFloat = 0.12
    static let expandedBottomRadiusMax: CGFloat = 40
    static let notchExpandedWidth: CGFloat = 680
    static let notchExpandedHeight: CGFloat = 300
    static let spotifyColumnWidth: CGFloat = 200
    static let expandedHeaderHeight: CGFloat = 72
    static let expandedCalendarHeight: CGFloat = 196

    static let cellSize: CGFloat = 26

    static let notchSpringDuration: TimeInterval = 0.52
    static let notchCollapseDuration: TimeInterval = 0.40
    static let hoverMotionDuration: TimeInterval = 0.34

    static let notchSpring = Animation.spring(response: 0.52, dampingFraction: 0.72)
    static let notchCollapseSpring = Animation.spring(response: 0.40, dampingFraction: 0.86)
    static let hoverAnimation = Animation.spring(response: 0.34, dampingFraction: 0.88)
    static let contentFade = Animation.spring(response: 0.35, dampingFraction: 0.88)
    static let monthTransition = Animation.spring(response: 0.38, dampingFraction: 0.90)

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

    static func notchNookBottomRadius(height: CGFloat, progress: CGFloat) -> CGFloat {
        let collapsed = collapsedBottomRadius
        let expanded = min(height * expandedBottomRadiusRatio, expandedBottomRadiusMax)
        return collapsed + (expanded - collapsed) * progress
    }

    static func notchNookTopRadius(progress: CGFloat) -> CGFloat {
        collapsedTopRadius + (expandedTopRadius - collapsedTopRadius) * progress
    }
}
