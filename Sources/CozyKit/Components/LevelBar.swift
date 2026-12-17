import SwiftUI

/// Level badge plus an XP progress bar. When `level` goes up the badge pops with a sparkle burst.
///
/// The bar shows `xp` out of `goal` for the current level; when the user levels up, set
/// `level += 1` and reset `xp` to the leftover amount.
public struct CozyLevelBar: View {
    @Environment(\.cozyTheme) private var theme
    @State private var burst = false

    private let level: Int
    private let xp: Int
    private let goal: Int
    private let tone: CozyTone

    public init(level: Int, xp: Int, goal: Int, tone: CozyTone = .sunny) {
        self.level = level
        self.xp = xp
        self.goal = goal
        self.tone = tone
    }

    private var fraction: Double {
        goal > 0 ? Double(xp) / Double(goal) : 0
    }

    public var body: some View {
        let p = theme.palette

        return HStack(spacing: 14) {
            badge
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Level \(level)")
                        .font(CozyFont.headline)
                        .foregroundColor(p.textPrimary)
                    Spacer()
                    Text("\(xp) / \(goal) XP")
                        .font(CozyFont.caption)
                        .foregroundColor(p.textSecondary)
                        .contentTransition(.numericText())
                }
                CozyProgressBar(value: fraction, tone: tone, height: 14)
            }
        }
        .animation(CozyMotion.snappy, value: xp)
        .onChange(of: level) { _ in
            burst = true
            CozyHaptics.success()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) { burst = false }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Level \(level)"))
        .accessibilityValue(Text("\(xp) of \(goal) XP"))
    }

    private var badge: some View {
        let colors = theme.palette.tone(tone)

        return Text("\(level)")
            .font(.system(size: 24, weight: .heavy, design: .rounded))
            .foregroundColor(colors.onFace)
            .contentTransition(.numericText())
            .frame(width: 56, height: 56)
            .background(Circle().fill(colors.face))
            .overlay(Circle().strokeBorder(Color.white.opacity(0.35), lineWidth: 3).padding(5))
            .background(Circle().fill(colors.depth).offset(y: 4))
            .padding(.bottom, 4)
            .cozyPop(trigger: level, amount: 1.3)
            .overlay(CozySparkleBurst(trigger: burst, radius: 54))
    }
}

/// A short "+25 XP" label that floats up and fades each time `trigger` changes.
/// Put it in an overlay next to whatever just earned the points.
public struct CozyFloatingText: View {
    @Environment(\.cozyTheme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var lift: CGFloat = 0
    @State private var opacity: Double = 0

    private let text: String
    private let trigger: Int
    private let tone: CozyTone

    /// - Parameter trigger: increase it (for example `count += 1`) every time the label should play.
    public init(_ text: String, trigger: Int, tone: CozyTone = .sunny) {
        self.text = text
        self.trigger = trigger
        self.tone = tone
    }

    public var body: some View {
        Text(text)
            .font(CozyFont.title)
            .foregroundColor(theme.palette.tone(tone).accent)
            .offset(y: lift)
            .opacity(opacity)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
            .onChange(of: trigger) { _ in
                guard !reduceMotion else { return }
                lift = 0
                opacity = 1
                // animate on the next run loop so the reset above is rendered first
                DispatchQueue.main.async {
                    withAnimation(.easeOut(duration: 1.0)) {
                        lift = -56
                        opacity = 0
                    }
                }
            }
    }
}
