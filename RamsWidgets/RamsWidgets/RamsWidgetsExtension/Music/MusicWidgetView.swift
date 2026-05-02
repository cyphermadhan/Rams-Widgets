import SwiftUI
import WidgetKit
import AppIntents
#if canImport(UIKit)
import UIKit
#endif

struct MusicWidgetView: View {
    let entry: MusicEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        switch family {
        case .systemMedium:
            MusicMediumView(entry: entry)
        default:
            MusicSmallView(entry: entry)
        }
    }
}

// MARK: - systemSmall

struct MusicSmallView: View {
    let entry: MusicEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Album art (top ~60%)
            ArtworkView(image: entry.artworkImage)
                .aspectRatio(1, contentMode: .fit)
                .clipShape(RoundedRectangle(cornerRadius: 4))
                .overlay(
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(Color.ramsMetal, lineWidth: 0.5)
                )

            Spacer(minLength: 6)

            // Track info
            Text(entry.trackTitle)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(.ramsCharcoal)
                .lineLimit(1)

            Text(entry.trackArtist)
                .font(.system(size: 10))
                .foregroundColor(.ramsWarmGrey)
                .lineLimit(1)
        }
        .padding(10)
    }
}

// MARK: - systemMedium

struct MusicMediumView: View {
    let entry: MusicEntry

    var body: some View {
        HStack(spacing: 0) {
            // Album art square, left column
            ArtworkView(image: entry.artworkImage)
                .aspectRatio(1, contentMode: .fit)
                .clipShape(RoundedRectangle(cornerRadius: 4))
                .overlay(
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(Color.ramsMetal, lineWidth: 0.5)
                )
                .padding(10)

            // Hairline divider
            Rectangle()
                .fill(Color.ramsMetal)
                .frame(width: 0.5)
                .padding(.vertical, 12)

            // Track info + controls
            VStack(alignment: .leading, spacing: 10) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(entry.trackTitle)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.ramsCharcoal)
                        .lineLimit(1)

                    Text(entry.trackArtist)
                        .font(.system(size: 11))
                        .foregroundColor(.ramsWarmGrey)
                        .lineLimit(1)
                }

                // Playback controls (AppIntent buttons — iOS 17+)
                HStack(spacing: 18) {
                    Button(intent: SkipPrevIntent()) {
                        Image(systemName: "backward.fill")
                            .font(.system(size: 14))
                            .foregroundColor(.ramsCharcoal)
                    }
                    .buttonStyle(.plain)

                    Button(intent: PlayPauseIntent()) {
                        Image(systemName: entry.isPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: 16))
                            .foregroundColor(.ramsOrange)
                    }
                    .buttonStyle(.plain)

                    Button(intent: SkipNextIntent()) {
                        Image(systemName: "forward.fill")
                            .font(.system(size: 14))
                            .foregroundColor(.ramsCharcoal)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

// MARK: - Artwork placeholder (Braun-inspired geometric fallback)

struct ArtworkView: View {
    let image: UIImage?

    var body: some View {
        if let image {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
        } else {
            ZStack {
                Color(red: 0.93, green: 0.91, blue: 0.88)  // ramsIvory-ish
                VStack(spacing: 4) {
                    Rectangle()
                        .fill(Color.ramsOrange)
                        .frame(height: 3)
                    Rectangle()
                        .fill(Color.ramsMetal)
                        .frame(height: 1)
                    Rectangle()
                        .fill(Color.ramsCharcoal)
                        .frame(height: 2)
                }
                .padding(.horizontal, 12)
            }
        }
    }
}
