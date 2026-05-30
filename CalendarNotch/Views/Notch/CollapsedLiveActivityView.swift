import SwiftUI

struct CollapsedLiveActivityView: View {
    let state: NowPlayingState
    let dayNumber: String
    let monthAbbrev: String

    @State private var glowPulse = false

    var body: some View {
        VStack(spacing: 2) {
            ZStack {
                if state.hasActiveSession {
                    HStack(spacing: 0) {
                        flankingArtwork
                        Spacer(minLength: 0)
                        flankingArtwork
                    }
                    .padding(.horizontal, 4)
                }

                HStack(spacing: 8) {
                    Text(dayNumber)
                        .font(DesignTokens.geistMono(14, weight: .medium))
                        .foregroundStyle(DesignTokens.textPrimary)

                    if state.isPlaying {
                        equalizerBars
                    }

                    Spacer(minLength: 4)

                    Text(monthAbbrev)
                        .font(DesignTokens.geistMono(11))
                        .foregroundStyle(DesignTokens.accent.opacity(0.9))
                }
                .padding(.horizontal, 12)
            }

            if state.isPlaying, state.hasActiveSession {
                MarqueeText(
                    text: state.title,
                    font: DesignTokens.geistMono(8),
                    color: DesignTokens.textMuted
                )
                .padding(.horizontal, 14)
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.bottom, DesignTokens.collapsedContentBottomInset)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        .onAppear { glowPulse = state.isPlaying }
        .onChange(of: state.isPlaying) { _, playing in
            glowPulse = playing
        }
    }

    private var flankingArtwork: some View {
        artworkImage
            .frame(width: DesignTokens.liveActivityArtSize, height: DesignTokens.liveActivityArtSize)
            .clipShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 5, style: .continuous)
                    .strokeBorder(DesignTokens.border.opacity(0.8), lineWidth: 0.5)
            }
            .shadow(color: DesignTokens.accent.opacity(state.isPlaying && glowPulse ? 0.35 : 0), radius: 6)
            .opacity(state.isPlaying ? 1 : 0.75)
    }

    @ViewBuilder
    private var artworkImage: some View {
        if let image = state.artwork {
            Image(nsImage: image)
                .resizable()
                .scaledToFill()
        } else if let url = state.artworkURL {
            AsyncImage(url: url) { phase in
                if case .success(let image) = phase {
                    image.resizable().scaledToFill()
                } else {
                    artworkPlaceholder
                }
            }
        } else {
            artworkPlaceholder
        }
    }

    private var artworkPlaceholder: some View {
        ZStack {
            DesignTokens.surface
            Image(systemName: "music.note")
                .font(.system(size: 8, weight: .light))
                .foregroundStyle(DesignTokens.textMuted)
        }
    }

    private var equalizerBars: some View {
        HStack(spacing: 2) {
            ForEach(0..<3, id: \.self) { index in
                RoundedRectangle(cornerRadius: 1, style: .continuous)
                    .fill(DesignTokens.accent)
                    .frame(width: 2, height: glowPulse ? 10 : 4)
                    .animation(
                        .easeInOut(duration: 0.45)
                            .repeatForever(autoreverses: true)
                            .delay(Double(index) * 0.12),
                        value: glowPulse
                    )
            }
        }
        .frame(width: 14, height: 12)
        .onAppear { glowPulse = true }
    }
}
