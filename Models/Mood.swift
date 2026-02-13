import SwiftUI

enum Mood: String, Codable, CaseIterable, Identifiable {
    case angry
    case stressed
    case neutral
    case calm
    case happy

    var id: String { rawValue }

    // MARK: - Display Name
    var displayName: String {
        switch self {
        case .angry: return "Angry"
        case .stressed: return "Stressed"
        case .neutral: return "Neutral"
        case .calm: return "Calm"
        case .happy: return "Happy"
        }
    }

    // MARK: - Colors
    var color: Color {
        switch self {
        case .angry: return .moodAngry
        case .stressed: return .moodStressed
        case .neutral: return .moodNeutral
        case .calm: return .moodCalm
        case .happy: return .moodHappy
        }
    }

    var darkColor: Color {
        switch self {
        case .angry: return .moodAngryDark
        case .stressed: return .moodStressedDark
        case .neutral: return .moodNeutralDark
        case .calm: return .moodCalmDark
        case .happy: return .moodHappyDark
        }
    }

    var gradient: LinearGradient {
        switch self {
        case .angry: return .angryGradient
        case .stressed: return .stressedGradient
        case .neutral: return .neutralGradient
        case .calm: return .calmGradient
        case .happy: return .happyGradient
        }
    }

    // MARK: - Glow Color (for shadows)
    var glowColor: Color {
        color.opacity(0.5)
    }

    // MARK: - Emoji (for stats display)
    var emoji: String {
        switch self {
        case .angry: return "😤"
        case .stressed: return "😰"
        case .neutral: return "😐"
        case .calm: return "😌"
        case .happy: return "😊"
        }
    }

    // MARK: - Haptic Intensity
    var hapticIntensity: CGFloat {
        switch self {
        case .angry: return 1.0
        case .stressed: return 0.8
        case .neutral: return 0.5
        case .calm: return 0.3
        case .happy: return 0.4
        }
    }

    // MARK: - Sound Frequency (for mood selection sound)
    var soundFrequency: Double {
        switch self {
        case .angry: return 180
        case .stressed: return 220
        case .neutral: return 330
        case .calm: return 440
        case .happy: return 520
        }
    }

    // MARK: - Bar Height (for trend visualization)
    var trendHeight: CGFloat {
        switch self {
        case .angry: return 55
        case .stressed: return 45
        case .neutral: return 30
        case .calm: return 20
        case .happy: return 15
        }
    }

    // MARK: - Position in orb layout (angle in degrees)
    var orbAngle: Double {
        switch self {
        case .angry: return -60
        case .stressed: return -30
        case .neutral: return 0
        case .calm: return 30
        case .happy: return 60
        }
    }
}
