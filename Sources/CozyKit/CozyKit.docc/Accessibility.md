# Accessibility

What CozyKit does for you, and what is left for your app.

## Built in

- **VoiceOver.** Controls have labels, values and traits. Custom controls such as ``CozySlider``,
  ``CozyStepper`` and the time picker support the adjust gesture (swipe up and down). Decorative drawings
  are hidden from VoiceOver.
- **Dynamic Type.** ``CozyFont`` is built on text styles, so text grows with the user's setting.
- **Reduce Motion.** Animated loops and large movements are skipped. See <doc:Motion>.
- **Contrast.** Text on a tone's `face` uses a dark ink. See "Contrast numbers" below for the measured values.
- **Touch targets.** Main buttons, rows and answer tiles are large (about 46 points or more). Compact
  controls, such as `.small` buttons and ``CozyIconButton`` at its default size, are about 34 to 40 points, so
  avoid them for primary actions.
- **Dark mode.** Colors adapt automatically.

## What you should do

- **Label icon-only buttons.** ``CozyIconButton`` requires a label. Do the same for your own icon buttons.
- **Label toggles in rows.** In a ``CozyListRow`` a toggle has no visible text of its own, so add
  `.accessibilityLabel("Daily reminders")` to it.
- **Check custom colors.** If you replace the palette (see <doc:Theming>), check contrast in light and dark mode.
- **Describe charts.** Charts expose a short text summary of their values. For important data, show the
  numbers as text as well.
- **Test on a device** with VoiceOver, the largest Dynamic Type sizes and Reduce Motion turned on.

## Contrast numbers

Measured against the default light theme (WCAG contrast ratios; 4.5 is the AA goal for normal text, 3 for
large or bold text of about 14 points and up):

| What | Contrast |
| --- | --- |
| Ink on a tone's `face` (button labels), built-in tones | 4.4 to 6.7 (lowest: `.berry` at 4.37) |
| Ink on a swatch's `face`, all 92 pastel swatches | at least 4.5 (lowest 4.58) |
| `accent` text on the cream background, built-in tones | 3.2 to 4.6 (lowest: `.sunny`) |
| Primary text on the cream background | 9.3 |
| Gray secondary text (captions) on the cream background | 3.5 |
| `accent` text on the dark background | 7.3 to 11.4 |

In practice this means the large, bold labels and numbers (buttons, stat pills, titles) meet the large-text
goal, while small gray captions and small colored text on the light background are **below** 4.5. If your app
needs full AA for small text, darken `accent` and `textSecondary` in your own palette (see <doc:Theming>).

## Known limits

- The kit has not yet been audited with VoiceOver on a physical device.
- Dragging across a line chart to scrub values is a touch-only convenience. The same values are available
  through the chart's accessibility value.
- Haptics are always on in the components; if your app has a "haptics" setting, check it before triggering
  your own feedback with ``CozyHaptics``.
