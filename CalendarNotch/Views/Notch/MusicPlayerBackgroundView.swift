import SwiftUI

struct MusicPlayerBackgroundView: View {
    var dotSpacing: CGFloat = 8
    var dotSize: CGFloat = 1.1

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    DesignTokens.musicPlayerGradientTop,
                    DesignTokens.musicPlayerGradientBottom,
                    DesignTokens.background.opacity(0.9)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Canvas { context, size in
                let cols = Int(size.width / dotSpacing) + 1
                let rows = Int(size.height / dotSpacing) + 1

                for row in 0..<rows {
                    for col in 0..<cols {
                        let x = CGFloat(col) * dotSpacing + dotSpacing * 0.5
                        let y = CGFloat(row) * dotSpacing + dotSpacing * 0.5
                        let rect = CGRect(
                            x: x - dotSize * 0.5,
                            y: y - dotSize * 0.5,
                            width: dotSize,
                            height: dotSize
                        )
                        let noise = (x * 0.17 + y * 0.23).truncatingRemainder(dividingBy: 1)
                        let opacity = 0.04 + noise * 0.06
                        context.fill(
                            Path(ellipseIn: rect),
                            with: .color(DesignTokens.accent.opacity(opacity))
                        )
                    }
                }
            }
        }
        .allowsHitTesting(false)
    }
}
