import Foundation

/// Number formatting for chart labels.
public enum CozyChartFormat {
    /// 12 → "12", 12.5 → "12.5", 1250 → "1.3k", 18000 → "18k", 2400000 → "2.4M".
    public static func compact(_ value: Double) -> String {
        let magnitude = abs(value)
        if magnitude >= 1_000_000 { return String(format: "%.1fM", value / 1_000_000) }
        if magnitude >= 10_000 { return String(format: "%.0fk", value / 1_000) }
        if magnitude >= 1_000 { return String(format: "%.1fk", value / 1_000) }
        if value == value.rounded() { return String(Int(value)) }
        return String(format: "%.1f", value)
    }
}

/// Pure math behind the charts (kept free of SwiftUI so it is easy to test).
enum CozyChartMath {
    /// A pleasant axis maximum and step for `divisions` grid lines, for example 90 → max 100, step 25.
    static func niceScale(maxValue: Double, divisions: Int = 4) -> (max: Double, step: Double) {
        guard maxValue > 0, maxValue.isFinite, divisions > 0 else {
            return (Double(max(divisions, 1)), 1)
        }
        let rawStep = maxValue / Double(divisions)
        let exponent = floor(log10(rawStep))
        let magnitude = pow(10, exponent)
        let fraction = rawStep / magnitude
        let candidates: [Double] = [1, 1.5, 2, 2.5, 3, 4, 5, 6, 8, 10]
        let nice = candidates.first { fraction <= $0 + 1e-9 } ?? 10
        let step = nice * magnitude
        return (step * Double(divisions), step)
    }

    /// Cumulative boundaries between slices, from 0 to 1. Three equal slices → [0, 1/3, 2/3, 1].
    static func boundaries(of values: [Double]) -> [Double] {
        let cleaned = values.map { max($0, 0) }
        let total = cleaned.reduce(0, +)
        guard total > 0 else { return Array(repeating: 0, count: values.count + 1) }
        var result: [Double] = [0]
        var running = 0.0
        for value in cleaned {
            running += value
            result.append(running / total)
        }
        return result
    }

    /// Which donut slice is at `point`? `nil` when the point is inside the hole or outside the ring.
    static func sliceIndex(boundaries: [Double], point: CGPoint, center: CGPoint,
                           innerRadius: CGFloat, outerRadius: CGFloat) -> Int? {
        let dx = Double(point.x - center.x)
        let dy = Double(point.y - center.y)
        let distance = (dx * dx + dy * dy).squareRoot()
        guard distance >= Double(innerRadius), distance <= Double(outerRadius),
              boundaries.count >= 2 else { return nil }

        // angle measured clockwise from 12 o'clock, as a fraction of a full turn
        var angle = atan2(dx, -dy)
        if angle < 0 { angle += 2 * Double.pi }
        let fraction = angle / (2 * Double.pi)

        for index in 0..<(boundaries.count - 1)
        where fraction >= boundaries[index] && fraction < boundaries[index + 1] {
            return index
        }
        return nil
    }

    /// Squeezes values into 0...1 (1 = top) with some padding, for sparklines.
    static func normalize(_ values: [Double], padding: Double = 0.12) -> [Double] {
        guard let low = values.min(), let high = values.max() else { return [] }
        guard high > low else { return values.map { _ in 0.5 } }
        return values.map { padding + (1 - 2 * padding) * ($0 - low) / (high - low) }
    }

    /// Heatmap intensity level 0...4 for a value.
    static func activityLevel(value: Double, maxValue: Double) -> Int {
        guard value > 0, maxValue > 0 else { return 0 }
        return min(4, max(1, Int((value / maxValue * 4).rounded(.up))))
    }

    /// Index of the nearest column when a chart is split into `count` equal columns.
    static func columnIndex(x: CGFloat, width: CGFloat, count: Int) -> Int {
        guard count > 0, width > 0 else { return 0 }
        let raw = Int((x / width * CGFloat(count)).rounded(.down))
        return min(max(raw, 0), count - 1)
    }
}
