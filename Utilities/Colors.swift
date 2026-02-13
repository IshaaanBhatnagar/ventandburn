import SwiftUI

extension Color {
    // MARK: - Initialize from Hex
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }

    // MARK: - App Background (warm ember-tinted dark)
    static let ventBackground = Color(hex: "#1a1410")
    static let ventBackgroundAlt = Color(hex: "#1e1614")
    static let ventSurface = Color.white.opacity(0.04)
    static let ventSurfaceHover = Color.white.opacity(0.06)
    static let ventBorder = Color.white.opacity(0.08)

    // MARK: - Ember Glow Colors
    static let emberPrimary = Color(hex: "#B43C14")
    static let emberSecondary = Color(hex: "#C8501E")
    static let emberTertiary = Color(hex: "#8B0000")

    // MARK: - Flame / Streak Colors
    static let ventFlame = Color(hex: "#F59E0B")
    static let ventFlameInner = Color(hex: "#FCD34D")
    static let ventFlameOuter = Color(hex: "#EA580C")
    static let ventFlameDeep = Color(hex: "#DC2626")

    // MARK: - Mood Colors
    static let moodAngry = Color(hex: "#FF5555")
    static let moodAngryDark = Color(hex: "#AA1111")
    static let moodStressed = Color(hex: "#FFBB55")
    static let moodStressedDark = Color(hex: "#CC7711")
    static let moodNeutral = Color(hex: "#888888")
    static let moodNeutralDark = Color(hex: "#444444")
    static let moodCalm = Color(hex: "#66DDBB")
    static let moodCalmDark = Color(hex: "#339977")
    static let moodHappy = Color(hex: "#CC99FF")
    static let moodHappyDark = Color(hex: "#8855BB")

    // MARK: - Text Colors
    static let ventTextPrimary = Color.white.opacity(0.95)
    static let ventTextSecondary = Color.white.opacity(0.7)
    static let ventTextTertiary = Color.white.opacity(0.4)
    static let ventTextWarm = Color(hex: "#FFC896")

    // MARK: - Accent Colors
    static let ventAccentOrange = Color(hex: "#FF7850")
    static let ventAccentBlue = Color(hex: "#7799FF")
    static let ventAccentPurple = Color(hex: "#BB99FF")

    // MARK: - Frozen / Ice Colors (for missed days)
    static let ventIce = Color(hex: "#93C5FD")
    static let ventIceLight = Color(hex: "#BAE6FD")

    // MARK: - Status Colors
    static let ventSuccess = Color(hex: "#66FFAA")
    static let ventWarning = Color(hex: "#FFBB55")
    static let ventDanger = Color(hex: "#FF6666")
}

// MARK: - Gradient Presets
extension LinearGradient {
    static let flameGradient = LinearGradient(
        colors: [Color.ventFlameDeep, Color.ventFlameOuter, Color.ventFlame, Color.ventFlameInner],
        startPoint: .bottom,
        endPoint: .top
    )

    static let angryGradient = LinearGradient(
        colors: [Color.moodAngryDark, Color.moodAngry],
        startPoint: .bottomLeading,
        endPoint: .topTrailing
    )

    static let stressedGradient = LinearGradient(
        colors: [Color.moodStressedDark, Color.moodStressed],
        startPoint: .bottomLeading,
        endPoint: .topTrailing
    )

    static let neutralGradient = LinearGradient(
        colors: [Color.moodNeutralDark, Color.moodNeutral],
        startPoint: .bottomLeading,
        endPoint: .topTrailing
    )

    static let calmGradient = LinearGradient(
        colors: [Color.moodCalmDark, Color.moodCalm],
        startPoint: .bottomLeading,
        endPoint: .topTrailing
    )

    static let happyGradient = LinearGradient(
        colors: [Color.moodHappyDark, Color.moodHappy],
        startPoint: .bottomLeading,
        endPoint: .topTrailing
    )

    static let iceGradient = LinearGradient(
        colors: [Color.ventIce.opacity(0.3), Color.ventIceLight.opacity(0.1)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}
