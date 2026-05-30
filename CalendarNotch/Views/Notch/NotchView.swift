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
    @ObservedObject private var nowPlaying = NowPlayingService.shared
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
                isLiveActivityPlaying: nowPlaying.state.isPlaying && viewModel.phase == .collapsed
            ) {
                ZStack {
                    if viewModel.showsExpandedContent {
                        expandedContent
                    } else {
                        collapsedContent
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
            .contentShape(Rectangle())
            .onHover { viewModel.setHovered($0) }
            .onTapGesture {
                if viewModel.phase == .collapsed {
                    viewModel.expand()
                }
            }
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
        .onChange(of: viewModel.expansionProgress) { _, progress in
            viewModel.syncPhase(with: progress)
        }
        .onChange(of: nowPlaying.state.isPlaying) { _, playing in
            viewModel.isLiveActivityPlaying = playing
        }
        .onAppear {
            viewModel.isLiveActivityPlaying = nowPlaying.state.isPlaying
        }
        .onReceive(clockTimer) { today = $0 }
        .background(ScrollWheelHandler(onScroll: handleScroll))
    }

    private var collapsedContent: some View {
        CollapsedLiveActivityView(
            state: nowPlaying.state,
            dayNumber: collapsedDayNumber,
            monthAbbrev: collapsedMonthAbbrev
        )
    }

    private var expandedContent: some View {
        GeometryReader { geometry in
            let safeTop = DesignTokens.expandedContentTopInset
            let musicWidth = DesignTokens.musicColumnWidth(for: geometry.size.width)
            let calendarWidth = geometry.size.width - musicWidth
            HStack(alignment: .top, spacing: 0) {
                NowPlayingMiniPlayerView(nowPlaying: nowPlaying)
                    .frame(width: musicWidth)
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
