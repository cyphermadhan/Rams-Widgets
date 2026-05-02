import WidgetKit
import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct MusicProvider: TimelineProvider {
    func placeholder(in context: Context) -> MusicEntry {
        .placeholder
    }

    func getSnapshot(in context: Context, completion: @escaping (MusicEntry) -> Void) {
        completion(context.isPreview ? .placeholder : currentEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<MusicEntry>) -> Void) {
        let entry = currentEntry()
        let refresh = Date().addingTimeInterval(5 * 60)  // re-check every 5 min
        completion(Timeline(entries: [entry], policy: .after(refresh)))
    }

    private func currentEntry() -> MusicEntry {
        let title   = SharedDefaults.trackTitle
        let artist  = SharedDefaults.trackArtist
        let playing = SharedDefaults.isPlaying
        var image: UIImage? = nil
        if let data = SharedDefaults.artworkData {
            image = UIImage(data: data)
        }
        return MusicEntry(date: Date(), trackTitle: title, trackArtist: artist,
                          artworkImage: image, isPlaying: playing)
    }
}

struct MusicWidget: Widget {
    let kind = "MusicWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: MusicProvider()) { entry in
            MusicWidgetView(entry: entry)
                .containerBackground(Color.ramsIvory, for: .widget)
        }
        .configurationDisplayName("Rams Music")
        .description("Now Playing in Dieter Rams style.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
