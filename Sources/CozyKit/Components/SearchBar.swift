import SwiftUI

/// Pill-shaped search field with a clear button and an animated "Cancel".
public struct CozySearchBar: View {
    @Environment(\.cozyTheme) private var theme
    @FocusState private var focused: Bool

    @Binding private var text: String

    private let placeholder: LocalizedStringKey
    private let onSubmit: (() -> Void)?

    public init(text: Binding<String>, placeholder: LocalizedStringKey = "Search",
                onSubmit: (() -> Void)? = nil) {
        self._text = text
        self.placeholder = placeholder
        self.onSubmit = onSubmit
    }

    public var body: some View {
        let p = theme.palette
        let focusTone = p.tone(.blueberry)

        return HStack(spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 16, weight: .heavy, design: .rounded))
                    .foregroundColor(focused ? focusTone.accent : p.textSecondary)

                TextField(placeholder, text: $text)
                    .focused($focused)
                    .font(CozyFont.body)
                    .foregroundColor(p.textPrimary)
                    .submitLabel(.search)
                    .onSubmit { onSubmit?() }

                if !text.isEmpty {
                    Button {
                        text = ""
                        CozyHaptics.tap()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(p.textSecondary)
                    }
                    .buttonStyle(.plain)
                    .transition(.scale.combined(with: .opacity))
                    .accessibilityLabel("Clear")
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Capsule().fill(focused ? p.surface : p.surfaceAlt))
            .overlay(Capsule().strokeBorder(focused ? focusTone.face : p.border, lineWidth: 2))
            .contentShape(Capsule())
            .onTapGesture { focused = true }

            if focused {
                Button("Cancel") {
                    text = ""
                    focused = false
                }
                .font(CozyFont.buttonSmall)
                .foregroundColor(focusTone.accent)
                .buttonStyle(.plain)
                .transition(.move(edge: .trailing).combined(with: .opacity))
            }
        }
        .animation(CozyMotion.snappy, value: focused)
        .animation(CozyMotion.snappy, value: text.isEmpty)
    }
}
