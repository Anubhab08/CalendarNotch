import SwiftUI

struct HeroDateView: View {
    let date: Date

    private var dayNumber: String {
        String(Calendar.current.component(.day, from: date))
    }

    var body: some View {
        Text(dayNumber)
            .font(DesignTokens.mono(200, weight: .ultraLight))
            .foregroundStyle(DesignTokens.textPrimary)
            .tracking(-10)
            .minimumScaleFactor(0.5)
            .lineLimit(1)
            .frame(maxWidth: .infinity)
    }
}

struct ExpandedNotchHeaderView: View {
    let date: Date

    private var monthName: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM"
        return formatter.string(from: date).uppercased()
    }

    private var year: String {
        String(Calendar.current.component(.year, from: date))
    }

    var body: some View {
        HStack {
            Text(monthName)
                .font(DesignTokens.mono(13))
                .foregroundStyle(DesignTokens.textPrimary)
            Spacer()
            Text(year)
                .font(DesignTokens.mono(13))
                .foregroundStyle(DesignTokens.textSecondary)
        }
        .padding(.horizontal, 24)
    }
}
