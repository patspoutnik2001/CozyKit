import SwiftUI
import CozyKit

/// Dashboard with stat cards, a weekly/monthly bar chart, a skills donut and an activity grid.
public struct CozyStatsScreen: View {
    @Environment(\.cozyTheme) private var theme
    @State private var range = "Week"

    private let week: [CozyChartPoint]
    private let month: [CozyChartPoint]
    private let skills: [CozyChartSlice]
    private let activity: [Double]
    private let onBack: (() -> Void)?

    public init(week: [CozyChartPoint] = CozySampleData.weekMinutes,
                month: [CozyChartPoint] = CozySampleData.monthMinutes,
                skills: [CozyChartSlice] = CozySampleData.skills,
                activity: [Double] = CozySampleData.activity,
                onBack: (() -> Void)? = nil) {
        self.week = week
        self.month = month
        self.skills = skills
        self.activity = activity
        self.onBack = onBack
    }

    public var body: some View {
        let p = theme.palette

        return VStack(spacing: 0) {
            CozyNavigationBar("Stats", onBack: onBack)

            ScrollView {
                VStack(spacing: 22) {
                    HStack(alignment: .top, spacing: 14) {
                        CozyStatCard("Lessons", value: "128", delta: "+12%",
                                     trend: [3, 5, 4, 7, 6, 9, 12], tone: .matcha)
                        CozyStatCard("Accuracy", value: "92%", delta: "-2%", isPositive: false,
                                     trend: [95, 94, 96, 93, 94, 92], tone: .berry)
                    }

                    CozyCard {
                        VStack(alignment: .leading, spacing: 14) {
                            Text("Minutes practiced")
                                .font(CozyFont.headline)
                                .foregroundColor(p.textPrimary)
                            CozySegmentedControl(["Week", "Month"], selection: $range, tone: .blueberry) { $0 }
                            CozyBarChart(range == "Week" ? week : month, tone: .blueberry)
                                .id(range)
                        }
                    }

                    CozyCard {
                        VStack(alignment: .leading, spacing: 14) {
                            Text("Time by skill")
                                .font(CozyFont.headline)
                                .foregroundColor(p.textPrimary)
                            HStack(alignment: .center, spacing: 20) {
                                CozyDonutChart(skills, centerTitle: "6h", centerSubtitle: "this week",
                                               size: 160, lineWidth: 24)
                                CozyChartLegend(slices: skills)
                            }
                        }
                    }

                    CozyCard {
                        VStack(alignment: .leading, spacing: 14) {
                            Text("Consistency")
                                .font(CozyFont.headline)
                                .foregroundColor(p.textPrimary)
                            CozyActivityGrid(values: activity, tone: .matcha, cellSize: 16, spacing: 4)
                        }
                    }
                }
                .padding(20)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .cozyScreenBackground()
    }
}
