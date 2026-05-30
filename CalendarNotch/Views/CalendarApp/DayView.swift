import SwiftUI

struct DayView: View {
    @ObservedObject var viewModel: CalendarViewModel

    private let hours = Array(0..<24)
    private let calendar = Calendar.current

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                dayHeader

                ForEach(hours, id: \.self) { hour in
                    hourRow(hour)
                }
            }
            .padding(24)
        }
        .background(DesignTokens.background)
    }

    private var dayHeader: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(dayTitle)
                .font(DesignTokens.mono(24, weight: .light))
                .foregroundStyle(DesignTokens.textPrimary)
            Text(weekdayTitle)
                .font(DesignTokens.mono(12))
                .foregroundStyle(DesignTokens.textSecondary)
                .textCase(.uppercase)
        }
        .padding(.bottom, 24)
    }

    private func hourRow(_ hour: Int) -> some View {
        let events = eventsForHour(hour)

        return HStack(alignment: .top, spacing: 16) {
            Text(hourLabel(hour))
                .font(DesignTokens.mono(11))
                .foregroundStyle(DesignTokens.textSecondary)
                .frame(width: 48, alignment: .trailing)

            Rectangle()
                .fill(DesignTokens.border)
                .frame(height: 1)
                .padding(.top, 8)

            VStack(alignment: .leading, spacing: 4) {
                ForEach(events) { event in
                    EventBlockView(event: event) {
                        viewModel.editEvent(event)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(minHeight: 48)
    }

    private func eventsForHour(_ hour: Int) -> [CalendarEvent] {
        viewModel.eventManager.events(on: viewModel.selectedDate).filter { event in
            calendar.component(.hour, from: event.startDate) == hour
        }
    }

    private func hourLabel(_ hour: Int) -> String {
        String(format: "%02d:00", hour)
    }

    private var dayTitle: String {
        String(calendar.component(.day, from: viewModel.selectedDate))
    }

    private var weekdayTitle: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMMM yyyy"
        return formatter.string(from: viewModel.selectedDate)
    }
}

struct EventBlockView: View {
    let event: CalendarEvent
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 2) {
                Text(event.title.isEmpty ? "Untitled" : event.title)
                    .font(DesignTokens.mono(12))
                    .foregroundStyle(DesignTokens.textPrimary)
                Text(timeRange)
                    .font(DesignTokens.mono(10))
                    .foregroundStyle(DesignTokens.textSecondary)
            }
            .padding(8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(DesignTokens.selectedBackground)
            .overlay(
                RoundedRectangle(cornerRadius: 2)
                    .stroke(DesignTokens.accent.opacity(0.5), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    private var timeRange: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return "\(formatter.string(from: event.startDate)) – \(formatter.string(from: event.endDate))"
    }
}
