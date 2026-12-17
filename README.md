# CozyKit

A playful, tactile SwiftUI design system for iPhone apps. Cozy pastel colors, chunky rounded
controls, a built-in vector mascot (**Mochi**) and gamified feedback (streaks, XP, confetti).

- iOS 16+, Swift 5.9+, no third-party dependencies, no image assets
- Light and dark mode
- Dynamic Type, VoiceOver labels, Reduce Motion respected
- One theme object to restyle everything
- 60+ components, 10 ready-made screens and a demo app
- Looks like this: open [`preview/CozyKit-Preview.pdf`](preview/CozyKit-Preview.pdf) (23 pages)

## Install

In Xcode: **File → Add Package Dependencies…** and paste the repository URL.
Add `CozyKit` to your app target. Add `CozyKitTemplates` for the ready-made screens and `CozyKitGallery` for the component gallery.

Or in `Package.swift` (there is no tagged release yet, so use the `main` branch):

```swift
.package(url: "https://github.com/<owner>/CozyKit.git", branch: "main")
```

> While the repository is private, everyone who wants to use it needs read access (add them as
> collaborators). Xcode asks for their GitHub account the first time.

## Try it in 30 seconds

```swift
import SwiftUI
import CozyKitGallery

@main
struct DemoApp: App {
    var body: some Scene {
        WindowGroup { GalleryView() }
    }
}
```

## Use it

```swift
import CozyKit

struct WelcomeView: View {
    @State private var name = ""

    var body: some View {
        VStack(spacing: 20) {
            MochiView(mood: .cheer, size: 160)
            Text("Welcome!").font(CozyFont.display)
            CozyTextField("Your name", text: $name, systemImage: "person.fill")
            CozyButton("Get started") { /* ... */ }
        }
        .padding()
        .cozyScreenBackground()
    }
}
```

## What is inside

| Area | Components |
| --- | --- |
| Tokens | `CozyPalette`, `CozyTone`, `CozyFont`, `CozySpacing`, `CozyRadius`, `CozyTheme`, `CozyHaptics` |
| Controls | `CozyButton` (solid / outline), `CozyTextField`, `CozyToggleStyle`, `CozyChip`, `CozyChoiceTile`, `CozySegmentedControl`, `CozySlider`, `CozyStepper` |
| Date & time | `CozyCalendar`, `CozyTimePicker`, `CozyDateTimePicker`, `CozyDateField` (opens a sheet) |
| Colors | `CozySwatches` (92 pastel colors), `CozySwatchPicker`, `CozyTone.swatch(_:)`, `CozyTone.custom(hex:)` |
| Containers | `CozyCard`, `CozyAvatar`, `CozyTabBar`, `CozyNavigationBar`, `CozyIconButton`, `CozyListSection` / `CozyListRow` |
| Selection | `CozyCheckbox`, `CozyRadioGroup`, `CozySearchBar`, `CozyPageDots` |
| Overlays | `.cozyDialog`, `.cozyBottomSheet`, `CozyOnboardingPager`, `CozySpeechBubble`, `CozyMochiSays` |
| Achievements | `CozyStreakWeek`, `CozyAchievementBadge` |
| Gamification | `CozyLevelBar`, `CozyFloatingText`, `CozyDailyGoalRing`, `CozyLeaderboardRow`, `CozyRewardChest`, `CozyHeartsView`, `CozyCountdown`, `CozyTimerRing` |
| Charts | `CozyBarChart`, `CozyLineChart`, `CozyDonutChart`, `CozySparkline`, `CozyChartLegend`, `CozyStatCard`, `CozyActivityGrid` |
| Progress and game | `CozyProgressBar`, `CozyProgressRing`, `CozyStatPill` (streak, hearts, gems, XP), `CozyLessonPath` |
| Feedback | `CozyFeedbackBar`, `.cozyToast`, `CozyConfetti`, `CozyEmptyState`, `CozyCelebrationView` |
| Motion | `CozyMotion`, `.cozyAppear`, `.cozyShake`, `.cozyPop`, `.cozyPulse`, `.cozyFloat`, `.cozyShimmer`, `CozySparkleBurst`, `CozyLoader`, `CozySkeleton` |
| Mascot | `MochiView` with moods: happy, cheer, sad, sleepy, thinking |

Every colorful component takes a `CozyTone`: `.matcha`, `.blueberry`, `.peach`, `.sunny`,
`.berry`, `.lavender`, `.neutral`.

## Pastel palette

92 named pastel colors (14 hue families x 6 shades, plus 8 neutrals). Any of them works as a tone,
and the depth edge, tint, ink and accent colors are derived automatically.

```swift
let bubblegum = CozySwatches.named("Bubblegum Candy")!
CozyButton("Save", tone: bubblegum.tone) { }
CozyProgressBar(value: 0.6, tone: .custom(hex: 0xA8E6CF))   // or any hex you like

@State private var color = CozySwatches.all[0]
CozySwatchPicker(selection: $color)                          // let users choose
```

## Date and time

```swift
@State private var date = Date()

CozyDateField("Birthday", selection: $date)                                   // date only
CozyDateField("Reminder", selection: $date, components: .dateAndTime)         // date + time
CozyDateTimePicker(selection: $date)                                          // inline
```

