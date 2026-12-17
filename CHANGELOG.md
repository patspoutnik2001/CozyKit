# Changelog

All notable changes are listed here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Added
- `LICENSE` (MIT), `THIRD_PARTY_NOTICES.md`, `CONTRIBUTING.md` and DocC documentation catalogs for
  `CozyKit` and `CozyKitTemplates`.

## [0.1.0] - not tagged yet

First version of the kit.

### Added
- **Design tokens:** `CozyTheme`, `CozyPalette`, `CozyTone`, `CozyFont`, `CozySpacing`, `CozyRadius`,
  light and dark mode, and a 92-color pastel palette (`CozySwatches`).
- **Controls:** buttons (solid, outline, loading), text field, toggle, chips, choice tiles, segmented
  control, slider, stepper, checkbox, radio group, search bar, icon button.
- **Containers and navigation:** card, avatar, tab bar, navigation bar, list rows and sections.
- **Dates and time:** calendar, time picker, date-time picker and date field.
- **Overlays:** `.cozyDialog`, `.cozyBottomSheet`, `.cozyToast`, onboarding pager.
- **Mascot:** Mochi with five moods, speech bubbles.
- **Gamification:** level bar, floating XP text, daily goal ring, streak week, achievement badges,
  leaderboard row, reward chest, hearts with a breaking animation, countdown and timer ring.
- **Charts:** bar, line, donut, sparkline, legend, stat card and activity grid.
- **Motion:** shared springs and modifiers (`cozyAppear`, `cozyShake`, `cozyPop`, `cozyPulse`,
  `cozyFloat`, `cozyShimmer`), confetti, sparkle burst, loader and skeleton. Everything respects
  Reduce Motion.
- **`CozyKitTemplates`:** welcome, login, sign-up, home, lesson, profile, settings, shop, leaderboard
  and stats screens, plus `CozyTemplatesShowcase`, a click-through demo app.
- **`CozyKitGallery`:** a scrolling showcase of every component.
- Preview PDF and motion video in `preview/`.

### Known limitations
- Small gray captions (3.5:1) and the colored `accent` text on the light background (3.2 to 4.6:1) are
  below the WCAG AA goal of 4.5:1 for small text. Large, bold text meets the 3:1 goal. Details in the
  Accessibility article.
- The code has been syntax-checked and its pure logic unit-tested, but it has not yet been compiled
  or run in Xcode or on a device.
