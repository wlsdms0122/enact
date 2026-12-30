# ENACT-18: Drafts

Status: accepted
Supersedes: ENACT-12
Release: 0.5.0

## Summary

A draft is a scenario written from what was done to a device, by the lines of a session or by the input the device was given. Each thing done becomes the verb that does the same, each press is aimed at what the screen showed under it, and each screen a press led to is waited for. It runs as it is, and it is for a person to edit.

## Motivation

Most of the work of a first scenario is naming what is pressed and what to wait for, and both are on the screen at the moment of the press. A record of points and times would replay only on the screen it was made on.

A draft from recorded input is done when whoever gives the input stops it. Where they do so by closing the terminal, what they gave last is as much a part of it as after an interrupt.

## Rules

`enact draft --udid <udid> --output <file>` writes a scenario to the file, named as the file is in upper camel case, or `Draft` where that gives no name that starts with an ASCII letter or gives [a name no scenario is found under](../ENACT-2/SPEC.md#calling-another-scenario), `Enact`, `Native` or `Standard`, with one procedure, a public `main`. The file is written again after every input, so it can be run at any moment. Text the draft is given, a label, what was typed or a line of the session, is written so that it stays on its line, in a comment as in a string: a character that would end the line, or that YAML does not hold, is escaped as in a double-quoted scalar.

### From the lines of a session

Without `--record-input` the command is a session ([DIGIT-18](../../digit/DIGIT-18/SPEC.md#the-session)): it takes the same lines and gives the same answers. Each line that does something to the device becomes a statement, in the order the lines came, by the verb that does the same. A line is answered once the file holds its statement.

A line that only reads the device, one that is refused, one that fails and one that [a signal stopped](../../digit/DIGIT-18/SPEC.md#the-session) are not written. What no verb does is written as a comment, and nothing is waited for after it. A push whose payload holds an integer past a scenario's `Int` is among these, as a scenario cannot say that payload.

### Naming what is pressed

A press is named by what a look and `element_at` read under it before it is made, which is where a stroke begins. An element as large as the screen names no press.

| what was done | named | not named |
|---|---|---|
| a tap | a `wait_for`, and `tap` on what it returns | a `tap_point`, after `element_at` finds the label or the `id` of what answered there, or with a comment to confirm what is there where nothing it can be checked by did |
| a long press, a slider moved | a `wait_for`, and the verb on what it returns | a comment |
| a swipe, a drag, a two-finger drag, a gesture in steps | a `wait_for` by what the first finger went down on, then `swipe_between`, `drag`, `two_finger_drag` or `gesture` from point to point | the stroke alone |

A press made where no look could be read is a comment.

A point of a stroke or a gesture past the edge of the screen is written at the edge, since a verb takes no point past it, and the device takes a finger going down at the edge as one that came from beyond it ([DIGIT-9](../../digit/DIGIT-9/SPEC.md#the-edge-of-the-screen)). A swipe or a drag whose ends are then one point is a comment, and so is a two-finger drag in which neither finger then moves, or both begin or end at one point, and a gesture in steps that moved and whose points are then all one.

The `wait_for` catches the element by the first of these that catches it alone:

1. its `label`;
2. its `id`;
3. its `role` and its `displayed_text`.

Where none does, it is the first under which the element is the first in reading order, which is the one `wait_for` returns, else the first it has, with a comment that says which of the elements it catches was pressed.

### Waiting for what a press led to

Whatever presses the screen may lead to another, a tap, a long press, a stroke and a slider moved alike. A press that is written as a comment is not made when the draft runs, so nothing is waited for after it. The look before the next input, or once the input has ended where there is none, is the screen the press led to. What it newly shows is waited for after the press: a heading, else a field or a button, else a text, and never anything of the keyboard, and among several the first whose text the screen shows once, else the first in reading order. Where it shows nothing new, or could not be read, a comment stands in place of the wait.

### From recorded input

With `--record-input` the draft is written from the input the device is given ([DIGIT-25](../../digit/DIGIT-25/SPEC.md#recorded-input)), a person's as much as any other, until [a signal stops it](../../digit/DIGIT-18/SPEC.md#signals-that-stop-a-command). A second signal does nothing, and the command ends once the file holds what was given. The rules above hold, and beside them:

- A swipe is a `swipe_between` from where it began, the way it went, as far as a `swipe` reaches and no further than the edge of the screen.
- Keys of the software keyboard tapped in a row are one `type_text` of the text they compose, or a comment where typing that text would compose it otherwise. A delete takes back what was typed, the keys that only change the keyboard are left out, and a key that types no text is a tap on it.
- A hardware key is a `press_key` and the home button a `press_button`.
- A gesture no verb does is a comment, as are a function key, an application coming to the front and the interface turning.
- A press is named by the look taken after the input before it, and only where the application showed the same element there when it was pressed. Any other is a `tap_point`.
- That look is taken again, up to five times, until two in a row agree, and the last one taken is the one used, whether or not two agreed. Where two agreed, it began when the first of the two did. The look the recording begins with, and the one after an input that writes nothing yet, as a key of a text being typed, is taken once.
- An input given before that look began leaves a comment where the wait would stand.

A recording the device ends fails the command, with what was given so far written.

What a person meant by a run of inputs, as a few swipes and a tap that look for a row, is the reader's to write.

## Interactions

Composing a scenario is Enact's and not Digit's, so `draft` stands beside `run` and not under `device`. That it is given a simulator, and how an action of an element is drafted, is [ENACT-21](../ENACT-21/SPEC.md#drafts)'s.

## Alternatives considered

- **Writing the points and the times as they came.** It would replay on one device, in one language, at one speed.
- **Guessing what was meant.** A draft that turned swipes and a tap into a `scroll_to` would be wrong where the swipes were the point.

## Notes

**Note.** A look taken while an application is coming to the front can hold still on the screen being left, so a press right after one is often a `tap_point`. A just launched application's elements are read only once it draws, and a press sent at once gets a comment in place of a wait.
