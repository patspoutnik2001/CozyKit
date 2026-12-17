import SwiftUI
import CozyKit

/// Gallery sections for the charts: bar, line, donut, stat cards and the activity grid.
struct ChartsGallery: View {
    @State private var range = "Week"
    @State private var skillSelection: Int?

    private let week = [
        CozyChartPoint("Mon", 12), CozyChartPoint("Tue", 25), CozyChartPoint("Wed", 18),
        CozyChartPoint("Thu", 32), CozyChartPoint("Fri", 22), CozyChartPoint("Sat", 40, tone: .sunny),
        CozyChartPoint("Sun", 15)
    ]

    private let month = [
        CozyChartPoint("W1", 110), CozyChartPoint("W2", 142), CozyChartPoint("W3", 98),
        CozyChartPoint("W4", 165), CozyChartPoint("W5", 130)
    ]

    private let xpPerDay = [
        CozyChartPoint("1", 40), CozyChartPoint("2", 65), CozyChartPoint("3", 55), CozyChartPoint("4", 90),
        CozyChartPoint("5", 80), CozyChartPoint("6", 120), CozyChartPoint("7", 105), CozyChartPoint("8", 150)
    ]

    private let skills = [
        CozyChartSlice("Vocabulary", 40, tone: .matcha),
        CozyChartSlice("Grammar", 25, tone: .blueberry),
        CozyChartSlice("Listening", 20, tone: .peach),
        CozyChartSlice("Speaking", 15, tone: .lavender)
    ]

    private let activity: [Double] = (0..<105).map { index in
        Double((index * 7 + index / 3) % 5)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 36) {
            barSection
            lineSection
            donutSection
            cardSection
            activitySection
        }
    }

    // MARK: sections

    private var barSection: some View {
        section("Bar chart") {
            CozySegmentedControl(["Week", "Month"], selection: $range, tone: .blueberry) { $0 }
            CozyCard {
                VStack(alignment: .leading, spacing: 12) {
                    Text(range == "Week" ? "Minutes practiced" : "Minutes per week")
                        .font(CozyFont.headline)
                    CozyBarChart(range == "Week" ? week : month, tone: .blueberry)
                        .id(range)
                    Text("Tap a bar to see its value.")
                        .font(CozyFont.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
    }

    private var lineSection: some View {
        section("Line chart") {
            CozyCard {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("XP this week").font(CozyFont.headline)
                        Spacer()
                        CozyStatPill.xp(705)
                    }
                    CozyLineChart(xpPerDay, tone: .matcha)
                }
            }
        }
    }

    private var donutSection: some View {
        section("Donut chart") {
            CozyCard {
                HStack(alignment: .center, spacing: 20) {
                    CozyDonutChart(skills, centerTitle: "6h", centerSubtitle: "this week",
                                   size: 170, lineWidth: 26, selection: $skillSelection)
                    CozyChartLegend(slices: skills)
                }
            }
        }
    }

    private var cardSection: some View {
        section("Stat cards") {
            HStack(alignment: .top, spacing: 14) {
                CozyStatCard("Lessons", value: "128", delta: "+12%",
                             trend: [3, 5, 4, 7, 6, 9, 12], tone: .matcha)
                CozyStatCard("Accuracy", value: "92%", delta: "-2%", isPositive: false,
                             trend: [95, 94, 96, 93, 94, 92], tone: .berry)
            }
        }
    }

    private var activitySection: some View {
        section("Activity grid") {
            CozyCard {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Last 15 weeks").font(CozyFont.headline)
                    CozyActivityGrid(values: activity, tone: .matcha)
                }
            }
        }
    }

    private func section<Content: View>(_ title: String,
                                        @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title).font(CozyFont.title)
            content()
        }
    }
}
