import SwiftUI

// Apple-like motion presets inspired by open-swiftui-animations patterns.
// https://github.com/amosgyamfi/open-swiftui-animations
enum NotchAnimations {
    static let islandExpand = Animation.spring(duration: 0.55, bounce: 0.28)
    static let islandCollapse = Animation.spring(duration: 0.42, bounce: 0.14)
    static let hoverLift = Animation.spring(duration: 0.32, bounce: 0.20)
    static let contentReveal = Animation.spring(duration: 0.38, bounce: 0.22)
    static let monthSlide = Animation.spring(duration: 0.40, bounce: 0.16)
    static let tapJiggle = Animation.spring(duration: 0.30, bounce: 0.38)
    static let livePulse = Animation.spring(duration: 0.45, bounce: 0.32)

    static let bouncySpring = Spring(duration: 0.45, bounce: 0.32)
    static let smoothSpring = Spring(duration: 0.38, bounce: 0.12)
    static let snappySpring = Spring(duration: 0.28, bounce: 0.42)
}

enum IslandMotionKind: Equatable {
    case none
    case expand
    case collapse
}

private struct IslandJiggleValues {
    var scaleX: CGFloat = 1
    var scaleY: CGFloat = 1
}

private struct TapJiggleValues {
    var scale: CGFloat = 1
    var rotation: Angle = .zero
}

private struct ArtworkPopValues {
    var scale: CGFloat = 1
    var yOffset: CGFloat = 0
}

extension View {
    /// Subtle width/height overshoot when the island expands or collapses.
    func islandJiggle(kind: IslandMotionKind, trigger: Int) -> some View {
        Group {
            switch kind {
            case .expand:
                keyframeAnimator(initialValue: IslandJiggleValues(), trigger: trigger) { content, values in
                    content
                        .scaleEffect(x: values.scaleX, y: values.scaleY, anchor: .top)
                } keyframes: { _ in
                    KeyframeTrack(\.scaleX) {
                        SpringKeyframe(1.045, duration: 0.20, spring: NotchAnimations.bouncySpring)
                        SpringKeyframe(1.0, duration: 0.36, spring: NotchAnimations.smoothSpring)
                    }
                    KeyframeTrack(\.scaleY) {
                        SpringKeyframe(1.065, duration: 0.24, spring: NotchAnimations.bouncySpring)
                        SpringKeyframe(1.0, duration: 0.40, spring: NotchAnimations.smoothSpring)
                    }
                }
            case .collapse:
                keyframeAnimator(initialValue: IslandJiggleValues(), trigger: trigger) { content, values in
                    content
                        .scaleEffect(x: values.scaleX, y: values.scaleY, anchor: .top)
                } keyframes: { _ in
                    KeyframeTrack(\.scaleX) {
                        CubicKeyframe(0.985, duration: 0.10)
                        SpringKeyframe(1.0, duration: 0.28, spring: NotchAnimations.smoothSpring)
                    }
                    KeyframeTrack(\.scaleY) {
                        CubicKeyframe(0.970, duration: 0.12)
                        SpringKeyframe(1.0, duration: 0.30, spring: NotchAnimations.smoothSpring)
                    }
                }
            case .none:
                self
            }
        }
    }

    /// Quick bounce + wiggle for icon buttons (transport, calendar nav).
    func notchTapJiggle(trigger: Int) -> some View {
        keyframeAnimator(initialValue: TapJiggleValues(), trigger: trigger) { content, values in
            content
                .scaleEffect(values.scale)
                .rotationEffect(values.rotation)
        } keyframes: { _ in
            KeyframeTrack(\.scale) {
                SpringKeyframe(0.86, duration: 0.08, spring: NotchAnimations.snappySpring)
                SpringKeyframe(1.08, duration: 0.14, spring: NotchAnimations.bouncySpring)
                SpringKeyframe(1.0, duration: 0.22, spring: NotchAnimations.smoothSpring)
            }
            KeyframeTrack(\.rotation) {
                LinearKeyframe(.degrees(-4), duration: 0.06)
                LinearKeyframe(.degrees(3), duration: 0.08)
                SpringKeyframe(.zero, duration: 0.18, spring: NotchAnimations.smoothSpring)
            }
        }
    }

    /// Soft opacity pulse when a focus session completes at 00:00.
    @ViewBuilder
    func focusCompletionBlink(isActive: Bool) -> some View {
        if isActive {
            phaseAnimator([false, true], trigger: isActive) { content, isDimmed in
                content.opacity(isDimmed ? 0.45 : 1.0)
            } animation: { _ in
                .easeInOut(duration: 0.9).repeatForever(autoreverses: true)
            }
        } else {
            self
        }
    }

    /// Pop-in when artwork or track metadata changes in the collapsed live activity.
    func artworkPop(trigger: Int) -> some View {
        keyframeAnimator(initialValue: ArtworkPopValues(), trigger: trigger) { content, values in
            content
                .scaleEffect(values.scale)
                .offset(y: values.yOffset)
        } keyframes: { _ in
            KeyframeTrack(\.scale) {
                CubicKeyframe(0.82, duration: 0.08)
                SpringKeyframe(1.06, duration: 0.16, spring: NotchAnimations.bouncySpring)
                SpringKeyframe(1.0, duration: 0.24, spring: NotchAnimations.smoothSpring)
            }
            KeyframeTrack(\.yOffset) {
                SpringKeyframe(-3, duration: 0.12, spring: NotchAnimations.bouncySpring)
                SpringKeyframe(0, duration: 0.22, spring: NotchAnimations.smoothSpring)
            }
        }
    }
}

struct NotchBouncyButtonStyle: ButtonStyle {
    @State private var jiggleToken = 0

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .notchTapJiggle(trigger: jiggleToken)
            .opacity(configuration.isPressed ? 0.82 : 1)
            .animation(NotchAnimations.tapJiggle, value: configuration.isPressed)
            .onChange(of: configuration.isPressed) { _, pressed in
                if !pressed {
                    jiggleToken += 1
                }
            }
    }
}

struct EqualizerBarView: View {
    let phaseOffset: Double

    var body: some View {
        PhaseAnimator([0, 1, 2, 1]) { phase in
            RoundedRectangle(cornerRadius: 1, style: .continuous)
                .fill(DesignTokens.accent)
                .frame(width: 2, height: barHeight(for: phase))
        } animation: { _ in
            .spring(duration: 0.38 + phaseOffset * 0.06, bounce: 0.34)
        }
    }

    private func barHeight(for phase: Int) -> CGFloat {
        switch phase {
        case 0: 4
        case 1: 10
        case 2: 6
        default: 8
        }
    }
}
