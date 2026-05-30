import SwiftUI

struct DynamicIslandContainer<Content: View>: View {
    let width: CGFloat
    let height: CGFloat
    let topCornerRadius: CGFloat
    let bottomCornerRadius: CGFloat
    let expansionProgress: CGFloat
    let isHovered: Bool
    let isLiveActivityPlaying: Bool
    @ViewBuilder let content: () -> Content

    private var clipShape: NotchClipShape {
        NotchClipShape(
            topCornerRadius: topCornerRadius,
            bottomCornerRadius: bottomCornerRadius
        )
    }

    private var isCollapsed: Bool {
        expansionProgress <= 0.001
    }

    private var shadowOpacity: Double {
        if !isCollapsed { return 0.75 }
        if isLiveActivityPlaying { return 0.55 }
        if isHovered { return 0.50 }
        return 0.40
    }

    private var shadowRadius: CGFloat {
        if !isCollapsed { return 28 }
        if isLiveActivityPlaying { return 18 }
        if isHovered { return 16 }
        return 12
    }

    private var shadowYOffset: CGFloat {
        if !isCollapsed { return 14 }
        if isLiveActivityPlaying { return 6 }
        if isHovered { return 6 }
        return 4
    }

    var body: some View {
        ZStack {
            DottedBackgroundView()
            content()
        }
        .frame(width: width, height: height, alignment: .top)
        .background(DesignTokens.background)
        .background {
            clipShape
                .fill(Color.black.opacity(0.85))
                .shadow(
                    color: .black.opacity(shadowOpacity),
                    radius: shadowRadius,
                    x: 0,
                    y: shadowYOffset
                )
                .shadow(
                    color: .black.opacity(shadowOpacity * 0.45),
                    radius: shadowRadius * 0.35,
                    x: 0,
                    y: shadowYOffset * 0.4
                )
        }
        .clipShape(clipShape)
        .overlay {
            clipShape
                .strokeBorder(DesignTokens.border.opacity(0.9), lineWidth: 1)
        }
        .scaleEffect(isHovered && isCollapsed ? 1.02 : 1, anchor: .top)
        .brightness(isHovered && isCollapsed ? 0.04 : 0)
        .animation(DesignTokens.hoverAnimation, value: isHovered)
    }
}
