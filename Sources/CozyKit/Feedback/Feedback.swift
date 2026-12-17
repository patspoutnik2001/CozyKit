import SwiftUI

// MARK: - Confetti

/// A burst of confetti. Show it when something good happens; it draws itself, then goes quiet.
/// Respects "Reduce Motion".
public struct CozyConfetti: View {
    private struct Piece {
        let angle: Double
        let speed: Double
        let size: CGSize
        let spin: Double
        let tone: CozyTone
    }

    @Environment(\.cozyTheme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pieces: [Piece]
    @State private var start = Date()

    private let duration: Double

    public init(count: Int = 70, duration: Double = 2.6) {
        self.duration = duration
        let tones: [CozyTone] = [.matcha, .blueberry, .peach, .sunny, .berry, .lavender]
        _pieces = State(initialValue: (0..<count).map { i in
            Piece(angle: Double.random(in: (-Double.pi * 0.95)...(-Double.pi * 0.05)),
                  speed: Double.random(in: 260...620),
                  size: CGSize(width: CGFloat.random(in: 6...11), height: CGFloat.random(in: 10...16)),
                  spin: Double.random(in: -9...9),
                  tone: tones[i % tones.count])
        })
    }

    public var body: some View {
        Group {
            if reduceMotion {
                Color.clear
            } else {
                TimelineView(.animation) { timeline in
                    Canvas { context, size in
                        let t = timeline.date.timeIntervalSince(start)
                        guard t < duration else { return }
                        let origin = CGPoint(x: size.width / 2, y: size.height * 0.45)
                        let gravity = 900.0
                        for piece in pieces {
                            let x = origin.x + cos(piece.angle) * piece.speed * t
                            let y = origin.y + sin(piece.angle) * piece.speed * t + 0.5 * gravity * t * t
                            var layer = context
                            layer.opacity = min(1, (duration - t) / 0.6)
                            layer.translateBy(x: x, y: y)
                            layer.rotate(by: .radians(piece.spin * t))
                            let rect = CGRect(x: -piece.size.width / 2, y: -piece.size.height / 2,
                                              width: piece.size.width, height: piece.size.height)
                            layer.fill(Path(roundedRect: rect, cornerRadius: 2),
                                       with: .color(theme.palette.tone(piece.tone).face))
                        }
                    }
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

// MARK: - Feedback bar ("Correct!" / "Not quite")

/// Bottom banner shown after the user answers. Mochi cheers or comforts.
public struct CozyFeedbackBar: View {
    @Environment(\.cozyTheme) private var theme

    private let isCorrect: Bool
    private let title: String
    private let message: String?
    private let buttonTitle: LocalizedStringKey
    private let action: () -> Void

    public init(isCorrect: Bool, title: String, message: String? = nil,
                buttonTitle: LocalizedStringKey = "Continue", action: @escaping () -> Void) {
        self.isCorrect = isCorrect
        self.title = title
        self.message = message
        self.buttonTitle = buttonTitle
        self.action = action
    }

    public var body: some View {
        let colors = theme.palette.tone(isCorrect ? .matcha : .berry)
        return VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                MochiView(mood: isCorrect ? .cheer : .sad, size: 64)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(CozyFont.title)
                        .foregroundColor(colors.accent)
                    if let message {
                        Text(message)
                            .font(CozyFont.body)
                            .foregroundColor(colors.accent)
                    }
                }
                Spacer(minLength: 0)
            }
            CozyButton(buttonTitle, tone: isCorrect ? .matcha : .berry, action: action)
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, 12)
        .background(colors.soft.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) {
            Rectangle().fill(colors.face).frame(height: 2)
        }
        .onAppear {
            isCorrect ? CozyHaptics.success() : CozyHaptics.error()
        }
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }
}

// MARK: - Toast

private struct CozyToastModifier: ViewModifier {
    @Environment(\.cozyTheme) private var theme
    @Binding var isPresented: Bool
    let message: String
    let systemImage: String
    let tone: CozyTone
    let duration: Double

    func body(content: Content) -> some View {
        let colors = theme.palette.tone(tone)
        let shape = RoundedRectangle(cornerRadius: theme.radius.medium, style: .continuous)

        return content
            .overlay(alignment: .top) {
                if isPresented {
                    HStack(spacing: 10) {
                        Image(systemName: systemImage)
                        Text(message)
                    }
                    .font(CozyFont.headline)
                    .foregroundColor(colors.onFace)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 12)
                    .background(shape.fill(colors.face))
                    .background(shape.fill(colors.depth).offset(y: 4))
                    .padding(.top, 12)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .task {
                        try? await Task.sleep(nanoseconds: UInt64(duration * 1_000_000_000))
                        isPresented = false
                    }
                    .accessibilityElement(children: .combine)
                }
            }
            .animation(.spring(response: 0.4, dampingFraction: 0.7), value: isPresented)
    }
}

public extension View {
    /// Shows a small toast at the top that dismisses itself.
    func cozyToast(isPresented: Binding<Bool>, message: String,
                   systemImage: String = "checkmark.circle.fill",
                   tone: CozyTone = .matcha, duration: Double = 2.2) -> some View {
        modifier(CozyToastModifier(isPresented: isPresented, message: message,
                                   systemImage: systemImage, tone: tone, duration: duration))
    }
}

// MARK: - Empty state

public struct CozyEmptyState: View {
    @Environment(\.cozyTheme) private var theme

    private let mood: MochiMood
    private let title: String
    private let message: String
    private let actionTitle: LocalizedStringKey?
    private let action: (() -> Void)?

    public init(mood: MochiMood = .sleepy, title: String, message: String,
                actionTitle: LocalizedStringKey? = nil, action: (() -> Void)? = nil) {
        self.mood = mood
        self.title = title
        self.message = message
        self.actionTitle = actionTitle
        self.action = action
    }

    public var body: some View {
        VStack(spacing: 12) {
            MochiView(mood: mood, size: 150)
            Text(title)
                .font(CozyFont.title)
                .foregroundColor(theme.palette.textPrimary)
                .multilineTextAlignment(.center)
            Text(message)
                .font(CozyFont.body)
                .foregroundColor(theme.palette.textSecondary)
                .multilineTextAlignment(.center)
            if let actionTitle, let action {
                CozyButton(actionTitle, fullWidth: false, action: action)
                    .padding(.top, 8)
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Celebration screen

public struct CozyRewardStat: Identifiable {
    public let id = UUID()
    public let systemImage: String
    public let title: String
    public let value: String
    public let tone: CozyTone

    public init(systemImage: String, title: String, value: String, tone: CozyTone) {
        self.systemImage = systemImage
        self.title = title
        self.value = value
        self.tone = tone
    }
}

/// Full-screen "Lesson complete!" moment: confetti, cheering Mochi, reward tiles.
public struct CozyCelebrationView: View {
    @Environment(\.cozyTheme) private var theme

    private let title: String
    private let subtitle: String
    private let stats: [CozyRewardStat]
    private let buttonTitle: LocalizedStringKey
    private let action: () -> Void

    public init(title: String = "Lesson complete!", subtitle: String = "You are on a roll.",
                stats: [CozyRewardStat], buttonTitle: LocalizedStringKey = "Continue",
                action: @escaping () -> Void) {
        self.title = title
        self.subtitle = subtitle
        self.stats = stats
        self.buttonTitle = buttonTitle
        self.action = action
    }

    public var body: some View {
        let palette = theme.palette
        return ZStack {
            palette.background.ignoresSafeArea()
            CozyConfetti().ignoresSafeArea()

            VStack(spacing: 20) {
                Spacer()
                MochiView(mood: .cheer, size: 200)
                    .cozyAppear(delay: 0.05, offsetY: 40, scale: 0.5)
                Text(title)
                    .font(CozyFont.display)
                    .foregroundColor(palette.textPrimary)
                    .multilineTextAlignment(.center)
                    .cozyAppear(delay: 0.3)
                Text(subtitle)
                    .font(CozyFont.body)
                    .foregroundColor(palette.textSecondary)
                    .cozyAppear(delay: 0.4)

                HStack(spacing: 12) {
                    ForEach(Array(stats.enumerated()), id: \.element.id) { index, stat in
                        statTile(stat)
                            .cozyAppear(delay: 0.6 + Double(index) * 0.15, offsetY: 24, scale: 0.8)
                    }
                }
                .padding(.top, 8)

                Spacer()
                CozyButton(buttonTitle, action: action)
                    .cozyAppear(delay: 1.1)
            }
            .padding(24)
        }
    }

    private func statTile(_ stat: CozyRewardStat) -> some View {
        let colors = theme.palette.tone(stat.tone)
        let shape = RoundedRectangle(cornerRadius: theme.radius.medium, style: .continuous)
        return VStack(spacing: 0) {
            Text(stat.title.uppercased())
                .font(.system(.caption2, design: .rounded, weight: .heavy))
                .foregroundColor(colors.onFace)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
                .background(colors.face)
            HStack(spacing: 6) {
                Image(systemName: stat.systemImage)
                Text(stat.value)
            }
            .font(CozyFont.stat)
            .foregroundColor(colors.accent)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(theme.palette.surface)
        }
        .clipShape(shape)
        .overlay(shape.strokeBorder(colors.face, lineWidth: 2))
        .accessibilityElement(children: .combine)
    }
}
