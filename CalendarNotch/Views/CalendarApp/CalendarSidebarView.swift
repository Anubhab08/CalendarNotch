import SwiftUI

struct CalendarSidebarView: View {
    @ObservedObject var viewModel: CalendarViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            ForEach(CalendarViewMode.allCases) { mode in
                Button {
                    viewModel.viewMode = mode
                } label: {
                    HStack {
                        Text(mode.label.uppercased())
                            .font(DesignTokens.mono(12))
                            .foregroundStyle(
                                viewModel.viewMode == mode
                                    ? DesignTokens.textPrimary
                                    : DesignTokens.textSecondary
                            )
                        Spacer()
                        Text(mode.shortcut)
                            .font(DesignTokens.mono(10))
                            .foregroundStyle(DesignTokens.textSecondary.opacity(0.6))
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(
                        viewModel.viewMode == mode
                            ? DesignTokens.selectedBackground
                            : Color.clear
                    )
                    .overlay(
                        Rectangle()
                            .stroke(
                                viewModel.viewMode == mode ? DesignTokens.accent : Color.clear,
                                lineWidth: 1
                            )
                    )
                }
                .buttonStyle(.plain)
            }

            Spacer()

            VStack(alignment: .leading, spacing: 8) {
                Text("SELECTED")
                    .font(DesignTokens.mono(9))
                    .foregroundStyle(DesignTokens.textSecondary)
                Text(formattedSelectedDate)
                    .font(DesignTokens.mono(13))
                    .foregroundStyle(DesignTokens.textPrimary)
            }
            .padding(16)
        }
        .padding(.top, 16)
        .background(DesignTokens.surface)
    }

    private var formattedSelectedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd.MM.yyyy"
        return formatter.string(from: viewModel.selectedDate)
    }
}
