# ENACT-15: Looking

Status: accepted
Supersedes: ENACT-4
Release: 0.5.0

## Summary

A look reads the screen once and gives everything on it as values: the size of the screen and each element as a snapshot. On a Mac a look is of one window, which a scenario picks from the windows there are. Questions are then asked of those values and touch no device. Two more verbs read the element that answers at a point, one of a screen and one of a window.

## Motivation

A scenario chooses what to act on by what the screen shows. A verb that both searches the screen and acts would read it again for every question, and two questions about one screen could be answered by two different screens. Reading once and asking of what was read makes every answer about one moment, and leaves how to choose to the language, which already filters and orders collections.

A Mac has no one screen to look at. What a scenario reads there is a window, and an element read from one is pressed in that one, so what a look gives has to say which window it is of. Were it the scenario's to carry the window beside each element, a press given the element of one window and the number of another would land on whatever stands there.

## Rules

### A look

`look()` reads the screen once, as [DIGIT-20](../../digit/DIGIT-20/SPEC.md) reads it, and returns an `Enact.Screen`. `look_at(window: Enact.Window)` reads a window of a Mac so, as [DIGIT-24](../../digit/DIGIT-24/SPEC.md#reading-a-window) reads one. A look is an act on the device at one moment, and two looks are two acts.

| type | field | type of the field | meaning |
|---|---|---|---|
| `Enact.Screen` | `width`, `height` | `Double` | the size of the screen, in points |
| | `elements` | `Array<Enact.Snapshot>` | every element of the tree, in reading order, each before the elements inside it |
| | `window` | `Enact.Window?` | the window `look_at` was given, and none from `look` |
| `Enact.Snapshot` | `id`, `label`, `value` | `String?` | the element's, without the white space around it |
| | `role` | `Enact.Role` | the element's |
| | `enabled` | `Bool` | the element's |
| | `selected`, `expanded` | `Bool?` | the element's, and none where the device does not say |
| | `placeholder`, `help`, `mark` | `String?` | the element's, without the white space around it, and none where the device does not say |
| | `actions` | `Array<String>` | the element's |
| | `frame` | `Enact.Frame` | the element's, in points |
| | `track` | `Enact.Frame?` | the rail of a slider, in points, and none for anything else |
| | `index_path` | `Array<Int>` | its place among its parent's children, after its parent's own path |
| | `window` | `Enact.Window?` | the window it was read in, and none where it was read from a screen |
| `Enact.Frame` | `x`, `y`, `width`, `height` | `Double` | an area |
| `Enact.Window` | `number` | `Int` | the window's number, the `window` of [`list-windows`](../../digit/DIGIT-24/SPEC.md#naming-a-window) |
| | `bundle_id`, `title` | `String?` | its `bundleID` and its `title` there |
| | `frame` | `Enact.Frame` | its `frame` there |
| | `minimized`, `shown` | `Bool` | its `minimized` and its `shown` there |
| | `key_window` | `Bool` | its `keyWindow` there, which does not say that a person types in it |

What this series says of the screen is said of the window, where a snapshot, an `Enact.Screen` or a point is of a window.

### The windows

`windows(bundle_id: String?)` returns the windows of the application, or of every application where it is left out, as an `Array<Enact.Window>` in the order [`list-windows`](../../digit/DIGIT-24/SPEC.md#naming-a-window) gives them. An `Enact.Window` says what was so when it was read, and a verb given one goes by its `number` alone.

### Questions of a look

Each is pure: it reads no device and the same values give the same answer. A question about nothing answers an empty list and not a failure. A closure over snapshots writes the type of its parameter, `one: Enact.Snapshot`.

| procedure | returns |
|---|---|
| `within(elements, in)` | the elements inside the container `in` at any depth, by the tree of the look they came from. A snapshot that stands in no look holds none |
| `in_area(elements, area, screen)` | the elements whose frame overlaps `area`, an `Enact.Frame` of fractions of the screen. One whose left, top, right or bottom side lies outside 0 to 1, or with no width or height, is `argument_refused` |
| `nearest(elements, to, screen)` | the elements ordered by the distance from the middle of each to the point `to`, the nearest first, and those as near as each other in the order they were given |
| `fully_visible(elements, in, screen)` | the elements that lie whole inside the part of the container `in` that the screen shows |
| `displayed_text(of)` | the text the element shows: a `field`'s or a `secureField`'s `value`; a `heading`'s or a `text`'s `label`, or its `value` where the label is empty; anything else's `label`; and the empty text where that is none |
| `screen_point(on, at, screen)` | the point at fractions `at` of the frame of `on`, as fractions of the screen, for a verb that takes one, as `element_at`, `tap_point`, `gesture`, `drag_pointer` and `pointer_gesture` |

An element whose frame has no width or no height, as one that accessibility gives no finite frame has ([DIGIT-20](../../digit/DIGIT-20/SPEC.md#an-element)), is shown nowhere. `in_area` and `fully_visible` leave it out, and `nearest` puts it after the others, in the order given.

Every other question is the language's, over the collection `elements` is.

### The element at a point

`element_at(at)` returns the snapshot of the element that answers at a point of the screen, or none where nothing answers. At a far edge, a fraction of 1, the point is off the screen and `argument_refused`. `element_in(window: Enact.Window, at: Enact.Point)` returns the one that answers at a point of a window. At a far edge the point is off the window, where only [what lies over the window](../../digit/DIGIT-24/SPEC.md#reading-a-window), as an open menu, can answer. Either stands in no look, so its `index_path` is empty.

## Interactions

A snapshot is what a press is aimed by, on a simulator by [ENACT-5](../ENACT-5/SPEC.md#aiming) and on a Mac by [ENACT-21](../ENACT-21/SPEC.md#aiming), which aims `perform_action` on either. Which of these verbs a device takes is [ENACT-21](../ENACT-21/SPEC.md#the-device-a-verb-is-for)'s.

## Alternatives considered

- **A verb that finds an element by criteria given to it.** Each criterion would be a parameter, and the library would grow a query language beside the one Warp has.
- **A handle that stays bound to an element.** The screen changes between statements, so a handle would have to say what it means once the element is gone. A snapshot is a value and says what one look saw.
- **An optional window on `look`.** It would be needed on one device and refused on the other, and which of the two would be found out by a run.
- **A look of every window at once.** Reading each is as dear as a look, and an element of a covered window and one over it would have frames that overlap with nothing to tell them apart.

## Notes

**Note.** A closure's parameter written without its type reads as `Any`, which has no fields.

**Note.** Warp leaves no field out of a struct that a text writes by hand. A scenario that writes an `Enact.Screen` or an `Enact.Snapshot` itself, and does not take it from a look, writes every field of it, those that are none as `null`. A field added to one is so a scenario that no longer builds, as is a role added for a `switch` that names every one.

**Note.** A look is the dearest thing a scenario does often. Questions cost nothing beside it, so a scenario asks many of one look.
