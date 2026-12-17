# Getting started

Add CozyKit to an app, build your first screen and explore every component in the gallery.

## Add the package

In Xcode choose **File → Add Package Dependencies…**, paste the repository URL and add the products you need
to your app target:

| Product | What it is |
| --- | --- |
| `CozyKit` | The components, design tokens and mascot. Start here. |
| `CozyKitTemplates` | Ready-made screens (login, lesson, shop, ...). |
| `CozyKitGallery` | A scrolling showcase of every component, handy while you learn. |

Or add it to your own `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/<owner>/CozyKit.git", branch: "main")
],
targets: [
    .target(name: "MyApp", dependencies: ["CozyKit"])
]
```

CozyKit needs iOS 16 or newer and Swift 5.9 or newer.

## Build your first screen

Import the library, give the screen the warm background and use the components like any other SwiftUI view:

```swift
import SwiftUI
import CozyKit

struct HomeView: View {
    @State private var saving = false

    var body: some View {
        VStack(spacing: 20) {
            MochiView(mood: .happy, size: 140)

            CozyCard {
                CozyLevelBar(level: 6, xp: 70, goal: 100)
            }

            CozyButton("Start lesson", systemImage: "play.fill", isLoading: saving) {
                saving = true
            }
        }
        .padding(20)
        .cozyScreenBackground()
    }
}
```

`cozyScreenBackground()` fills the screen with the theme's cream (or dark plum) background and ignores the
safe area, so it is usually the last modifier on a screen.

## See everything in the gallery

Add the gallery to a throwaway app to explore every component, try the animations and copy snippets:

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

## Next steps

- Change the look of the whole app: <doc:Theming>
- Learn how the animations work and how to reuse them: <doc:Motion>
- Make sure everyone can use your app: <doc:Accessibility>
- Show dialogs, sheets and toasts: <doc:OverlaysAndSheets>
- Put several components together: <doc:BuildingAScreen>
