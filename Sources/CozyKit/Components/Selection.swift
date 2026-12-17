import SwiftUI

/// The tick mark of a checkbox. Animates by trimming the path.
struct CozyCheckShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX + rect.width * 0.12, y: rect.minY + rect.height * 0.55))
        p.addLine(to: CGPoint(x: rect.minX + rect.width * 0.40, y: rect.minY + rect.height * 0.82))
        p.addLine(to: CGPoint(x: rect.minX + rect.width * 0.88, y: rect.minY + rect.height * 0.22))
        return p
    }
}

/// Springy checkbox with a drawn-on tick.
public struct CozyCheckbox: View {
    @Environment(\.cozyTheme) private var theme

    @Binding private var isOn: Bool

    private let label: LocalizedStringKey?
    private let tone: CozyTone

    public init(isOn: Binding<Bool>, label: LocalizedStringKey? = nil, tone: CozyTone = .matcha) {
        self._isOn = isOn
        self.label = label
        self.tone = tone
    }

    public var body: some View {
        let p = theme.palette

        return Button {
            withAnimation(CozyMotion.pop) { isOn.toggle() }
            CozyHaptics.tap()
        } label: {
            HStack(spacing: 12) {
                box
                if let label {
                    Text(label)
                        .font(CozyFont.body)
                        .foregroundColor(p.textPrimary)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityValue(isOn ? Text("Checked") : Text("Not checked"))
        .accessibilityAddTraits(.isButton)
    }

    private var box: some View {
        let p = theme.palette
        let colors = p.tone(tone)
        let shape = RoundedRectangle(cornerRadius: 9, style: .continuous)

        return CozyCheckShape()
            .trim(from: 0, to: isOn ? 1 : 0)
            .stroke(colors.onFace, style: StrokeStyle(lineWidth: 3.5, lineCap: .round, lineJoin: .round))
            .padding(7)
            .frame(width: 30, height: 30)
            .background(shape.fill(isOn ? colors.face : p.surface))
            .overlay(shape.strokeBorder(isOn ? colors.face : p.border, lineWidth: 2))
            .background(shape.fill(isOn ? colors.depth : p.borderDepth).offset(y: 3))
            .padding(.bottom, 3)
            .scaleEffect(isOn ? 1.0 : 0.96)
    }
}

/// One option of a radio group. Use `CozyRadioGroup` unless you need full control.
public struct CozyRadioRow: View {
    @Environment(\.cozyTheme) private var theme

    private let title: String
    private let subtitle: String?
    private let isSelected: Bool
    private let tone: CozyTone
    private let action: () -> Void

    public init(_ title: String, subtitle: String? = nil, isSelected: Bool,
                tone: CozyTone = .matcha, action: @escaping () -> Void) {
        self.title = title
        self.subtitle = subtitle
        self.isSelected = isSelected
        self.tone = tone
        self.action = action
    }

    public var body: some View {
        let p = theme.palette

        return Button {
            withAnimation(CozyMotion.pop) { action() }
            CozyHaptics.tap()
        } label: {
            HStack(spacing: 14) {
                radio
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(CozyFont.body)
                        .foregroundColor(p.textPrimary)
                    if let subtitle {
                        Text(subtitle)
                            .font(CozyFont.caption)
                            .foregroundColor(p.textSecondary)
                    }
                }
                Spacer(minLength: 0)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }

    private var radio: some View {
        let p = theme.palette
        let colors = p.tone(tone)

        return ZStack {
            Circle()
                .fill(Color.white)
                .frame(width: 12, height: 12)
                .scaleEffect(isSelected ? 1 : 0.01)
                .opacity(isSelected ? 1 : 0)
        }
        .frame(width: 30, height: 30)
        .background(Circle().fill(isSelected ? colors.face : p.surface))
        .overlay(Circle().strokeBorder(isSelected ? colors.face : p.border, lineWidth: 2))
        .background(Circle().fill(isSelected ? colors.depth : p.borderDepth).offset(y: 3))
        .padding(.bottom, 3)
    }
}

/// A group of radio options where exactly one can be chosen.
public struct CozyRadioGroup<Value: Hashable>: View {
    private let options: [Value]
    @Binding private var selection: Value
    private let tone: CozyTone
    private let title: (Value) -> String
    private let subtitle: ((Value) -> String?)?

    public init(_ options: [Value], selection: Binding<Value>, tone: CozyTone = .matcha,
                title: @escaping (Value) -> String, subtitle: ((Value) -> String?)? = nil) {
        self.options = options
        self._selection = selection
        self.tone = tone
        self.title = title
        self.subtitle = subtitle
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            ForEach(options, id: \.self) { option in
                CozyRadioRow(title(option), subtitle: subtitle?(option),
                             isSelected: option == selection, tone: tone) {
                    selection = option
                }
            }
        }
    }
}
