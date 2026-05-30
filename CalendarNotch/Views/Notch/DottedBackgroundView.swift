import SwiftUI

struct DottedBackgroundView: View {
    var dotSpacing: CGFloat = 10
    var dotSize: CGFloat = 1.2

    var body: some View {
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
                    context.fill(Path(ellipseIn: rect), with: .color(DesignTokens.dotColor))
                }
            }
        }
        .allowsHitTesting(false)
    }
}
