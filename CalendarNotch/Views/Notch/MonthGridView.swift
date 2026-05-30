import SwiftUI

struct MonthGridView: View {
    let month: Date
    let selectedDate: Date
    var showsHeader: Bool = true
    let onSelectDate: (Date) -> Void

    private let calendar = Calendar.current
    private let columnCount = 7
    private let rowCount = DesignTokens.calendarRowCount
    private let gridSpacing = DesignTokens.calendarGridSpacing

    private var orderedWeekdaySymbols: [String] {
        let symbols = calendar.shortWeekdaySymbols
        let startIndex = calendar.firstWeekday - 1
        return (0..<columnCount).map { symbols[(startIndex + $0) % columnCount].uppercased() }
    }

    private var cellSize: CGFloat { DesignTokens.cellSize }

    var body: some View {
        VStack(spacing: gridSpacing) {
            if showsHeader {
                monthHeader
            }

            weekdayHeaderRow

            LazyVGrid(
                columns: Array(
                    repeating: GridItem(.flexible(minimum: 0), spacing: gridSpacing),
                    count: columnCount
                ),
                spacing: gridSpacing
            ) {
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
                    .frame(height: cellSize)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var weekdayHeaderRow: some View {
        HStack(spacing: gridSpacing) {
            ForEach(orderedWeekdaySymbols, id: \.self) { symbol in
                Text(symbol)
                    .font(DesignTokens.mono(7))
                    .foregroundStyle(DesignTokens.textSecondary)
                    .frame(maxWidth: .infinity)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
        }
        .frame(height: 12)
    }

    private var monthHeader: some View {
        HStack {
            Text(monthTitle)
                .font(DesignTokens.mono(11))
                .foregroundStyle(DesignTokens.textPrimary)
                .textCase(.uppercase)
            Spacer()
            Text(yearTitle)
                .font(DesignTokens.mono(11))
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
        guard let monthStart = calendar.date(from: calendar.dateComponents([.year, .month], from: month)) else {
            return []
        }

        let weekday = calendar.component(.weekday, from: monthStart)
        let leadingDays = (weekday - calendar.firstWeekday + columnCount) % columnCount

        guard let gridStart = calendar.date(byAdding: .day, value: -leadingDays, to: monthStart) else {
            return []
        }

        var dates: [Date] = []
        var current = gridStart
        for _ in 0..<(columnCount * rowCount) {
            dates.append(current)
            guard let next = calendar.date(byAdding: .day, value: 1, to: current) else { break }
            current = next
        }
        return dates
    }
}
