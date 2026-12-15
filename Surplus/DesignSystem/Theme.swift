import SwiftUI

/// Monochrome colour tokens (PRD §6.1). Never hard-code a colour in a view: use these.
enum Theme {
    static let bg = Color(hex: 0x1F1F1F)
    static let surface = Color(hex: 0x2A2A2A)
    static let surfaceRaised = Color(hex: 0x333333)
    static let line = Color(hex: 0x3A3A3A)
    static let muted = Color(hex: 0x5C5C5C)
    static let textSecondary = Color(hex: 0xBFBFBF)
    static let textPrimary = Color(hex: 0xFFFFFF)
    /// Only ever applied via `GoalStatusEvaluator` returning `.missed` (PRD §4.7).
    static let miss = Color(hex: 0xFF5A5F)

    // Data is told apart by brightness, not hue.
    static let calories = textPrimary
    static let protein = textSecondary
}

extension Color {
    /// `Color(hex: 0x1F1F1F)`: opaque sRGB colour from a 24-bit hex value.
    init(hex: UInt32) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: 1
        )
    }
}