These are custom controls (not wrappers around Apple's `DatePicker`) so they match the look of the
kit; Apple's pickers can only be tinted. They still use a plain `Date` binding.

## Motion

Everything is animated out of the box (press-and-sink buttons, springy toggles and chips, sliding
calendar months, shaking wrong answers, sparkles on correct ones, a blinking mascot...). You can also
use the same effects on your own views. All of them respect **Reduce Motion**.

```swift
CozyAvatar(initials: "PK").cozyAppear(delay: 0.2)      // pop in (stagger with the delay)
card.cozyShake(when: hasError)                          // shake when it turns true
badge.cozyPop(trigger: score)                           // bounce whenever score changes
icon.cozyPulse()                                        // breathing loop
mascot.cozyFloat()                                      // floating loop
placeholder.cozyShimmer()                               // light sweep

CozyButton("Save", isLoading: isSaving) { save() }      // bouncing dots inside the button
CozyLoader()                                            // three bouncing dots
CozySkeleton(width: 160)                                // shimmering placeholder
CozySparkleBurst(trigger: didSucceed)                   // ring of stars
```

## Charts

Pure SwiftUI (no dependencies), animated, pastel, tap to inspect.

```swift
CozyBarChart([CozyChartPoint("Mon", 12), CozyChartPoint("Tue", 25), CozyChartPoint("Wed", 18)])

CozyLineChart(points, tone: .matcha)                       // smooth line, soft area, dots

CozyDonutChart([CozyChartSlice("Vocabulary", 40, tone: .matcha),
                CozyChartSlice("Grammar", 25, tone: .blueberry)],
               centerTitle: "6h", centerSubtitle: "this week")
CozyChartLegend(slices: slices)

CozyStatCard("Lessons", value: "128", delta: "+12%", trend: [3, 5, 4, 7, 6, 9, 12])
CozyActivityGrid(values: dailyMinutes)                      // 7 rows, one column per week
```

## Screen templates

`CozyKitTemplates` is a second library with complete, ready-made screens built **only** from the
components above. Use them as they are, or copy a file into your project and edit it.

```swift
import CozyKitTemplates

@main
struct DemoApp: App {
    var body: some Scene {
        WindowGroup { CozyTemplatesShowcase() }   // click through the whole demo app
    }
}
```

| Template | What it gives you |
| --- | --- |
| `CozyWelcomeScreen` | Mochi, headline, "Get started" and "I already have an account" |
| `CozyLoginScreen` / `CozySignUpScreen` | Validated forms, loading button, error banner, optional Apple / Google buttons |
| `CozyHomeScreen` | Stats in the top bar, level, weekly streak and the lesson path |
| `CozyLessonScreen` | A full quiz: progress, hearts, feedback bar, quit dialog, celebration or "out of hearts" |
| `CozyProfileScreen` | Avatar, level, key numbers, streak week and achievement badges |
| `CozySettingsScreen` | Grouped rows with toggles, language, log out and delete-account dialogs |
| `CozyShopScreen` | Gem balance, daily reward chest and a list of power-ups to buy |
| `CozyLeaderboardScreen` | League header, ranked list with promotion and demotion zones |
| `CozyStatsScreen` | Stat cards, bar chart, donut and activity grid |

The screens only handle the UI. You pass in your data (`CozyUser`, `CozyQuizQuestion`, `CozyShopItem`...)
and get closures back (`onLogin`, `onFinish`, `onBuy`...), so plugging in your own backend is a matter of
filling those in. `CozySampleData` contains fake data so everything runs out of the box.

## Theming

```swift
var theme = CozyTheme.cozy
theme.radius = CozyRadius(small: 8, medium: 10, large: 16)   // squarer look
ContentView().cozyTheme(theme)
```

To change colors, build your own `CozyPalette` and pass it to `CozyTheme(palette:)`.

## Documentation

The API is documented with DocC: a landing page for each library, plus articles on
[getting started](Sources/CozyKit/CozyKit.docc/GettingStarted.md),
[theming](Sources/CozyKit/CozyKit.docc/Theming.md),
[motion](Sources/CozyKit/CozyKit.docc/Motion.md),
[accessibility](Sources/CozyKit/CozyKit.docc/Accessibility.md),
[dialogs and sheets](Sources/CozyKit/CozyKit.docc/OverlaysAndSheets.md),
[building a screen](Sources/CozyKit/CozyKit.docc/BuildingAScreen.md) and
[customizing the templates](Sources/CozyKitTemplates/CozyKitTemplates.docc/CustomizingTemplates.md).

To browse it as a normal documentation website inside Xcode, open the package and choose
**Product → Build Documentation** (⌃⇧⌘D).

## Accessibility

Controls have VoiceOver labels, values and traits; text scales with Dynamic Type; animated loops respect
**Reduce Motion**; colors adapt to dark mode. Be aware that small gray captions and some small colored text
on the light background are below the WCAG AA goal of 4.5:1 (large, bold text meets 3:1). The
[accessibility article](Sources/CozyKit/CozyKit.docc/Accessibility.md) lists the measured numbers and what to
check in your own app.

## Repository layout

| Path | What is in it |
| --- | --- |
| `Sources/CozyKit` | The component library: tokens, components, charts, mascot, motion |
| `Sources/CozyKitTemplates` | Ready-made screens, sample data and the demo app |
| `Sources/CozyKitGallery` | A scrolling showcase of every component |
| `Tests/CozyKitTests` | Unit tests for the pure logic (chart math, validation, XP, colors) |
| `preview` | Preview PDF, motion video and the HTML they are made from |

## Status

Version 0.1: the first complete version. The code has been syntax-checked and its pure logic is
unit-tested, but it has **not yet been compiled or run in Xcode or on a device**, so expect small fixes when it
is first opened. Please open issues for anything that looks off. See the [changelog](CHANGELOG.md).

## Contributing

Contributions are welcome. [CONTRIBUTING.md](CONTRIBUTING.md) has the checklist for adding a component.

## License

CozyKit is released under the [MIT license](LICENSE). Notes about the font used in the preview files and about
Apple's SF Symbols are in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
