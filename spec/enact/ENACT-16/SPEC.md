# ENACT-16: The verbs of a Mac

Status: draft

## Summary

The verbs that act on a window of a Mac and on an application's menus, over Digit's operations for them. One given an element acts in the window the element was read in, and is refused where it would not land on it. A scenario that uses them is refused on a simulator before it runs, and one that uses the verbs of a screen is refused so on a Mac.

## Motivation

The verbs that press are a finger's and name no window. On a Mac a scenario could open an application and find an element in its window, and then have no verb to click it, to enter text beside it or to choose from a menu.

A press aimed at an element read earlier can miss on a Mac as it can on a simulator, and there it can miss in a second way, by landing in another window. Which window an element was in is known from the look, so the verb can take it from there and a scenario has nothing to get wrong.

## Rules

### Verbs

| verb | arguments | operation |
|---|---|---|
| `click` | `on: Enact.Snapshot`, `at: Enact.Point?`, `modifiers: Array<Enact.Modifier> = []` | [`click`](../../digit/DIGIT-16/SPEC.md#operations), at the middle of `on` or at fractions `at` of its frame |
| `double_click` | the same | `click` with a count of 2 |
| `right_click` | the same | `click` with the right button |
| `drag_pointer` | `window: Enact.Window`, `from: Enact.Point`, `to: Enact.Point`, `duration: Double = 0.5`, `modifiers: Array<Enact.Modifier> = []` | [`drag-pointer`](../../digit/DIGIT-16/SPEC.md#operations) with the left button, from one point of the window to another |
| `scroll_by` | `on: Enact.Snapshot`, `at: Enact.Point?`, `x: Int = 0`, `y: Int = 0` | [`scroll`](../../digit/DIGIT-16/SPEC.md#operations) by `x` and `y` points, at the point of `on` a `click` would take |
| `press_key_in` | `window: Enact.Window`, `key: String`, `modifiers: Array<Enact.Modifier> = []` | [`press-key`](../../digit/DIGIT-17/SPEC.md#pressing-a-key) in the window. A key's name is read as [`press_key`](../ENACT-6/SPEC.md#keys-buttons-and-text) reads it |
| `insert_text` | `window: Enact.Window`, `text: String` | [`insert-text`](../../digit/DIGIT-17/SPEC.md#inserting-text) |
| `perform_action` | `on: Enact.Snapshot`, `action: String` | [`perform-action`](../../digit/DIGIT-17/SPEC.md#accessibility-actions) at the middle of `on` |
| `menu_items` | `bundle_id: String`, returns `Array<Enact.MenuItem>` | [`list-menu`](../../digit/DIGIT-15/SPEC.md#menus) |
| `choose_menu` | `bundle_id: String`, `path: Array<String>` | [`choose-menu`](../../digit/DIGIT-15/SPEC.md#menus) |
| `screenshot_of` | `window: Enact.Window`, `name: String?`, returns `String` | [`screenshot`](../../digit/DIGIT-15/SPEC.md#reading-a-window) of the window, kept as [`screenshot`](../ENACT-8/SPEC.md#files) keeps one |

`Enact.MenuItem` is a struct of `path`, an `Array<String>`, and `enabled`, a `Bool`.

### Aiming

`click`, `double_click`, `right_click`, `scroll_by` and `perform_action` act in the `window` of `on`. They are `reference_unfit`, and do nothing, where [a `tap`](../ENACT-5/SPEC.md#aiming) would be, read in that window, and where `on` has no `window`. `perform_action` is so too where `action` is not among the `actions` of `on`.

`drag_pointer`, `press_key_in` and `insert_text` are checked against no element. A point of `drag_pointer` at a far edge of the window, a fraction of 1, is off it and `argument_refused`.

### The device a verb is for

A verb is refused before a run by the operation it asks for, where the device does not support it ([ENACT-9](../ENACT-9/SPEC.md#refusing-a-run)). An operation that is given a window on a Mac and a screen on a simulator is one the device supports in only one of the two forms, and a verb asks for one of them.

| form | verbs |
|---|---|
| of a screen, which a Mac does not support | `look`, `element_at`, `screenshot`, `press_key`, and what is made of them, `wait_for`, `scroll_to`, `paste_text` and `clear_text` |
| of a window, which a simulator does not support | `look_at`, `element_in`, `screenshot_of`, `press_key_in` |

The verbs of what a Mac and a simulator both do in one form, `launch_app`, `activate_app`, `terminate_app`, `app_state`, `open_url`, `set_pasteboard` and `read_pasteboard`, are for both.

### Evidence on a Mac

The [evidence](../ENACT-10/SPEC.md#failures-and-evidence) of a statement that failed on a Mac is of the window that the last verb called in it was given, itself or by a snapshot, among those that were given one. A statement in which no verb was given a window, or whose window is no longer there, keeps none.

### Drafts

[`enact draft`](../ENACT-12/SPEC.md) writes a scenario from a simulator. Given a Mac it is `argument_refused`.

## Interactions

A scenario waits for what a window shows with [`repeat`](../ENACT-7/SPEC.md#repeating), whose `body` looks at the window.

## Alternatives considered

- **One set of verbs for both devices**, `tap` being a click on a Mac. A scenario would build and run on a device it was not written for, and do something else there: what a finger drags scrolls, and what a pointer drags is selected.
- **A window beside the element**, as `click(window, on)`. The two could disagree.
- **A window that later verbs take without naming it.** What a statement does would depend on one that ran before, and a verb would say something other than what its call shows.
- **`button` and `count` on `click`.** Right click and double click are what they are called, and each would be written a second way.
- **A draft that names a window by its number.** The number is another the next time the application runs, so the draft would run once. How a draft would name a window instead is a decision of its own.

## Notes

**Note.** The check before a press reads the window again, so it catches an element that moved. A window that itself was moved is no miss, since what is in it is placed from its own corner.

**Note.** `perform_action` acts on the innermost element at the point that offers the action. Where an element and one inside it at its middle both offer it, as a row that can be pressed with a button in its middle, it is the inner one that acts. The check does not catch that, as `tap`'s does not.

**Note.** No verb clicks the middle button or three times, though Digit does.
