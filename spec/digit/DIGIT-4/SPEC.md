# DIGIT-4: Touch gestures

Status: accepted
Release: 0.2.0

## Summary

A gesture is a whole movement of a finger: it goes down, may move, and lifts. A tap and a long press stay where they land, a swipe lifts while it moves, and a drag comes to rest before it lifts.

## Motivation

A list that is flung comes to rest where the device decides, while one that is dragged stops where the finger did. A caller that has to know where the content is needs the second, and one that stands for a person's flick needs the first, so the two are told apart by name.

## Rules

### Gestures

| gesture | what the finger does |
|---|---|
| tap | goes down and lifts at one point |
| long press | goes down at one point and lifts there after its duration |
| swipe | goes down, moves to another point over its duration, and lifts right after its last move, so content that scrolls goes on after it |
| drag | goes down, moves to another point over its duration, comes to rest there, and lifts, so content that scrolls stops where the stroke does |

A duration is in seconds, more than 0 and at most 31,536,000, a year. A stroke's two ends differ, and are at most 10,000 points apart. A gesture that breaks any of these is `argument_refused`.

A tap and a long press are on the screen, and one at a point off it is `argument_refused`. The screen is from 0 up to its width and its height, which are off it. A swipe and a drag may begin or end off the screen, as a finger that comes from beyond its edge does.

A gesture touches whatever is at its points. What is there is not read, and nothing is refused for it.

### Moving a slider

A slider is moved by a drag that takes hold of its thumb, so where the thumb stands is given with where it is to go, each a fraction from 0 to 1 of the rail ([DIGIT-20](../DIGIT-20/SPEC.md#an-element)), whose frame is given. Nothing is done where the two are one. A rail of 30 points or less is `argument_refused`.

### Commands

| command | where the duration is left out |
|---|---|
| `tap --udid <udid> --point <x,y>` | |
| `long-press --udid <udid> --point <x,y> [--duration <seconds>]` | 0.5 |
| `swipe --udid <udid> --from <x,y> --to <x,y> [--duration <seconds>]` | 0.3 |
| `drag --udid <udid> --from <x,y> --to <x,y> [--duration <seconds>]` | 1.0 |
| `move-slider --udid <udid> --frame <x,y,width,height> --from <fraction> --to <fraction> [--duration <seconds>]` | 0.4 |

## Interactions

A gesture that begins at an edge of the screen comes from beyond it, and none is made while a finger is down ([DIGIT-9](../DIGIT-9/SPEC.md)). A gesture of two fingers is [DIGIT-10](../DIGIT-10/SPEC.md).

## Alternatives considered

- **One stroke with a flag for how it ends.** The two leave content in different places, which is what a caller chooses between.
- **A gesture that waits for the screen to settle first.** What counts as settled is the caller's.

## Notes
