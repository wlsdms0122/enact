# ENACT-4: Looking

Status: accepted
Superseded-By: ENACT-15
Release: 0.2.0

## Summary

A look reads the screen once and gives everything on it as values: the size of the screen and each element as a snapshot. Questions are then asked of those values and touch no device. One more verb reads the element that answers at a point.

## Motivation

A scenario chooses what to act on by what the screen shows. A verb that both searches the screen and acts would read it again for every question, and two questions about one screen could be answered by two different screens. Reading once and asking of what was read makes every answer about one moment, and leaves how to choose to the language, which already filters and orders collections.

## Rules

### A look

`look()` reads the screen once, as [DIGIT-3](../../digit/DIGIT-3/SPEC.md) reads it, and returns an `Enact.Screen`. A look is an act on the device at one moment, and two looks are two acts.

| type | field | type of the field | meaning |
|---|---|---|---|
| `Enact.Screen` | `width`, `height` | `Double` | the size of the screen, in points |
| | `elements` | `Array<Enact.Snapshot>` | every element of the tree, in reading order, each before the elements inside it |
| `Enact.Snapshot` | `id`, `label`, `value` | `String?` | the element's, without the white space around it |
| | `role` | `Enact.Role` | the element's |
| | `enabled` | `Bool` | the element's |
| | `actions` | `Array<String>` | the element's |
| | `frame` | `Enact.Frame` | the element's, in points |
| | `track` | `Enact.Frame?` | the rail of a slider, in points, and none for anything else |
| | `index_path` | `Array<Int>` | its place among its parent's children, after its parent's own path |
| `Enact.Frame` | `x`, `y`, `width`, `height` | `Double` | an area |

### Questions of a look

Each is pure: it reads no device and the same values give the same answer. A question about nothing answers an empty list and not a failure. A closure over snapshots writes the type of its parameter, `one: Enact.Snapshot`.

| procedure | returns |
|---|---|
| `within(elements, in)` | the elements inside the container `in` at any depth, by the tree of the look they came from. A snapshot that stands in no look holds none |
| `in_area(elements, area, screen)` | the elements whose frame overlaps `area`, an `Enact.Frame` of fractions of the screen. One whose left, top, right or bottom side lies outside 0 to 1, or with no width or height, is `argument_refused` |
| `nearest(elements, to, screen)` | the elements ordered by the distance from the middle of each to the point `to`, the nearest first, and those as near as each other in the order they were given |
| `fully_visible(elements, in, screen)` | the elements that lie whole inside the part of the container `in` that the screen shows |
| `displayed_text(of)` | the text the element shows: a `field`'s or a `secureField`'s `value`; a `heading`'s or a `text`'s `label`, or its `value` where the label is empty; anything else's `label`; and the empty text where that is none |
| `screen_point(on, at, screen)` | the point at fractions `at` of the frame of `on`, as fractions of the screen, for a verb that takes one, as `element_at`, `tap_point` and `gesture` |

An element whose frame has no width or no height, as one that accessibility gives no finite frame has ([DIGIT-3](../../digit/DIGIT-3/SPEC.md#an-element)), is shown nowhere. `in_area` and `fully_visible` leave it out, and `nearest` puts it after the others, in the order given.

Every other question is the language's, over the collection `elements` is.

### The element at a point

`element_at(at)` returns the snapshot of the element that answers at a point of the screen, or none where nothing answers. At a far edge, a fraction of 1, the point is off the screen and `argument_refused`. It stands in no look, so its `index_path` is empty.

## Interactions

A snapshot is what a press is aimed by ([ENACT-5](../ENACT-5/SPEC.md#aiming)).

## Alternatives considered

- **A verb that finds an element by criteria given to it.** Each criterion would be a parameter, and the library would grow a query language beside the one Warp has.
- **A handle that stays bound to an element.** The screen changes between statements, so a handle would have to say what it means once the element is gone. A snapshot is a value and says what one look saw.

## Notes

**Note.** A closure's parameter written without its type reads as `Any`, which has no fields.

**Note.** A look is the dearest thing a scenario does often. Questions cost nothing beside it, so a scenario asks many of one look.
