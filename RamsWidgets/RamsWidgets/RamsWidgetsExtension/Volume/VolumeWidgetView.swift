import SwiftUI
import WidgetKit

struct VolumeWidgetView: View {
    let entry: VolumeEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        switch family {
        case .accessoryCircular:
            AccessoryVolumeView(volume: entry.volume)
        default:
            BraunVolumeDialView(volume: entry.volume)
        }
    }
}

// MARK: - systemSmall: Braun rotary dial

struct BraunVolumeDialView: View {
    let volume: Float

    var body: some View {
        GeometryReader { geo in
            let size = min(geo.size.width, geo.size.height)
            ZStack {
                // Dial face
                Circle()
                    .fill(Color.white)
                    .frame(width: size * 0.82, height: size * 0.82)
                    .shadow(color: .black.opacity(0.07), radius: 2, x: 0, y: 1)

                // 270° sweep background arc (grey)
                DialArcShape(fraction: 1.0, sweepDegrees: 270)
                    .stroke(
                        Color.ramsWarmGrey.opacity(0.25),
                        style: StrokeStyle(lineWidth: 5, lineCap: .round)
                    )
                    .frame(width: size * 0.62, height: size * 0.62)

                // Volume fill arc (orange)
                DialArcShape(fraction: Double(volume), sweepDegrees: 270)
                    .stroke(
                        Color.ramsOrange,
                        style: StrokeStyle(lineWidth: 5, lineCap: .round)
                    )
                    .frame(width: size * 0.62, height: size * 0.62)

                // Tick marks (9 ticks at 30° intervals across the 270° range)
                DialTickMarks(size: size * 0.82)

                // Volume percentage
                Text("\(Int(volume * 100))")
                    .font(.system(size: size * 0.18, weight: .thin, design: .monospaced))
                    .foregroundColor(.ramsCharcoal)
                    .offset(y: -size * 0.04)

                // "VOL" label
                Text("VOL")
                    .font(.system(size: size * 0.085, weight: .medium))
                    .tracking(2)
                    .foregroundColor(.ramsWarmGrey)
                    .offset(y: size * 0.13)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
    }
}

// MARK: - accessoryCircular

struct AccessoryVolumeView: View {
    let volume: Float

    var body: some View {
        ZStack {
            AccessoryWidgetBackground()
            Gauge(value: Double(volume)) {
                Image(systemName: "speaker.fill")
            }
            .gaugeStyle(.accessoryCircular)
            .tint(Color.ramsOrange)
        }
    }
}

// MARK: - Shapes

/// Arc from the start of a 270° sweep (135° below-left) to `fraction` of the sweep.
struct DialArcShape: Shape {
    var fraction: Double
    let sweepDegrees: Double

    var animatableData: Double {
        get { fraction }
        set { fraction = newValue }
    }

    func path(in rect: CGRect) -> Path {
        guard fraction > 0 else { return Path() }
        var p = Path()
        // The 270° dial starts at 135° (bottom-left) and sweeps clockwise to 45° (bottom-right)
        let startDeg = 135.0
        let endDeg   = startDeg + sweepDegrees * fraction
        p.addArc(
            center:     CGPoint(x: rect.midX, y: rect.midY),
            radius:     Swift.min(rect.width, rect.height) / 2,
            startAngle: .degrees(startDeg),
            endAngle:   .degrees(endDeg),
            clockwise:  false   // visually clockwise in UIKit coords
        )
        return p
    }
}

/// Tick marks at 30° intervals across the 270° dial range.
struct DialTickMarks: View {
    let size: CGFloat

    var body: some View {
        Canvas { ctx, canvasSize in
            let cx = canvasSize.width  / 2
            let cy = canvasSize.height / 2
            let r  = Swift.min(canvasSize.width, canvasSize.height) / 2

            // 9 tick positions: 135°, 165°, 195°, 225°, 255°, 285°, 315°, 345°, 405° (=45°)
            for i in 0..<10 {
                let deg    = 135.0 + Double(i) * 30.0
                let angle  = deg * .pi / 180.0
                let outerR = r * 0.92
                let innerR = r * 0.80
                let lw: CGFloat = i % 2 == 0 ? 2.0 : 1.0

                var path = Path()
                path.move(to: CGPoint(x: cx + cos(angle) * innerR, y: cy + sin(angle) * innerR))
                path.addLine(to: CGPoint(x: cx + cos(angle) * outerR, y: cy + sin(angle) * outerR))
                ctx.stroke(path, with: .color(.init(red: 0.54, green: 0.53, blue: 0.50)),
                           style: StrokeStyle(lineWidth: lw, lineCap: .round))
            }
        }
        .frame(width: size, height: size)
    }
}
