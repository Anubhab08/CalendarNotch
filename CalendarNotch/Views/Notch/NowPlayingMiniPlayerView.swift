import SwiftUI

struct NowPlayingMiniPlayerView: View {
    @ObservedObject var nowPlaying: NowPlayingService

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Circle()
                    .fill(nowPlaying.state.isPlaying ? DesignTokens.accent : DesignTokens.textMuted)
                    .frame(width: 6, height: 6)
                Text(nowPlaying.state.sourceLabel)
                    .font(DesignTokens.geistMono(9, weight: .medium))
                    .foregroundStyle(DesignTokens.accent)
                    .tracking(1.2)
            }

            artwork

            VStack(alignment: .leading, spacing: 3) {
                MarqueeText(
                    text: nowPlaying.state.title,
                    font: DesignTokens.geistMono(11, weight: .medium),
                    color: DesignTokens.textPrimary
                )

                MarqueeText(
                    text: nowPlaying.state.artist,
                    font: DesignTokens.geistMono(10),
                    color: DesignTokens.textSecondary
                )
            }

            if nowPlaying.state.hasActiveSession {
                HStack(spacing: 14) {
                    transportButton(icon: "backward.fill", action: nowPlaying.previousTrack)
                    transportButton(
                        icon: nowPlaying.state.isPlaying ? "pause.fill" : "play.fill",
                        action: nowPlaying.togglePlayPause,
                        prominent: true
                    )
                    transportButton(icon: "forward.fill", action: nowPlaying.nextTrack)
                }
                .frame(maxWidth: .infinity)
            } else {
                Text("Play something on your Mac")
                    .font(DesignTokens.geistMono(10))
                    .foregroundStyle(DesignTokens.textMuted)
            }

            Spacer(minLength: 0)
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(DesignTokens.surface.opacity(0.6))
        .overlay(alignment: .trailing) {
            Rectangle()
                .fill(DesignTokens.border)
                .frame(width: 1)
        }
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
        .frame(width: 96, height: 96)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .strokeBorder(DesignTokens.border, lineWidth: 1)
        }
        .shadow(color: .black.opacity(0.35), radius: 8, y: 4)
    }

    private var artworkPlaceholder: some View {
        ZStack {
            DesignTokens.hoverBackground
            Image(systemName: "music.note")
                .font(.system(size: 24, weight: .light))
                .foregroundStyle(DesignTokens.textMuted)
        }
    }

    private func transportButton(icon: String, action: @escaping () -> Void, prominent: Bool = false) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: prominent ? 13 : 11, weight: .semibold))
                .foregroundStyle(prominent ? DesignTokens.accent : DesignTokens.textSecondary)
                .frame(width: 28, height: 28)
                .background(prominent ? DesignTokens.selectedBackground : .clear)
                .clipShape(Circle())
                .overlay {
                    if prominent {
                        Circle().strokeBorder(DesignTokens.accent.opacity(0.35), lineWidth: 1)
                    }
                }
        }
        .buttonStyle(.plain)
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
                        .background(widthReader)
                        .onAppear { containerWidth = geometry.size.width }
                }
            }
            .frame(width: geometry.size.width, alignment: .leading)
            .clipped()
        }
        .frame(height: 14)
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
