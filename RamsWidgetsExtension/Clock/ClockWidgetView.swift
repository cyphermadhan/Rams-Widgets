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
        default:
            BraunClockBody(date: entry.date)
        }
    }
}

// MARK: - systemSmall: Full Braun AB 314 analog face

struct BraunClockBody: View {
    let date: Date

    var body: some View {
        GeometryReader { geo in
            let size = min(geo.size.width, geo.size.height)
            ZStack {
                // White plastic body
                RoundedRectangle(cornerRadius: size * 0.14)
                    .fill(Color.white)

                // Decorative: top-left alarm button
                Circle()
                    .fill(Color(white: 0.93))
                    .frame(width: size * 0.07, height: size * 0.07)
                    .offset(x: -size * 0.35, y: -size * 0.35)

                // Decorative: top-right speaker grille
                SpeakerGrille()
                    .frame(width: size * 0.10, height: size * 0.10)
                    .offset(x: size * 0.33, y: -size * 0.34)

                // Clock face
                BraunClockFace(date: date, faceRadius: size * 0.40)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
    }
}

// MARK: - The analog clock face

struct BraunClockFace: View {
    let date: Date
    let faceRadius: CGFloat

    private var cal: Calendar { .current }
    private var sec: Double { Double(cal.component(.second, from: date)) }
    private var min: Double { Double(cal.component(.minute, from: date)) }
    private var hr:  Double { Double(cal.component(.hour,   from: date) % 12) }

    private var secondAngle: Angle { .degrees(sec * 6 - 90) }
    private var minuteAngle: Angle { .degrees(min * 6 + sec * 0.1 - 90) }
    private var hourAngle:   Angle { .degrees(hr  * 30 + min * 0.5 - 90) }

    // Fraction of the hour elapsed (0 → 1), drives the orange sweep arc
    private var arcFraction: Double { (min * 6 + sec * 0.1) / 360.0 }

    var body: some View {
        let d = faceRadius * 2

        ZStack {
            // 1. Face disc
            Circle()
                .fill(Color.white)
                .frame(width: d, height: d)
                .shadow(color: .black.opacity(0.07), radius: 3, x: 0, y: 1)

            // Face ring
            Circle()
                .stroke(Color(white: 0.87), lineWidth: 1.5)
                .frame(width: d, height: d)

            // 2. Tick marks via Canvas (60 marks, major at 5-min multiples)
            Canvas { ctx, size in
                let r = Swift.min(size.width, size.height) / 2
                let cx = size.width  / 2
                let cy = size.height / 2

                for i in 0..<60 {
                    let angle   = Double(i) * .pi * 2.0 / 60.0 - .pi / 2.0
                    let isMajor = i % 5 == 0
                    let outerR  = r * 0.93
                    let innerR  = isMajor ? r * 0.80 : r * 0.88
                    let lw: CGFloat = isMajor ? 2.5 : 1.2

                    var path = Path()
                    path.move(to:    CGPoint(x: cx + cos(angle) * innerR, y: cy + sin(angle) * innerR))
                    path.addLine(to: CGPoint(x: cx + cos(angle) * outerR, y: cy + sin(angle) * outerR))

                    ctx.stroke(path,
                               with: .color(Color.ramsCharcoal),
                               style: StrokeStyle(lineWidth: lw, lineCap: .round))
                }
            }
            .frame(width: d, height: d)

            // 3. Minute numbers (5, 10, 15 ... 55, 60)
            ForEach([0, 5, 10, 15, 20, 25, 30, 35, 40, 45, 50, 55], id: \.self) { m in
                let label = m == 0 ? 60 : m
                let angle = Double(m) / 60.0 * .pi * 2 - .pi / 2
                let r     = faceRadius * 0.72

                Text("\(label)")
                    .font(.system(size: faceRadius * 0.105, weight: .regular))
                    .foregroundColor(Color.ramsCharcoal)
                    .offset(x: cos(angle) * r, y: sin(angle) * r)
            }

            // 4. Hour numbers: 12, 3, 6, 9
            ForEach([(12, 0.0), (3, 90.0), (6, 180.0), (9, 270.0)], id: \.0) { hour, deg in
                let angle = (deg - 90.0) * .pi / 180.0
                let r     = faceRadius * 0.50

                Text("\(hour)")
                    .font(.system(size: faceRadius * 0.22, weight: .regular))
                    .foregroundColor(Color.ramsCharcoal)
                    .offset(x: cos(angle) * r, y: sin(angle) * r)
            }

            // 5. Orange sweep arc: 12 o'clock → current minute position
            if arcFraction > 0 {
                SweepArcShape(fraction: arcFraction)
                    .stroke(
                        Color.ramsOrange,
                        style: StrokeStyle(lineWidth: 3.5, lineCap: .round)
                    )
                    .frame(width: faceRadius * 1.72, height: faceRadius * 1.72)
            }

            // 6. "RAMS" wordmark
            Text("RAMS")
                .font(.system(size: faceRadius * 0.13, weight: .semibold))
                .tracking(3)
                .foregroundColor(Color.ramsCharcoal)
                .offset(y: -faceRadius * 0.08)

            // 7. Date label at ~6 o'clock
            Text(date, format: .dateTime.day(.twoDigits).month(.abbreviated))
                .font(.system(size: faceRadius * 0.115))
                .foregroundColor(Color.ramsWarmGrey)
                .offset(y: faceRadius * 0.52)

            // 8. Hour hand
            ClockHandShape(tipLength: faceRadius * 0.48, tailLength: faceRadius * 0.09, width: 4.5)
                .fill(Color.ramsCharcoal)
                .frame(width: d, height: d)
                .rotationEffect(hourAngle)

            // 9. Minute hand
            ClockHandShape(tipLength: faceRadius * 0.72, tailLength: faceRadius * 0.10, width: 3.0)
                .fill(Color.ramsCharcoal)
                .frame(width: d, height: d)
                .rotationEffect(minuteAngle)

            // 10. Second hand (orange line with counterbalance tail)
            SecondHandShape(tipLength: faceRadius * 0.80, tailLength: faceRadius * 0.22)
                .stroke(Color.ramsOrange, style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
                .frame(width: d, height: d)
                .rotationEffect(secondAngle)

            // 11. Center cap: white ring + orange dot
            Circle()
                .fill(Color.white)
                .frame(width: 12, height: 12)
            Circle()
                .fill(Color.ramsOrange)
                .frame(width: 7, height: 7)
        }
        .frame(width: d, height: d)
    }
}

// MARK: - Shapes

/// Clock hand centered in its rect; pivot is the rect center.
/// `tipLength` extends upward (toward 12), `tailLength` downward (small counterbalance).
struct ClockHandShape: Shape {
    let tipLength:  CGFloat
    let tailLength: CGFloat
    let width:      CGFloat

    func path(in rect: CGRect) -> Path {
        Path(roundedRect: CGRect(
            x: rect.midX - width / 2,
            y: rect.midY - tipLength,
            width:  width,
            height: tipLength + tailLength
        ), cornerRadius: width / 2)
    }
}

/// Thin second hand: line from `tailLength` below center to `tipLength` above center.
struct SecondHandShape: Shape {
    let tipLength:  CGFloat
    let tailLength: CGFloat

    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to:    CGPoint(x: rect.midX, y: rect.midY + tailLength))
        p.addLine(to: CGPoint(x: rect.midX, y: rect.midY - tipLength))
        return p
    }
}

/// Arc sweeping clockwise from 12 o'clock by `fraction` of a full revolution.
struct SweepArcShape: Shape {
    var fraction: Double

