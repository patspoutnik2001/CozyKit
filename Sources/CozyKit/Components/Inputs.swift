import SwiftUI

public struct CozyTextField: View {
    @Environment(\.cozyTheme) private var theme
    @FocusState private var focused: Bool

    private let placeholder: String
    @Binding private var text: String
    private let systemImage: String?
    private let isSecure: Bool
    private let error: String?

    public init(_ placeholder: String, text: Binding<String>, systemImage: String? = nil,
                isSecure: Bool = false, error: String? = nil) {
        self.placeholder = placeholder
        self._text = text
        self.systemImage = systemImage
        self.isSecure = isSecure
        self.error = error
    }

    public var body: some View {
        let palette = theme.palette
        let shape = RoundedRectangle(cornerRadius: theme.radius.medium, style: .continuous)
        let borderColor: Color = error != nil
            ? palette.tone(.berry).face
            : (focused ? palette.tone(.blueberry).face : palette.border)

        return VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 10) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .foregroundColor(focused ? palette.tone(.blueberry).accent : palette.textSecondary)
                }
                Group {
                    if isSecure {
                        SecureField(placeholder, text: $text)
                    } else {
                        TextField(placeholder, text: $text)
                    }
                }
                .focused($focused)
                .font(CozyFont.body)
                .foregroundColor(palette.textPrimary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(shape.fill(focused ? palette.surface : palette.surfaceAlt))
            .overlay(shape.strokeBorder(borderColor, lineWidth: 2))
            .contentShape(shape)
            .onTapGesture { focused = true }
            .animation(.easeOut(duration: 0.15), value: focused)

            if let error {
                Label(error, systemImage: "exclamationmark.circle.fill")
                    .font(CozyFont.caption)
                    .foregroundColor(palette.tone(.berry).accent)
            }
        }
    }
}

public struct CozyToggleStyle: ToggleStyle {
    @Environment(\.cozyTheme) private var theme

    private let tone: CozyTone

    public init(tone: CozyTone = .matcha) {
        self.tone = tone
    }

    public func makeBody(configuration: Configuration) -> some View {
        let palette = theme.palette
        let colors = palette.tone(tone)
        let on = configuration.isOn

        return Button {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.7)) {
                configuration.isOn.toggle()
            }
            CozyHaptics.tap()
        } label: {
            HStack {
                configuration.label
                    .font(CozyFont.body)
                    .foregroundColor(palette.textPrimary)
                Spacer()
                ZStack(alignment: on ? .trailing : .leading) {
                    Capsule()
                        .fill(on ? colors.face : palette.border)
                        .frame(width: 54, height: 32)
                        .background(
                            Capsule()
                                .fill(on ? colors.depth : palette.borderDepth)
                                .offset(y: 3)
                        )
                    Circle()
                        .fill(Color.white)
                        .frame(width: 24, height: 24)
                        .shadow(color: Color.black.opacity(0.12), radius: 1, y: 1)
                        .padding(4)
                }
                .padding(.bottom, 3)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityValue(on ? Text("On") : Text("Off"))
        .accessibilityAddTraits(.isButton)
    }
}

public extension ToggleStyle where Self == CozyToggleStyle {
    static var cozy: CozyToggleStyle { CozyToggleStyle() }
    static func cozy(tone: CozyTone) -> CozyToggleStyle { CozyToggleStyle(tone: tone) }
}
