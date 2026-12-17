# Contributing to CozyKit

Thanks for helping! This guide keeps new components consistent with the rest of the kit.

## Set up

1. Open the repository folder in Xcode 15 or newer (**File → Open…**, pick the folder with `Package.swift`).
2. Run the **CozyKitGallery** scheme on an iPhone simulator. It shows every component in one scroll.
3. Run the tests with **⌘U**.

Requirements: iOS 16+, Swift 5.9+. There are no third-party dependencies and there should not be any.

## Adding a component

A component is finished when it has all of these:

- [ ] **Uses tokens, not literals.** Colors come from `theme.palette` (`CozyTone`), type from `CozyFont`,
      corner sizes from `theme.radius`, springs from `CozyMotion`. No hard-coded hex colors in views.
- [ ] **Light and dark mode** look right (use the palette; check both in the gallery).
- [ ] **Accessibility:** `accessibilityLabel` or a readable label for icon-only controls, sensible traits,
      values for custom controls (sliders, steppers, charts), and Dynamic Type friendly sizing.
- [ ] **Reduce Motion:** loops and big movements read `\.accessibilityReduceMotion` (or use the motion
      modifiers, which already do).
- [ ] **Public API is small and documented** with `///` comments (they become the DocC pages).
- [ ] **Pure logic lives in a SwiftUI-free type** and has a unit test (see `ChartMath.swift`).
- [ ] **A gallery section** in `Sources/CozyKitGallery`.
- [ ] **A README row** and, if it is a big feature, a DocC article.
- [ ] **A line in `CHANGELOG.md`.**

## Style

- Keep views small; build bigger ones out of the existing components.
- Prefer `let` and early returns; avoid force unwraps in views.
- A `ViewBuilder` block holds at most 10 views. Wrap extra children in `Group`.
- Public initializers have sensible defaults so the common case is one line.

## Documentation

The DocC catalogs live in `Sources/CozyKit/CozyKit.docc` and `Sources/CozyKitTemplates/CozyKitTemplates.docc`.
Build them in Xcode with **Product → Build Documentation** (⌃⇧⌘D). When you add a public type, add it to the
**Topics** list on the matching landing page.

## Commits and pull requests

Small, focused commits with a clear message are easiest to review. Describe what changed and how you tested it
(screenshots of the gallery help a lot for visual changes).

## License

By contributing you agree that your work is released under the repository's [MIT license](LICENSE).
