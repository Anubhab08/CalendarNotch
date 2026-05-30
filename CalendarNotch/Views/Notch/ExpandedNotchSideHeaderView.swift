import SwiftUI

struct ExpandedNotchSideHeaderView: View {
    let selectedDate: Date
    let displayMonth: Date

    private var dayNumber: String {
        String(Calendar.current.component(.day, from: selectedDate))
    }

    private var monthName: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM"
        return formatter.string(from: displayMonth).uppercased()
    }

    private var yearString: String {
        String(Calendar.current.component(.year, from: displayMonth))
    }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text(dayNumber)
                .font(DesignTokens.geistPixel(52))
                .foregroundStyle(DesignTokens.textPrimary)
                .minimumScaleFactor(0.6)
                .lineLimit(1)
                .padding(.top, DesignTokens.notchContentTopInset)

            Spacer(minLength: 8)

            VStack(alignment: .trailing, spacing: 2) {
                Text(monthName)
                    .font(DesignTokens.geistMono(11, weight: .medium))
                    .foregroundStyle(DesignTokens.textPrimary)
                    .tracking(0.5)
                    .padding(.top, DesignTokens.notchContentTopInset + 4)

                Spacer(minLength: 0)

                Text(yearString)
                    .font(DesignTokens.geistMono(11))
                    .foregroundStyle(DesignTokens.accent.opacity(0.85))
            }
            .frame(height: DesignTokens.expandedHeaderHeight)
        }
        .padding(.horizontal, 16)
        .frame(height: DesignTokens.expandedHeaderHeight + DesignTokens.notchContentTopInset)
    }
}
