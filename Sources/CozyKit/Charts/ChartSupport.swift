import SwiftUI

/// One value on a bar or line chart. Give it a `tone` to color a single bar differently.
public struct CozyChartPoint: Hashable {
    public var label: String
    public var value: Double
    public var tone: CozyTone?

    public init(_ label: String, _ value: Double, tone: CozyTone? = nil) {
        self.label = label
        self.value = value
        self.tone = tone
    }
}

/// One slice of a donut chart.
public struct CozyChartSlice: Hashable {
    public var label: String
    public var value: Double
    public var tone: CozyTone

    public init(_ label: String, _ value: Double, tone: CozyTone) {
        self.label = label
        self.value = value
        self.tone = tone
    }
}

// MARK: - Shared pieces

/// Faint horizontal lines behind a chart (four lines plus the baseline).
struct CozyChartGridLines: View {
    @Environment(\.cozyTheme) private var theme

    let plotHeight: CGFloat

    var body: some View {
        let p = theme.palette

        return ZStack(alignment: .top) {
            VStack(spacing: 0) {
                ForEach(0..<4, id: \.self) { _ in
                    Rectangle().fill(p.border.opacity(0.7)).frame(height: 2)
                    Spacer(minLength: 0)
                }
            }
            Rectangle()
                .fill(p.border)
                .frame(height: 2)
                .frame(maxHeight: .infinity, alignment: .bottom)
        }
        .frame(height: plotHeight)
        .accessibilityHidden(true)
    }
}

/// Value labels down the left side that line up with `CozyChartGridLines`.
struct CozyChartAxis: View {
    @Environment(\.cozyTheme) private var theme

    let plotHeight: CGFloat
    let scale: (max: Double, step: Double)
    let formatter: (Double) -> String

    var body: some View {
        VStack(spacing: 0) {
            ForEach(0..<4, id: \.self) { index in
                Text(formatter(scale.max - Double(index) * scale.step))
                    .font(.system(.caption2, design: .rounded, weight: .bold))
                    .foregroundColor(theme.palette.textSecondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .frame(height: plotHeight / 4, alignment: .top)
                    .offset(y: -6)
            }
        }
        .frame(width: 34, height: plotHeight, alignment: .top)
        .accessibilityHidden(true)
    }
}

/// Dark pill that shows the value of the selected bar or point.
struct CozyChartTooltip: View {
    @Environment(\.cozyTheme) private var theme

    let text: String

    var body: some View {
        Text(text)
            .font(.system(.caption, design: .rounded, weight: .heavy))
            .foregroundColor(theme.palette.background)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(Capsule().fill(theme.palette.textPrimary))
            .fixedSize()
    }
}

// MARK: - Legend

public struct CozyLegendItem: Hashable {
    public var label: String
    public var tone: CozyTone
    public var detail: String?

    public init(_ label: String, tone: CozyTone, detail: String? = nil) {
        self.label = label
        self.tone = tone
        self.detail = detail
    }
}

/// Color key for a chart: a colored chip, a label and an optional value on the right.
public struct CozyChartLegend: View {
    @Environment(\.cozyTheme) private var theme

    private let items: [CozyLegendItem]

    public init(_ items: [CozyLegendItem]) {
        self.items = items
    }

    /// Builds a legend from donut slices, showing each slice's share as a percentage.
    public init(slices: [CozyChartSlice], showsPercent: Bool = true) {
        let total = slices.reduce(0) { $0 + max($1.value, 0) }
        self.items = slices.map { slice in
            let detail: String? = showsPercent && total > 0
                ? String(format: "%.0f%%", max(slice.value, 0) / total * 100)
                : nil
            return CozyLegendItem(slice.label, tone: slice.tone, detail: detail)
        }
    }

    public var body: some View {
        let p = theme.palette

        return VStack(alignment: .leading, spacing: 10) {
            ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                let colors = p.tone(item.tone)
                HStack(spacing: 10) {
                    RoundedRectangle(cornerRadius: 5, style: .continuous)
                        .fill(colors.face)
                        .frame(width: 16, height: 16)
                        .background(
                            RoundedRectangle(cornerRadius: 5, style: .continuous)
                                .fill(colors.depth)
                                .offset(y: 2)
                        )
                    Text(item.label)
                        .font(CozyFont.body)
                        .foregroundColor(p.textPrimary)
                    Spacer(minLength: 8)
                    if let detail = item.detail {
                        Text(detail)
                            .font(CozyFont.stat)
                            .foregroundColor(p.textSecondary)
                    }
                }
                .accessibilityElement(children: .combine)
            }
        }
    }
}
