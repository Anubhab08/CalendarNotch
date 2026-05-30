import SwiftUI

struct DynamicIslandContainer<Content: View>: View {
    let width: CGFloat
    let height: CGFloat
    let topFlare: CGFloat
    let bottomCornerRadius: CGFloat
    let expansionProgress: CGFloat
    let isHovered: Bool
    let isLiveActivityPlaying: Bool
    let islandMotionKind: IslandMotionKind
    let islandMotionToken: Int
    @ViewBuilder let content: () -> Content

    private var clipShape: NotchClipShape {
        NotchClipShape(
            topFlare: topFlare,
            bottomCornerRadius: bottomCornerRadius
        )
    }

    private var isCollapsed: Bool {
        expansionProgress <= 0.001
    }

    /// Drives blur strength and shadow weight together.
    private var elevationProgress: CGFloat {
        if !isCollapsed {
            return min(1, max(0.55, expansionProgress))
        }
        if isLiveActivityPlaying { return 0.62 }
        if isHovered { return 0.56 }
        return 0.48
    }

    private var shadowOpacity: Double {
        if !isCollapsed { return 0.68 }
        if isLiveActivityPlaying { return 0.52 }
        if isHovered { return 0.48 }
        return 0.44
    }

    private var shadowRadius: CGFloat {
        if !isCollapsed { return 24 }
        if isLiveActivityPlaying { return 14 }
        if isHovered { return 12 }
        return 10
    }

    private var shadowYOffset: CGFloat {
        if !isCollapsed { return 10 }
        if isLiveActivityPlaying { return 5 }
        if isHovered { return 4 }
        return 3
    }

    private var shadowLayers: some View {
        clipShape
            .fill(Color.black.opacity(0.001))
            .compositingGroup()
            .shadow(
                color: .black.opacity(shadowOpacity),
                radius: shadowRadius,
                x: 0,
                y: shadowYOffset
            )
            .shadow(
                color: .black.opacity(shadowOpacity * 0.4),
                radius: shadowRadius * 0.45,
                x: 0,
                y: shadowYOffset * 0.75
            )
    }

    private var progressiveBlurMask: LinearGradient {
        let top = 0.12 + elevationProgress * 0.08
        let mid = 0.42 + elevationProgress * 0.28
        return LinearGradient(
            stops: [
                .init(color: .white.opacity(top), location: 0),
                .init(color: .white.opacity(mid), location: 0.38),
                .init(color: .white, location: 0.72),
                .init(color: .white, location: 1)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    private var progressiveTint: LinearGradient {
        LinearGradient(
            colors: [
                Color.black.opacity(0.90 - Double(elevationProgress) * 0.04),
                Color.black.opacity(0.82 - Double(elevationProgress) * 0.06),
                Color.black.opacity(0.72 - Double(elevationProgress) * 0.08)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    var body: some View {
        ZStack {
            DottedBackgroundView()
                .opacity(0.9)
            content()
        }
        .frame(width: width, height: height, alignment: .top)
        .clipped()
        .background(DesignTokens.background.opacity(0.001))
        .background {
            ZStack {
                clipShape
                    .fill(.thinMaterial)
                    .opacity(0.28 + elevationProgress * 0.52)
                    .mask(progressiveBlurMask)

                clipShape
                    .fill(progressiveTint)
            }
        }
        .clipShape(clipShape)
        .background(alignment: .top) {
            shadowLayers
        }
        .overlay {
            clipShape
                .strokeBorder(DesignTokens.border.opacity(0.9), lineWidth: 1)
        }
        .scaleEffect(isHovered && isCollapsed ? 1.02 : 1, anchor: .top)
        .brightness(isHovered && isCollapsed ? 0.04 : 0)
        .animation(DesignTokens.hoverAnimation, value: isHovered)
        .animation(DesignTokens.hoverAnimation, value: width)
        .islandJiggle(kind: islandMotionKind, trigger: islandMotionToken)
        .animation(DesignTokens.notchSpring, value: expansionProgress)
    }
}
