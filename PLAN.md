# Plan: Rams Widgets — iOS Widget App in Dieter Rams Aesthetic

## Context

An iOS app whose sole purpose is offering aesthetically exceptional home screen and lock screen widgets inspired by Dieter Rams / Braun product design. The appeal is purely visual — people buy it for how it looks. Three initial widgets: Clock, Music Player, Volume Display. The directory is empty; everything is created from scratch.

---

## iOS Platform Constraints (Critical)

| Widget | Can Display | Can Control | Approach |
|---|---|---|---|
| **Clock** | Time + date | — | TimelineProvider, 1-min refresh |
| **Music** | Now Playing metadata + artwork | Play/Pause/Skip via **AppIntent** (iOS 17+) | MPMusicPlayerController in AppIntent |
| **Volume** | Volume level (read-only) | ❌ Cannot control from widget | Beautiful arc meter, tap opens app |

Volume widget cannot adjust system volume from a widget extension. The widget is a display piece; the main app has a rotary knob (the payoff for the tap).

---

## Design System — Dieter Rams / Braun Language

**Color Palette (light mode):**
- `ramsIvory` — `#F5F0E8` — background (Braun product surfaces)
- `ramsCharcoal` — `#1A1A1A` — primary text
- `ramsWarmGrey` — `#8A8680` — secondary text / tick marks
- `ramsRed` — `#CC3300` — accent (Braun's signature red)
- `ramsMetal` — `#C8C4BC` — chrome / dividers
- `ramsBlack` — `#2A2520` — dark variant surfaces

**Dark mode**: Swap ivory ↔ ramsBlack; red accent remains.

**Typography:**
- Time display: `.monospacedDigit()` + `.fontWeight(.thin)` — large, airy
- Labels: SF Pro Display Light
- Secondary info: SF Pro Text Regular

**Design rules:**
- No gradients. Flat fills only.
- Hairline separators (0.5pt, `ramsMetal`)
- Generous whitespace (8pt grid)
- Circular motifs for dials/arcs (volume, music progress)
- Corner radii: 0 internally — system provides widget rounding

---

## Project Setup (Manual Xcode Steps)

Do this in Xcode before writing any code:

1. **New Project**: iOS App, product name `RamsWidgets`, SwiftUI, Swift, bundle ID `com.yourname.ramswidgets`
2. **Add Widget Extension target**: File > New > Target > Widget Extension, name `RamsWidgetsExtension`, include Live Activities: NO
3. **Add App Group** to both targets' entitlements: `group.com.yourname.ramswidgets`
4. **Minimum Deployment**: iOS 17.0 for interactive widgets (AppIntent play/pause)
5. **Add MusicKit entitlement** to the main app target

---

## File Structure

```
RamsWidgets/
├── RamsWidgets/                          ← Main app target
│   ├── RamsWidgetsApp.swift
│   ├── ContentView.swift                 ← Widget gallery / info screen
│   ├── VolumeControlView.swift           ← Rotary knob (the volume widget's payoff)
│   └── Assets.xcassets
│
├── Shared/                               ← Added to BOTH targets
│   ├── RamsTheme.swift                   ← Colors, fonts, spacing constants
│   └── SharedDefaults.swift             ← App Group UserDefaults keys + helpers
│
└── RamsWidgetsExtension/
    ├── RamsWidgetsBundle.swift           ← @main WidgetBundle
    ├── Clock/
    │   ├── ClockWidget.swift
    │   ├── ClockEntry.swift
    │   └── ClockWidgetView.swift
    ├── Music/
    │   ├── MusicWidget.swift
    │   ├── MusicEntry.swift
    │   ├── MusicWidgetView.swift
    │   └── MusicIntents.swift            ← PlayPauseIntent, SkipNextIntent
    └── Volume/
        ├── VolumeWidget.swift
        ├── VolumeEntry.swift
        └── VolumeWidgetView.swift
```

---

## Implementation Plan

### 1. `Shared/RamsTheme.swift`
Defines `RamsColors` (SwiftUI `Color` extensions), `RamsFont` (static helpers for each text role), and `RamsSpacing` constants.

### 2. `Shared/SharedDefaults.swift`
```swift
struct SharedDefaults {
    static let suiteName = "group.com.yourname.ramswidgets"
    static var store: UserDefaults { UserDefaults(suiteName: suiteName)! }
    // Keys
    static let trackTitle = "trackTitle"
    static let trackArtist = "trackArtist"
    static let artworkData = "artworkData"    // PNG data
    static let isPlaying = "isPlaying"
    static let volumeLevel = "volumeLevel"    // Float 0–1
}
```

### 3. Clock Widget

**Reference design**: Braun AB 314 analog alarm clock.

**`ClockEntry`**: `date: Date` only.

**`ClockWidget`** — `StaticConfiguration`, `.supportedFamilies([.systemSmall, .accessoryCircular, .accessoryRectangular])`, timeline refreshes every **5 seconds** (for second hand movement).

**`ClockWidgetView`** — adapts per `@Environment(\.widgetFamily)`:
- `.systemSmall`: Full Braun AB 314 analog face (see below)
- `.accessoryCircular`: Simplified analog face, `AccessoryWidgetBackground()`
- `.accessoryRectangular`: Digital time + date

#### `.systemSmall` — Braun AB 314 Analog Face

Render as a `ZStack` sized to fill the widget. All drawing is proportional to `min(width, height)`.

**Layers (bottom to top):**

1. **Body background**: White rounded rect (the plastic casing). Full widget bounds, cornerRadius ~20% of width. White `#FFFFFF`.

2. **Clock face disc**: `Circle()`, diameter ~78% of widget. White fill with subtle inner shadow ring (1pt stroke, `#E8E8E8`).

3. **Tick marks** (60 total, drawn with `Canvas` or `ForEach` + `rotationEffect`):
   - At each minute position (0°–354° in 6° steps)
   - **Major tick** (at multiples of 5): height 8% of face diameter, width 2.5pt, color `#1A1A1A`
   - **Minor tick** (all others): height 4% of face diameter, width 1pt, color `#1A1A1A`, circular cap

4. **Minute numbers** (outside tick ring, inside face edge): 5, 10, 15, 20, 25, 30, 35, 40, 45, 50, 55, 60 — font size ~7% of face diameter, color `#1A1A1A`, SF Pro Text

5. **Hour numbers** (12, 3, 6, 9): larger (~12% of face diameter), bold, centered at their positions, color `#1A1A1A`

6. **Orange sweep arc**: `Path` arc from 12 o'clock (270° in standard coords) clockwise to the current minute hand angle. Stroke width 3pt, color `#FF6600` (`ramsRed`). Drawn at radius ~85% of tick ring radius (just inside the major ticks).

7. **"BRAUN" wordmark**: Text centered at 45% height of face, font ~8% of face diameter, tracking +4, color `#1A1A1A`

8. **Hour hand**: Black `RoundedRectangle`, length 28% of face radius, width 3pt, rounded ends. Rotated by `hourAngle`. Anchor at center.

9. **Minute hand**: Black `RoundedRectangle`, length 40% of face radius, width 2pt, rounded ends. Rotated by `minuteAngle`.

10. **Second hand**: Orange `#FF6600`, thin line (1pt) with a counterbalance tail. Total length spans from -20% to +45% of face radius. Rotated by `secondAngle`.

11. **Center cap**: White circle (6pt diameter) with orange fill circle (3pt) on top.

12. **Date label**: e.g. "01 May" — at bottom of face, ~6 o'clock position, 7% face size, `ramsWarmGrey`

**Decorative body elements (optional, rendered outside the face circle):**
- Top-left: small white circle (3% of body) — alarm button
- Top-right: 4×4 dot grid (2pt dots, 3pt spacing) — speaker grille

**Angle calculations:**
```swift
let seconds = Calendar.current.component(.second, from: date)
let minutes = Calendar.current.component(.minute, from: date)
let hours   = Calendar.current.component(.hour, from: date) % 12

let secondAngle = Angle(degrees: Double(seconds) * 6 - 90)
let minuteAngle = Angle(degrees: Double(minutes) * 6 + Double(seconds) * 0.1 - 90)
let hourAngle   = Angle(degrees: Double(hours) * 30 + Double(minutes) * 0.5 - 90)
```

### 4. Music Widget

**`MusicEntry`**: `trackTitle`, `trackArtist`, `artworkImage: UIImage?`, `isPlaying: Bool`

**`MusicIntents.swift`**:
```swift
struct PlayPauseIntent: AppIntent {
    static var title: LocalizedStringResource = "Play / Pause"
    func perform() async throws -> some IntentResult {
        MPMusicPlayerController.systemMusicPlayer.togglePlayPause()
        return .result()
    }
}
struct SkipNextIntent: AppIntent { /* systemMusicPlayer.skipToNextItem() */ }
struct SkipPrevIntent: AppIntent { /* systemMusicPlayer.skipToPreviousItem() */ }
```

**`MusicWidget`** — `StaticConfiguration`, `.supportedFamilies([.systemSmall, .systemMedium])`, 5-min timeline refresh (reads from SharedDefaults).

**`MusicWidgetView`**:
- `.systemSmall`: Album art (rounded 4pt) top 60%, track + artist below, warm ivory bg
- `.systemMedium`: Album art square left, vertical hairline, title + artist + 3 icon buttons (prev / play-pause / next) using `Button(intent: PlayPauseIntent())` — Braun panel layout

Artwork fallback: Braun-style geometric rectangle with accent red and grey if no art available.

**Main app** updates SharedDefaults via `MPMusicPlayerController` + `NotificationCenter` observer on `.MPMusicPlayerControllerNowPlayingItemDidChange`.

### 5. Volume Widget

**`VolumeEntry`**: `volume: Float` (0–1), read from SharedDefaults.

**`VolumeWidget`** — `.supportedFamilies([.systemSmall, .accessoryCircular])`.

**`VolumeWidgetView`**:
- `.systemSmall`: Circular arc meter (270° sweep), volume level as arc fill in ramsRed, tick marks every 30° in ramsWarmGrey (like a Braun dial), percentage label center, "VOL" label 9pt below — `.widgetURL` to open app
- `.accessoryCircular`: `Gauge(value: entry.volume)` with `.gaugeStyle(.accessoryCircular)`

**`VolumeControlView`** in main app: Full-screen rotary knob using `DragGesture` on a circular path. Sets system volume via a hidden `MPVolumeView` (the Apple-approved way). Braun amplifier aesthetic — large knob, tick marks, red indicator.

### 6. `RamsWidgetsBundle.swift`
```swift
@main
struct RamsWidgetsBundle: WidgetBundle {
    var body: some Widget {
        ClockWidget()
        MusicWidget()
        VolumeWidget()
    }
}
```

### 7. `ContentView.swift` (Main App)
- Three widget preview cards with brief descriptions
- "Add to Home Screen →" instructional copy
- Tap "Volume" card navigates to `VolumeControlView`
- Entire UI in Rams aesthetic: ivory, large thin labels, hairline rules

---

## Key Design Details

**Clock face**: Fully analog. All elements drawn with SwiftUI `Canvas` or layered `Path`/`Shape` for pixel-perfect rendering at any widget size. The orange sweep arc is the hero element — it visually tracks elapsed minutes through the hour.

**Album art treatment**: If art exists, apply `.clipShape(RoundedRectangle(cornerRadius: 4))` + 1pt `ramsMetal` stroke overlay. No drop shadows.

**Volume arc** (systemSmall): Drawn with `Path` + `trim(from:to:)` on a `Circle`. Background arc in `ramsWarmGrey` opacity 0.2, filled arc in `ramsRed`. Tick marks via a `ForEach` of small rectangles rotated around center.

**Dark mode**: Use `.colorScheme`-aware `Color` assets in `Assets.xcassets` for `ramsBackground` and `ramsSurface`.

---

## Verification Steps

1. **Clock**: Add widget to home screen → time updates every ~1 min. Lock screen accessory families display correctly.
2. **Music**: Play a song in Apple Music. Check SharedDefaults updates. Widget shows title/artist/art. Tap play/pause button in medium widget → music stops/starts.
3. **Volume**: In main app, volume level stored in SharedDefaults. Widget shows arc at correct fill level. Tap widget → opens app to `VolumeControlView`.
4. **Aesthetics**: Screenshot all three widgets on a warm/beige wallpaper. Verify minimal, functional, honest feel.
5. **Dark mode**: Enable dark mode → widgets invert to dark surface with ivory text and red accent.

---

## Files to Create (in order)

1. `Shared/RamsTheme.swift`
2. `Shared/SharedDefaults.swift`
3. `RamsWidgetsExtension/Clock/ClockEntry.swift`
4. `RamsWidgetsExtension/Clock/ClockWidgetView.swift`
5. `RamsWidgetsExtension/Clock/ClockWidget.swift`
6. `RamsWidgetsExtension/Music/MusicEntry.swift`
7. `RamsWidgetsExtension/Music/MusicIntents.swift`
8. `RamsWidgetsExtension/Music/MusicWidgetView.swift`
9. `RamsWidgetsExtension/Music/MusicWidget.swift`
10. `RamsWidgetsExtension/Volume/VolumeEntry.swift`
11. `RamsWidgetsExtension/Volume/VolumeWidgetView.swift`
12. `RamsWidgetsExtension/Volume/VolumeWidget.swift`
13. `RamsWidgetsExtension/RamsWidgetsBundle.swift`
14. `RamsWidgets/VolumeControlView.swift`
15. `RamsWidgets/ContentView.swift`
16. `RamsWidgets/RamsWidgetsApp.swift`
