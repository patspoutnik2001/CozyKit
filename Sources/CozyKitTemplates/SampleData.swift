import SwiftUI
import CozyKit

/// Ready-made fake data so every template runs out of the box. Replace with your real data.
public enum CozySampleData {
    public static let user = CozyUser(name: "Alex Morgan", level: 6, xp: 70, xpGoal: 100, streak: 7,
                                      gems: 340, hearts: 5, avatarTone: .lavender)

    public static let questions: [CozyQuizQuestion] = [
        CozyQuizQuestion("Which one is “la manzana”?",
                         options: [CozyQuizOption("The apple", emoji: "🍎"),
                                   CozyQuizOption("The bread", emoji: "🍞"),
                                   CozyQuizOption("The cheese", emoji: "🧀")],
                         correctIndex: 0, explanation: "“Manzana” means apple."),
        CozyQuizQuestion("How do you say “thank you”?",
                         options: [CozyQuizOption("Gracias"), CozyQuizOption("Hola"), CozyQuizOption("Adiós")],
                         correctIndex: 0),
        CozyQuizQuestion("Select “the water”",
                         options: [CozyQuizOption("El pan", emoji: "🍞"),
                                   CozyQuizOption("El agua", emoji: "💧"),
                                   CozyQuizOption("La leche", emoji: "🥛")],
                         correctIndex: 1, explanation: "“Agua” is water."),
        CozyQuizQuestion("What does “buenos días” mean?",
                         options: [CozyQuizOption("Good night"), CozyQuizOption("Good morning"),
                                   CozyQuizOption("Good evening")],
                         correctIndex: 1),
        CozyQuizQuestion("Which one is “the cat”?",
                         options: [CozyQuizOption("El perro", emoji: "🐶"),
                                   CozyQuizOption("El pájaro", emoji: "🐦"),
                                   CozyQuizOption("El gato", emoji: "🐱")],
                         correctIndex: 2)
    ]

    /// A winding path where the first `completed` lessons are done and the next one is current.
    public static func pathItems(completed: Int) -> [CozyPathItem] {
        let icons = ["star.fill", "book.fill", "headphones", "mic.fill", "text.bubble.fill",
                     "gamecontroller.fill", "trophy.fill"]
        let tones: [CozyTone] = [.matcha, .blueberry, .peach, .lavender, .matcha, .berry, .sunny]
        return icons.enumerated().map { index, icon in
            let state: CozyNodeState
            if index < completed {
                state = .completed
            } else if index == completed {
                state = .current
            } else {
                state = .locked
            }
            return CozyPathItem(id: "lesson-\(index)", systemImage: icon, state: state,
                                progress: index == completed ? 0.4 : 0, tone: tones[index])
        }
    }

    public static let completedDays: [Bool] = [true, true, false, true, true, false, false]

    public static let achievements: [CozyAchievement] = [
        CozyAchievement("First lesson", systemImage: "star.fill", isUnlocked: true),
        CozyAchievement("Week warrior", subtitle: "7 day streak", systemImage: "flame.fill", tone: .peach,
                        isUnlocked: false, progress: 0.7),
        CozyAchievement("Scholar", subtitle: "50 lessons", systemImage: "book.fill", tone: .blueberry,
                        isUnlocked: false, progress: 0.3),
        CozyAchievement("Perfect", subtitle: "No mistakes", systemImage: "checkmark.seal.fill", tone: .matcha,
                        isUnlocked: true),
        CozyAchievement("Night owl", systemImage: "moon.fill", tone: .lavender, isUnlocked: false),
        CozyAchievement("Friendly", systemImage: "person.2.fill", tone: .berry, isUnlocked: false)
    ]

    public static let shopItems: [CozyShopItem] = [
        CozyShopItem(id: "hearts", title: "Heart refill", subtitle: "Fill all your hearts",
                     systemImage: "heart.fill", tone: .berry, price: 50),
        CozyShopItem(id: "freeze", title: "Streak freeze", subtitle: "Protect your streak for a day",
                     systemImage: "snowflake", tone: .blueberry, price: 100),
        CozyShopItem(id: "xp", title: "Double XP", subtitle: "15 minutes of double points",
                     systemImage: "bolt.fill", tone: .sunny, price: 150),
        CozyShopItem(id: "hat", title: "Party hat", subtitle: "A little style for your mascot",
                     systemImage: "party.popper.fill", tone: .lavender, price: 250)
    ]

    public static let leaderboard: [CozyLeaderboardEntry] = [
        CozyLeaderboardEntry("Mia", xp: 1240, tone: .peach, trend: .up),
        CozyLeaderboardEntry("Leo", xp: 1105, tone: .blueberry),
        CozyLeaderboardEntry("Alex Morgan", xp: 980, tone: .lavender, trend: .up, isCurrentUser: true),
        CozyLeaderboardEntry("Ava", xp: 910, tone: .matcha, trend: .down),
        CozyLeaderboardEntry("Sam", xp: 760, tone: .sunny),
        CozyLeaderboardEntry("Noah", xp: 640, tone: .berry, trend: .down),
        CozyLeaderboardEntry("Zoe", xp: 520, tone: .peach),
        CozyLeaderboardEntry("Eli", xp: 410, tone: .blueberry, trend: .down)
    ]

    public static let weekMinutes: [CozyChartPoint] = [
        CozyChartPoint("Mon", 12), CozyChartPoint("Tue", 25), CozyChartPoint("Wed", 18),
        CozyChartPoint("Thu", 32), CozyChartPoint("Fri", 22), CozyChartPoint("Sat", 40, tone: .sunny),
        CozyChartPoint("Sun", 15)
    ]

    public static let monthMinutes: [CozyChartPoint] = [
        CozyChartPoint("W1", 110), CozyChartPoint("W2", 142), CozyChartPoint("W3", 98),
        CozyChartPoint("W4", 165), CozyChartPoint("W5", 130)
    ]

    public static let skills: [CozyChartSlice] = [
        CozyChartSlice("Vocabulary", 40, tone: .matcha),
        CozyChartSlice("Grammar", 25, tone: .blueberry),
        CozyChartSlice("Listening", 20, tone: .peach),
        CozyChartSlice("Speaking", 15, tone: .lavender)
    ]

    public static let activity: [Double] = (0..<105).map { index in
        Double((index * 7 + index / 3) % 5)
    }
}
