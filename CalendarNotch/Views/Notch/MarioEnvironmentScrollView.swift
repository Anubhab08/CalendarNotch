import SwiftUI

enum EnvironmentLayout {
    case strip
    case fullPanel
}

/// Side-scrolling Mario level backdrop.
struct MarioEnvironmentScrollView: View {
    var layout: EnvironmentLayout = .strip
    var height: CGFloat = DesignTokens.focusEnvironmentStripHeight
    var isAnimating: Bool = true
    var scrollDuration: TimeInterval = 6
    var imageName: String?

    private let stripZoomScale: CGFloat = 2.4
    private let stripVerticalFocus: CGFloat = 0.72

    var body: some View {
        GeometryReader { geometry in
            let tileWidth = tileWidth(for: geometry.size)
            let tileHeight = tileHeight(for: geometry.size)

            TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
                let elapsed = timeline.date.timeIntervalSinceReferenceDate
                let progress = isAnimating
                    ? elapsed.truncatingRemainder(dividingBy: scrollDuration) / scrollDuration
                    : 0
                let offsetX = -progress * tileWidth

                HStack(spacing: 0) {
                    environmentTile(width: tileWidth, height: tileHeight)
                    environmentTile(width: tileWidth, height: tileHeight)
                }
                .offset(x: offsetX)
            }
        }
        .modifier(EnvironmentFrameModifier(layout: layout, height: height))
        .clipped()
    }

    @ViewBuilder
    private func environmentTile(width: CGFloat, height: CGFloat) -> some View {
        if let image = environmentImage {
            switch layout {
            case .fullPanel:
                Image(nsImage: image)
                    .resizable()
                    .interpolation(.none)
                    .scaledToFill()
                    .frame(width: width, height: height)
                    .clipped()
            case .strip:
                Image(nsImage: image)
                    .resizable()
                    .interpolation(.none)
                    .scaledToFill()
                    .frame(width: width, height: height * stripZoomScale)
                    .offset(y: height * (stripVerticalFocus - 1))
                    .frame(width: width, height: height, alignment: .bottom)
                    .clipped()
            }
        } else {
            LinearGradient(
                colors: [Color(hex: "#5C94FC"), Color(hex: "#C84C0C")],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(width: width, height: height)
        }
    }

    private func tileWidth(for size: CGSize) -> CGFloat {
        switch layout {
        case .strip:
            return size.width * stripZoomScale
        case .fullPanel:
            return size.width
        }
    }

    private func tileHeight(for size: CGSize) -> CGFloat {
        switch layout {
        case .strip:
            return height
        case .fullPanel:
            return size.height
        }
    }

    private var resolvedImageName: String {
        if let imageName { return imageName }
        switch layout {
        case .fullPanel:
            if Bundle.main.url(forResource: "mario-environment-expanded", withExtension: "png") != nil {
                return "mario-environment-expanded"
            }
            return "mario-environment"
        case .strip:
            return "mario-environment"
        }
    }

    private var environmentImage: NSImage? {
        let name = resolvedImageName
        guard let url = Bundle.main.url(forResource: name, withExtension: "png")
            ?? Bundle.main.url(forResource: name, withExtension: "jpg") else {
            return nil
        }
        return NSImage(contentsOf: url)
    }
}

private struct EnvironmentFrameModifier: ViewModifier {
    let layout: EnvironmentLayout
    let height: CGFloat

    func body(content: Content) -> some View {
        switch layout {
        case .strip:
            content.frame(height: height)
        case .fullPanel:
            content.frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}