    var animatableData: Double {
        get { fraction }
        set { fraction = newValue }
    }

    func path(in rect: CGRect) -> Path {
        guard fraction > 0 else { return Path() }
        var p = Path()
        p.addArc(
            center:     CGPoint(x: rect.midX, y: rect.midY),
            radius:     min(rect.width, rect.height) / 2,
            startAngle: .degrees(-90),
            endAngle:   .degrees(fraction * 360 - 90),
            clockwise:  false   // false = clockwise visually in UIKit/SwiftUI coordinate space
        )
        return p
    }
}

// MARK: - Speaker grille (decorative)

struct SpeakerGrille: View {
    var body: some View {
        Canvas { ctx, size in
            let dotR: CGFloat = 1.2
            let spacing: CGFloat = size.width / 4.5
            let cols = 4
            let rows = 4
            let startX = (size.width  - CGFloat(cols - 1) * spacing) / 2
            let startY = (size.height - CGFloat(rows - 1) * spacing) / 2

            for row in 0..<rows {
                for col in 0..<cols {
                    let cx = startX + CGFloat(col) * spacing
                    let cy = startY + CGFloat(row) * spacing
                    let dot = Path(ellipseIn: CGRect(x: cx - dotR, y: cy - dotR,
                                                     width: dotR * 2, height: dotR * 2))
                    ctx.fill(dot, with: .color(Color(white: 0.70)))
                }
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
        BraunClockBody(date: Date())
            .frame(width: 170, height: 170)
            .previewLayout(.sizeThatFits)
            .padding()
    }
}
#endif
