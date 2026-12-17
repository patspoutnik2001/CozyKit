import SwiftUI
import CozyKit

/// Gallery sections for the gamified components: level bar, daily goal, leaderboard,
/// reward chest, hearts and countdowns.
struct BatchTwoGallery: View {
    @State private var level = 6
    @State private var xp = 70
    @State private var xpTick = 0

    @State private var minutes = 6

    @State private var chestOpen = false
    @State private var hearts = 5

    @State private var deadline = Date().addingTimeInterval(2 * 3600 + 14 * 60 + 55)
    @State private var timerSeconds = 18.0

    private struct Entry: Identifiable {
        let id = UUID()
        let name: String
        let xp: Int
        let tone: CozyTone
        let trend: CozyRankTrend
        let isYou: Bool
    }

    private let entries = [
        Entry(name: "Mia", xp: 1240, tone: .peach, trend: .up, isYou: false),
        Entry(name: "Leo", xp: 1105, tone: .blueberry, trend: .steady, isYou: false),
        Entry(name: "Patryk", xp: 980, tone: .lavender, trend: .up, isYou: true),
        Entry(name: "Ava", xp: 910, tone: .matcha, trend: .down, isYou: false),
        Entry(name: "Sam", xp: 760, tone: .sunny, trend: .steady, isYou: false)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 36) {
            levelSection
            goalSection
            leaderboardSection
            chestSection
            heartsSection
            countdownSection
        }
    }

    // MARK: sections

    private var levelSection: some View {
        section("Level & XP") {
            CozyCard {
                CozyLevelBar(level: level, xp: xp, goal: 100)
            }
            .overlay(alignment: .topTrailing) {
                CozyFloatingText("+25 XP", trigger: xpTick)
                    .padding(.trailing, 24)
            }
            CozyButton("Earn 25 XP", systemImage: "bolt.fill", tone: .sunny, size: .small, fullWidth: false) {
                earnXP()
            }
        }
    }

    private var goalSection: some View {
        section("Daily goal") {
            HStack(spacing: 24) {
                CozyDailyGoalRing(current: minutes, goal: 10, unit: "min")
                VStack(alignment: .leading, spacing: 12) {
                    Text("Practice minutes").font(CozyFont.headline)
                    CozyStepper(value: $minutes, in: 0...12, tone: .sunny)
                    Text("Reach 10 to complete the goal.")
                        .font(CozyFont.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
    }

    private var leaderboardSection: some View {
        section("Leaderboard") {
            CozyListSection("This week") {
                ForEach(Array(entries.enumerated()), id: \.element.id) { index, entry in
                    CozyLeaderboardRow(rank: index + 1, name: entry.name, xp: entry.xp,
                                       avatarTone: entry.tone, trend: entry.trend,
                                       isCurrentUser: entry.isYou)
                    if index < entries.count - 1 {
                        CozyListDivider(leadingInset: 16)
                    }
                }
            }
        }
    }

    private var chestSection: some View {
        section("Reward chest") {
            HStack {
                Spacer()
                CozyRewardChest(isOpen: chestOpen, reward: "+50") {
                    chestOpen = true
                }
                Spacer()
            }
            CozyButton("Close the chest", tone: .peach, variant: .outline, size: .small, fullWidth: false) {
                chestOpen = false
            }
        }
    }

    private var heartsSection: some View {
        section("Hearts") {
            CozyHeartsView(hearts: hearts, maxHearts: 5, size: 36)
            HStack(spacing: 12) {
                CozyButton("Lose a heart", systemImage: "heart.slash.fill", tone: .berry,
                           size: .small, fullWidth: false) {
                    hearts = max(0, hearts - 1)
                }
                CozyButton("Refill", tone: .berry, variant: .outline, size: .small, fullWidth: false) {
                    hearts = 5
                }
            }
        }
    }

    private var countdownSection: some View {
        section("Countdown & timer") {
            CozyCountdown(until: deadline, tone: .berry)
            CozyButton("Restart (2h 14m)", tone: .berry, variant: .outline, size: .small, fullWidth: false) {
                deadline = Date().addingTimeInterval(2 * 3600 + 14 * 60 + 55)
            }
            HStack(spacing: 20) {
                CozyTimerRing(seconds: Int(timerSeconds), total: 30)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Time limit").font(CozyFont.caption).foregroundColor(.secondary)
                    CozySlider(value: $timerSeconds, in: 0...30, step: 1, tone: .matcha)
                }
            }
        }
    }

    // MARK: helpers

    private func earnXP() {
        let newXP = xp + 25
        xpTick += 1
        if newXP >= 100 {
            // fill the bar first, then level up
            xp = 100
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                level += 1
                xp = newXP - 100
            }
        } else {
            xp = newXP
        }
    }

    private func section<Content: View>(_ title: String,
                                        @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title).font(CozyFont.title)
            content()
        }
    }
}
