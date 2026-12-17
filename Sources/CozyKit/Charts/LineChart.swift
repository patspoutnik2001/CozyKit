import SwiftUI

/// A (smooth) line through values between 0 and 1, where 1 is the top of the rect.
struct CozyLineShape: Shape {
    var values: [Double]
    var smooth: Bool = true
    /// `false`: points sit in the middle of equal columns (lines up with bar charts and labels).
    /// `true`: first point at the left edge, last point at the right edge (sparklines).
    var edgeToEdge: Bool = false
    var inset: CGFloat = 0
    /// Closes the path down to the bottom edge so it can be filled as an area.
    var closesToBottom: Bool = false

    func path(in rect: CGRect) -> Path {
        let points = CozyLineShape.points(values: values, in: rect, edgeToEdge: edgeToEdge, inset: inset)
        var path = Path()
        guard let first = points.first else { return path }
        path.move(to: first)

        if points.count == 1 {
            path.addLine(to: first)
        } else if smooth {
            // Catmull-Rom spline converted to cubic curves
            for i in 0..<(points.count - 1) {
                let p0 = points[max(i - 1, 0)]
                let p1 = points[i]
                let p2 = points[i + 1]
                let p3 = points[min(i + 2, points.count - 1)]
                let c1 = CGPoint(x: p1.x + (p2.x - p0.x) / 6, y: p1.y + (p2.y - p0.y) / 6)
                let c2 = CGPoint(x: p2.x - (p3.x - p1.x) / 6, y: p2.y - (p3.y - p1.y) / 6)
                path.addCurve(to: p2, control1: c1, control2: c2)
            }
        } else {
            for point in points.dropFirst() {
                path.addLine(to: point)
            }
        }

        if closesToBottom, let last = points.last {
            path.addLine(to: CGPoint(x: last.x, y: rect.maxY))
            path.addLine(to: CGPoint(x: first.x, y: rect.maxY))
            path.closeSubpath()
        }
        return path
    }

    static func points(values: [Double], in rect: CGRect, edgeToEdge: Bool, inset: CGFloat) -> [CGPoint] {
        let count = values.count
        return values.enumerated().map { index, value in
            let x: CGFloat
            if count == 1 {
                x = rect.midX
            } else if edgeToEdge {
                x = rect.minX + inset + (rect.width - 2 * inset) * CGFloat(index) / CGFloat(count - 1)
            } else {
                x = rect.minX + rect.width * (CGFloat(index) + 0.5) / CGFloat(count)
            }
            let clamped = min(max(value, 0), 1)
            let y = rect.minY + rect.height * (1 - CGFloat(clamped))
            return CGPoint(x: x, y: y)
        }
    }
}

/// Smooth pastel line chart with an optional soft area, dots and tap-to-inspect.
/// The line draws itself in on appear.
public struct CozyLineChart: View {
    @Environment(\.cozyTheme) private var theme
    @State private var progress: CGFloat = 0
    @State private var internalSelection: Int?

    private let data: [CozyChartPoint]
    private let tone: CozyTone
    private let height: CGFloat
    private let showsAxis: Bool
    private let showsArea: Bool
    private let showsDots: Bool
    private let smooth: Bool
    private let externalSelection: Binding<Int?>?
    private let formatter: (Double) -> String

