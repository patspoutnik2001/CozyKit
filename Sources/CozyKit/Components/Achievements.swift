import SwiftUI

// MARK: - Streak week

public enum CozyStreakDayState: Equatable {
    case done, today, missed, upcoming

    var accessibilityName: LocalizedStringKey {
        switch self {
        case .done: return "Completed"
        case .today: return "Today"
        case .missed: return "Missed"
        case .upcoming: return "Upcoming"
        }
    }
}

/// A row of seven days showing which ones you practiced. Great under a "7 day streak" headline.
public struct CozyStreakWeek: View {
    @Environment(\.cozyTheme) private var theme

    private let states: [CozyStreakDayState]
    private let labels: [String]

    /// - Parameters:
    ///   - completed: one entry per day, in the order you show them.
    ///   - todayIndex: position of today. Days before it that are not completed show as missed,
    ///     days after it as upcoming. Pass `nil` to treat every open day as missed.
    ///   - labels: the letter above each day.
    public init(completed: [Bool], todayIndex: Int? = nil,
                labels: [String] = ["M", "T", "W", "T", "F", "S", "S"]) {
        self.states = CozyStreakWeek.states(completed: completed, todayIndex: todayIndex)
        self.labels = labels
    }

    /// Turns raw "did I practice?" flags into display states.
    public static func states(completed: [Bool], todayIndex: Int?) -> [CozyStreakDayState] {
        completed.enumerated().map { index, done in
            if done { return .done }
            guard let today = todayIndex else { return .missed }
            if index == today { return .today }
            return index < today ? .missed : .upcoming
        }
    }

    public var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(states.enumerated()), id: \.offset) { index, state in
                VStack(spacing: 8) {
                    Text(index < labels.count ? labels[index] : "")
                        .font(CozyFont.caption.weight(.heavy))
                        .foregroundColor(theme.palette.textSecondary)
                    dayCircle(state)
                        .cozyAppear(delay: Double(index) * 0.06, offsetY: 8, scale: 0.5)
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text(index < labels.count ? labels[index] : ""))
                .accessibilityValue(Text(state.accessibilityName))
            }
        }
    }

    private func dayCircle(_ state: CozyStreakDayState) -> some View {
        let p = theme.palette
        let flame = p.tone(.peach)
        let size: CGFloat = 38

        return ZStack {
            switch state {
            case .done:
                Image(systemName: "flame.fill")
                    .font(.system(size: 17, weight: .heavy))
                    .foregroundColor(flame.onFace)
                    .frame(width: size, height: size)
                    .background(Circle().fill(flame.face))
                    .background(Circle().fill(flame.depth).offset(y: 3))
            case .today:
                Image(systemName: "flame.fill")
                    .font(.system(size: 17, weight: .heavy))
                    .foregroundColor(flame.face.opacity(0.7))
                    .frame(width: size, height: size)
                    .background(Circle().fill(p.surface))
                    .overlay(
                        Circle().strokeBorder(flame.face, style: StrokeStyle(lineWidth: 2.5, dash: [5, 4]))
                    )
            case .missed:
                Image(systemName: "xmark")
                    .font(.system(size: 13, weight: .heavy))
                    .foregroundColor(p.textSecondary.opacity(0.7))
                    .frame(width: size, height: size)
                    .background(Circle().fill(p.surfaceAlt))
            case .upcoming:
                Color.clear
                    .frame(width: size, height: size)
                    .overlay(Circle().strokeBorder(p.border, lineWidth: 2.5))
            }
        }
        .padding(.bottom, 3)
    }
}

// MARK: - Achievement badge

struct CozyHexagon: Shape {
    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        var p = Path()
        for i in 0..<6 {
            let angle = Double.pi / 180 * (Double(i) * 60 - 90)
            let point = CGPoint(x: center.x + radius * CGFloat(cos(angle)),
                                y: center.y + radius * CGFloat(sin(angle)))
            if i == 0 {
                p.move(to: point)
            } else {
                p.addLine(to: point)
            }
        }
        p.closeSubpath()
        return p
    }
}

/// A hexagon medal: locked (gray), in progress (with a bar) or unlocked (colored, with a sparkle burst).
public struct CozyAchievementBadge: View {
    @Environment(\.cozyTheme) private var theme

    private let title: String
    private let subtitle: String?
    private let systemImage: String
    private let tone: CozyTone
    private let isUnlocked: Bool
    private let progress: Double?
    private let size: CGFloat

    /// - Parameter progress: 0 to 1, shown as a small bar while the badge is still locked.
    public init(_ title: String, subtitle: String? = nil, systemImage: String,
                tone: CozyTone = .sunny, isUnlocked: Bool, progress: Double? = nil, size: CGFloat = 84) {
        self.title = title
        self.subtitle = subtitle
        self.systemImage = systemImage
        self.tone = tone
        self.isUnlocked = isUnlocked
        self.progress = progress
        self.size = size
    }

    public var body: some View {
        let p = theme.palette

        return VStack(spacing: 8) {
            medal
                .cozyPop(trigger: isUnlocked, amount: 1.2)
                .overlay(CozySparkleBurst(trigger: isUnlocked, radius: size * 0.8))
            Text(title)
                .font(CozyFont.headline)
                .foregroundColor(isUnlocked ? p.textPrimary : p.textSecondary)
                .multilineTextAlignment(.center)
            if let subtitle {
                Text(subtitle)
                    .font(CozyFont.caption)
                    .foregroundColor(p.textSecondary)
                    .multilineTextAlignment(.center)
            }
            if !isUnlocked, let progress {
                CozyProgressBar(value: progress, tone: tone, height: 10)
                    .frame(width: size * 0.9)
            }
        }
        .frame(width: size + 24)
        .accessibilityElement(children: .combine)
        .accessibilityValue(isUnlocked ? Text("Unlocked") : Text("Locked"))
    }

    private var medal: some View {
        let p = theme.palette
        let colors = isUnlocked ? p.tone(tone) : p.disabled
        let line = size * 0.12

        return ZStack {
            hexagon(colors.depth, line: line).offset(y: 5)
            hexagon(colors.face, line: line)
            // glossy highlight
            Capsule()
                .fill(Color.white.opacity(isUnlocked ? 0.38 : 0.25))
                .frame(width: size * 0.3, height: size * 0.07)
                .rotationEffect(.degrees(-38))
                .offset(x: -size * 0.18, y: -size * 0.27)
            Image(systemName: isUnlocked ? systemImage : "lock.fill")
                .font(.system(size: size * 0.38, weight: .heavy, design: .rounded))
                .foregroundColor(colors.onFace)
        }
        .frame(width: size, height: size + 5)
    }

    /// Hexagon with softly rounded corners (filled plus a round-joined stroke of the same color).
    private func hexagon(_ color: Color, line: CGFloat) -> some View {
        ZStack {
            CozyHexagon().fill(color)
            CozyHexagon().stroke(color, style: StrokeStyle(lineWidth: line, lineJoin: .round))
        }
        .padding(line / 2)
        .frame(width: size, height: size)
    }
}
