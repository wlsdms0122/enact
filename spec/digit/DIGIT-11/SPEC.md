# DIGIT-11: A gesture in steps

Status: accepted
Release: 0.3.0

## Summary

One finger goes down, takes any number of steps, each a move or a rest, and lifts. A gesture is given by where the finger is and when, so one that no other operation is can be made whole.

## Motivation

The gestures of [DIGIT-4](../DIGIT-4/SPEC.md) are each one line or none. A finger that turns a corner without lifting, as in a signature or a pattern that unlocks, one that is held before it moves, and one that slows before it lets go are none of them. Two gestures sent one after the other lift the finger between them. [Phases](../DIGIT-9/SPEC.md#phases) can make all of these, and leave the finger down when what sends them stops halfway.

## Rules

`gesture --udid <udid> --from <x,y> --step <step> [--step <step> ...]` is the gesture. The finger goes down at `from`, takes each step in the order given, and lifts right after the last, at the point it is then at.

| step | what the finger does |
|---|---|
| `<x,y,seconds>` | moves in a straight line to the point, at one speed, over the seconds |
| `<seconds>` | rests where it is for the seconds |

- There is at least one step. The seconds of each step, and of all of them together, are bounded as [a duration](../DIGIT-4/SPEC.md#gestures) is, and all the moves together are at most 10,000 points long. A gesture that breaks any of these is `argument_refused`.
- A step to the point the finger is at is a rest.
- A finger that has rested for 0.2 seconds or more since its last move has come to rest: content that scrolls stops where it is let go of, as after a drag. One that lifts right after a move leaves the content going on, as after a swipe, and one that rested for less may leave it either way.
- A gesture may go off the screen, and begins at an edge of it as [a drag does](../DIGIT-9/SPEC.md#the-edge-of-the-screen). One in which the finger never moves is a press: it is on the screen as [a long press is](../DIGIT-4/SPEC.md#gestures), and comes from no edge.

## Interactions

It is refused while a finger is down ([DIGIT-9](../DIGIT-9/SPEC.md#what-is-down)). A long press is a gesture of one rest, a swipe of one move, and a drag of a move and a rest, and each stays an operation of its own, named for what it is. Two fingers are [DIGIT-10](../DIGIT-10/SPEC.md).

## Alternatives considered

- **An operation for each shape**, as a drag through points and a drag after a hold. Each new shape would be another, though all of them are one finger at a place at a time.
- **`drag` with more points.** What a drag is, that it comes to rest before it lifts, would hold for some of what it did.
- **A curve as a step.** It is moves close together.
- **A finger that rests at every corner by itself.** The gesture would not be the one given, and a caller that means the finger to pass a corner could not say so.

## Notes

**Note.** For content to stop, the device has to be told of a finger that is still there and all but still, so a finger resting before it lifts may be reported up to half a point to the side for the first 0.2 seconds.

**Note.** An application may read a touch once for each frame it draws, so a corner the finger passes without a rest can be missed and drawn cut. A caller to whom the corner matters rests there for two frames.

**Note.** An application decides what a held finger that then moves does. On an iPhone 17 Pro simulator with iOS 27.0, an icon of the home screen held and then moved opened its menu and was not carried, by this gesture and by phases alike.
