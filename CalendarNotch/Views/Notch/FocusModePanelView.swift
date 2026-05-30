import SwiftUI

struct FocusModePanelView: View {
    @ObservedObject var focus: FocusModeService

    var body: some View {
        ZStack(alignment: .top) {
            MarioEnvironmentScrollView(
                layout: .fullPanel,
                isAnimating: focus.isEnabled,
                scrollDuration: focus.isRunning ? 5 : 9
            )
            .allowsHitTesting(false)

            LinearGradient(
                colors: [
                    Color.black.opacity(0.65),
                    Color.black.opacity(0.35),
                    Color.black.opacity(0.55)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .allowsHitTesting(false)

            VStack(spacing: 8) {
                controlsSection
                Spacer(minLength: 0)
                marioSprite
            }
            .padding(.horizontal, 12)
            .padding(.top, DesignTokens.panelPadding)
            .padding(.bottom, 10)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
        .background(
            GeometryReader { geometry in
                Color.clear.preference(
                    key: FocusPanelFrameKey.self,
                    value: geometry.frame(in: .named("notchRoot"))
                )
            }
        )
    }

    private var controlsSection: some View {
        VStack(spacing: 8) {
            Text(focus.isRunning ? focus.formattedCountdown : formattedIdleDuration)
                .font(DesignTokens.geistMono(18, weight: .medium))
                .foregroundStyle(DesignTokens.textPrimary)
                .monospacedDigit()
                .contentTransition(.numericText())
                .animation(NotchAnimations.livePulse, value: focus.formattedCountdown)

            durationPicker

            startStopButton
        }
    }

    private var marioSprite: some View {
        HStack {
            AnimatedMarioView(
                size: DesignTokens.focusMarioExpandedSize,
                flipped: true,
                cropScale: 2.6
            )
            .fixedSize()
            .offset(y: -2)
            .allowsHitTesting(false)
            .shadow(color: .black.opacity(0.45), radius: 2, y: 1)
            Spacer(minLength: 0)
        }
    }

    private var startStopButton: some View {
        Text(focus.isEnabled ? "END FOCUS" : "START FOCUS")
            .font(DesignTokens.geistMono(8, weight: .medium))
            .foregroundStyle(focus.isEnabled ? DesignTokens.textSecondary : DesignTokens.accent)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(DesignTokens.background.opacity(0.45))
            .clipShape(Capsule())
            .contentShape(Capsule())
            .fixedSize()
            .background(focusControlFrame(kind: .startStop))
    }

    private var formattedIdleDuration: String {
        String(format: "%02d:00", focus.selectedDurationMinutes)
    }

    private var durationPicker: some View {
        HStack(spacing: 6) {
            ForEach(FocusModeService.durationOptions, id: \.self) { minutes in
                durationChip(minutes)
            }
        }
    }

    private func durationChip(_ minutes: Int) -> some View {
        let isSelected = focus.selectedDurationMinutes == minutes
        let isDisabled = focus.isRunning

        return Text("\(minutes)")
            .font(DesignTokens.geistMono(9, weight: .medium))
            .foregroundStyle(isSelected ? DesignTokens.textPrimary : DesignTokens.textMuted)
            .frame(width: 28, height: 22)
            .background(isSelected ? DesignTokens.selectedBackground : DesignTokens.hoverBackground.opacity(0.5))
            .overlay {
                RoundedRectangle(cornerRadius: 5, style: .continuous)
                    .strokeBorder(isSelected ? DesignTokens.accent : Color.clear, lineWidth: 1)
            }
            .clipShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
            .contentShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
            .opacity(isDisabled ? 0.45 : 1)
    }

    private func focusControlFrame(kind: FocusControlKind) -> some View {
        GeometryReader { geometry in
            Color.clear.preference(
                key: FocusControlRegionsKey.self,
                value: [FocusControlRegion(kind: kind, frame: geometry.frame(in: .named("notchRoot")))]
            )
        }
    }
}
