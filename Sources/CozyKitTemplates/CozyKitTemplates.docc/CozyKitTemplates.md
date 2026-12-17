# ``CozyKitTemplates``

Complete, ready-made app screens built only from CozyKit components.

## Overview

`CozyKitTemplates` gives you finished screens you can drop into an app or copy and edit: login, a full quiz
lesson, a shop, a profile and more. They are built only from the public components in `CozyKit`, so they are
also good examples of how to combine those components.

The screens only handle the interface. You pass in your data (for example ``CozyUser`` or
``CozyQuizQuestion``) and get closures back (`onLogin`, `onFinish`, `onBuy` ...), so connecting your own
backend means filling in those closures. ``CozySampleData`` holds fake data so every screen runs out of the box.

To click through a complete prototype, put the showcase in a `WindowGroup`:

```swift
import SwiftUI
import CozyKitTemplates

@main
struct DemoApp: App {
    var body: some Scene {
        WindowGroup { CozyTemplatesShowcase() }
    }
}
```

## Topics

### Essentials

- <doc:CustomizingTemplates>
- ``CozyTemplatesShowcase``

### Getting people in

- ``CozyWelcomeScreen``
- ``CozyLoginScreen``
- ``CozySignUpScreen``
- ``CozyFormValidation``

### Learning

- ``CozyHomeScreen``
- ``CozyLessonScreen``
- ``CozyQuizQuestion``
- ``CozyQuizOption``
- ``CozyLessonResult``

### Progress and community

- ``CozyProfileScreen``
- ``CozyStatsScreen``
- ``CozyLeaderboardScreen``
- ``CozyLeaderboardEntry``
- ``CozyAchievement``

### Shop and settings

- ``CozyShopScreen``
- ``CozyShopItem``
- ``CozySettingsScreen``
- ``CozySettingsModel``

### Data and logic

- ``CozyUser``
- ``CozyProgression``
- ``CozySampleData``
