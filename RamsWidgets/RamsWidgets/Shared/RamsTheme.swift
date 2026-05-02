import SwiftUI

// MARK: - Colors

extension Color {
    /// Warm ivory — Braun product surface
    static let ramsIvory     = Color(red: 0.961, green: 0.941, blue: 0.910)
    /// Near-black — primary text and hands
    static let ramsCharcoal  = Color(red: 0.102, green: 0.102, blue: 0.102)
    /// Warm grey — secondary labels, tick marks
    static let ramsWarmGrey  = Color(red: 0.541, green: 0.525, blue: 0.502)
    /// Braun signature orange — second hand, sweep arc, accents
    static let ramsOrange    = Color(red: 1.000, green: 0.333, blue: 0.000)
    /// Brushed metal — hairlines, dividers
    static let ramsMetal     = Color(red: 0.784, green: 0.769, blue: 0.737)
    /// Dark surface — dark mode base
    static let ramsDarkSurface = Color(red: 0.165, green: 0.145, blue: 0.125)
}

// MARK: - Typography helpers

enum RamsFont {
    /// Large display: time, major labels
    static func display(size: CGFloat, weight: Font.Weight = .thin) -> Font {
        .system(size: size, weight: weight, design: .default)
    }
    /// Body: descriptions, secondary info
    static func body(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .default)
    }
    /// Monospaced: clock digits
    static func mono(size: CGFloat, weight: Font.Weight = .thin) -> Font {
        .system(size: size, weight: weight, design: .monospaced)
    }
}

// MARK: - Spacing

enum RamsSpacing {
    static let xs: CGFloat =  4
    static let sm: CGFloat =  8
    static let md: CGFloat = 16
    static let lg: CGFloat = 24
    static let xl: CGFloat = 32
}
