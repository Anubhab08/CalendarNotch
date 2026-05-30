import SwiftUI

private struct PillFrameKey: PreferenceKey {
    static var defaultValue: CGRect = .zero
    static func reduce(value: inout CGRect, nextValue: () -> CGRect) {
        value = nextValue()
    }
}

private struct HeroFrameKey: PreferenceKey {
    static var defaultValue: CGRect = .zero
    static func reduce(value: inout CGRect, nextValue: () -> CGRect) {
        value = nextValue()
    }
}

struct NotchView: View {
    @ObservedObject var viewModel: NotchViewModel
    @ObservedObject private var focus = FocusModeService.shared
    @State private var today = Date()

    private let clockTimer = Timer.publish(every: 60, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack(alignment: .top) {
            DynamicIslandContainer(
                width: viewModel.visualWidth,
                height: viewModel.visualHeight,
                topFlare: viewModel.topFlare,
                bottomCornerRadius: viewModel.bottomCornerRadius,
                expansionProgress: viewModel.expansionProgress,
                isHovered: viewModel.isHovered,
                isLiveActivityPlaying: false,
                islandMotionKind: viewModel.islandMotionKind,
                islandMotionToken: viewModel.islandMotionToken
            ) {
                ZStack {
                    if viewModel.showsExpandedContent {
                        expandedContent
                            .opacity(focus.isEnabled && viewModel.phase == .collapsing ? 0 : 1)
                    }

                    if !viewModel.showsExpandedContent || (focus.isEnabled && viewModel.phase == .collapsing) {
                        collapsedContent
                            .contentShape(Rectangle())
                            .onTapGesture {
                                viewModel.expand()
                            }
                    }
                }
            }
            .background(
                GeometryReader { geometry in
                    Color.clear.preference(
                        key: PillFrameKey.self,
                        value: geometry.frame(in: .named("notchRoot"))
                    )
                }
            )
            .onHover { viewModel.setHovered($0) }
        }
        .coordinateSpace(name: "notchRoot")
        .frame(
            width: DesignTokens.notchExpandedWidth,
            height: DesignTokens.notchExpandedHeight,
            alignment: .top
        )
        .onPreferenceChange(PillFrameKey.self) { frame in
            viewModel.pillFrame = frame
        }
        .onPreferenceChange(HeroFrameKey.self) { frame in
            viewModel.heroFrame = frame
        }
        .onPreferenceChange(FocusPanelFrameKey.self) { frame in
            viewModel.focusPanelFrame = frame
            viewModel.refreshFocusControlRegions()
        }
        .onPreferenceChange(FocusControlRegionsKey.self) { regions in
            viewModel.startStopRegion = regions.first(where: {
                if case .startStop = $0.kind { return true }
                return false
            })
            viewModel.refreshFocusControlRegions()
        }
        .onChange(of: viewModel.expansionProgress) { _, progress in
            viewModel.syncPhase(with: progress)
        }
        .onAppear {
            viewModel.isFocusModeActive = focus.isEnabled
            if focus.isEnabled {
                viewModel.isHoverExpanded = false
            }
        }
        .onChange(of: focus.isEnabled) { _, enabled in
            viewModel.isFocusModeActive = enabled
            if enabled {
                viewModel.isHoverExpanded = false
                if viewModel.isExpanded {
                    viewModel.collapse()
                }
            }
        }
        .onReceive(clockTimer) { today = $0 }
        .background(ScrollWheelHandler(onScroll: handleScroll))
    }

    private var collapsedContent: some View {
        Group {
            if focus.isEnabled {
                FocusModeCollapsedView(focus: focus)
            } else {
                CollapsedDateView(
                    dayNumber: collapsedDayNumber,
                    monthAbbrev: collapsedMonthAbbrev
                )
            }
        }
    }

    private var expandedContent: some View {
        GeometryReader { geometry in
            let safeTop = DesignTokens.expandedContentTopInset
            let timerWidth = DesignTokens.musicColumnWidth(for: geometry.size.width)
            let calendarWidth = geometry.size.width - timerWidth
            HStack(alignment: .top, spacing: 0) {
                FocusModePanelView(focus: focus)
                    .frame(width: timerWidth)
                    .padding(.top, safeTop)

                VStack(spacing: 0) {
                    ExpandedNotchHeaderBand(
                        selectedDate: viewModel.selectedDate,
                        onCollapse: viewModel.collapseFromHeroTap
                    )
                    .background(
                        GeometryReader { geo in
                            Color.clear.preference(
                                key: HeroFrameKey.self,
                                value: geo.frame(in: .named("notchRoot"))
                            )
                        }
                    )

                    DualMonthView(
                        viewModel: viewModel,
                        onSelectDate: viewModel.selectDate,
                        onPrevious: viewModel.previousMonth,
                        onNext: viewModel.nextMonth
                    )
                }
                .frame(width: calendarWidth, alignment: .top)
                .padding(.top, safeTop)
                .padding(.bottom, DesignTokens.expandedBottomPadding)
                .clipped()
            }
            .frame(height: geometry.size.height, alignment: .top)
            .clipped()
        }
        .opacity(viewModel.contentOpacity)
        .scaleEffect(0.94 + 0.06 * viewModel.contentOpacity, anchor: .top)
        .animation(DesignTokens.contentFade, value: viewModel.contentOpacity)
    }

    private var collapsedDayNumber: String {
        String(Calendar.current.component(.day, from: today))
    }

    private var collapsedMonthAbbrev: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM"
        return formatter.string(from: today).uppercased()
    }

    private func handleScroll(_ delta: CGFloat) {
        guard viewModel.isExpanded else { return }
        if delta > 0 {
            viewModel.nextMonth()
        } else if delta < 0 {
            viewModel.previousMonth()
        }
    }
}

private struct CollapsedDateView: View {
    let dayNumber: String
    let monthAbbrev: String

    var body: some View {
        HStack(spacing: 8) {
            Text(dayNumber)
                .font(DesignTokens.geistMono(14, weight: .medium))
                .foregroundStyle(DesignTokens.textPrimary)
                .contentTransition(.numericText())

            Spacer(minLength: 4)

            Text(monthAbbrev)
                .font(DesignTokens.geistMono(11))
                .foregroundStyle(DesignTokens.accent.opacity(0.9))
        }
        .padding(.horizontal, 12)
        .padding(.bottom, DesignTokens.collapsedContentBottomInset)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
    }
}

struct ScrollWheelHandler: NSViewRepresentable {
    let onScroll: (CGFloat) -> Void

    func makeNSView(context: Context) -> ScrollWheelNSView {
        let view = ScrollWheelNSView()
        view.onScroll = onScroll
        return view
    }

    func updateNSView(_ nsView: ScrollWheelNSView, context: Context) {
        nsView.onScroll = onScroll
    }
}

final class ScrollWheelNSView: NSView {
    var onScroll: ((CGFloat) -> Void)?

    override func scrollWheel(with event: NSEvent) {
        onScroll?(event.scrollingDeltaY)
    }

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func hitTest(_ point: NSPoint) -> NSView? {
        nil
    }
}
