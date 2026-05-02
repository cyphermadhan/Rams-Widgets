import WidgetKit
import SwiftUI
import AppIntents

// MARK: - User-configurable style

enum ClockSecondHandStyle: String, AppEnum {
    case ticking  = "ticking"
    case none     = "none"
    case sweep    = "sweep"

    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Second Hand"
    static var caseDisplayRepresentations: [ClockSecondHandStyle: DisplayRepresentation] = [
        .ticking: "Quartz  —  classic tick",
        .none:    "Hidden  —  hands only",
        .sweep:   "Sweep  —  smooth motion"
    ]
}

struct ClockConfigIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Clock Style"
    static var description = IntentDescription("Choose how the seconds are shown.")

    @Parameter(title: "Second Hand", default: .ticking)
    var style: ClockSecondHandStyle
}

// MARK: - Timeline provider

struct ClockProvider: AppIntentTimelineProvider {
    typealias Entry  = ClockEntry
    typealias Intent = ClockConfigIntent

    func placeholder(in context: Context) -> ClockEntry {
        ClockEntry(date: Date(), style: .ticking)
    }

    func snapshot(for config: ClockConfigIntent, in context: Context) async -> ClockEntry {
        ClockEntry(date: Date(), style: config.style)
    }

    func timeline(for config: ClockConfigIntent, in context: Context) async -> Timeline<ClockEntry> {
        let now   = Date()
        let start = Calendar.current.date(bySetting: .nanosecond, value: 0, of: now) ?? now

        // Only generate per-second entries when the second hand is visible
        let entries: [ClockEntry]
        let refreshAt: Date

        if config.style == .ticking || config.style == .sweep {
            // Per-second entries for both quartz tick and smooth sweep.
            // Start from second 0 of current minute to avoid the "jump to second 2" gap.
            var comps = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: now)
            comps.second = 0
            let minuteStart = Calendar.current.date(from: comps) ?? now
            entries   = (0..<120).map { i in ClockEntry(date: minuteStart.addingTimeInterval(Double(i)), style: config.style) }
            refreshAt = minuteStart.addingTimeInterval(120)
        } else {
            // Hidden second hand — refresh every minute
            entries   = (0..<60).map { i in ClockEntry(date: start.addingTimeInterval(Double(i) * 60), style: config.style) }
            refreshAt = start.addingTimeInterval(3600)
        }

        return Timeline(entries: entries, policy: .after(refreshAt))
    }
}

// MARK: - Widget

struct ClockWidget: Widget {
    let kind = "ClockWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: kind, intent: ClockConfigIntent.self, provider: ClockProvider()) { entry in
            ClockWidgetView(entry: entry)
                .containerBackground(for: .widget) {
                    Image("WidgetBg")
                        .resizable()
                        .scaledToFill()
                }
        }
        .configurationDisplayName("Rams Clock")
        .description("Analog clock in Dieter Rams style.")
        .supportedFamilies([
            .systemSmall,
            .systemMedium,
            .accessoryCircular,
            .accessoryRectangular
        ])
    }
}
