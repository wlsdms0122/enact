# ENACT-14: Gestures of a scenario's own

Status: accepted
Release: 0.3.0

## Summary

`gesture` is any whole movement of one finger, given in steps, so a scenario can make a gesture no verb is and give it a name of its own. `drag_path` is one such, a drag through many points.

## Motivation

A scenario writes a gesture whole ([ENACT-13](../ENACT-13/SPEC.md#phases-are-not-verbs)), and every verb that moves a finger moves it along one line. A signature, a pattern that unlocks and a finger held before it moves are out of a scenario's reach, though the device takes each.

## Rules

| verb | arguments | operation |
|---|---|---|
| `gesture` | `from: Enact.Point`, `steps: Array<Enact.GestureStep>` | [`gesture`](../../digit/DIGIT-11/SPEC.md#rules) |
| `drag_path` | `points: Array<Enact.Point>`, `duration: Double = 1` | the same, by the steps below |

`Enact.GestureStep` is an enum, and a step is written as its case with what it carries, `{ case: { rest: { duration: 0.5 } } }`.

| case | carries | what the finger does |
|---|---|---|
| `move` | `to: Enact.Point`, `duration: Double` | moves in a straight line to `to` over `duration` seconds |
| `rest` | `duration: Double` | rests where it is for `duration` seconds |

### A drag through points

`drag_path` puts the finger down at the first point, moves it to each of the others in turn, and rests there 0.2 seconds before it lifts, as [a drag](../../digit/DIGIT-4/SPEC.md#gestures) comes to rest.

- `duration` is from the first point to the last, and the rest at the last comes after it. The finger moves at one speed.
- At each point between the first and the last it rests for a thirtieth of a second, or for less where those rests would come to more than half of `duration`, in which case each is an equal part of that half.
- Fewer than two points, and points that are all one, are `argument_refused`.

## Interactions

The points of both are [of the screen](../ENACT-3/SPEC.md#points), and what is there is not checked. A point given against an element is `screen_point`'s to turn into one of the screen.

A gesture a scenario makes often is a procedure of its own that calls `gesture`, and other scenarios [call it](../ENACT-2/SPEC.md#calling-another-scenario) as they call any.

A draft writes a session's `gesture` as `gesture` ([ENACT-18](../ENACT-18/SPEC.md#naming-what-is-pressed)).

## Alternatives considered

- **`drag_path` alone.** The next gesture that is not one line would be another verb, and one that is held before it moves could not be made.
- **`gesture` alone.** What a drag through points mostly is, one speed and a finger that stops at its corners, would be worked out from their distances each time it is written.
- **The other verbs written as `gesture`.** They say what they are, and those that are aimed at an element check it first ([ENACT-5](../ENACT-5/SPEC.md#aiming)).

## Notes

**Note.** A thirtieth of a second is two frames of a screen drawn 60 times a second, and an application may read a touch once a frame. Where many points shorten the rests below a frame, a corner among them can be passed between two frames and drawn cut.
