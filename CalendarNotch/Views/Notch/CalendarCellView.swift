import SwiftUI

struct CalendarCellView: View {
    let day: Int
    let isToday: Bool
    let isSelected: Bool
    let isCurrentMonth: Bool
    let onSelect: () -> Void

    @State private var isHovered = false

    var body: some View {
        Button(action: onSelect) {
            Text("\(day)")
                .font(DesignTokens.mono(10))
                .foregroundStyle(textColor)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(backgroundColor)
                .overlay(
                    RoundedRectangle(cornerRadius: 2)
                        .strokeBorder(borderColor, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
        .scaleEffect(isSelected ? 1.06 : (isHovered ? 1.03 : 1))
        .animation(NotchAnimations.tapJiggle, value: isSelected)
        .animation(NotchAnimations.hoverLift, value: isHovered)
        .onHover { isHovered = $0 }
    }

    private var textColor: Color {
        if isSelected { DesignTokens.textPrimary }
        else if isToday { DesignTokens.textPrimary }
        else if isCurrentMonth { DesignTokens.textMuted }
        else { DesignTokens.textSecondary.opacity(0.45) }
    }

    private var backgroundColor: Color {
        if isSelected { DesignTokens.selectedBackground }
        else if isHovered { DesignTokens.hoverBackground }
        else { .clear }
    }

    private var borderColor: Color {
        if isSelected { DesignTokens.accent }
        else if isHovered { DesignTokens.hoverBorder }
        else { .clear }
    }
}
