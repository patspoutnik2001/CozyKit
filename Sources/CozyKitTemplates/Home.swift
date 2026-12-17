import SwiftUI
import CozyKit

/// The main "Learn" tab: stats in the top bar, level, weekly streak and the lesson path.
public struct CozyHomeScreen: View {
    @Environment(\.cozyTheme) private var theme

    private let user: CozyUser
    private let unitTitle: String
    private let pathItems: [CozyPathItem]
    private let completedDays: [Bool]
    private let todayIndex: Int?
    private let onSelectLesson: (CozyPathItem) -> Void

    public init(user: CozyUser,
                unitTitle: String = "Unit 3 · Greetings",
                pathItems: [CozyPathItem],
                completedDays: [Bool] = CozySampleData.completedDays,
                todayIndex: Int? = 4,
                onSelectLesson: @escaping (CozyPathItem) -> Void) {
        self.user = user
        self.unitTitle = unitTitle
        self.pathItems = pathItems
        self.completedDays = completedDays
        self.todayIndex = todayIndex
        self.onSelectLesson = onSelectLesson
    }

    public var body: some View {
        let p = theme.palette

        return VStack(spacing: 0) {
            CozyNavigationBar("Learn", subtitle: unitTitle) {
                HStack(spacing: 10) {
                    CozyStatPill.streak(user.streak)
                    CozyStatPill.hearts(user.hearts)
                }
            }

            ScrollView {
                VStack(spacing: 22) {
                    CozyCard {
                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                Text("Hi, \(user.firstName)!")
                                    .font(CozyFont.title)
                                    .foregroundColor(p.textPrimary)
                                Spacer()
                                CozyStatPill.gems(user.gems)
                            }
                            CozyLevelBar(level: user.level, xp: user.xp, goal: user.xpGoal)
                        }
                    }

                    CozyCard {
                        VStack(alignment: .leading, spacing: 14) {
                            Text("This week")
                                .font(CozyFont.headline)
                                .foregroundColor(p.textPrimary)
                            CozyStreakWeek(completed: completedDays, todayIndex: todayIndex)
                        }
                    }

                    Text("Your path")
                        .font(CozyFont.title)
                        .foregroundColor(p.textPrimary)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    CozyLessonPath(items: pathItems, onSelect: onSelectLesson)
                        .padding(.bottom, 12)
                }
                .padding(20)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .cozyScreenBackground()
    }
}
