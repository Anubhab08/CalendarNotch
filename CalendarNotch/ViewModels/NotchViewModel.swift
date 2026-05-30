import Foundation
import Combine
import SwiftUI

@MainActor
final class NotchViewModel: ObservableObject {
    @Published var selectedDate: Date = Date()
    @Published var displayMonth: Date = Date()
    @Published var phase: NotchExpansionPhase = .collapsed
    @Published var isHovered = false
    @Published var isHoverExpanded = false
    @Published var expansionProgress: CGFloat = 0
    @Published var pillFrame: CGRect = .zero
    @Published var heroFrame: CGRect = .zero
    @Published var isLiveActivityPlaying = false

    private var hoverCollapseTask: DispatchWorkItem?

    private var clampedProgress: CGFloat {
        min(1, max(0, expansionProgress))
    }

    private var collapsedWidth: CGFloat {
        let base = isHoverExpanded
            ? NotchGeometry.shared.hoverExpandedWidth
            : NotchGeometry.shared.notchWidth
        let liveActivityBump = (phase == .collapsed && isLiveActivityPlaying) ? DesignTokens.liveActivityWidthBump : 0
        return base + liveActivityBump
    }

    var visualWidth: CGFloat {
        let expanded = DesignTokens.notchExpandedWidth
        return collapsedWidth + (expanded - collapsedWidth) * clampedProgress
    }

    var visualHeight: CGFloat {
        let collapsed = NotchGeometry.shared.menuBarHeight
        let expanded = DesignTokens.notchExpandedHeight
        return collapsed + (expanded - collapsed) * clampedProgress
    }

    var topCornerRadius: CGFloat {
        DesignTokens.notchNookTopRadius(progress: clampedProgress)
    }

    var bottomCornerRadius: CGFloat {
        DesignTokens.notchNookBottomRadius(height: visualHeight, progress: clampedProgress)
    }

    var contentOpacity: Double {
        min(1, max(0, Double((clampedProgress - 0.35) / 0.4)))
    }

    var contentScale: CGFloat {
        0.92 + 0.08 * clampedProgress
    }

    /// Hero tap target extended upward under the physical notch.
    var heroCollapseHitFrame: CGRect {
        guard heroFrame.width > 0, heroFrame.height > 0 else { return .zero }
        return CGRect(
            x: heroFrame.minX,
            y: heroFrame.minY - DesignTokens.heroCollapseTopExtension,
            width: heroFrame.width,
            height: heroFrame.height + DesignTokens.heroCollapseTopExtension
        )
    }

    var isExpanded: Bool {
        phase == .expanded
    }

    var showsExpandedContent: Bool {
        clampedProgress > 0.08
    }

    var canCollapseFromHeroTap: Bool {
        phase == .expanded
    }

    func setHovered(_ hovered: Bool) {
        hoverCollapseTask?.cancel()

        guard phase == .collapsed, expansionProgress <= 0.001 else {
            if !hovered { isHoverExpanded = false }
            isHovered = hovered
            return
        }

        isHovered = hovered

        withAnimation(DesignTokens.hoverAnimation) {
            isHoverExpanded = hovered
        }
    }

    func expand() {
        guard phase == .collapsed else { return }

        hoverCollapseTask?.cancel()

        let today = Date()
        selectedDate = today
        displayMonth = startOfMonth(for: today)

        isHoverExpanded = false
        phase = .expanding

        withAnimation(DesignTokens.notchSpring) {
            expansionProgress = 1
        }
    }

    func collapse() {
        guard phase == .expanded else { return }

        hoverCollapseTask?.cancel()

        phase = .collapsing

        withAnimation(DesignTokens.notchCollapseSpring) {
            expansionProgress = 0
        }
    }

    func syncPhase(with progress: CGFloat) {
        if phase == .expanding, progress >= 0.999 {
            phase = .expanded
        }

        if phase == .collapsing, progress <= 0.001 {
            phase = .collapsed
            isHoverExpanded = false
            isHovered = false
        }
    }

    func collapseFromHeroTap() {
        guard canCollapseFromHeroTap else { return }
        collapse()
    }

    func toggle() {
        if phase == .collapsed {
            expand()
        } else if phase == .expanded {
            collapse()
        }
    }

    func previousMonth() {
        guard let newMonth = Calendar.current.date(byAdding: .month, value: -1, to: displayMonth) else { return }
        withAnimation(DesignTokens.monthTransition) {
            displayMonth = newMonth
        }
    }

    func nextMonth() {
        guard let newMonth = Calendar.current.date(byAdding: .month, value: 1, to: displayMonth) else { return }
        withAnimation(DesignTokens.monthTransition) {
            displayMonth = newMonth
        }
    }

    func selectDate(_ date: Date) {
        guard phase == .expanded else { return }

        withAnimation(DesignTokens.contentFade) {
            selectedDate = date
        }
        syncDisplayMonthIfNeeded(for: date)
    }

    private func syncDisplayMonthIfNeeded(for date: Date) {
        let calendar = Calendar.current
        guard !calendar.isDate(date, equalTo: displayMonth, toGranularity: .month) else { return }
        withAnimation(DesignTokens.monthTransition) {
            displayMonth = startOfMonth(for: date)
        }
    }

    private func startOfMonth(for date: Date) -> Date {
        Calendar.current.date(from: Calendar.current.dateComponents([.year, .month], from: date)) ?? date
    }
}
