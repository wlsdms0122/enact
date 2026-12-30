# ENACT-21: The verbs of a Mac, and the actions of an element

Status: accepted
Supersedes: ENACT-16
Release: 0.10.0

## Summary

The verbs that act on a window of a Mac and on an application's menus, over Digit's operations for them, and the verb that has an element do an action it offers, on a Mac and on a simulator. One given an element acts in the window the element was read in, and is refused where another element answers in its place. A scenario that uses the verbs of a window is refused on a simulator before it runs, and one that uses the verbs of a screen is refused so on a Mac.

## Motivation

The verbs that press are a finger's and name no window. On a Mac a scenario could open an application and find an element in its window, and then have no verb to click it, to enter text beside it or to choose from a menu. Nor could it wait there as it waits on a simulator, since `wait_for` and `scroll_to` look at a screen.

A press aimed at an element read earlier can miss on a Mac as it can on a simulator, and there it can miss in a second way, by landing in another window. Which window an element was in is known from the look, so the verb can take it from there and a scenario has nothing to get wrong.

A look tells which actions an element offers, on either device. A scenario that reads `Archive` among those of a row has it done by the same call on both.

## Rules

### Verbs

| verb | arguments | operation |
|---|---|---|
| `click` | `on: Enact.Snapshot`, `at: Enact.Point?`, `modifiers: Array<Enact.Modifier> = []` | [`click`](../../digit/DIGIT-16/SPEC.md#operations), at the middle of `on` or at fractions `at` of its frame |
| `double_click` | the same | `click` with a count of 2 |
| `right_click` | the same | `click` with the right button |
| `drag_pointer` | `window: Enact.Window`, `points: Array<Enact.Point>`, `duration: Double = 0.5`, `button: Enact.PointerButton = left`, `modifiers: Array<Enact.Modifier> = []` | [`drag-pointer`](../../digit/DIGIT-16/SPEC.md#operations) through points of the window, by [the steps below](#dragging-the-pointer) |
| `pointer_gesture` | `window: Enact.Window`, `from: Enact.Point`, `steps: Array<Enact.GestureStep>`, `button: Enact.PointerButton = left`, `modifiers: Array<Enact.Modifier> = []` | [`drag-pointer`](../../digit/DIGIT-16/SPEC.md#operations) by the steps given |
| `scroll_by` | `on: Enact.Snapshot`, `at: Enact.Point?`, `x: Int`, `y: Int`, `modifiers: Array<Enact.Modifier> = []` | [`scroll`](../../digit/DIGIT-16/SPEC.md#operations) by `x` and `y` points, at the middle of the part of `on` the window shows, or at fractions `at` of its frame |
| `press_key_in` | `window: Enact.Window`, `key: String`, `modifiers: Array<Enact.Modifier> = []` | [`press-key`](../../digit/DIGIT-27/SPEC.md#pressing-a-key) in the window. A key's name is read as [`press_key`](../ENACT-6/SPEC.md#keys-buttons-and-text) reads it |
| `insert_text` | `window: Enact.Window`, `text: String` | [`insert-text`](../../digit/DIGIT-27/SPEC.md#inserting-text) |
| `perform_action` | `on: Enact.Snapshot`, `action: String` | [`perform-action`](../../digit/DIGIT-27/SPEC.md#accessibility-actions) at the middle of `on`, in the window `on` was read in or on the screen |
| `menu_items` | `bundle_id: String`, returns `Array<Enact.MenuItem>` | [`list-menu`](../../digit/DIGIT-24/SPEC.md#menus) |
| `choose_menu` | `bundle_id: String`, `path: Array<String>` | [`choose-menu`](../../digit/DIGIT-24/SPEC.md#menus) |
| `screenshot_of` | `window: Enact.Window`, `name: String?`, returns `String` | [`screenshot`](../../digit/DIGIT-24/SPEC.md#reading-a-window) of the window, kept as [`screenshot`](../ENACT-8/SPEC.md#files) keeps one |

`Enact.MenuItem` is a struct of `path`, an `Array<String>`, `enabled`, a `Bool`, and `mark`, a `String?`, none for an item with no mark.

### Aiming

`click`, `double_click`, `right_click` and `scroll_by` act in the `window` of `on`, and are `reference_unfit`, doing nothing, where it has none. `perform_action` acts where `on` was read, in its `window` or, where it has none, on the screen, and is `reference_unfit` where the device has no such place: a window on a simulator, or a screen on a Mac. The rest of what they refuse so is [what a verb of a finger does](../ENACT-5/SPEC.md#aiming), read in that place:

- `click`, `double_click` and `right_click` what a `tap` does;
- `perform_action` what a `tap` does but for a point off the window, where [an item of an open menu](../../digit/DIGIT-24/SPEC.md#reading-a-window) can be, and also an `action` that is not among the `actions` of `on`;
- `scroll_by` an `on` the window shows nothing of, and a point `at` that is off the window.

`drag_pointer`, `pointer_gesture`, `press_key_in` and `insert_text` are checked against no element. A point of the first two at a far edge of the window, a fraction of 1, is off it and `argument_refused`.

### Dragging the pointer

`drag_pointer` presses the button at the first point, moves the pointer to each of the others in turn, and lets the button go right as it gets to the last. Two points are a straight line.

- `duration` is from the first point to the last. The pointer moves at one speed, and rests at each point between the two as the finger of [`drag_path`](../ENACT-14/SPEC.md#a-drag-through-points) does.
- Fewer than two points, and points that are all one, are `argument_refused`.

A step of `pointer_gesture` is [a step of `gesture`](../ENACT-14/SPEC.md#rules), taken by the pointer with its button held, and its `to` is a point of the window.

### Waiting and scrolling to an element

`wait_for_in(window: Enact.Window, where, timeout: Double = 10, debounce: Double = 0.5)` is [`wait_for`](../ENACT-7/SPEC.md#waiting-for-an-element) over looks of `window`.

`scroll_to_in(where, on: Enact.Snapshot, direction: Enact.Direction, timeout: Double = 30, debounce: Double = 0.5)` is [`scroll_to`](../ENACT-7/SPEC.md#scrolling-to-an-element) over looks of the `window` of `on`, and is `reference_unfit` where `on` has none. Where `scroll_to` makes a [drag](../ENACT-5/SPEC.md#verbs), it makes a `scroll_by` on `on` that asks for the content to move the same way and as far as the finger would, each of `x` and `y` rounded to the nearest whole point and a half away from 0. A wheel has no stroke, so what is said of one that is too short, or that begins at an edge of the screen, is not said of it. Where `x` and `y` are then both 0, nothing is scrolled in that round. A round in which no match is shown whole and the window shows nothing of `on` is `reference_unfit`.

### The device a verb is for

A verb is refused before a run by the operation it asks for, where the device does not support it ([ENACT-17](../ENACT-17/SPEC.md#refusing-a-run)). An operation that is given a window on a Mac and a screen on a simulator is one the device supports in only one of the two forms, and every verb but `perform_action` asks for one of them.

| form | verbs |
|---|---|
| of a screen, which a Mac does not support | `look`, `element_at`, `screenshot`, `record`, `press_key`, and what is made of them, `wait_for`, `scroll_to`, `paste_text` and `clear_text` |
| of a window, which a simulator does not support | `look_at`, `element_in`, `screenshot_of`, [`record_of`](../ENACT-19/SPEC.md), `press_key_in`, and what is made of them, `wait_for_in` and `scroll_to_in` |

The verbs of what a Mac and a simulator both do in one form, `launch_app`, `activate_app`, `terminate_app`, `app_state`, `open_url`, `set_pasteboard` and `read_pasteboard`, are for both. So is `perform_action`, which asks for its operation in the form `on` was read in, and no run is refused for that form.

### Evidence on a Mac

The [evidence](../ENACT-10/SPEC.md#failures-and-evidence) of a statement that failed on a Mac is of the window that the last verb called in it was given, itself or by a snapshot, among those that were given one. A statement in which no verb was given a window, or whose window is no longer there, keeps none. What cannot be taken is left out, whatever the reason: the `screenshot` without [`capture`](../../digit/DIGIT-22/SPEC.md#the-permissions-of-a-mac), and all of it without `control` or while the Mac is locked. The failure is charged to its statement whether or not there is evidence of it.

### Drafts

[`enact draft`](../ENACT-18/SPEC.md) writes a scenario from a simulator. Given a Mac it is `argument_refused`. A line of a session that has an element do an action is written as [a long press is](../ENACT-18/SPEC.md#naming-what-is-pressed), by `perform_action` on what a `wait_for` returns or as a comment, and [what it led to](../ENACT-18/SPEC.md#waiting-for-what-a-press-led-to) is waited for.

## Interactions

What a scenario waits for in a window that is not an element, it waits for with [`repeat`](../ENACT-7/SPEC.md#repeating), as it does on a simulator.

## Alternatives considered

- **One set of verbs for both devices**, `tap` being a click on a Mac. A scenario would build and run on a device it was not written for, and do something else there: what a finger drags scrolls, and what a pointer drags is selected.
- **A `wait_for` that takes a window where there is one**, and a `scroll_to` that goes by the window of `on`. Each could then ask for the operations of both devices, and [what a scenario can ask](../ENACT-17/SPEC.md#refusing-a-run) is read from all it can reach, so a scenario that used either would be refused on both.
- **A `perform_action` for each device.** What a scenario asks for is the same on both, and where is known from `on`. It cannot ask for a form its device does not have but by a snapshot of another device, since the look that gives `on` is refused there before the run.
- **A window beside the element**, as `click(window, on)`. The two could disagree.
- **A window that later verbs take without naming it.** What a statement does would depend on one that ran before, and a verb would say something other than what its call shows.
- **`button` and `count` on `click`.** Right click and double click are what they are called, and each would be written a second way.
- **A verb for the straight line and another for many points**, as `drag` and `drag_path` of a finger are. Those two end alike and are aimed alike, and are two since the first was there before the second. A line is two points.
- **A rest at the last point of `drag_pointer`**, as `drag_path` has. A finger's keeps content that scrolls from going on, and what a pointer drags stays where it is let go of. Where the application needs one, `pointer_gesture` has it.
- **`gesture` with a window.** It could ask for the operations of both devices, as `wait_for` with one could, and be refused on both.
- **A draft that names a window by its number.** The number is another the next time the application runs, so the draft would run once. How a draft would name a window instead is a decision of its own.

## Notes

**Note.** The check before a press reads the window again, so it catches an element that moved. A window that itself was moved is no miss, since what is in it is placed from its own corner.

**Note.** In a window, `perform_action` acts on the innermost element at the point that offers the action. Where an element and one inside it at its middle both offer it, as a row that can be pressed with a button in its middle, it is the inner one that acts. The check does not catch that, as `tap`'s does not. On iOS 27.0 neither acts where the application gives both an action of that name ([DIGIT-27](../../digit/DIGIT-27/SPEC.md#notes)), and the call is `device_refused`.

**Note.** A context menu is opened by `perform_action` with `show-menu`, and an item of it chosen by `perform_action` with `press` on the item, read by a `look_at` in between. The menu a `right_click` opens [was seen to close at once](../../digit/DIGIT-16/SPEC.md#operations).

**Note.** How far a `scroll_by` moves content is the application's, so a round of `scroll_to_in` can fall short of the element or pass it. The next round looks again.

**Note.** An element in a popover or an open menu passes the check where it is in the window, and a `click` or a `scroll_by` sent at it [is not refused](../../digit/DIGIT-16/SPEC.md#operations) and may not reach it. A click at an item of an open menu was seen to close the menu and choose nothing. `perform_action` acts on it.

**Note.** No verb clicks three times, though [Digit does](../../digit/DIGIT-16/SPEC.md#operations). What such a click is for, as a paragraph selected, a scenario asks for by a click and one with shift, by keys or by `drag_pointer`. No verb is named for a click of the middle button either, and `pointer_gesture` with that button and one short rest is one. It is aimed by a point and not by an element, so no check of what answers there is made before it.