    public init(_ data: [CozyChartPoint], tone: CozyTone = .matcha, height: CGFloat = 180,
                showsAxis: Bool = true, showsArea: Bool = true, showsDots: Bool = true,
                smooth: Bool = true, selection: Binding<Int?>? = nil,
                valueFormatter: @escaping (Double) -> String = CozyChartFormat.compact) {
        self.data = data
        self.tone = tone
        self.height = height
        self.showsAxis = showsAxis
        self.showsArea = showsArea
        self.showsDots = showsDots
        self.smooth = smooth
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
                plot(scale: scale)
                    .frame(height: height)

                HStack(spacing: 0) {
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
        .onAppear {
            withAnimation(.easeOut(duration: 0.9)) { progress = 1 }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Line chart"))
        .accessibilityValue(Text(data.map { "\($0.label) \(formatter($0.value))" }.joined(separator: ", ")))
    }

    private func plot(scale: (max: Double, step: Double)) -> some View {
        let colors = theme.palette.tone(tone)
        let normalized = data.map { scale.max > 0 ? $0.value / scale.max : 0 }

        return GeometryReader { geo in
            let rect = CGRect(origin: .zero, size: geo.size)
            let points = CozyLineShape.points(values: normalized, in: rect, edgeToEdge: false, inset: 0)
            let stroke = StrokeStyle(lineWidth: 6, lineCap: .round, lineJoin: .round)

            ZStack(alignment: .topLeading) {
                CozyChartGridLines(plotHeight: height)

                if showsArea {
                    CozyLineShape(values: normalized, smooth: smooth, closesToBottom: true)
                        .fill(LinearGradient(colors: [colors.face.opacity(0.4), colors.face.opacity(0.02)],
                                             startPoint: .top, endPoint: .bottom))
                        .opacity(Double(progress))
                }

                if let selected, points.indices.contains(selected) {
                    Path { path in
                        path.move(to: CGPoint(x: points[selected].x, y: 0))
                        path.addLine(to: CGPoint(x: points[selected].x, y: geo.size.height))
                    }
                    .stroke(colors.face.opacity(0.7), style: StrokeStyle(lineWidth: 2, dash: [5, 5]))
                }

                CozyLineShape(values: normalized, smooth: smooth)
                    .trim(from: 0, to: progress)
                    .stroke(colors.depth, style: stroke)
                    .offset(y: 3)
                CozyLineShape(values: normalized, smooth: smooth)
                    .trim(from: 0, to: progress)
                    .stroke(colors.face, style: stroke)

                if showsDots || selected != nil {
                    ForEach(Array(points.enumerated()), id: \.offset) { index, point in
                        if showsDots || selected == index {
                            dot(isSelected: selected == index, at: point)
                        }
                    }
                }

                if let selected, points.indices.contains(selected) {
                    CozyChartTooltip(text: formatter(data[selected].value))
                        .position(x: min(max(points[selected].x, 30), max(geo.size.width - 30, 30)),
                                  y: max(points[selected].y - 26, 14))
                        .transition(.scale(scale: 0.6).combined(with: .opacity))
                }
            }
            .animation(CozyMotion.snappy, value: selected)
            .contentShape(Rectangle())
            .gesture(
                SpatialTapGesture().onEnded { value in
                    let index = CozyChartMath.columnIndex(x: value.location.x, width: geo.size.width,
                                                          count: data.count)
                    select(selected == index ? nil : index)
                    CozyHaptics.tap()
                }
            )
            .simultaneousGesture(
                DragGesture(minimumDistance: 12).onChanged { value in
                    let index = CozyChartMath.columnIndex(x: value.location.x, width: geo.size.width,
                                                          count: data.count)
                    if selected != index { select(index) }
                }
            )
        }
    }

    private func dot(isSelected: Bool, at point: CGPoint) -> some View {
        let colors = theme.palette.tone(tone)
        let size: CGFloat = isSelected ? 20 : 13

        return Circle()
            .fill(Color.white)
            .overlay(Circle().strokeBorder(colors.face, lineWidth: isSelected ? 5 : 3.5))
            .frame(width: size, height: size)
            .background(Circle().fill(colors.depth).offset(y: 2))
            .scaleEffect(progress >= 1 ? 1 : 0.01)
            .opacity(Double(progress))
            .position(point)
    }
}

/// A tiny line with no axes, for stat cards and list rows.
public struct CozySparkline: View {
    @Environment(\.cozyTheme) private var theme
    @State private var progress: CGFloat = 0

    private let values: [Double]
    private let tone: CozyTone
    private let lineWidth: CGFloat
    private let showsArea: Bool

    public init(values: [Double], tone: CozyTone = .matcha, lineWidth: CGFloat = 3.5, showsArea: Bool = true) {
        self.values = values
        self.tone = tone
        self.lineWidth = lineWidth
        self.showsArea = showsArea
    }

    public var body: some View {
        let colors = theme.palette.tone(tone)
        let normalized = CozyChartMath.normalize(values)
        let edge: CGFloat = 7

        return ZStack {
            if showsArea {
                CozyLineShape(values: normalized, edgeToEdge: true, inset: edge, closesToBottom: true)
                    .fill(LinearGradient(colors: [colors.face.opacity(0.35), colors.face.opacity(0.0)],
                                         startPoint: .top, endPoint: .bottom))
                    .opacity(Double(progress))
            }
            CozyLineShape(values: normalized, edgeToEdge: true, inset: edge)
                .trim(from: 0, to: progress)
                .stroke(colors.face, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))
        }
        .overlay(
            GeometryReader { geo in
                let rect = CGRect(origin: .zero, size: geo.size)
                let last = CozyLineShape.points(values: normalized, in: rect, edgeToEdge: true, inset: edge).last
                if let last {
                    Circle()
                        .fill(Color.white)
                        .overlay(Circle().strokeBorder(colors.face, lineWidth: 3))
                        .frame(width: 12, height: 12)
                        .position(last)
                        .opacity(progress >= 1 ? 1 : 0)
                }
            }
        )
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) { progress = 1 }
        }
        .accessibilityHidden(true)
    }
}
