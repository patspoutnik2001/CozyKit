# Motion

How CozyKit animates, and how to add the same effects to your own views.

## The feel

Everything moves with a small set of springs in ``CozyMotion``:

- `CozyMotion.pop`: a bouncy overshoot for pops, celebrations and selections
- `CozyMotion.snappy`: quick and tidy for toggles, chips and state changes
- `CozyMotion.gentle`: slow and soft for banners, sheets and month changes

```swift
withAnimation(CozyMotion.snappy) { isChecked = true }
```

## Built in

Most components animate on their own: buttons sink when pressed, toggles stretch their knob, calendars slide
between months, wrong answers shake, correct answers pop and sparkle, bars grow in, lines draw themselves and
Mochi blinks.

## Modifiers for your own views

| Modifier | Effect |
| --- | --- |
| `cozyAppear(delay:offsetY:scale:)` | Fades, slides up and scales in when the view first appears. Use `delay` to stagger a list. |
| `cozyShake(when:)` | Shakes sideways when the condition turns `true`. |
| `cozyPop(trigger:amount:)` | A quick bounce every time `trigger` changes. |
| `cozyPulse(scale:duration:isActive:)` | A gentle breathing loop. |
| `cozyFloat(distance:duration:isActive:)` | A gentle floating loop. |
| `cozyShimmer(isActive:)` | A soft light sweep, handy for loading placeholders. |

```swift
ForEach(Array(friends.enumerated()), id: \.offset) { index, friend in
    FriendRow(friend)
        .cozyAppear(delay: Double(index) * 0.08)
}

TextField("Code", text: $code)
    .cozyShake(when: codeIsWrong)
```

Bigger effects are views: ``CozySparkleBurst``, ``CozyConfetti``, ``CozyLoader``, ``CozySkeleton`` and
``CozyFloatingText``.

## Reduce Motion

All of the above check the user's **Reduce Motion** setting. Loops stop, big movements are skipped and content
simply appears. If you write your own animations, read `@Environment(\.accessibilityReduceMotion)` and do the
same.

## Triggers that always replay

Some effects need a fresh trigger each time:

- ``CozyFloatingText`` takes an `Int` trigger. Increase it (`count += 1`) every time it should play.
- `cozyShake(when:)` plays when the value **becomes** `true`. Set it back to `false` afterwards, for example
  after half a second, so it can fire again.
