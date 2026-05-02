import WidgetKit
import SwiftUI

struct VolumeProvider: TimelineProvider {
    func placeholder(in context: Context) -> VolumeEntry {
        VolumeEntry(date: Date(), volume: 0.6)
    }

    func getSnapshot(in context: Context, completion: @escaping (VolumeEntry) -> Void) {
        let vol = context.isPreview ? 0.6 : SharedDefaults.volumeLevel
        completion(VolumeEntry(date: Date(), volume: vol))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<VolumeEntry>) -> Void) {
        let vol = SharedDefaults.volumeLevel
        let entry = VolumeEntry(date: Date(), volume: vol)
        let refresh = Date().addingTimeInterval(60)  // re-check each minute
        completion(Timeline(entries: [entry], policy: .after(refresh)))
    }
}

struct VolumeWidget: Widget {
    let kind = "VolumeWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: VolumeProvider()) { entry in
            VolumeWidgetView(entry: entry)
                .containerBackground(Color.white, for: .widget)
                .widgetURL(URL(string: "ramswidgets://volume"))
        }
        .configurationDisplayName("Rams Volume")
        .description("Volume level in Dieter Rams style. Tap to control.")
        .supportedFamilies([.systemSmall, .accessoryCircular])
    }
}
