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
            VStack(spacing: 1) {
                if isToday {
                    RoundedRectangle(cornerRadius: 1)
                        .fill(DesignTokens.accent)
                        .frame(width: 10, height: 2)
                } else {
                    Color.clear.frame(height: 2)
                }

                Text("\(day)")
                    .font(DesignTokens.mono(11))
                    .foregroundStyle(textColor)
            }
            .frame(width: DesignTokens.cellSize, height: DesignTokens.cellSize)
            .background(backgroundColor)
            .overlay(
                RoundedRectangle(cornerRadius: 2)
                    .strokeBorder(borderColor, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
    }

    private var textColor: Color {
        if isSelected { DesignTokens.textPrimary }
        else if isToday { DesignTokens.textPrimary }
        else if isCurrentMonth { DesignTokens.textMuted }
        else { DesignTokens.textSecondary.opacity(0.5) }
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
