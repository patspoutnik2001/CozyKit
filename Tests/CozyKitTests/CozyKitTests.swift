import XCTest
import SwiftUI
@testable import CozyKit

final class CozyKitTests: XCTestCase {
    func testEveryToneHasColors() {
        for tone in CozyTone.allCases {
            XCTAssertNotNil(CozyPalette.cozy.tones[tone], "Missing colors for \(tone)")
        }
    }

    func testUnknownToneFallsBackToNeutral() {
        var palette = CozyPalette.cozy
        palette.tones[.lavender] = nil
        _ = palette.tone(.lavender) // must not crash
    }

    func testStatPillFactories() {
        _ = CozyStatPill.streak(3)
        _ = CozyStatPill.hearts(5)
        _ = CozyStatPill.gems(120)
        _ = CozyStatPill.xp(40)
    }

    func testPaletteSize() {
        XCTAssertEqual(CozySwatches.all.count, 92)
        XCTAssertEqual(Set(CozySwatches.all.map { $0.name }).count, 92, "names must be unique")
    }

    func testSwatchLookupAndTone() {
        let swatch = CozySwatches.named("Rose Candy")
        XCTAssertNotNil(swatch)
        XCTAssertEqual(CozyPalette.cozy.tone(.swatch(swatch!)).face, swatch!.color)
    }

    func testHSLRoundTrip() {
        for swatch in CozySwatches.all {
            let hsl = CozyHSL(hex: swatch.hex)
            let back = hsl.hex
            // allow +-1 per channel for rounding
            for shift in [16, 8, 0] {
                let a = Int((swatch.hex >> UInt32(shift)) & 0xFF)
                let b = Int((back >> UInt32(shift)) & 0xFF)
                XCTAssertLessThanOrEqual(abs(a - b), 1, "\(swatch.name)")
            }
        }
    }

    func testCalendarDayMath() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        let start = calendar.date(from: DateComponents(year: 2026, month: 2, day: 1))!
        XCTAssertEqual(calendar.range(of: .day, in: .month, for: start)?.count, 28)
    }

    func testStreakWeekStates() {
        let states = CozyStreakWeek.states(completed: [true, false, true, false, false],
                                           todayIndex: 3)
        XCTAssertEqual(states, [.done, .missed, .done, .today, .upcoming])
    }

    func testStreakWeekWithoutToday() {
        XCTAssertEqual(CozyStreakWeek.states(completed: [true, false], todayIndex: nil), [.done, .missed])
    }

    func testCountdownParts() {
        let parts = CozyCountdown.parts(remaining: 3725)
        XCTAssertEqual(parts.hours, 1)
        XCTAssertEqual(parts.minutes, 2)
        XCTAssertEqual(parts.seconds, 5)
        XCTAssertEqual(CozyCountdown.parts(remaining: -10).seconds, 0)
    }

    func testChartNiceScale() {
        let scale = CozyChartMath.niceScale(maxValue: 90)
        XCTAssertEqual(scale.max, 100, accuracy: 1e-9)
        XCTAssertEqual(scale.step, 25, accuracy: 1e-9)
        XCTAssertGreaterThan(CozyChartMath.niceScale(maxValue: 0).max, 0)
    }

    func testChartBoundariesAndSliceHit() {
        let bounds = CozyChartMath.boundaries(of: [1, 1, 2])
        XCTAssertEqual(bounds.count, 4)
        XCTAssertEqual(bounds[1], 0.25, accuracy: 1e-9)
        let hit = CozyChartMath.sliceIndex(boundaries: bounds, point: CGPoint(x: 170, y: 100),
                                           center: CGPoint(x: 100, y: 100),
                                           innerRadius: 50, outerRadius: 90)
        XCTAssertEqual(hit, 1)
        XCTAssertNil(CozyChartMath.sliceIndex(boundaries: bounds, point: CGPoint(x: 100, y: 100),
                                              center: CGPoint(x: 100, y: 100),
                                              innerRadius: 50, outerRadius: 90))
    }

    func testChartNormalizeAndLevels() {
        let normalized = CozyChartMath.normalize([10, 20, 30])
        XCTAssertEqual(normalized[0], 0.12, accuracy: 1e-9)
        XCTAssertEqual(normalized[2], 0.88, accuracy: 1e-9)
        XCTAssertEqual(CozyChartMath.activityLevel(value: 0, maxValue: 10), 0)
        XCTAssertEqual(CozyChartMath.activityLevel(value: 10, maxValue: 10), 4)
        XCTAssertEqual(CozyChartMath.columnIndex(x: 150, width: 300, count: 3), 1)
    }

    func testChartFormat() {
        XCTAssertEqual(CozyChartFormat.compact(12), "12")
        XCTAssertEqual(CozyChartFormat.compact(18000), "18k")
    }
}
