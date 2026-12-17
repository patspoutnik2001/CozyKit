import SwiftUI
import CozyKit

/// Profile tab: avatar, level, key numbers, weekly streak and achievement badges.
public struct CozyProfileScreen: View {
    @Environment(\.cozyTheme) private var theme

    private let user: CozyUser
    private let achievements: [CozyAchievement]
    private let completedDays: [Bool]
    private let todayIndex: Int?
    private let onSettings: () -> Void
    private let onEdit: (() -> Void)?

    public init(user: CozyUser,
                achievements: [CozyAchievement] = CozySampleData.achievements,
                completedDays: [Bool] = CozySampleData.completedDays,
                todayIndex: Int? = 4,
                onSettings: @escaping () -> Void,
                onEdit: (() -> Void)? = nil) {
        self.user = user
        self.achievements = achievements
        self.completedDays = completedDays
        self.todayIndex = todayIndex
        self.onSettings = onSettings
        self.onEdit = onEdit
    }

    public var body: some View {
        let p = theme.palette

        return VStack(spacing: 0) {
            CozyNavigationBar("Profile") {
                CozyIconButton(systemImage: "gearshape.fill", label: "Settings", action: onSettings)
            }

            ScrollView {
                VStack(spacing: 22) {
                    VStack(spacing: 10) {
                        CozyAvatar(initials: user.initials, tone: user.avatarTone, size: 96)
                        Text(user.name)
                            .font(CozyFont.display)
                            .foregroundColor(p.textPrimary)
                        if let onEdit {
                            CozyButton("Edit profile", systemImage: "pencil", tone: .blueberry,
                                       variant: .outline, size: .small, fullWidth: false, action: onEdit)
                        }
                    }

                    CozyCard {
                        CozyLevelBar(level: user.level, xp: user.xp, goal: user.xpGoal)
                    }

                    HStack(alignment: .top, spacing: 12) {
                        statTile(systemImage: "flame.fill", value: "\(user.streak)", label: "Day streak", tone: .peach)
                        statTile(systemImage: "bolt.fill", value: "\(user.level * user.xpGoal + user.xp)",
                                 label: "Total XP", tone: .sunny)
                        statTile(systemImage: "diamond.fill", value: "\(user.gems)", label: "Gems", tone: .blueberry)
                    }

                    CozyCard {
                        VStack(alignment: .leading, spacing: 14) {
                            Text("This week")
                                .font(CozyFont.headline)
                                .foregroundColor(p.textPrimary)
                            CozyStreakWeek(completed: completedDays, todayIndex: todayIndex)
                        }
                    }

                    VStack(alignment: .leading, spacing: 14) {
                        Text("Achievements")
                            .font(CozyFont.title)
                            .foregroundColor(p.textPrimary)
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), alignment: .top), count: 3),
                                  spacing: 18) {
                            ForEach(achievements) { achievement in
                                CozyAchievementBadge(achievement.title, subtitle: achievement.subtitle,
                                                     systemImage: achievement.systemImage,
                                                     tone: achievement.tone,
                                                     isUnlocked: achievement.isUnlocked,
                                                     progress: achievement.progress, size: 64)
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

    private func statTile(systemImage: String, value: String, label: String, tone: CozyTone) -> some View {
        let p = theme.palette
        let colors = p.tone(tone)

        return CozyCard(padding: 12) {
            VStack(spacing: 4) {
                Image(systemName: systemImage)
                    .font(.system(size: 22, weight: .heavy))
                    .foregroundColor(colors.face)
                Text(value)
                    .font(CozyFont.stat)
                    .foregroundColor(colors.accent)
                    .minimumScaleFactor(0.7)
                    .lineLimit(1)
                Text(label)
                    .font(CozyFont.caption)
                    .foregroundColor(p.textSecondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity)
        }
    }
}
