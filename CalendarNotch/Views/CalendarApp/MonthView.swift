import SwiftUI

struct MonthView: View {
    @ObservedObject var viewModel: CalendarViewModel

    var body: some View {
        ZStack(alignment: .topTrailing) {
            NativeMonthCalendarView(selection: $viewModel.selectedDate)
                .padding(24)
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            eventIndicators
                .padding(32)
        }
        .background(DesignTokens.background)
    }

    private var eventIndicators: some View {
        let count = viewModel.eventManager.events(on: viewModel.selectedDate).count
        return Group {
            if count > 0 {
                Text("\(count) EVENT\(count == 1 ? "" : "S")")
                    .font(DesignTokens.mono(10))
                    .foregroundStyle(DesignTokens.accent)
            }
        }
    }
}
