import SwiftUI

public enum CozyChoiceState {
    case idle, selected, correct, wrong
}

/// Answer option for quizzes, onboarding questions, settings pickers.
public struct CozyChoiceTile: View {
    @Environment(\.cozyTheme) private var theme

    private let title: String
    private let subtitle: String?
    private let leading: String?
    private let state: CozyChoiceState
    private let action: () -> Void

    /// - Parameter leading: usually an emoji, shown big on the left.
    public init(_ title: String, subtitle: String? = nil, leading: String? = nil,
                state: CozyChoiceState = .idle, action: @escaping () -> Void) {
        self.title = title
        self.subtitle = subtitle
        self.leading = leading
        self.state = state
        self.action = action
    }

    public var body: some View {
        let palette = theme.palette
        let textColor: Color = {
            switch state {
            case .idle: return palette.textPrimary
            case .selected: return palette.tone(.blueberry).accent
            case .correct: return palette.tone(.matcha).accent
            case .wrong: return palette.tone(.berry).accent
            }
        }()

        return Button(action: action) {
            HStack(spacing: 14) {
                if let leading {
                    Text(leading).font(.system(.title, design: .rounded))
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(CozyFont.headline)
                        .foregroundColor(textColor)
                    if let subtitle {
                        Text(subtitle)
                            .font(CozyFont.caption)
                            .foregroundColor(palette.textSecondary)
                    }
                }
                Spacer(minLength: 8)
                if state == .correct {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(palette.tone(.matcha).face)
                        .font(.title2)
                } else if state == .wrong {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(palette.tone(.berry).face)
                        .font(.title2)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(CozyChoiceStyle(state: state))
        .cozyShake(when: state == .wrong)
        .cozyPop(trigger: state == .correct, amount: 1.04)
        .overlay(alignment: .trailing) {
            CozySparkleBurst(trigger: state == .correct)
                .padding(.trailing, 24)
        }
        .accessibilityAddTraits(state == .idle ? [] : .isSelected)
    }
}

struct CozyChoiceStyle: ButtonStyle {
    @Environment(\.cozyTheme) private var theme
    let state: CozyChoiceState

    private func colors() -> (fill: Color, stroke: Color, edge: Color) {
        let p = theme.palette
        switch state {
        case .idle:
            return (p.surface, p.border, p.borderDepth)
        case .selected:
            let t = p.tone(.blueberry)
            return (t.soft, t.face, t.depth)
        case .correct:
            let t = p.tone(.matcha)
            return (t.soft, t.face, t.depth)
        case .wrong:
            let t = p.tone(.berry)
            return (t.soft, t.face, t.depth)
        }
    }

    func makeBody(configuration: Configuration) -> some View {
        let c = colors()
        let depth: CGFloat = 4
        let shape = RoundedRectangle(cornerRadius: theme.radius.medium, style: .continuous)

        return configuration.label
            .background(shape.fill(c.fill))
            .overlay(shape.strokeBorder(c.stroke, lineWidth: 2))
            .contentShape(shape)
            .offset(y: configuration.isPressed ? depth : 0)
            .background(shape.fill(c.edge).offset(y: depth))
            .padding(.bottom, depth)
            .animation(.spring(response: 0.18, dampingFraction: 0.7), value: configuration.isPressed)
            .animation(.easeOut(duration: 0.15), value: state)
            .onChange(of: configuration.isPressed) { pressed in
                if pressed { CozyHaptics.tap() }
            }
    }
}
