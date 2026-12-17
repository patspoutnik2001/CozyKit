import SwiftUI
import CozyKit

/// Weekly league: a header with the league and days left, and a ranked list with
/// promotion and demotion zones.
public struct CozyLeaderboardScreen: View {
    @Environment(\.cozyTheme) private var theme

    private let leagueName: String
    private let entries: [CozyLeaderboardEntry]
    private let promoteCount: Int
    private let demoteCount: Int
    private let daysLeft: Int
    private let onBack: (() -> Void)?

    public init(leagueName: String = "Sapphire League",
                entries: [CozyLeaderboardEntry] = CozySampleData.leaderboard,
                promoteCount: Int = 3,
                demoteCount: Int = 2,
                daysLeft: Int = 4,
                onBack: (() -> Void)? = nil) {
        self.leagueName = leagueName
        self.entries = entries
        self.promoteCount = promoteCount
        self.demoteCount = demoteCount
        self.daysLeft = daysLeft
        self.onBack = onBack
    }

    public var body: some View {
        let p = theme.palette

        return VStack(spacing: 0) {
            CozyNavigationBar("Leaderboard", onBack: onBack)

            ScrollView {
                VStack(spacing: 22) {
                    CozyCard(tone: .blueberry) {
                        HStack(spacing: 16) {
                            CozyAchievementBadge(leagueName, subtitle: "Top \(promoteCount) move up",
                                                 systemImage: "trophy.fill", tone: .blueberry,
                                                 isUnlocked: true, size: 72)
                            Spacer(minLength: 0)
                            VStack(spacing: 2) {
                                Text("\(daysLeft)")
                                    .font(.system(size: 40, weight: .heavy, design: .rounded))
                                    .foregroundColor(p.tone(.blueberry).accent)
                                Text("days left")
                                    .font(CozyFont.caption)
                                    .foregroundColor(p.textSecondary)
                            }
                        }
                    }

                    CozyListSection("This week") {
                        ForEach(Array(entries.enumerated()), id: \.element.id) { position, entry in
                            CozyLeaderboardRow(rank: position + 1, name: entry.name, xp: entry.xp,
                                               avatarTone: entry.tone, trend: entry.trend,
                                               isCurrentUser: entry.isCurrentUser)
                            if position == promoteCount - 1 {
                                zoneLabel("Promotion zone ends here", systemImage: "arrow.up", tone: .matcha)
                            } else if position == entries.count - demoteCount - 1 {
                                zoneLabel("Demotion zone", systemImage: "arrow.down", tone: .berry)
                            } else if position < entries.count - 1 {
                                CozyListDivider(leadingInset: 16)
                            }
                        }
                    }
                }
                .padding(20)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .cozyScreenBackground()
    }

    private func zoneLabel(_ text: String, systemImage: String, tone: CozyTone) -> some View {
        let colors = theme.palette.tone(tone)

        return HStack(spacing: 6) {
            Image(systemName: systemImage)
            Text(text)
        }
        .font(CozyFont.caption.weight(.heavy))
        .foregroundColor(colors.accent)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(colors.soft)
    }
}
