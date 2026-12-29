# ENACT-3: The verb library

Status: accepted
Release: 0.2.0

## Summary

A verb is a procedure of the module `Enact` that asks one thing of a device. Every operation of Digit that a step of a scenario could be has a verb, each distinct sentence is a verb of its own, and what a verb cannot take is refused before it touches the device. Beside the verbs stand compositions, which say with verbs what a scenario often does.

## Motivation

Input that is dropped in silence is reported as success. Three cases from use: a permission call whose application was misspelled granted the permission to every application on the device; a search whose criterion was misspelled matched another element and tapped it; a loop whose body was misspelled ran no step to its end. Each finished without a failure. A signature that names every argument and its type leaves nothing to drop, so the library gives each thing it does a signature that can say it whole.

## Rules

### A verb for every operation

The library grows as Digit grows: an operation of Digit that acts on a device or reads it has a verb, or is one of these.

| operation | why no scenario writes it |
|---|---|
| `describe-ui`, `describe-screen` | `look`, `look_at`, `element_at` and `element_in` are the verbs over them ([ENACT-15](../ENACT-15/SPEC.md)) |
| `record-video`, `record-log` | `record`, `record_of` and `record_log` are the verbs over them ([ENACT-8](../ENACT-8/SPEC.md), [ENACT-19](../ENACT-19/SPEC.md)) |
| `stream-video`, `record-input` | watching is no step of a scenario |
| `touch`, `key`, `button`, `release-input` | a scenario writes a gesture whole ([ENACT-13](../ENACT-13/SPEC.md#phases-are-not-verbs)) |
| `session` | a run already holds its device |
| `list-apps`, `app-container`, `app-groups` | they answer what is on this machine and not on the screen |
| the device set, its power and its lock ([DIGIT-22](../../digit/DIGIT-22/SPEC.md)) | a run is given a device that is on, and holds it |
| `permissions`, `request-permission` | a run whose scenario can need a permission that is missing [does not start](../ENACT-17/SPEC.md) |

### A sentence is a verb

Each distinct combination of arguments is a verb of its own: `swipe` and `swipe_between`, `set_location` and `clear_location`. No verb has arguments of which some exclude or require others, so the build refuses an incomplete sentence.

A verb whose parameters are all optional or defaulted, or that has none, is called with no `arguments`.

### Verbs and compositions

A verb is one call of the native procedure of its name, in the module `Native`, which only the library uses. A composition calls verbs and never a native, so it says nothing a scenario could not say itself.

A native takes, gives and fails as its declaration says. One whose implementation reads other parameters than its declaration has is refused when the library is built. What an implementation returns and fails with is not seen by a build, and is the library's to keep.

### Words

A set of words, such as the directions, is an enum, and a word is its case, written as a case literal, `{ case: applePay }`. The build refuses a word its set does not have.

Where the words are Digit's, the cases are those and no others, each in lower camel case: `apple-pay` is `applePay`.

| type | the words of |
|---|---|
| `Enact.Role` | [an element's `role`](../../digit/DIGIT-20/SPEC.md#an-element) |
| `Enact.Button`, `Enact.Modifier` | [a button](../../digit/DIGIT-5/SPEC.md#pressing), [a modifier](../../digit/DIGIT-5/SPEC.md#naming-a-key) |
| `Enact.PointerButton` | [a button of the pointer](../../digit/DIGIT-16/SPEC.md#operations) |
| `Enact.AppState` | [`app-state`](../../digit/DIGIT-23/SPEC.md#applications) |
| `Enact.Appearance`, `Enact.ContentSize`, `Enact.Contrast`, `Enact.Orientation`, `Enact.BiometricOutcome` | [the setting of each](../../digit/DIGIT-23/SPEC.md#settings) |
| `Enact.DataNetwork`, `Enact.WifiMode`, `Enact.CellularMode`, `Enact.BatteryState` | the options of [`set-status-bar`](../../digit/DIGIT-23/SPEC.md#settings) |
| `Enact.PrivacyDecision`, `Enact.PrivacyService` | [`set-privacy`](../../digit/DIGIT-23/SPEC.md#permissions) |

`Enact.Direction` is Enact's own ([ENACT-5](../ENACT-5/SPEC.md#verbs)).

A key is named by text ([DIGIT-5](../../digit/DIGIT-5/SPEC.md#naming-a-key)).

### Points

A point is an `Enact.Point`, a struct of `x` and `y`, each a `Double` and a fraction from 0 to 1: of the element for an `at` beside an `on`, and of the screen for any other. The `at` of `screen_point` alone may leave 0 to 1, for a place beside the element, since it presses nothing. What it returns may then be off the screen.

### Refusal

An unknown name, a missing argument and a type that does not fit are refused by the build, before a device is touched. A refusal names the file, the line and the column of the text.

What a signature cannot say is a fact about a value, and the verb refuses it when it runs, before it acts: a key the keyboard does not have, a point outside 0 to 1, a wait that is negative or longer than a year. A verb does not judge again what its signature has judged.

### Failure

A step fails with one of these kinds. The first two are [Digit's](../../digit/DIGIT-13/SPEC.md#failure).

| kind | what happened |
|---|---|
| `device_refused` | the device did not do what it was asked |
| `argument_refused` | what the scenario handed does not fit, by its value, a calculation refused for its operands among them, as a division by zero |
| `timed_out` | what was waited for did not come in time |
| `reference_unfit` | what a value refers to is not there, as an element past the end of a list, or is not what it is used as, a refused cast among them |
| `recording_failed` | a recording could not start or could not be closed, or the device ended it |
| `interrupted` | the run was stopped from outside |
| `aborted` | the scenario ended itself with Warp's `abort` |

A kind is a mechanical cause that a reader branches on. It does not say whether the application or the scenario is at fault.

What a `try` takes is the language's to say. It takes what a verb fails with, a refused cast and an `abort`. It does not take an interruption, nor what the language holds to be a mistake of the text: a reference to what is not there and a refused calculation go past it and end the run.

A `catch` and a `failing` name a failure by its type. For what a verb fails with, the type is the kind. For what the language itself fails with, the type is the language's own word, which the report translates to a kind, so the two can differ: a refused cast is `cast_refused` in a scenario and `reference_unfit` in the report.

A verb declares the kinds it may fail with, and the build refuses a scenario that declares less than what it calls.

| procedure | kinds |
|---|---|
| a verb aimed by a snapshot: `tap`, `long_press`, `move_slider`, `swipe_on`, `drag_on`, `drag_toward`, `pinch`, `click`, `double_click`, `right_click`, `scroll_by`, `perform_action` | `device_refused`, `argument_refused`, `reference_unfit` |
| every other verb that acts on the device or reads it, `paste_text` and `clear_text` | `device_refused`, `argument_refused` |
| `sleep`, `in_area`, `nearest` | `argument_refused` |
| `record`, `record_of`, `record_log`, `repeat`, `wait_for`, `scroll_to`, `wait_for_in`, `scroll_to_in` | anything, since they run what they are handed |
| `within`, `fully_visible`, `screen_point`, `displayed_text` | nothing |

## Interactions

What each verb takes is given in [ENACT-5](../ENACT-5/SPEC.md) to [ENACT-8](../ENACT-8/SPEC.md), [ENACT-13](../ENACT-13/SPEC.md) to [ENACT-15](../ENACT-15/SPEC.md), [ENACT-19](../ENACT-19/SPEC.md) and [ENACT-21](../ENACT-21/SPEC.md).

## Alternatives considered

- **One verb with every argument optional.** Which arguments go together would be found out by a run.
- **A checker beside the build.** Two readings of one text drift apart. `enact check` is the front of a run and not a second reading ([ENACT-20](../ENACT-20/SPEC.md)).

## Notes
