import SwiftUI

// MARK: - Swatch picker (the big pastel palette)

/// Lets the user choose a color from the pastel palette.
/// Great for avatar colors, theme colors, tags, habit colors...
public struct CozySwatchPicker: View {
    @Environment(\.cozyTheme) private var theme

    @Binding private var selection: CozySwatch

    private let families: [CozySwatchFamily]
    private let grouped: Bool
    private let swatchSize: CGFloat

    /// - Parameters:
    ///   - grouped: show a titled row per color family (otherwise one flat grid).
    ///   - families: pass a subset to offer fewer colors.
    public init(selection: Binding<CozySwatch>,
                families: [CozySwatchFamily] = CozySwatches.families,
                grouped: Bool = true, swatchSize: CGFloat = 44) {
        self._selection = selection
        self.families = families
        self.grouped = grouped
        self.swatchSize = swatchSize
    }

    private var columns: [GridItem] {
        [GridItem(.adaptive(minimum: swatchSize, maximum: swatchSize + 8), spacing: 10)]
    }

    public var body: some View {
        if grouped {
            VStack(alignment: .leading, spacing: 18) {
                ForEach(families) { family in
                    VStack(alignment: .leading, spacing: 8) {
                        Text(family.name)
                            .font(CozyFont.caption.weight(.heavy))
                            .foregroundColor(theme.palette.textSecondary)
                        LazyVGrid(columns: columns, alignment: .leading, spacing: 12) {
                            ForEach(family.swatches) { swatch in
                                swatchButton(swatch)
                            }
                        }
                    }
                }
            }
        } else {
            LazyVGrid(columns: columns, alignment: .leading, spacing: 12) {
                ForEach(families.flatMap { $0.swatches }) { swatch in
                    swatchButton(swatch)
                }
            }
        }
    }

    private func swatchButton(_ swatch: CozySwatch) -> some View {
        let colors = swatch.toneColors
        let isSelected = swatch == selection

        return Button {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.7)) {
                selection = swatch
            }
            CozyHaptics.tap()
        } label: {
            ZStack {
                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: swatchSize * 0.4, weight: .heavy, design: .rounded))
                        .foregroundColor(colors.onFace)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .frame(width: swatchSize, height: swatchSize)
            .background(Circle().fill(colors.face))
            .overlay(Circle().strokeBorder(isSelected ? theme.palette.textPrimary : Color.clear, lineWidth: 3))
            .background(Circle().fill(colors.depth).offset(y: 3))
            .padding(.bottom, 3)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(swatch.name))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

// MARK: - Segmented control

/// Pill-shaped segmented control; the selected segment is a raised chunky tile.
public struct CozySegmentedControl<Value: Hashable>: View {
    @Environment(\.cozyTheme) private var theme
    @Namespace private var namespace

    private let options: [Value]
    @Binding private var selection: Value
    private let title: (Value) -> String
    private let tone: CozyTone

    public init(_ options: [Value], selection: Binding<Value>, tone: CozyTone = .matcha,
                title: @escaping (Value) -> String) {
        self.options = options
        self._selection = selection
        self.tone = tone
        self.title = title
    }

