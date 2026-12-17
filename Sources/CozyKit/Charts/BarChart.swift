import SwiftUI

/// Chunky pastel bar chart. Bars grow in on appear; tap a bar to see its value.
///
/// ```swift
/// CozyBarChart([CozyChartPoint("Mon", 12), CozyChartPoint("Tue", 25), CozyChartPoint("Wed", 18)])
/// ```
public struct CozyBarChart: View {
    @Environment(\.cozyTheme) private var theme
    @State private var appeared = false
    @State private var internalSelection: Int?

    private let data: [CozyChartPoint]
    private let tone: CozyTone
    private let height: CGFloat
    private let showsAxis: Bool
    private let showsValues: Bool
    private let externalSelection: Binding<Int?>?
    private let formatter: (Double) -> String

    /// - Parameters:
    ///   - tone: bar color (a point can override it with its own `tone`).
    ///   - height: height of the plot area.
    ///   - showsValues: print every value above its bar (otherwise only the tapped one shows).
    ///   - selection: optional binding to read or set the selected bar yourself.
    public init(_ data: [CozyChartPoint], tone: CozyTone = .blueberry, height: CGFloat = 180,
                showsAxis: Bool = true, showsValues: Bool = false,
                selection: Binding<Int?>? = nil,
                valueFormatter: @escaping (Double) -> String = CozyChartFormat.compact) {
        self.data = data
        self.tone = tone
        self.height = height
        self.showsAxis = showsAxis
        self.showsValues = showsValues
        self.externalSelection = selection
        self.formatter = valueFormatter
    }

    private var selected: Int? {
        externalSelection?.wrappedValue ?? internalSelection
    }

    private func select(_ index: Int?) {
        if let externalSelection {
            externalSelection.wrappedValue = index
        } else {
            internalSelection = index
        }
        if index != nil { CozyHaptics.tap() }
    }

    public var body: some View {
        let p = theme.palette
        let highest = data.map(\.value).max() ?? 1
        let scale = CozyChartMath.niceScale(maxValue: highest * 1.08)

        return HStack(alignment: .top, spacing: 8) {
            if showsAxis {
                CozyChartAxis(plotHeight: height, scale: scale, formatter: formatter)
            }
            VStack(spacing: 10) {
                ZStack(alignment: .bottom) {
                    CozyChartGridLines(plotHeight: height)
                    HStack(alignment: .bottom, spacing: 8) {
                        ForEach(Array(data.enumerated()), id: \.offset) { index, point in
                            column(index: index, point: point, maxValue: scale.max)
                        }
                    }
                }
                .frame(height: height)

                HStack(spacing: 8) {
                    ForEach(Array(data.enumerated()), id: \.offset) { _, point in
                        Text(point.label)
                            .font(CozyFont.caption.weight(.heavy))
                            .foregroundColor(p.textSecondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                            .frame(maxWidth: .infinity)
                    }
                }
                .accessibilityHidden(true)
            }
        }
        .onAppear { appeared = true }
    }

    private func column(index: Int, point: CozyChartPoint, maxValue: Double) -> some View {
        let p = theme.palette
        let colors = p.tone(point.tone ?? tone)
        let fraction = maxValue > 0 ? min(max(point.value / maxValue, 0), 1) : 0
        let isSelected = selected == index
        let dimmed = selected != nil && !isSelected
        let shape = RoundedRectangle(cornerRadius: 12, style: .continuous)
        let barHeight = appeared ? max(CGFloat(fraction) * height, point.value > 0 ? 8 : 0) : 0

        return VStack(spacing: 6) {
            Spacer(minLength: 0)
            if isSelected {
                CozyChartTooltip(text: formatter(point.value))
                    .transition(.scale(scale: 0.6, anchor: .bottom).combined(with: .opacity))
            } else if showsValues {
                Text(formatter(point.value))
                    .font(.system(.caption2, design: .rounded, weight: .heavy))
                    .foregroundColor(colors.accent)
            }
            shape
                .fill(colors.face)
                .frame(maxWidth: 44)
                .frame(height: barHeight)
                .background(
                    shape.fill(colors.depth)
                        .frame(maxWidth: 44)
                        .frame(height: barHeight)
                        .offset(y: appeared ? 4 : 0)
                )
                .animation(CozyMotion.gentle.delay(Double(index) * 0.05), value: appeared)
                .animation(CozyMotion.snappy, value: point.value)
        }
        .frame(maxWidth: .infinity, maxHeight: height, alignment: .bottom)
        .opacity(dimmed ? 0.45 : 1)
        .animation(CozyMotion.snappy, value: selected)
        .contentShape(Rectangle())
        .onTapGesture { select(isSelected ? nil : index) }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(point.label))
        .accessibilityValue(Text(formatter(point.value)))
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }
}
