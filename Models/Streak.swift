import Foundation
import SwiftUI

struct Streak: Codable {
    var currentCount: Int
    var lastVentDate: Date?
    var longestStreak: Int
    var totalSessions: Int
    var emberShields: Int

    // MARK: - Initialization
    init(
        currentCount: Int = 0,
        lastVentDate: Date? = nil,
        longestStreak: Int = 0,
        totalSessions: Int = 0,
        emberShields: Int = 0
    ) {
        self.currentCount = currentCount
        self.lastVentDate = lastVentDate
        self.longestStreak = longestStreak
        self.totalSessions = totalSessions
        self.emberShields = emberShields
    }

    // MARK: - Computed Properties
    var isActiveToday: Bool {
        guard let lastVent = lastVentDate else { return false }
        return Calendar.current.isDateInToday(lastVent)
    }

    var isBroken: Bool {
        guard let lastVent = lastVentDate else { return false }
        let calendar = Calendar.current
        let daysSinceLastVent = calendar.dateComponents([.day], from: lastVent, to: Date()).day ?? 0
        return daysSinceLastVent > 1
    }

    var canRepair: Bool {
        guard let lastVent = lastVentDate else { return false }
        let hoursSinceLastVent = Date().timeIntervalSince(lastVent) / 3600
        return hoursSinceLastVent <= 48 // 48-hour repair window
    }

    var hoursLeftToRepair: Int {
        guard let lastVent = lastVentDate else { return 0 }
        let hoursSinceLastVent = Date().timeIntervalSince(lastVent) / 3600
        return max(0, 48 - Int(hoursSinceLastVent))
    }

    // MARK: - Milestones
    static let milestones: [Int: Milestone] = [
        3: Milestone(title: "Spark Ignited!", subtitle: "3 days of releasing what doesn't serve you", reward: 1),
        7: Milestone(title: "Week Warrior!", subtitle: "7 days of releasing what doesn't serve you", reward: 1),
        14: Milestone(title: "Flame Keeper!", subtitle: "14 days of burning bright", reward: 2),
        30: Milestone(title: "Fire Master!", subtitle: "30 days of consistent release", reward: 2),
        60: Milestone(title: "Inferno!", subtitle: "60 days of transformation", reward: 3),
        90: Milestone(title: "Legendary!", subtitle: "90 days — you're unstoppable", reward: 5)
    ]

    var currentMilestone: Milestone? {
        Streak.milestones[currentCount]
    }

    var nextMilestoneCount: Int? {
        let milestoneKeys = Streak.milestones.keys.sorted()
        return milestoneKeys.first { $0 > currentCount }
    }

    var progressToNextMilestone: Double {
        guard let next = nextMilestoneCount else { return 1.0 }
        let previous = Streak.milestones.keys.sorted().last { $0 < next } ?? 0
        let progress = Double(currentCount - previous) / Double(next - previous)
        return min(1.0, max(0.0, progress))
    }

    // MARK: - Flame Stage (visual progression)
    var flameStage: Int {
        switch currentCount {
        case 0: return 0
        case 1...6: return 1
        case 7...13: return 2
        case 14...29: return 3
        case 30...59: return 4
        default: return 5
        }
    }
}

// MARK: - Milestone
struct Milestone: Codable {
    let title: String
    let subtitle: String
    let reward: Int // Ember Shields

    var rewardText: String {
        "\(reward) Ember Shield\(reward > 1 ? "s" : "")"
    }
}

// MARK: - Sample Data
extension Streak {
    static var sample: Streak {
        Streak(
            currentCount: 7,
            lastVentDate: Date(),
            longestStreak: 14,
            totalSessions: 42,
            emberShields: 3
        )
    }

    static var broken: Streak {
        let calendar = Calendar.current
        let twoDaysAgo = calendar.date(byAdding: .day, value: -2, to: Date())!

        return Streak(
            currentCount: 7,
            lastVentDate: twoDaysAgo,
            longestStreak: 14,
            totalSessions: 42,
            emberShields: 3
        )
    }
}
