import SwiftUI

struct DualMonthView: View {
    @ObservedObject var viewModel: NotchViewModel
    let onSelectDate: (Date) -> Void
    let onPrevious: () -> Void
    let onNext: () -> Void

    private var secondMonth: Date {
        Calendar.current.date(byAdding: .month, value: 1, to: viewModel.displayMonth) ?? viewModel.displayMonth
    }

    var body: some View {
        VStack(spacing: 6) {
            calendarNavRow

            HStack(alignment: .top, spacing: DesignTokens.sectionGap) {
                MonthGridView(
                    month: viewModel.displayMonth,
                    selectedDate: viewModel.selectedDate,
                    showsHeader: false,
                    onSelectDate: onSelectDate
                )
                .frame(maxWidth: .infinity, alignment: .leading)
                .id(viewModel.displayMonth)

                MonthGridView(
                    month: secondMonth,
                    selectedDate: viewModel.selectedDate,
                    showsHeader: false,
                    onSelectDate: onSelectDate
                )
                .frame(maxWidth: .infinity, alignment: .leading)
                .id(secondMonth)
            }
        }
        .padding(.horizontal, DesignTokens.panelPadding)
        .fixedSize(horizontal: false, vertical: true)
    }

    private var calendarNavRow: some View {
        HStack(spacing: 8) {
            navButton(icon: "chevron.left", action: onPrevious)

            Text(monthLabel(viewModel.displayMonth))
                .font(DesignTokens.mono(9, weight: .medium))
                .foregroundStyle(DesignTokens.textSecondary)
                .textCase(.uppercase)
                .frame(maxWidth: .infinity)

            Text(monthLabel(secondMonth))
                .font(DesignTokens.mono(9, weight: .medium))
                .foregroundStyle(DesignTokens.textSecondary)
                .textCase(.uppercase)
                .frame(maxWidth: .infinity)

            navButton(icon: "chevron.right", action: onNext)
        }
    }

    private func navButton(icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(DesignTokens.textSecondary)
                .frame(width: 22, height: 22)
                .background(DesignTokens.hoverBackground.opacity(0.6))
                .clipShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func monthLabel(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM yyyy"
        return formatter.string(from: date)
    }
}
