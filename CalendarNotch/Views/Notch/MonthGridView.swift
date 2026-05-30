import SwiftUI

struct MonthGridView: View {
    let month: Date
    let selectedDate: Date
    var showsHeader: Bool = true
    let onSelectDate: (Date) -> Void

    private let calendar = Calendar.current
    private let weekdaySymbols = Calendar.current.shortWeekdaySymbols

    var body: some View {
        VStack(spacing: 4) {
            if showsHeader {
                monthHeader
            }

            HStack(spacing: 0) {
                ForEach(weekdaySymbols, id: \.self) { symbol in
                    Text(symbol.uppercased())
                        .font(DesignTokens.mono(8))
                        .foregroundStyle(DesignTokens.textSecondary)
                        .frame(maxWidth: .infinity)
                }
            }

            LazyVGrid(columns: Array(repeating: GridItem(.fixed(DesignTokens.cellSize), spacing: 2), count: 7), spacing: 2) {
                ForEach(daysInGrid, id: \.self) { date in
                    let day = calendar.component(.day, from: date)
                    let isCurrentMonth = calendar.isDate(date, equalTo: month, toGranularity: .month)
                    let isToday = calendar.isDateInToday(date)
                    let isSelected = calendar.isDate(date, inSameDayAs: selectedDate)

                    CalendarCellView(
                        day: day,
                        isToday: isToday,
                        isSelected: isSelected,
                        isCurrentMonth: isCurrentMonth,
                        onSelect: { onSelectDate(date) }
                    )
                }
            }
        }
    }

    private var monthHeader: some View {
        HStack {
            Text(monthTitle)
                .font(DesignTokens.mono(13))
                .foregroundStyle(DesignTokens.textPrimary)
                .textCase(.uppercase)
            Spacer()
            Text(yearTitle)
                .font(DesignTokens.mono(13))
                .foregroundStyle(DesignTokens.textSecondary)
        }
    }

    private var monthTitle: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: month)
    }

    private var yearTitle: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy"
        return formatter.string(from: month)
    }

    private var daysInGrid: [Date] {
        guard let monthInterval = calendar.dateInterval(of: .month, for: month),
              let firstWeekday = calendar.dateInterval(of: .weekOfMonth, for: monthInterval.start)?.start else {
            return []
        }

        var dates: [Date] = []
        var current = firstWeekday
        while dates.count < 42 {
            dates.append(current)
            guard let next = calendar.date(byAdding: .day, value: 1, to: current) else { break }
            current = next
        }
        return dates
    }
}
