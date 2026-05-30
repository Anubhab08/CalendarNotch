import SwiftUI

struct ExpandedNotchHeaderBand: View {
    let selectedDate: Date
    let onCollapse: () -> Void

    private var dayNumber: String {
        String(Calendar.current.component(.day, from: selectedDate))
    }

    var body: some View {
        HStack(alignment: .center, spacing: DesignTokens.rowGap) {
            Text(dayNumber)
                .font(DesignTokens.geistPixel(28))
                .foregroundStyle(DesignTokens.textPrimary)
                .lineLimit(1)

            Spacer(minLength: 0)

            Text("TAP TO CLOSE")
                .font(DesignTokens.geistMono(8))
                .foregroundStyle(DesignTokens.textMuted)
        }
        .padding(.horizontal, DesignTokens.panelPadding)
        .frame(height: DesignTokens.expandedHeaderBandHeight, alignment: .center)
        .contentShape(Rectangle())
        .onTapGesture(perform: onCollapse)
    }
}
