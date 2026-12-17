# Customizing the templates

Use a template as it is, change its data, or copy it into your project and make it yours.

## Three ways to use a template

1. **As it is.** Add `CozyKitTemplates`, create the screen and wire its closures.
2. **With your data.** Replace ``CozySampleData`` with your own models: your questions, shop items,
   leaderboard entries and so on.
3. **As source.** Copy the template's file into your project and edit it freely. Each file uses only public
   `CozyKit` API, so it compiles on its own.

## Plug in your backend

Screens never talk to a server. They call closures and show whatever state you give them. For the login screen:

```swift
struct LoginFlow: View {
    @State private var loading = false
    @State private var error: String?

    var body: some View {
        CozyLoginScreen(
            isLoading: loading,
            errorMessage: error,
            onLogin: { email, password in
                loading = true
                error = nil
                Task {
                    do {
                        try await auth.signIn(email: email, password: password)
                    } catch {
                        self.error = "That email and password do not match."
                    }
                    loading = false
                }
            },
            onForgotPassword: { showReset = true },
            onSwitchToSignUp: { showSignUp = true })
    }
}
```

The screen validates the fields first (using ``CozyFormValidation``), so `onLogin` only runs with an
email that looks right and a long enough password. Change the rules by editing that type or the screen.

## Run your own lessons

Give ``CozyLessonScreen`` any list of ``CozyQuizQuestion`` values:

```swift
CozyLessonScreen(
    questions: [
        CozyQuizQuestion("Which one is “la manzana”?",
                         options: [CozyQuizOption("The apple", emoji: "🍎"),
                                   CozyQuizOption("The bread", emoji: "🍞")],
                         correctIndex: 0,
                         explanation: "“Manzana” means apple.")
    ],
    hearts: 5,
    onExit: { dismiss() },
    onFinish: { result in
        user.addXP(result.xp)
        dismiss()
    })
```

`result` is a ``CozyLessonResult`` with the number correct, the XP earned and the hearts left. ``CozyUser``
and ``CozyProgression`` show one way to handle XP and level-ups; replace them with your own model.

## Style them

Templates use the theme from the environment, so everything in <doc:Theming> applies. Apply a theme to the
whole showcase or to a single screen:

```swift
CozyShopScreen(gems: $gems)
    .cozyTheme(myTheme)
```

## Demo-only behavior

A few things are placeholders so the screens work out of the box. Replace them before you ship:

- ``CozyShopScreen`` pretends to contact a server for a moment when you buy something.
- ``CozyTemplatesShowcase`` fakes the network on login and sign-up.
- The sample data in ``CozySampleData``.
