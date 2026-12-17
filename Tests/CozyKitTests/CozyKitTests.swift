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
}
