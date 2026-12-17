# Theming

Change colors, corner sizes and fonts for a whole screen or the whole app, and use the 92-color pastel palette.

## How theming works

Every component reads a ``CozyTheme`` from the SwiftUI environment. A theme holds a ``CozyPalette`` (all colors)
and a ``CozyRadius`` (corner sizes). The default is ``CozyTheme/cozy``. To restyle a view tree, apply another
theme with the `cozyTheme(_:)` modifier:

```swift
var theme = CozyTheme.cozy
theme.radius = CozyRadius(small: 8, medium: 10, large: 16)   // squarer corners

ContentView()
    .cozyTheme(theme)
```

Put the modifier near the top of your app (for example on the root view in your `WindowGroup`) so everything
below inherits it.

## Tones

Colorful components take a ``CozyTone`` such as `.matcha`, `.blueberry`, `.peach`, `.sunny`, `.berry`,
`.lavender` or `.neutral`. A tone resolves to a ``CozyToneColors`` with five colors:

| Color | Used for |
| --- | --- |
| `face` | the bright flat top of a button, bar or tile |
| `depth` | the darker "thickness" edge under tactile controls |
| `soft` | a pastel tint for backgrounds, selected states and banners |
| `onFace` | text and icons that sit **on** the face (a dark ink with good contrast) |
| `accent` | text and icons that sit on the screen background (adapts to dark mode) |

```swift
CozyButton("Save", tone: .peach) { }
CozyProgressBar(value: 0.6, tone: .blueberry)
```

## Using the pastel palette

``CozySwatches`` contains 92 named pastel colors in 14 hue families plus neutrals. Any swatch can be used as a
tone, and the depth, tint, ink and accent colors are derived automatically:

```swift
let bubblegum = CozySwatches.named("Bubblegum Candy")!
CozyButton("Looks good", tone: bubblegum.tone) { }

// or use any color you like
CozyProgressBar(value: 0.5, tone: .custom(hex: 0xA8E6CF))
```

Let people choose a color with ``CozySwatchPicker``:

```swift
@State private var color = CozySwatches.all[0]

CozySwatchPicker(selection: $color)
CozyAvatar(initials: "AM", tone: color.tone)
```

## Replacing the colors

Build your own palette by starting from the default and replacing what you want:

```swift
var palette = CozyPalette.cozy
palette.tones[.matcha] = CozyToneColors(
    face: Color(hex: 0x6FD3A0),
    depth: Color(hex: 0x44A878),
    soft: Color(light: Color(hex: 0xDFF7EA), dark: Color(hex: 0x24402F)),
    onFace: Color(hex: 0x14412B),
    accent: Color(light: Color(hex: 0x2E9466), dark: Color(hex: 0x86E0B5)))

ContentView().cozyTheme(CozyTheme(palette: palette))
```

`Color(light:dark:)` creates a color that switches with the system appearance, so one palette serves both
light and dark mode.

> Tip: keep `onFace` dark and `face` bright. White text on pastel faces is hard to read.

## Type and spacing

``CozyFont`` offers rounded, heavy text styles (`display`, `title`, `headline`, `body`, `caption`, `button`,
`stat`). They are built on Dynamic Type styles, so they grow with the user's text size. ``CozySpacing`` has a
small set of spacing values (`xs` to `xxl`) to keep layouts consistent.
