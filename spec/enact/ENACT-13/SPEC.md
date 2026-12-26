# ENACT-13: Two fingers and held buttons

Status: accepted
Release: 0.2.0

## Summary

The verbs over the operations that hold a button down and that move two fingers, and `pinch`, which spreads or closes two fingers over an element by a scale.

## Motivation

A scenario's statements run one after another, so no number of the verbs there are puts two fingers on the screen at once or holds a button for a time. What needs either is out of a scenario's reach, though the device takes it.

Most of what two fingers are for in a scenario is a pinch over an element, whose points would be worked out by hand each time from its frame and the part of it the screen shows.

## Rules

### Verbs

| verb | arguments | operation |
|---|---|---|
| `long_press_button` | `button: Enact.Button`, `duration: Double = 1` | [`long-press-button`](../../digit/DIGIT-9/SPEC.md#holding-a-button) |
| `two_finger_drag` | `first: Enact.Stroke`, `second: Enact.Stroke`, `duration: Double = 0.5` | [`two-finger-drag`](../../digit/DIGIT-10/SPEC.md#rules) |
| `pinch` | `on: Enact.Snapshot`, `scale: Double`, `duration: Double = 0.5` | the same, by the points below |

`Enact.Stroke` is a struct of `from` and `to`, each an `Enact.Point` of the screen.

### A pinch

`pinch` moves two fingers along the horizontal line through the middle of the part of `on` the screen shows, as far from that middle as each other. The distance between them where they end is `scale` times the distance where they begin: above 1 they spread, and below 1 they close. The greater of the two distances is three fifths of the width of that part.

- `scale` is positive and is not 1. Any other is `argument_refused`.
- Where the screen shows nothing of `on` it is `reference_unfit`.

### Phases are not verbs

A scenario writes a gesture whole, so no verb is [a phase](../../digit/DIGIT-9/SPEC.md#phases). A draft writes each phase as it writes [anything no verb does](../ENACT-18/SPEC.md#from-the-lines-of-a-session), a comment.

## Interactions

A stroke that begins at the edge of the screen comes from beyond it, so a `swipe_between` from the bottom edge goes home and one from the top brings Notification Center, with no verb of their own ([DIGIT-9](../../digit/DIGIT-9/SPEC.md#the-edge-of-the-screen)).

## Alternatives considered

- **`pinch` alone.** The points of the fingers would be enact's to choose, and a control that answers only fingers in one place could not be reached.
- **A verb for the swipe from an edge.** It would be `swipe_between` said a second time.
- **Phases as verbs.** A failure between a down and an up that a `try` caught would leave the finger down for everything the run did after.
- **A verb that holds a finger or a key while a body runs**, as `record` does. The path of the finger would be the statements of the body, each as slow as a statement is, and no hand moves so.

## Notes

**Note.** An application reads a pinch once the fingers have moved a little, so what it scales by can fall short of `scale`, whether the fingers spread or close. A scenario that needs a size looks at what came of it.

**Note.** A draft from recorded input writes a pinch as a swipe, since the device tells it so, and has to be given its pinch by hand.