    public var body: some View {
        let p = theme.palette
        let colors = p.tone(tone)
        let outer = RoundedRectangle(cornerRadius: theme.radius.medium, style: .continuous)
        let inner = RoundedRectangle(cornerRadius: theme.radius.small, style: .continuous)

        return HStack(spacing: 4) {
            ForEach(options, id: \.self) { option in
                let isSelected = option == selection
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                        selection = option
                    }
                    CozyHaptics.tap()
                } label: {
                    Text(title(option))
                        .font(CozyFont.buttonSmall)
                        .foregroundColor(isSelected ? colors.onFace : p.textSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background {
                            if isSelected {
                                inner.fill(colors.face)
                                    .background(inner.fill(colors.depth).offset(y: 3))
                                    .matchedGeometryEffect(id: "segment", in: namespace)
                            }
                        }
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(4)
        .padding(.bottom, 3)
        .background(outer.fill(p.surfaceAlt))
        .overlay(outer.strokeBorder(p.border, lineWidth: 2))
    }
}

// MARK: - Slider

/// Chunky slider with a big round thumb. Supports an optional `step`.
public struct CozySlider: View {
    @Environment(\.cozyTheme) private var theme

    @Binding private var value: Double
    private let range: ClosedRange<Double>
    private let step: Double?
    private let tone: CozyTone

    private let thumb: CGFloat = 32
    private let trackHeight: CGFloat = 16

    public init(value: Binding<Double>, in range: ClosedRange<Double> = 0...1,
                step: Double? = nil, tone: CozyTone = .blueberry) {
        self._value = value
        self.range = range
        self.step = step
        self.tone = tone
    }

    private var fraction: Double {
        let span = range.upperBound - range.lowerBound
        guard span > 0 else { return 0 }
        return min(max((value - range.lowerBound) / span, 0), 1)
    }

    public var body: some View {
        let p = theme.palette
        let colors = p.tone(tone)

        return GeometryReader { geo in
            let usable = max(geo.size.width - thumb, 1)
            let thumbCenter = thumb / 2 + usable * fraction

            ZStack(alignment: .leading) {
                Capsule().fill(p.surfaceAlt)
                    .frame(height: trackHeight)
                Capsule().fill(colors.face)
                    .frame(width: max(thumbCenter, trackHeight), height: trackHeight)
                Circle()
                    .fill(Color.white)
                    .frame(width: thumb, height: thumb)
                    .overlay(Circle().strokeBorder(colors.face, lineWidth: 5))
                    .background(Circle().fill(colors.depth).offset(y: 3))
                    .offset(x: thumbCenter - thumb / 2)
            }
            .frame(maxHeight: .infinity)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { drag in
                        let f = min(max((drag.location.x - thumb / 2) / usable, 0), 1)
                        update(fraction: f)
                    }
            )
        }
        .frame(height: thumb + 6)
        .accessibilityElement()
        .accessibilityValue(Text("\(Int((fraction * 100).rounded())) percent"))
        .accessibilityAdjustableAction { direction in
            let delta = step ?? (range.upperBound - range.lowerBound) / 10
            switch direction {
            case .increment: value = min(value + delta, range.upperBound)
            case .decrement: value = max(value - delta, range.lowerBound)
            @unknown default: break
            }
        }
    }

    private func update(fraction f: Double) {
        var newValue = range.lowerBound + f * (range.upperBound - range.lowerBound)
        if let step, step > 0 {
            newValue = (newValue / step).rounded() * step
            newValue = min(max(newValue, range.lowerBound), range.upperBound)
        }
        if newValue != value {
            value = newValue
        }
    }
}

// MARK: - Stepper

/// "−  3  +" control with chunky round buttons.
public struct CozyStepper: View {
    @Environment(\.cozyTheme) private var theme

    @Binding private var value: Int
    private let range: ClosedRange<Int>
    private let tone: CozyTone

    public init(value: Binding<Int>, in range: ClosedRange<Int> = 0...99, tone: CozyTone = .peach) {
        self._value = value
        self.range = range
        self.tone = tone
    }

    public var body: some View {
        let p = theme.palette
        let colors = p.tone(tone)

        return HStack(spacing: 16) {
            stepButton(systemImage: "minus", label: "Decrease", enabled: value > range.lowerBound) {
                value = max(value - 1, range.lowerBound)
            }
            Text("\(value)")
                .font(.system(size: 28, weight: .heavy, design: .rounded))
                .monospacedDigit()
                .foregroundColor(colors.accent)
                .frame(minWidth: 48)
                .contentTransition(.numericText())
                .animation(.spring(response: 0.25, dampingFraction: 0.8), value: value)
            stepButton(systemImage: "plus", label: "Increase", enabled: value < range.upperBound) {
                value = min(value + 1, range.upperBound)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityValue(Text("\(value)"))
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: value = min(value + 1, range.upperBound)
            case .decrement: value = max(value - 1, range.lowerBound)
            @unknown default: break
            }
        }
    }

    private func stepButton(systemImage: String, label: LocalizedStringKey, enabled: Bool,
                            action: @escaping () -> Void) -> some View {
        let p = theme.palette
        let colors = enabled ? p.tone(tone) : p.disabled
        return Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 18, weight: .heavy, design: .rounded))
                .foregroundColor(colors.onFace)
                .frame(width: 46, height: 46)
        }
        .buttonStyle(CozyCircleButtonStyle(face: colors.face, edge: colors.depth, depth: 4))
        .disabled(!enabled)
        .accessibilityLabel(label)
    }
}
