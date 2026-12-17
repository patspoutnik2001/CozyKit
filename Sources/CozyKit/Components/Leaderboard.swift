import SwiftUI

public enum CozyRankTrend: Equatable {
    case up, down, steady
}

/// One line of a leaderboard: rank (gold, silver and bronze for the top three), avatar, name,
/// trend arrow and XP. Highlight the current user with `isCurrentUser`.
///
/// Put the rows inside a `CozyListSection` with `CozyListDivider(leadingInset: 16)` between them.
public struct CozyLeaderboardRow: View {
    @Environment(\.cozyTheme) private var theme

    private let rank: Int
    private let name: String
    private let xp: Int
    private let avatarTone: CozyTone
    private let trend: CozyRankTrend
    private let isCurrentUser: Bool

    public init(rank: Int, name: String, xp: Int, avatarTone: CozyTone = .lavender,
                trend: CozyRankTrend = .steady, isCurrentUser: Bool = false) {
        self.rank = rank
        self.name = name
        self.xp = xp
        self.avatarTone = avatarTone
        self.trend = trend
        self.isCurrentUser = isCurrentUser
    }

    /// Gold, silver and bronze. `nil` from rank 4 on.
    private var medalTone: CozyTone? {
        switch rank {
        case 1: return .sunny
        case 2: return .custom(hex: 0xC5CCD6, name: "Silver")
        case 3: return .custom(hex: 0xE0A47A, name: "Bronze")
        default: return nil
        }
    }

    public var body: some View {
        let p = theme.palette
        let highlight = p.tone(.blueberry)

        return HStack(spacing: 12) {
            rankView
            CozyAvatar(initials: String(name.prefix(2)), tone: avatarTone, size: 44)
            Text(name)
                .font(CozyFont.headline)
                .foregroundColor(isCurrentUser ? highlight.accent : p.textPrimary)
                .lineLimit(1)
            Spacer(minLength: 8)
            trendView
            HStack(spacing: 4) {
                Image(systemName: "bolt.fill")
                    .foregroundColor(p.tone(.sunny).face)
                Text("\(xp)")
                    .font(CozyFont.stat)
                    .foregroundColor(p.textPrimary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(isCurrentUser ? highlight.soft : Color.clear)
        .overlay(alignment: .leading) {
            if isCurrentUser {
                Rectangle().fill(highlight.face).frame(width: 4)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Rank \(rank), \(name)"))
        .accessibilityValue(Text("\(xp) XP"))
    }

    @ViewBuilder
    private var rankView: some View {
        if let medalTone {
            let colors = theme.palette.tone(medalTone)
            Text("\(rank)")
                .font(.system(size: 17, weight: .heavy, design: .rounded))
                .foregroundColor(colors.onFace)
                .frame(width: 34, height: 34)
                .background(Circle().fill(colors.face))
                .background(Circle().fill(colors.depth).offset(y: 3))
                .padding(.bottom, 3)
        } else {
            Text("\(rank)")
                .font(.system(size: 17, weight: .heavy, design: .rounded))
                .foregroundColor(theme.palette.textSecondary)
                .frame(width: 34, height: 34)
        }
    }

    @ViewBuilder
    private var trendView: some View {
        switch trend {
        case .up:
            Image(systemName: "arrow.up")
                .font(.system(size: 13, weight: .heavy, design: .rounded))
                .foregroundColor(theme.palette.tone(.matcha).accent)
        case .down:
            Image(systemName: "arrow.down")
                .font(.system(size: 13, weight: .heavy, design: .rounded))
                .foregroundColor(theme.palette.tone(.berry).accent)
        case .steady:
            EmptyView()
        }
    }
}
