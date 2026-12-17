import SwiftUI

/// A KPI card: small title, big number, a change badge and an optional sparkline.
public struct CozyStatCard: View {
    @Environment(\.cozyTheme) private var theme

    private let title: String
    private let value: String
    private let delta: String?
    private let isPositive: Bool
    private let trend: [Double]
    private let tone: CozyTone

    /// - Parameters:
    ///   - delta: change text such as "+12%". Shown green when `isPositive`, red otherwise.
    ///   - trend: values for the sparkline at the bottom. Leave empty to hide it.
    public init(_ title: String, value: String, delta: String? = nil, isPositive: Bool = true,
                trend: [Double] = [], tone: CozyTone = .blueberry) {
        self.title = title
        self.value = value
        self.delta = delta
        self.isPositive = isPositive
        self.trend = trend
        self.tone = tone
    }

    public var body: some View {
        let p = theme.palette

        return CozyCard {
            VStack(alignment: .leading, spacing: 8) {
                Text(title)
                    .font(CozyFont.caption.weight(.heavy))
                    .foregroundColor(p.textSecondary)
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(value)
                        .font(.system(.title, design: .rounded, weight: .heavy))
                        .foregroundColor(p.textPrimary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                    Spacer(minLength: 4)
                    if let delta {
                        deltaBadge(delta)
                    }
                }
                if !trend.isEmpty {
                    CozySparkline(values: trend, tone: tone)
                        .frame(height: 44)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(title))
        .accessibilityValue(Text(delta == nil ? value : "\(value), \(delta ?? "")"))
    }

    private func deltaBadge(_ text: String) -> some View {
        let colors = theme.palette.tone(isPositive ? .matcha : .berry)

        return HStack(spacing: 2) {
            Image(systemName: isPositive ? "arrow.up.right" : "arrow.down.right")
            Text(text)
        }
        .font(.system(.caption, design: .rounded, weight: .heavy))
        .foregroundColor(colors.accent)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Capsule().fill(colors.soft))
    }
}

/// Activity heatmap: a grid of rounded cells, darker the more happened that day.
/// Values run week by week: the first `rows` values are the first column, and so on.
public struct CozyActivityGrid: View {
    @Environment(\.cozyTheme) private var theme

    private let values: [Double]
    private let rows: Int
    private let tone: CozyTone
    private let cellSize: CGFloat
    private let spacing: CGFloat

    public init(values: [Double], rows: Int = 7, tone: CozyTone = .matcha,
                cellSize: CGFloat = 18, spacing: CGFloat = 5) {
        self.values = values
        self.rows = max(rows, 1)
        self.tone = tone
        self.cellSize = cellSize
        self.spacing = spacing
    }

    private var columns: Int {
        Int((Double(values.count) / Double(rows)).rounded(.up))
    }

    public var body: some View {
        let highest = values.max() ?? 0
        let active = values.filter { $0 > 0 }.count

        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: spacing) {
                ForEach(0..<columns, id: \.self) { column in
                    VStack(spacing: spacing) {
                        ForEach(0..<rows, id: \.self) { row in
                            cell(at: column * rows + row, highest: highest)
                        }
                    }
                }
            }
            .padding(.bottom, 3)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Activity"))
        .accessibilityValue(Text("\(active) active days out of \(values.count)"))
    }

    @ViewBuilder
    private func cell(at index: Int, highest: Double) -> some View {
        if index < values.count {
            let level = CozyChartMath.activityLevel(value: values[index], maxValue: highest)
            let shape = RoundedRectangle(cornerRadius: cellSize * 0.3, style: .continuous)
            shape
                .fill(color(for: level))
                .frame(width: cellSize, height: cellSize)
                .overlay(
                    shape.strokeBorder(level == 0 ? theme.palette.border : Color.clear, lineWidth: 1.5)
                )
        } else {
            Color.clear.frame(width: cellSize, height: cellSize)
        }
    }

    private func color(for level: Int) -> Color {
        let colors = theme.palette.tone(tone)
        switch level {
        case 0: return theme.palette.surfaceAlt
        case 1: return colors.face.opacity(0.35)
        case 2: return colors.face.opacity(0.6)
        case 3: return colors.face.opacity(0.85)
        default: return colors.depth
        }
    }
}
