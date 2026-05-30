import SwiftUI

struct CalendarNavigationView: View {
    let onPrevious: () -> Void
    let onNext: () -> Void

    var body: some View {
        HStack {
            Button(action: onPrevious) {
                Text("[ PREV ]")
                    .font(DesignTokens.geistMono(10, weight: .medium))
                    .foregroundStyle(DesignTokens.textSecondary)
            }
            .buttonStyle(.plain)

            Spacer()

            Button(action: onNext) {
                Text("[ NEXT ]")
                    .font(DesignTokens.geistMono(10, weight: .medium))
                    .foregroundStyle(DesignTokens.textSecondary)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
    }
}
