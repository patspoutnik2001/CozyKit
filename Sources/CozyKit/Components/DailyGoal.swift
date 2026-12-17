import SwiftUI

/// Big progress ring for a daily goal. It turns green and celebrates when the goal is reached.
public struct CozyDailyGoalRing: View {
    @Environment(\.cozyTheme) private var theme

    private let current: Int
    private let goal: Int
    private let unit: String
    private let tone: CozyTone
    private let size: CGFloat

    /// - Parameters:
    ///   - current: what the user has done so far (for example minutes practiced).
    ///   - goal: the target. The ring is full when `current >= goal`.
    ///   - unit: shown under the number, for example "min".
    public init(current: Int, goal: Int, unit: String = "", tone: CozyTone = .sunny, size: CGFloat = 150) {
        self.current = current
        self.goal = goal
        self.unit = unit
        self.tone = tone
        self.size = size
    }

    private var isDone: Bool { goal > 0 && current >= goal }
    private var progress: Double { goal > 0 ? min(Double(current) / Double(goal), 1) : 0 }

    public var body: some View {
        let p = theme.palette
        let doneColors = p.tone(.matcha)

        return ZStack {
            CozyProgressRing(value: progress, tone: isDone ? .matcha : tone, lineWidth: size * 0.11)
                .frame(width: size, height: size)

            VStack(spacing: 2) {
                if isDone {
                    Image(systemName: "checkmark")
                        .font(.system(size: size * 0.3, weight: .heavy, design: .rounded))
                        .foregroundColor(doneColors.accent)
                        .transition(.scale.combined(with: .opacity))
                    Text("Goal reached!")
                        .font(CozyFont.caption.weight(.heavy))
                        .foregroundColor(doneColors.accent)
                } else {
                    Text("\(current)")
                        .font(.system(size: size * 0.3, weight: .heavy, design: .rounded))
                        .foregroundColor(p.textPrimary)
                        .contentTransition(.numericText())
                    Text(unit.isEmpty ? "of \(goal)" : "of \(goal) \(unit)")
                        .font(CozyFont.caption)
                        .foregroundColor(p.textSecondary)
                }
            }
        }
        .animation(CozyMotion.snappy, value: current)
        .cozyPop(trigger: isDone, amount: 1.1)
        .overlay(CozySparkleBurst(trigger: isDone, radius: size * 0.62))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Daily goal"))
        .accessibilityValue(Text(unit.isEmpty ? "\(current) of \(goal)" : "\(current) of \(goal) \(unit)"))
    }
}
