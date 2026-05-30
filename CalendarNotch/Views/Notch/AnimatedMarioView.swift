import AppKit
import SwiftUI

struct AnimatedMarioView: View {
    let size: CGFloat
    var flipped: Bool = false
    /// Zooms into wide GIF frames so Mario fills the box.
    var cropScale: CGFloat = 2.8

    var body: some View {
        Group {
            if Bundle.main.url(forResource: "mario-run", withExtension: "gif") != nil {
                AnimatedMarioGIFRepresentable(size: size, cropScale: cropScale)
            } else {
                MarioPlaceholderView()
            }
        }
        .frame(width: size, height: size)
        .clipped()
        .scaleEffect(x: flipped ? -1 : 1, y: 1)
    }
}

private struct AnimatedMarioGIFRepresentable: NSViewRepresentable {
    let size: CGFloat
    let cropScale: CGFloat

    func makeNSView(context: Context) -> MarioGIFContainerView {
        let container = MarioGIFContainerView(size: size, cropScale: cropScale)
        loadGIF(into: container.imageView)
        return container
    }

    func updateNSView(_ container: MarioGIFContainerView, context: Context) {
        container.updateSize(size, cropScale: cropScale)
        if container.imageView.image == nil {
            loadGIF(into: container.imageView)
        }
        if !container.imageView.animates {
            container.imageView.animates = true
        }
    }

    func sizeThatFits(_ proposal: ProposedViewSize, nsView: MarioGIFContainerView, context: Context) -> CGSize? {
        CGSize(width: size, height: size)
    }

    private func loadGIF(into imageView: NSImageView) {
        guard let url = Bundle.main.url(forResource: "mario-run", withExtension: "gif"),
              let image = NSImage(contentsOf: url) else { return }
        imageView.image = image
        imageView.animates = true
    }
}

private final class MarioGIFContainerView: NSView {
    let imageView = NSImageView()

    private var fixedSize: CGFloat
    private var cropScale: CGFloat

    init(size: CGFloat, cropScale: CGFloat) {
        fixedSize = size
        self.cropScale = cropScale
        super.init(frame: NSRect(x: 0, y: 0, width: size, height: size))
        wantsLayer = true
        layer?.masksToBounds = true

        imageView.frame = expandedImageFrame()
        imageView.imageScaling = .scaleProportionallyUpOrDown
        imageView.imageAlignment = .alignCenter
        imageView.animates = true
        addSubview(imageView)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override var intrinsicContentSize: NSSize {
        NSSize(width: fixedSize, height: fixedSize)
    }

    func updateSize(_ size: CGFloat, cropScale: CGFloat) {
        fixedSize = size
        self.cropScale = cropScale
        frame.size = NSSize(width: size, height: size)
        imageView.frame = expandedImageFrame()
        invalidateIntrinsicContentSize()
    }

    private func expandedImageFrame() -> NSRect {
        let side = fixedSize * cropScale
        let origin = (fixedSize - side) / 2
        return NSRect(x: origin, y: origin, width: side, height: side)
    }

    override func layout() {
        super.layout()
        imageView.frame = expandedImageFrame()
    }
}

private struct MarioPlaceholderView: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .fill(DesignTokens.accent.opacity(0.85))
            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .strokeBorder(Color.white.opacity(0.2), lineWidth: 1)
        }
    }
}
