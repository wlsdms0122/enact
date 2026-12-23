# ENACT-5: Touching what was seen

Status: accepted
Release: 0.2.0

## Summary

The verbs that touch the screen are Digit's gestures aimed by what a look saw: at an element, along a direction inside one, or at a point where no look can name what is there. A press aimed at an element is refused where it would not land on it.

## Motivation

The screen can move between the look a scenario chose from and the press it makes. A press that lands on whatever is there now reports success and does something else, and nothing in the record shows it. Digit touches the points it is given and reads nothing of what is there, so whoever chose by an element has to be the one who checks it.

## Rules

### Verbs

| verb | arguments | what it does |
|---|---|---|
| `tap` | `on: Enact.Snapshot`, `at: Enact.Point?` | a [tap](../../digit/DIGIT-4/SPEC.md#gestures) at the middle of `on`, or at fractions `at` of its frame |
| `long_press` | `on: Enact.Snapshot`, `at: Enact.Point?`, `duration: Double = 0.5` | a long press there |
| `tap_point` | `at: Enact.Point` | a tap at a point of the screen |
| `swipe` | `direction: Enact.Direction`, `duration: Double = 0.2` | a swipe across the screen |
| `swipe_on`, `drag_on` | `on: Enact.Snapshot`, `direction: Enact.Direction`, `duration: Double = 0.2` | a swipe or a drag across the part of `on` the screen shows |
| `swipe_between`, `drag` | `from: Enact.Point`, `to: Enact.Point`, `duration: Double = 0.2` | a swipe or a drag from one point of the screen to another |
| `drag_toward` | `on: Enact.Snapshot`, `element: Enact.Snapshot` | a drag inside `on` that moves `element` toward the middle of what `on` shows |
| `move_slider` | `on: Enact.Snapshot`, `value: Double` | moves the thumb of a slider to the fraction `value` of its rail |

A direction is `up`, `down`, `left` or `right`, the way the content moves: `up` brings what is below into view. A stroke given by a direction runs along the middle of what it crosses, from a fifth of the way across it to four fifths.

A stroke inside an element, that of `swipe_on`, `drag_on` and `drag_toward`, moves its content. Where it would begin at an edge of the screen that it runs away from ([DIGIT-9](../../digit/DIGIT-9/SPEC.md#the-edge-of-the-screen)), it begins just clear of that edge instead. One that is then shorter than 10 points, too short to be read as a drag, is `reference_unfit`, whether the edge shortened it or what it crosses is small. One that runs along an edge it is at is the system's, as a finger's there is.

`drag_toward` moves the element along each way it is not already inside the part shown and is shorter than that part. One stroke goes no further than a `drag_on` does, and a move that is itself shorter than 10 points is not made, and is no failure.

`move_slider` reads where the thumb stands from the slider's `value`, a fraction from 0 to 1 or a percentage from 0 to 100, with or without white space before its `%`. Its decimal mark is a point. A snapshot with no `track`, or one with no width or no height, or whose value says neither, is `reference_unfit`. The slider is not read again before it is moved.

### Aiming

A press lands where the screen shows what was aimed at, or not at all. `tap` and `long_press` are `reference_unfit`, and touch nothing, where:

- the snapshot is disabled;
- its frame has no width or no height;
- the point is off the screen, whose far edges are not on it;
- read just before the press, nothing answers at the point, or the frame of the element that answers does not lie within the snapshot's, as one with no width or no height does not.

`swipe_on`, `drag_on` and `drag_toward` are `reference_unfit` where the screen shows nothing of `on`, and `drag_toward` where the frame of `element` has no width or no height.

`tap_point` is for what no look can name, and is checked against nothing but the screen: at a far edge, a fraction of 1, it is off it and `argument_refused`.

## Interactions

Bringing an element into view is a composition over these verbs ([ENACT-7](../ENACT-7/SPEC.md#scrolling-to-an-element)).

## Alternatives considered

- **A press that waits for the screen to settle first.** What counts as settled is the scenario's, and it says so with a wait.
- **Aiming in Digit.** A caller with a hand on the device touches where the hand is, and an element that moved is no mistake of its.

## Notes

**Note.** The check before a press catches a screen that moved since the look, and an element drawn over the snapshot that reaches past it. It does not catch an element drawn within the snapshot's frame, nor a view that accessibility does not answer for, and the latter takes the press. It refuses an element that moved a little and would still have taken the press, since its frame then reaches past where the look saw it.
