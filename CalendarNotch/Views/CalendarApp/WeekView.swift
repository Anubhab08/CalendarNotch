import SwiftUI

struct WeekView: View {
    @ObservedObject var viewModel: CalendarViewModel

    private let calendar = Calendar.current
    private let hours = Array(6..<22)

    var body: some View {
        ScrollView([.horizontal, .vertical]) {
            VStack(spacing: 0) {
                weekHeader
                ForEach(hours, id: \.self) { hour in
                    weekHourRow(hour)
                }
            }
        }
        .background(DesignTokens.background)
    }

    private var weekDays: [Date] {
        guard let weekStart = calendar.dateInterval(of: .weekOfYear, for: viewModel.selectedDate)?.start else {
            return []
        }
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: weekStart) }
    }

    private var weekHeader: some View {
        HStack(spacing: 0) {
            Color.clear.frame(width: 48)

            ForEach(weekDays, id: \.self) { date in
                VStack(spacing: 4) {
                    Text(dayAbbrev(date))
                        .font(DesignTokens.mono(10))
                        .foregroundStyle(DesignTokens.textSecondary)
                    Text(String(calendar.component(.day, from: date)))
                        .font(DesignTokens.mono(14))
                        .foregroundStyle(
                            calendar.isDateInToday(date)
                                ? DesignTokens.accent
                                : DesignTokens.textPrimary
                        )
                }
                .frame(width: 100)
            }
        }
        .padding(.vertical, 16)
        .padding(.horizontal, 16)
    }

    private func weekHourRow(_ hour: Int) -> some View {
        HStack(spacing: 0) {
            Text(String(format: "%02d", hour))
                .font(DesignTokens.mono(10))
                .foregroundStyle(DesignTokens.textSecondary)
                .frame(width: 48)

            ForEach(weekDays, id: \.self) { date in
                let events = events(for: date, hour: hour)
                VStack(spacing: 2) {
                    ForEach(events) { event in
                        Text(event.title.isEmpty ? "·" : event.title)
                            .font(DesignTokens.mono(9))
                            .foregroundStyle(DesignTokens.textPrimary)
                            .lineLimit(1)
                            .padding(4)
                            .frame(maxWidth: .infinity)
                            .background(DesignTokens.selectedBackground)
                            .onTapGesture { viewModel.editEvent(event) }
                    }
                }
                .frame(width: 100, height: 40)
                .overlay(Rectangle().stroke(DesignTokens.border, lineWidth: 0.5))
            }
        }
    }

    private func events(for date: Date, hour: Int) -> [CalendarEvent] {
        viewModel.eventManager.events(on: date).filter {
            calendar.component(.hour, from: $0.startDate) == hour
        }
    }

    private func dayAbbrev(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter.string(from: date).uppercased()
    }
}
