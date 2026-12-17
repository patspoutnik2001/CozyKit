import SwiftUI
import CozyKit

/// The signed-in person. Replace with your own model and map it where the screens need it.
public struct CozyUser: Equatable {
    public var name: String
    public var level: Int
    public var xp: Int
    public var xpGoal: Int
    public var streak: Int
    public var gems: Int
    public var hearts: Int
    public var avatarTone: CozyTone

    public init(name: String, level: Int = 1, xp: Int = 0, xpGoal: Int = 100, streak: Int = 0,
                gems: Int = 0, hearts: Int = 5, avatarTone: CozyTone = .lavender) {
        self.name = name
        self.level = level
        self.xp = xp
        self.xpGoal = xpGoal
        self.streak = streak
        self.gems = gems
        self.hearts = hearts
        self.avatarTone = avatarTone
    }

    /// "Alex Morgan" → "AM", "Alex" → "AL".
    public var initials: String {
        let words = name.split(separator: " ")
        if words.count >= 2 {
            return String(words[0].prefix(1) + words[1].prefix(1)).uppercased()
        }
        return String(name.prefix(2)).uppercased()
    }

    public var firstName: String {
        name.split(separator: " ").first.map(String.init) ?? name
    }

    /// Adds XP and levels up when the goal is reached. Returns how many levels were gained.
    @discardableResult
    public mutating func addXP(_ amount: Int) -> Int {
        let result = CozyProgression.apply(gain: amount, level: level, xp: xp, goal: xpGoal)
        level = result.level
        xp = result.xp
        return result.levelsGained
    }
}

public struct CozyQuizOption: Hashable {
    public var text: String
    public var emoji: String?

    public init(_ text: String, emoji: String? = nil) {
        self.text = text
        self.emoji = emoji
    }
}

public struct CozyQuizQuestion: Identifiable, Hashable {
    public let id = UUID()
    public var prompt: String
    public var options: [CozyQuizOption]
    public var correctIndex: Int
    public var explanation: String?

    public init(_ prompt: String, options: [CozyQuizOption], correctIndex: Int, explanation: String? = nil) {
        self.prompt = prompt
        self.options = options
        self.correctIndex = correctIndex
        self.explanation = explanation
    }
}

public struct CozyLessonResult: Equatable {
    public var correct: Int
    public var total: Int
    public var xp: Int
    public var heartsLeft: Int
    public var completed: Bool

    public init(correct: Int, total: Int, xp: Int, heartsLeft: Int, completed: Bool) {
        self.correct = correct
        self.total = total
        self.xp = xp
        self.heartsLeft = heartsLeft
        self.completed = completed
    }
}

public struct CozyAchievement: Identifiable {
    public let id = UUID()
    public var title: String
    public var subtitle: String?
    public var systemImage: String
    public var tone: CozyTone
    public var isUnlocked: Bool
    public var progress: Double?

    public init(_ title: String, subtitle: String? = nil, systemImage: String, tone: CozyTone = .sunny,
                isUnlocked: Bool, progress: Double? = nil) {
        self.title = title
        self.subtitle = subtitle
        self.systemImage = systemImage
        self.tone = tone
        self.isUnlocked = isUnlocked
        self.progress = progress
    }
}

public struct CozyShopItem: Identifiable, Hashable {
    public let id: String
    public var title: String
    public var subtitle: String
    public var systemImage: String
    public var tone: CozyTone
    public var price: Int

    public init(id: String, title: String, subtitle: String, systemImage: String,
                tone: CozyTone, price: Int) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.systemImage = systemImage
        self.tone = tone
        self.price = price
    }
}

public struct CozyLeaderboardEntry: Identifiable {
    public let id = UUID()
    public var name: String
    public var xp: Int
    public var tone: CozyTone
    public var trend: CozyRankTrend
    public var isCurrentUser: Bool

    public init(_ name: String, xp: Int, tone: CozyTone = .lavender, trend: CozyRankTrend = .steady,
                isCurrentUser: Bool = false) {
        self.name = name
        self.xp = xp
        self.tone = tone
        self.trend = trend
        self.isCurrentUser = isCurrentUser
    }
}

public struct CozySettingsModel: Equatable {
    public var dailyReminders: Bool
    public var soundEffects: Bool
    public var haptics: Bool
    public var language: String

    public init(dailyReminders: Bool = true, soundEffects: Bool = true, haptics: Bool = true,
                language: String = "English") {
        self.dailyReminders = dailyReminders
        self.soundEffects = soundEffects
        self.haptics = haptics
        self.language = language
    }
}
