# Dialogs, sheets and toasts

Show popups that match the rest of the kit.

## Attach them to a screen

The dialog, bottom sheet and toast are view modifiers. They draw over the view they are attached to, so attach
them to the **root view of a screen** (for example the outermost `VStack` or `ScrollView`), not to a small
button or row. That way the dimmed background covers the whole screen.

```swift
struct LessonView: View {
    @State private var showQuit = false
    @State private var showToast = false

    var body: some View {
        content
            .cozyToast(isPresented: $showToast, message: "Saved!")
            .cozyDialog(isPresented: $showQuit,
                        mood: .sad,
                        title: "Leave lesson?",
                        message: "You will lose your progress.",
                        confirmTitle: "Keep going",
                        cancelTitle: "Quit",
                        onConfirm: nil,
                        onCancel: { leave() })
    }
}
```

## Dialogs

`cozyDialog` shows Mochi, a title, a message and one or two buttons:

- `onConfirm` runs when the main button is tapped.
- `onCancel` runs when the secondary button is tapped.
- Tapping the dimmed background just closes the dialog and runs neither closure.

Leave `cancelTitle` as `nil` for a one-button dialog.

## Bottom sheets

`cozyBottomSheet` slides a card up from the bottom with a grabber. Drag it down to dismiss, or tap the dimmed
background.

```swift
.cozyBottomSheet(isPresented: $showPlans, title: "Pick a plan") {
    CozyRadioGroup(["Free", "Plus"], selection: $plan, title: { $0 })
    CozyButton("Choose plan") { showPlans = false }
}
```

## Toasts

`cozyToast` shows a small pill at the top that dismisses itself. Choose the icon, tone and duration:

```swift
.cozyToast(isPresented: $showToast, message: "Level up!", systemImage: "star.fill", tone: .sunny)
```

## Other ways to present

These overlays are custom views, not system presentations. If you need a system sheet, `fullScreenCover` or
navigation push, use SwiftUI's own and put CozyKit components inside it, for example:

```swift
.fullScreenCover(isPresented: $showOnboarding) {
    CozyOnboardingPager(pages: pages) { showOnboarding = false }
}
```
