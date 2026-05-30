import SwiftUI

struct DualMonthView: View {
    @ObservedObject var viewModel: NotchViewModel
    let onSelectDate: (Date) -> Void

    private var secondMonth: Date {
        Calendar.current.date(byAdding: .month, value: 1, to: viewModel.displayMonth) ?? viewModel.displayMonth
    }

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            monthColumn(viewModel.displayMonth)
            monthColumn(secondMonth)
        }
        .padding(.horizontal, 16)
    }

    private func monthColumn(_ month: Date) -> some View {
        VStack(spacing: 4) {
            Text(monthLabel(month))
                .font(DesignTokens.mono(9))
                .foregroundStyle(DesignTokens.textSecondary)
                .textCase(.uppercase)
                .frame(maxWidth: .infinity, alignment: .leading)

            MonthGridView(
                month: month,
                selectedDate: viewModel.selectedDate,
                showsHeader: false,
                onSelectDate: onSelectDate
            )
            .frame(maxWidth: .infinity)
            .id(month)
        }
    }

    private func monthLabel(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: date)
    }
}
