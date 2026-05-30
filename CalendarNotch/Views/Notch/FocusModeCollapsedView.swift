import SwiftUI

struct FocusModeCollapsedView: View {
    @ObservedObject var focus: FocusModeService

    var body: some View {
        HStack(spacing: 6) {
            ZStack(alignment: .bottomLeading) {
                MarioEnvironmentScrollView(
                    height: DesignTokens.focusEnvironmentCollapsedHeight,
                    isAnimating: focus.isRunning,
                    scrollDuration: focus.isRunning ? 4 : 7
                )
                .frame(width: DesignTokens.focusEnvironmentCollapsedWidth)

                AnimatedMarioView(
                    size: DesignTokens.focusMarioCollapsedSize,
                    flipped: true,
                    cropScale: 2.4
                )
                .fixedSize()
                .offset(y: -1)
                .padding(.leading, 1)
                .allowsHitTesting(false)
            }
            .frame(
                width: DesignTokens.focusEnvironmentCollapsedWidth,
                height: DesignTokens.focusEnvironmentCollapsedHeight
            )
            .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))

            Spacer(minLength: 2)

            Text(collapsedMinuteLabel)
                .font(DesignTokens.geistMono(DesignTokens.focusDigitFontSize, weight: .medium))
                .foregroundStyle(DesignTokens.textPrimary)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .contentTransition(.numericText())
                .animation(NotchAnimations.livePulse, value: collapsedMinuteLabel)
        }
        .focusCompletionBlink(isActive: focus.isCompleted)
        .padding(.horizontal, 16)
        .padding(.bottom, DesignTokens.collapsedContentBottomInset)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
    }

    private var collapsedMinuteLabel: String {
        if focus.isCompleted || focus.remainingSeconds == 0 {
            return "00"
        }
        if focus.isRunning {
            return "\(focus.remainingMinutes)"
        }
        return "\(focus.selectedDurationMinutes)"
    }
}
