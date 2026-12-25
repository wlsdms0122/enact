# DIGIT-10: Two fingers

Status: accepted
Release: 0.2.0

## Summary

Two fingers go down together, each moves from one point to another over the same time, and both come to rest and lift together. A pinch, a spread, a rotation and a two-finger scroll are this gesture with different points.

## Motivation

The gestures of [DIGIT-4](../DIGIT-4/SPEC.md) move one finger, and two of them sent one after another are never on the screen at once. What only answers two fingers, as a map that is rotated or a picture brought to a size between its double-tap steps, cannot be done by any number of them.

## Rules

`two-finger-drag --udid <udid> --from <x,y> --to <x,y> --second-from <x,y> --second-to <x,y> [--duration <seconds>]` is the gesture. The duration is 0.5 where it is left out.

Both fingers go down at once, move in a straight line over the duration, come to rest, and lift at once, as in a [drag](../DIGIT-4/SPEC.md#gestures). One of the two may stay where it is. The duration and how far each finger goes are bounded as [a stroke's](../DIGIT-4/SPEC.md#gestures) are, and a gesture in which neither finger moves, or in which both begin or both end at one point, is `argument_refused`.

A touch of two fingers does not come from an edge ([DIGIT-9](../DIGIT-9/SPEC.md#the-edge-of-the-screen)).

## Interactions

It is refused while a finger is down ([DIGIT-9](../DIGIT-9/SPEC.md#what-is-down)), and two fingers can also be put down, moved and lifted in phases.

## Alternatives considered

- **An operation for each of pinch, rotation and two-finger scroll, and no other.** A gesture that is none of them could not be made.
- **A pair of a swipe's kind, that lifts moving.** What the content does after it lifts is the device's, and where the gesture left it would not be known.
- **A turn as an angle.** It is two strokes, and one of more than a quarter of a circle is several.

## Notes

**Note.** The device tells this gesture back as a swipe of one finger ([DIGIT-19](../DIGIT-19/SPEC.md#recorded-input)).
