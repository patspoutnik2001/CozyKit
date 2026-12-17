# ``CozyKit``

A playful, tactile SwiftUI design system for iPhone apps: cozy pastel colors, chunky rounded controls,
a built-in mascot and gamified feedback.

## Overview

CozyKit is a library of ready-to-use SwiftUI components with one consistent look: warm cream backgrounds,
bright flat pastels, heavy rounded type and controls that sit on a thick edge and sink when pressed.

Everything is plain SwiftUI. There are no third-party dependencies and no image assets: even the mascot,
**Mochi**, is drawn with shapes, so it scales perfectly and follows your theme.

```swift
import CozyKit

struct WelcomeView: View {
    @State private var name = ""

    var body: some View {
        VStack(spacing: 20) {
            MochiView(mood: .cheer, size: 160)
            Text("Welcome!").font(CozyFont.display)
            CozyTextField("Your name", text: $name, systemImage: "person.fill")
            CozyButton("Get started") { }
        }
        .padding()
        .cozyScreenBackground()
    }
}
```

Looking for whole screens? The companion library `CozyKitTemplates` has login, lesson, shop, profile and more,
all built from the components listed here.

## Topics

### Essentials

- <doc:GettingStarted>
- <doc:Theming>
- <doc:Motion>
- <doc:Accessibility>
- <doc:OverlaysAndSheets>
- <doc:BuildingAScreen>

### Design tokens

- ``CozyTheme``
- ``CozyPalette``
- ``CozyTone``
- ``CozyToneColors``
- ``CozyFont``
- ``CozySpacing``
- ``CozyRadius``
- ``CozyHaptics``

### Pastel palette

- ``CozySwatches``
- ``CozySwatch``
- ``CozySwatchFamily``
- ``CozySwatchPicker``

### Buttons and inputs

- ``CozyButton``
- ``CozyButtonStyle``
- ``CozyOutlineButtonStyle``
- ``CozyButtonSize``
- ``CozyIconButton``
- ``CozyTextField``
- ``CozySearchBar``
- ``CozyToggleStyle``
- ``CozyChip``
- ``CozyCheckbox``
- ``CozyRadioGroup``
- ``CozyRadioRow``
- ``CozySegmentedControl``
- ``CozySlider``
- ``CozyStepper``

### Quizzes and choices

- ``CozyChoiceTile``
- ``CozyChoiceState``
- ``CozyFeedbackBar``

### Containers and navigation

- ``CozyCard``
- ``CozyAvatar``
- ``CozyNavigationBar``
- ``CozyTabBar``
- ``CozyTabItem``
- ``CozyListSection``
- ``CozyListRow``
- ``CozyListDivider``
- ``CozyRowValue``
- ``CozyRowChevron``

### Dates and time

- ``CozyCalendar``
- ``CozyTimePicker``
- ``CozyDateTimePicker``
- ``CozyDateField``
- ``CozyDateComponents``

### Progress and gamification

- ``CozyProgressBar``
- ``CozyProgressRing``
- ``CozyStatPill``
- ``CozyLevelBar``
- ``CozyFloatingText``
- ``CozyDailyGoalRing``
- ``CozyStreakWeek``
- ``CozyStreakDayState``
- ``CozyAchievementBadge``
- ``CozyLeaderboardRow``
- ``CozyRankTrend``
- ``CozyRewardChest``
- ``CozyHeartsView``
- ``CozyCountdown``
- ``CozyTimerRing``
- ``CozyLessonPath``
- ``CozyPathItem``
- ``CozyPathNode``
- ``CozyNodeState``

### Charts

- ``CozyBarChart``
- ``CozyLineChart``
- ``CozyDonutChart``
- ``CozySparkline``
- ``CozyChartLegend``
- ``CozyLegendItem``
- ``CozyChartPoint``
- ``CozyChartSlice``
- ``CozyChartFormat``
- ``CozyStatCard``
- ``CozyActivityGrid``

### Mascot and feedback

- ``MochiView``
- ``MochiMood``
- ``CozyMochiSays``
- ``CozySpeechBubble``
- ``CozyEmptyState``
- ``CozyCelebrationView``
- ``CozyRewardStat``
- ``CozyConfetti``
- ``CozySparkleBurst``
- ``CozyLoader``
- ``CozySkeleton``

### Onboarding

- ``CozyOnboardingPager``
- ``CozyOnboardingPage``
- ``CozyPageDots``

### Motion

- ``CozyMotion``
