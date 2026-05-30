import SwiftUI

struct NowPlayingMiniPlayerView: View {
    @ObservedObject var nowPlaying: NowPlayingService

    var body: some View {
        VStack(spacing: 8) {
            artwork

            sourcePill

            MarqueeText(
                text: nowPlaying.state.title,
                font: DesignTokens.geistMono(11, weight: .medium),
                color: DesignTokens.textPrimary
            )
            .frame(maxWidth: .infinity)

            MarqueeText(
                text: nowPlaying.state.artist,
                font: DesignTokens.geistMono(9),
                color: DesignTokens.textSecondary
            )
            .frame(maxWidth: .infinity)

            if nowPlaying.state.hasActiveSession {
                HStack(spacing: 12) {
                    transportButton(icon: "backward.fill", action: nowPlaying.previousTrack)
                    transportButton(
                        icon: nowPlaying.state.isPlaying ? "pause.fill" : "play.fill",
                        action: nowPlaying.togglePlayPause,
                        prominent: true
                    )
                    transportButton(icon: "forward.fill", action: nowPlaying.nextTrack)
                }
                .padding(.top, 2)
            } else {
                Text("Play something on your Mac")
                    .font(DesignTokens.geistMono(8))
                    .foregroundStyle(DesignTokens.textMuted)
                    .multilineTextAlignment(.center)
                    .padding(.top, 2)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, DesignTokens.panelPadding)
        .frame(maxWidth: .infinity, alignment: .top)
        .background {
            MusicPlayerBackgroundView()
        }
    }

    private var sourcePill: some View {
        HStack(spacing: 5) {
            Circle()
                .fill(nowPlaying.state.isPlaying ? DesignTokens.accent : DesignTokens.textMuted)
                .frame(width: 5, height: 5)
            Text(nowPlaying.state.sourceLabel)
                .font(DesignTokens.geistMono(8, weight: .medium))
                .foregroundStyle(DesignTokens.accent.opacity(0.95))
                .tracking(0.8)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 3)
        .background(DesignTokens.background.opacity(0.35))
        .clipShape(Capsule())
        .animation(NotchAnimations.livePulse, value: nowPlaying.state.isPlaying)
    }

    @ViewBuilder
    private var artwork: some View {
        Group {
            if let image = nowPlaying.state.artwork {
                Image(nsImage: image)
                    .resizable()
                    .scaledToFill()
            } else if let url = nowPlaying.state.artworkURL {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().scaledToFill()
                    default:
                        artworkPlaceholder
                    }
                }
            } else {
                artworkPlaceholder
            }
        }
        .frame(width: DesignTokens.musicArtSize, height: DesignTokens.musicArtSize)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .strokeBorder(DesignTokens.accent.opacity(0.25), lineWidth: 1)
        }
        .shadow(color: DesignTokens.accent.opacity(0.15), radius: 8, y: 4)
    }

    private var artworkPlaceholder: some View {
        ZStack {
            DesignTokens.hoverBackground
            Image(systemName: "play.rectangle.fill")
                .font(.system(size: 22, weight: .light))
                .foregroundStyle(DesignTokens.textMuted)
        }
    }

    private func transportButton(icon: String, action: @escaping () -> Void, prominent: Bool = false) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: prominent ? 12 : 10, weight: .semibold))
                .foregroundStyle(prominent ? DesignTokens.accent : DesignTokens.textSecondary)
                .frame(width: 28, height: 28)
                .background(prominent ? DesignTokens.background.opacity(0.45) : .clear)
                .clipShape(Circle())
                .contentTransition(.symbolEffect(.replace))
        }
        .buttonStyle(NotchBouncyButtonStyle())
    }
}

struct MarqueeText: View {
    let text: String
    let font: Font
    let color: Color

    @State private var animate = false
    @State private var textWidth: CGFloat = 0
    @State private var containerWidth: CGFloat = 0

    private var needsScroll: Bool {
        textWidth > containerWidth && containerWidth > 0
    }

    var body: some View {
        GeometryReader { geometry in
            Group {
                if needsScroll {
                    HStack(spacing: 24) {
                        Text(text)
                            .font(font)
                            .foregroundStyle(color)
                            .fixedSize()
                            .background(widthReader)
                        Text(text)
                            .font(font)
                            .foregroundStyle(color)
                            .fixedSize()
                    }
                    .offset(x: animate ? -(textWidth + 24) : 0)
                    .animation(
                        .linear(duration: Double(textWidth) / 28)
                            .repeatForever(autoreverses: false),
                        value: animate
                    )
                    .onAppear {
                        containerWidth = geometry.size.width
                        animate = true
                    }
                } else {
                    Text(text)
                        .font(font)
                        .foregroundStyle(color)
                        .lineLimit(1)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .background(widthReader)
                        .onAppear { containerWidth = geometry.size.width }
                }
            }
            .frame(width: geometry.size.width, alignment: .center)
            .clipped()
        }
        .frame(height: 13)
    }

    private var widthReader: some View {
        GeometryReader { textGeometry in
            Color.clear.onAppear {
                textWidth = textGeometry.size.width
            }
            .onChange(of: text) { _, _ in
                textWidth = textGeometry.size.width
            }
        }
    }
}
