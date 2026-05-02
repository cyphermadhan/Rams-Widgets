import WidgetKit
import SwiftUI

struct ClockProvider: TimelineProvider {
    func placeholder(in context: Context) -> ClockEntry {
        ClockEntry(date: Date())
    }

    func getSnapshot(in context: Context, completion: @escaping (ClockEntry) -> Void) {
        completion(ClockEntry(date: Date()))
    }

    /// Generate one entry per second for the next 60 seconds,
    /// so the second hand animates without burning the refresh budget.
    func getTimeline(in context: Context, completion: @escaping (Timeline<ClockEntry>) -> Void) {
        let now = Date()
        // Snap to the start of the current second
        let startOfSecond = Calendar.current.date(
            bySetting: .nanosecond, value: 0, of: now
        ) ?? now

        let entries = (0..<60).map { i in
            ClockEntry(date: startOfSecond.addingTimeInterval(Double(i)))
        }

        let refreshAt = startOfSecond.addingTimeInterval(60)
        completion(Timeline(entries: entries, policy: .after(refreshAt)))
    }
}

struct ClockWidget: Widget {
    let kind = "ClockWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: ClockProvider()) { entry in
            ClockWidgetView(entry: entry)
                .containerBackground(Color.white, for: .widget)
        }
        .configurationDisplayName("Rams Clock")
        .description("Analog clock in Dieter Rams style.")
        .supportedFamilies([
            .systemSmall,
            .accessoryCircular,
            .accessoryRectangular
        ])
    }
}
