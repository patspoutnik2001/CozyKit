# Building a screen from components

Put several components together into a "Daily goal" screen with progress, a streak and a reward.

## Plan the screen

We will build a screen with:

1. a navigation bar with the streak and hearts,
2. a level bar,
3. a daily goal ring with a stepper to log minutes,
4. the weekly streak, and
5. a button that saves and shows a toast.

## 1. The frame

Start with a navigation bar on top of a scroll view, and give the whole screen the theme background:

```swift
struct DailyGoalView: View {
    @State private var minutes = 6
    @State private var saving = false
    @State private var showToast = false

    var body: some View {
        VStack(spacing: 0) {
            CozyNavigationBar("Daily goal", onBack: { }) {
                HStack(spacing: 10) {
                    CozyStatPill.streak(7)
                    CozyStatPill.hearts(5)
                }
            }

            ScrollView {
                VStack(spacing: 22) {
                    // cards go here
                }
                .padding(20)
            }
        }
        .cozyScreenBackground()
        .cozyToast(isPresented: $showToast, message: "Progress saved!")
    }
}
```

## 2. Cards

Group related content in ``CozyCard``. A card gives you the soft border and thick bottom edge:

```swift
CozyCard {
    CozyLevelBar(level: 6, xp: 70, goal: 100)
}

CozyCard {
    HStack(spacing: 24) {
        CozyDailyGoalRing(current: minutes, goal: 10, unit: "min")
        VStack(alignment: .leading, spacing: 12) {
            Text("Practice minutes").font(CozyFont.headline)
            CozyStepper(value: $minutes, in: 0...12, tone: .sunny)
        }
    }
}
```

The ring turns green and celebrates by itself when `minutes` reaches the goal.

## 3. The streak

```swift
CozyCard {
    VStack(alignment: .leading, spacing: 14) {
        Text("This week").font(CozyFont.headline)
        CozyStreakWeek(completed: [true, true, false, true, false, false, false], todayIndex: 4)
    }
}
```

## 4. The action

A button with `isLoading` shows bouncing dots while you work. Finish by showing the toast:

```swift
CozyButton("Save progress", systemImage: "checkmark", isLoading: saving) {
    saving = true
    Task {
        try? await Task.sleep(nanoseconds: 800_000_000)   // pretend to save
        saving = false
        showToast = true
    }
}
```

## Where to go from here

- Look at the finished screens in `CozyKitTemplates` for bigger examples.
- Add motion to your own views with the modifiers described in <doc:Motion>.
- Restyle everything at once with <doc:Theming>.
