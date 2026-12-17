import SwiftUI

/// Chunky progress bar with a glossy highlight.
public struct CozyProgressBar: View {
    @Environment(\.cozyTheme) private var theme

    @State private var isShining = false

    private let value: Double
    private let tone: CozyTone
    private let height: CGFloat

    public init(value: Double, tone: CozyTone = .matcha, height: CGFloat = 16) {
        self.value = value
        self.tone = tone
        self.height = height
    }

    private var clamped: Double { min(max(value, 0), 1) }

    public var body: some View {
        let colors = theme.palette.tone(tone)
        return GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(theme.palette.surfaceAlt)
                if clamped > 0 {
                    Capsule()
                        .fill(colors.face)
                        .frame(width: max(height, geo.size.width * clamped))
                        .overlay(alignment: .top) {
                            Capsule()
                                .fill(Color.white.opacity(0.35))
                                .frame(height: height * 0.26)
                                .padding(.horizontal, height * 0.4)
                                .padding(.top, height * 0.2)
                        }
                        .cozyShimmer(isActive: isShining)
                }
            }
        }
        .frame(height: height)
        .animation(.spring(response: 0.45, dampingFraction: 0.8), value: clamped)
        .onChange(of: clamped) { _ in
            isShining = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.3) { isShining = false }
        }
        .accessibilityElement()
        .accessibilityValue(Text("\(Int(clamped * 100)) percent"))
    }
}

/// Circular progress ring (used around the current lesson node).
public struct CozyProgressRing: View {
    @Environment(\.cozyTheme) private var theme

    private let value: Double
    private let tone: CozyTone
    private let lineWidth: CGFloat

    public init(value: Double, tone: CozyTone = .sunny, lineWidth: CGFloat = 8) {
        self.value = value
        self.tone = tone
        self.lineWidth = lineWidth
    }

    public var body: some View {
        let clamped = min(max(value, 0), 1)
        return ZStack {
            Circle().stroke(theme.palette.border, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: clamped)
                .stroke(theme.palette.tone(tone).face,
                        style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
        .animation(.spring(response: 0.5, dampingFraction: 0.8), value: clamped)
        .padding(lineWidth / 2)
    }
}

/// Gamified counters: streak, hearts, gems, XP.
public struct CozyStatPill: View {
    @Environment(\.cozyTheme) private var theme

    private let systemImage: String
    private let value: String
    private let tone: CozyTone
    private let animatesIcon: Bool

    /// - Parameter animatesIcon: makes the icon gently pulse (nice for a streak flame).
    public init(systemImage: String, value: String, tone: CozyTone, animatesIcon: Bool = false) {
        self.systemImage = systemImage
        self.value = value
        self.tone = tone
        self.animatesIcon = animatesIcon
    }

    public var body: some View {
        let colors = theme.palette.tone(tone)
        return HStack(spacing: 6) {
            Image(systemName: systemImage)
                .font(.system(size: 20, weight: .heavy, design: .rounded))
                .foregroundColor(colors.face)
                .cozyPulse(scale: 1.14, duration: 0.8, isActive: animatesIcon)
            Text(value)
                .font(CozyFont.stat)
                .foregroundColor(colors.accent)
                .contentTransition(.numericText())
        }
        .cozyPop(trigger: value, amount: 1.2)
        .accessibilityElement(children: .combine)
    }

    public static func streak(_ days: Int) -> CozyStatPill {
        CozyStatPill(systemImage: "flame.fill", value: "\(days)", tone: .peach, animatesIcon: true)
    }

    public static func hearts(_ count: Int) -> CozyStatPill {
        CozyStatPill(systemImage: "heart.fill", value: "\(count)", tone: .berry)
    }

    public static func gems(_ count: Int) -> CozyStatPill {
        CozyStatPill(systemImage: "diamond.fill", value: "\(count)", tone: .blueberry)
    }

    public static func xp(_ count: Int) -> CozyStatPill {
        CozyStatPill(systemImage: "bolt.fill", value: "\(count)", tone: .sunny)
    }
}
