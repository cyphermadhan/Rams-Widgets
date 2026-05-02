import SwiftUI
import WidgetKit

// MARK: - Top-level widget view (dispatches by family)

struct ClockWidgetView: View {
    let entry: ClockEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        switch family {
        case .accessoryCircular:
            AccessoryClockView(date: entry.date)
        case .accessoryRectangular:
            AccessoryRectangularClockView(date: entry.date)
        case .systemMedium:
            MediumClockView(date: entry.date, style: entry.style)
        default:
            RoundClockBody(date: entry.date, style: entry.style)
        }
    }
}

// MARK: - Widget body: fills full widget

struct RoundClockBody: View {
    let date: Date
    let style: ClockSecondHandStyle

    var body: some View {
        GeometryReader { geo in
            let size = min(geo.size.width, geo.size.height) * 1.30
            RoundClockFace(date: date, size: size, style: style)
                .frame(width: size, height: size)
                .position(x: geo.size.width / 2, y: geo.size.height / 2)
        }
    }
}

// MARK: - Round analog clock face using SVG image assets

struct RoundClockFace: View {
    let date: Date
    let size: CGFloat      // full canvas size (= halfSize × 2)
    let style: ClockSecondHandStyle

    private var cal: Calendar { .current }

    private var seconds: Double { Double(cal.component(.second, from: date)) }
    private var minutes: Double { Double(cal.component(.minute, from: date)) }
    private var hours:   Double { Double(cal.component(.hour,   from: date) % 12) }

    // Continuously increasing second angle — never wraps back to 0, so animation
    // always sweeps clockwise (rotationEffect handles values > 360° fine visually).
    private var secondAngle: Angle {
        .degrees(date.timeIntervalSinceReferenceDate * 6.0)
    }
    private var minuteAngle: Angle { .degrees(minutes * 6.0 + seconds * 0.1) }
    private var hourAngle:   Angle { .degrees(hours   * 30.0 + minutes * 0.5) }

    private var halfSize: CGFloat { size / 2 }

    var body: some View {
        ZStack {
            // Static face: outer ring, inner disc, tick marks, numerals
            Image("ClockFace")
                .resizable()
                .frame(width: size, height: size)

            // Date label below center (dynamic — stays in SwiftUI)
            Text(date, format: .dateTime.day(.twoDigits).month(.abbreviated))
                .font(.custom("HelveticaNeue-Medium", size: halfSize * 0.060 + 2))
                .foregroundColor(Color(white: 0.55))
                .offset(y: halfSize * 0.378)

            // Hour hand
            Image("ClockHourHand")
                .resizable()
                .frame(width: size, height: size)
                .rotationEffect(hourAngle)

            // Minute hand
            Image("ClockMinuteHand")
                .resizable()
                .frame(width: size, height: size)
                .rotationEffect(minuteAngle)

            // Second hand
            if style == .ticking {
                // Quartz: snaps to each second (no animation)
                Image("ClockSecondHand")
                    .resizable()
                    .frame(width: size, height: size)
                    .rotationEffect(secondAngle)
                    .animation(nil, value: secondAngle)
            } else if style == .sweep {
                // Sweep: smooth linear motion. Duration matches WidgetKit's ~2s render cadence
                // so the hand never pauses between entries.
                Image("ClockSecondHand")
                    .resizable()
                    .frame(width: size, height: size)
                    .rotationEffect(secondAngle)
                    .animation(.linear(duration: 2), value: secondAngle)
            }

        }
        .frame(width: size, height: size)
    }
}

// MARK: - Medium layout: dot grid (left) + clock (right)

struct MediumClockView: View {
    let date: Date
    let style: ClockSecondHandStyle

    var body: some View {
        GeometryReader { geo in
            let h = geo.size.height
            // Clock occupies a square on the right; same 1.30x bleed as small widget
            let clockCanvasSize = h * 1.30
            let clockPanelWidth = h   // square panel for clock
            let gridPanelWidth  = geo.size.width - clockPanelWidth

            HStack(spacing: 0) {
                // Left: Braun radio-speaker dot grid (SVG asset)
                Image("RadioGrill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: gridPanelWidth, height: h, alignment: .leading)

                // Right: clock (overflows panel — widget system rounding clips naturally)
                ZStack {
                    RoundClockFace(date: date, size: clockCanvasSize, style: style)
                        .frame(width: clockCanvasSize, height: clockCanvasSize)
                }
                .frame(width: clockPanelWidth, height: h)
            }
        }
    }
}

// MARK: - Accessory families

struct AccessoryClockView: View {
    let date: Date
    var body: some View {
        ZStack {
            AccessoryWidgetBackground()
            Text(date, style: .time)
                .font(.system(size: 14, weight: .regular, design: .monospaced))
                .minimumScaleFactor(0.5)
        }
    }
}

struct AccessoryRectangularClockView: View {
    let date: Date
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(date, style: .time)
                .font(.system(size: 18, weight: .thin, design: .monospaced))
                .foregroundColor(.primary)
            Text(date, format: .dateTime.weekday(.abbreviated).day().month(.abbreviated))
                .font(.system(size: 11))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Preview

#if DEBUG
struct ClockWidgetView_Previews: PreviewProvider {
    static var previews: some View {
        RoundClockBody(date: Date(), style: .ticking)
            .frame(width: 155, height: 155)
            .previewLayout(.sizeThatFits)

        MediumClockView(date: Date(), style: .ticking)
            .frame(width: 329, height: 155)
            .background(Color(red: 0.945, green: 0.941, blue: 0.929)) // #F1F1ED
            .previewLayout(.sizeThatFits)
            .previewDisplayName("Medium")
    }
}
#endif
