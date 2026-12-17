import SwiftUI

/// Pastel donut chart. Slices sweep in on appear; tap a slice to pull it out and see its share.
public struct CozyDonutChart: View {
    @Environment(\.cozyTheme) private var theme
    @State private var progress: CGFloat = 0
    @State private var internalSelection: Int?

    private let slices: [CozyChartSlice]
    private let centerTitle: String?
    private let centerSubtitle: String?
    private let size: CGFloat
    private let lineWidth: CGFloat
    private let externalSelection: Binding<Int?>?

    /// - Parameters:
    ///   - centerTitle / centerSubtitle: text in the hole, for example "6h" and "this week".
    ///   - size: width and height of the chart.
    ///   - lineWidth: thickness of the ring.
    public init(_ slices: [CozyChartSlice], centerTitle: String? = nil, centerSubtitle: String? = nil,
                size: CGFloat = 200, lineWidth: CGFloat = 30, selection: Binding<Int?>? = nil) {
        self.slices = slices
        self.centerTitle = centerTitle
        self.centerSubtitle = centerSubtitle
        self.size = size
        self.lineWidth = lineWidth
        self.externalSelection = selection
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
    }

    public var body: some View {
        let p = theme.palette
        let bounds = CozyChartMath.boundaries(of: slices.map(\.value))
        let radius = (size - lineWidth) / 2

        return ZStack {
            Circle()
                .stroke(p.surfaceAlt, lineWidth: lineWidth)
                .padding(lineWidth / 2)

            ForEach(Array(slices.enumerated()), id: \.offset) { index, slice in
                segment(index: index, slice: slice, bounds: bounds)
            }

            center(bounds: bounds)
        }
        .frame(width: size, height: size)
        .contentShape(Circle())
        .gesture(
            SpatialTapGesture().onEnded { value in
                let hit = CozyChartMath.sliceIndex(
                    boundaries: bounds,
                    point: value.location,
                    center: CGPoint(x: size / 2, y: size / 2),
                    innerRadius: radius - lineWidth / 2 - 6,
                    outerRadius: radius + lineWidth / 2 + 12)
                select(hit == selected ? nil : hit)
                if hit != nil { CozyHaptics.tap() }
            }
        )
        .animation(CozyMotion.snappy, value: selected)
        .onAppear {
            withAnimation(.easeOut(duration: 1.0)) { progress = 1 }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Donut chart"))
        .accessibilityValue(Text(slices.map { "\($0.label) \(CozyChartFormat.compact($0.value))" }
            .joined(separator: ", ")))
    }

    private func segment(index: Int, slice: CozyChartSlice, bounds: [Double]) -> some View {
        let colors = theme.palette.tone(slice.tone)
        let start = bounds[index]
        let end = bounds[index + 1]
        let span = end - start

        let circumference = Double.pi * Double(size - lineWidth)
        let capFraction = Double(lineWidth / 2) / circumference
        let gapFraction = 5 / circumference

        // round caps when the slice is long enough, flat ends for very small slices
        let rounded = span > 2 * capFraction + gapFraction
        let low = rounded ? start + capFraction + gapFraction / 2 : start + gapFraction / 2
        let high = rounded ? end - capFraction - gapFraction / 2 : max(end - gapFraction / 2, low)

        let local = span > 0 ? min(max((Double(progress) - start) / span, 0), 1) : 0
        let isSelected = selected == index
        let dimmed = selected != nil && !isSelected

        return Circle()
            .trim(from: low, to: low + (high - low) * local)
            .stroke(colors.face, style: StrokeStyle(lineWidth: isSelected ? lineWidth + 10 : lineWidth,
                                                     lineCap: rounded ? .round : .butt))
            .rotationEffect(.degrees(-90))
            .padding(lineWidth / 2)
            .opacity(local > 0 ? (dimmed ? 0.4 : 1) : 0)
    }

    @ViewBuilder
    private func center(bounds: [Double]) -> some View {
        let p = theme.palette

        if let selected, slices.indices.contains(selected) {
            let share = (bounds[selected + 1] - bounds[selected]) * 100
            VStack(spacing: 2) {
                Text(String(format: "%.0f%%", share))
                    .font(.system(size: size * 0.2, weight: .heavy, design: .rounded))
                    .foregroundColor(p.tone(slices[selected].tone).accent)
                    .contentTransition(.numericText())
                Text(slices[selected].label)
                    .font(CozyFont.caption.weight(.heavy))
                    .foregroundColor(p.textSecondary)
            }
            .frame(width: size - lineWidth * 2 - 16)
        } else if centerTitle != nil || centerSubtitle != nil {
            VStack(spacing: 2) {
                if let centerTitle {
                    Text(centerTitle)
                        .font(.system(size: size * 0.2, weight: .heavy, design: .rounded))
                        .foregroundColor(p.textPrimary)
                }
                if let centerSubtitle {
                    Text(centerSubtitle)
                        .font(CozyFont.caption.weight(.heavy))
                        .foregroundColor(p.textSecondary)
                }
            }
            .frame(width: size - lineWidth * 2 - 16)
        }
    }
}
