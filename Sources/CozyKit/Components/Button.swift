import SwiftUI

public enum CozyButtonSize {
    case small, medium, large

    var verticalPadding: CGFloat {
        switch self {
        case .small: return 8
        case .medium: return 12
        case .large: return 16
        }
    }

    var horizontalPadding: CGFloat {
        switch self {
        case .small: return 14
        case .medium: return 20
        case .large: return 24
        }
    }

    /// Height of the chunky 3D edge under the button.
    var depth: CGFloat {
        switch self {
        case .small: return 3
        case .medium: return 4
        case .large: return 5
        }
    }

    var font: Font {
        self == .small ? CozyFont.buttonSmall : CozyFont.button
    }
}

/// Solid, tactile button: it sits on a thick edge and sinks when pressed.
public struct CozyButtonStyle: ButtonStyle {
    @Environment(\.cozyTheme) private var theme
    @Environment(\.isEnabled) private var isEnabled

    private let tone: CozyTone
    private let size: CozyButtonSize
    private let fullWidth: Bool

    public init(tone: CozyTone = .matcha, size: CozyButtonSize = .large, fullWidth: Bool = true) {
        self.tone = tone
        self.size = size
        self.fullWidth = fullWidth
    }

    public func makeBody(configuration: Configuration) -> some View {
        let colors = isEnabled ? theme.palette.tone(tone) : theme.palette.disabled
        let depth = size.depth
        let shape = RoundedRectangle(cornerRadius: theme.radius.medium, style: .continuous)

        return configuration.label
            .font(size.font)
            .foregroundColor(colors.onFace)
            .padding(.horizontal, size.horizontalPadding)
            .padding(.vertical, size.verticalPadding)
            .frame(maxWidth: fullWidth ? .infinity : nil)
            .background(shape.fill(colors.face))
            .contentShape(shape)
            .offset(y: configuration.isPressed ? depth : 0)
            .background(shape.fill(colors.depth).offset(y: depth))
            .padding(.bottom, depth)
            .animation(.spring(response: 0.18, dampingFraction: 0.7), value: configuration.isPressed)
            .onChange(of: configuration.isPressed) { pressed in
                if pressed { CozyHaptics.tap() }
            }
    }
}

/// Quiet sibling of `CozyButtonStyle`: white face, soft border, colored label.
public struct CozyOutlineButtonStyle: ButtonStyle {
    @Environment(\.cozyTheme) private var theme
    @Environment(\.isEnabled) private var isEnabled

    private let tone: CozyTone
    private let size: CozyButtonSize
    private let fullWidth: Bool

    public init(tone: CozyTone = .blueberry, size: CozyButtonSize = .large, fullWidth: Bool = true) {
        self.tone = tone
        self.size = size
        self.fullWidth = fullWidth
    }

    public func makeBody(configuration: Configuration) -> some View {
        let palette = theme.palette
        let textColor = isEnabled ? palette.tone(tone).accent : palette.textSecondary.opacity(0.6)
        let depth = size.depth
        let shape = RoundedRectangle(cornerRadius: theme.radius.medium, style: .continuous)

        return configuration.label
            .font(size.font)
            .foregroundColor(textColor)
            .padding(.horizontal, size.horizontalPadding)
            .padding(.vertical, size.verticalPadding)
            .frame(maxWidth: fullWidth ? .infinity : nil)
            .background(shape.fill(palette.surface))
            .overlay(shape.strokeBorder(palette.border, lineWidth: 2))
            .contentShape(shape)
            .offset(y: configuration.isPressed ? depth : 0)
            .background(shape.fill(palette.borderDepth).offset(y: depth))
            .padding(.bottom, depth)
            .animation(.spring(response: 0.18, dampingFraction: 0.7), value: configuration.isPressed)
            .onChange(of: configuration.isPressed) { pressed in
                if pressed { CozyHaptics.tap() }
            }
    }
}

public extension ButtonStyle where Self == CozyButtonStyle {
    static var cozy: CozyButtonStyle { CozyButtonStyle() }

    static func cozy(tone: CozyTone = .matcha, size: CozyButtonSize = .large,
                     fullWidth: Bool = true) -> CozyButtonStyle {
        CozyButtonStyle(tone: tone, size: size, fullWidth: fullWidth)
    }
}

public extension ButtonStyle where Self == CozyOutlineButtonStyle {
    static func cozyOutline(tone: CozyTone = .blueberry, size: CozyButtonSize = .large,
                            fullWidth: Bool = true) -> CozyOutlineButtonStyle {
        CozyOutlineButtonStyle(tone: tone, size: size, fullWidth: fullWidth)
    }
}

/// Convenience wrapper: title + optional SF Symbol.
public struct CozyButton: View {
    public enum Variant { case solid, outline }

    @Environment(\.cozyTheme) private var theme

    private let title: LocalizedStringKey
    private let systemImage: String?
    private let tone: CozyTone
    private let variant: Variant
    private let size: CozyButtonSize
    private let fullWidth: Bool
    private let isLoading: Bool
    private let action: () -> Void

    public init(_ title: LocalizedStringKey,
                systemImage: String? = nil,
                tone: CozyTone = .matcha,
                variant: Variant = .solid,
                size: CozyButtonSize = .large,
                fullWidth: Bool = true,
                isLoading: Bool = false,
                action: @escaping () -> Void) {
        self.title = title
        self.systemImage = systemImage
        self.tone = tone
        self.variant = variant
        self.size = size
        self.fullWidth = fullWidth
        self.isLoading = isLoading
        self.action = action
    }

    private var loaderColor: Color {
        let colors = theme.palette.tone(tone)
        return variant == .solid ? colors.onFace : colors.accent
    }

    public var body: some View {
        let button = Button(action: { if !isLoading { action() } }) {
            ZStack {
                HStack(spacing: 8) {
                    if let systemImage {
                        Image(systemName: systemImage)
                    }
                    Text(title)
                }
                .opacity(isLoading ? 0 : 1)

                if isLoading {
                    CozyLoader(color: loaderColor, size: 9)
                        .transition(.scale(scale: 0.5).combined(with: .opacity))
                }
            }
            .animation(CozyMotion.snappy, value: isLoading)
        }
        switch variant {
        case .solid:
            button.buttonStyle(CozyButtonStyle(tone: tone, size: size, fullWidth: fullWidth))
        case .outline:
            button.buttonStyle(CozyOutlineButtonStyle(tone: tone, size: size, fullWidth: fullWidth))
        }
    }
}
