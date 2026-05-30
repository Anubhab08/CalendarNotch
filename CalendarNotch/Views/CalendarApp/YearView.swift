import SwiftUI

struct YearView: View {
    @ObservedObject var viewModel: CalendarViewModel

    private let calendar = Calendar.current
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 16), count: 3)

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 24) {
                ForEach(monthsInYear, id: \.self) { month in
                    miniMonth(month)
                }
            }
            .padding(32)
        }
        .background(DesignTokens.background)
    }

    private var monthsInYear: [Date] {
        let year = calendar.component(.year, from: viewModel.selectedDate)
        return (1...12).compactMap { month in
            calendar.date(from: DateComponents(year: year, month: month, day: 1))
        }
    }

    private func miniMonth(_ month: Date) -> some View {
        Button {
            viewModel.selectedDate = month
            viewModel.viewMode = .month
        } label: {
            VStack(spacing: 8) {
                Text(monthName(month))
                    .font(DesignTokens.mono(11))
                    .foregroundStyle(DesignTokens.textPrimary)
                    .textCase(.uppercase)

                LazyVGrid(
                    columns: Array(repeating: GridItem(.flexible(), spacing: 2), count: 7),
                    spacing: 2
                ) {
                    ForEach(daysInMonth(month), id: \.self) { date in
                        let day = calendar.component(.day, from: date)
                        let isToday = calendar.isDateInToday(date)
                        Text("\(day)")
                            .font(DesignTokens.mono(8))
                            .foregroundStyle(
                                isToday ? DesignTokens.accent : DesignTokens.textMuted
                            )
                            .frame(width: 16, height: 16)
                    }
                }
            }
            .padding(12)
            .background(DesignTokens.surface)
            .overlay(Rectangle().stroke(DesignTokens.border, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private func monthName(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM"
        return formatter.string(from: date)
    }

    private func daysInMonth(_ month: Date) -> [Date] {
        guard let interval = calendar.dateInterval(of: .month, for: month),
              let firstWeek = calendar.dateInterval(of: .weekOfMonth, for: interval.start)?.start else {
            return []
        }
        var dates: [Date] = []
        var current = firstWeek
        while dates.count < 42 {
            dates.append(current)
            guard let next = calendar.date(byAdding: .day, value: 1, to: current) else { break }
            current = next
        }
        return dates
    }
}
