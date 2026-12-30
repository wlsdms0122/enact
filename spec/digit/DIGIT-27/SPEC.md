# DIGIT-27: Keys and text in a window, and accessibility actions

Status: accepted
Supersedes: DIGIT-17
Release: 0.10.0

## Summary

A window of a Mac takes a key, and takes text as it is written whatever keyboard the Mac is set to. On a Mac and on a simulator alike, an element does one of the accessibility actions it offers.

## Motivation

A Mac has no software keyboard for [`type-text`](../DIGIT-5/SPEC.md#typing-text) to tap, and a key types by the input source the person at the Mac has chosen: `a` is `ㅁ` where that is Korean. Text pressed key by key would come out by what somebody else set a moment ago, and to set it back would change it under their hands. Pasting replaces what they copied.

An element says which accessibility actions it offers ([DIGIT-20](../DIGIT-20/SPEC.md#an-element)) and it takes an operation to have it do one. For a window that is minimized, which takes neither a pointer nor a key, that is the only way to press a button in it. On a simulator an application names actions of its own, as `Archive` on a row of a list of mail, and what one does is otherwise behind a stroke or a menu that the application draws as it likes.

## Rules

### Pressing a key

`press-key --udid <udid> --window <number> --key <key> [--modifier <modifier>]...` presses a key in the window, as [DIGIT-5](../DIGIT-5/SPEC.md#pressing) says of a press. The key goes to whatever has the keyboard in that window.

A Mac has the keys below, by [their names](../DIGIT-5/SPEC.md#naming-a-key). Any other key is `device_refused`.

| keys | names |
|---|---|
| that type | a letter, a digit or a mark of the US layout, `space`, `intl-backslash`, `intl-ro`, `intl-yen` |
| that edit and move | `return`, `escape`, `delete`, `forward-delete`, `tab`, `up`, `down`, `left`, `right`, `home`, `end`, `page-up`, `page-down` |
| of functions | `f1` to `f20`, `help`, `context-menu` |
| of the number pad | `numpad-0` to `numpad-9`, `numpad-add`, `numpad-subtract`, `numpad-multiply`, `numpad-divide`, `numpad-decimal`, `numpad-comma`, `numpad-equal`, `numpad-enter`, `numpad-clear` |

What a key types is by the input source the Mac is set to, which no operation changes.

### Inserting text

`insert-text --udid <udid> --window <number> <text>` enters text into whatever has the keyboard in the window. It is a Mac's alone.

- Each character is entered as it is written, in the order of the text. No key is named, so the input source has no part in it.
- A line break, which is a line feed, a carriage return, or a carriage return and the line feed right after it, is a press of `return`, and a tab a press of `tab`.
- An empty text is `argument_refused`.
- It is answered once all of the text is sent. Whether anything had the keyboard, and what became of the text, is not looked at.

### Accessibility actions

`perform-action --udid <udid> [--window <number>] --point <x,y> <action>` has an element do one of its `actions`. In a window the element is the last, in reading order, of [the elements at the point](../DIGIT-24/SPEC.md#reading-a-window) that offer the action. On the screen of a simulator it is [the element that answers at the point](../DIGIT-20/SPEC.md#commands), and no other is looked for where that one does not offer it.

An element's `actions` are the ones its device has a word for, in the order of the table, and then the application's own, each by the name the application gives it, with no two alike. One with an empty name is left out. A Mac has the words below, for what macOS says the element does. A simulator has none. Where the element has an action of a word and the application gives it one of that name too, the name is the word's.

| word | what the element does |
|---|---|
| `press` | what a click on it does |
| `show-menu` | opens its context menu |
| `increment`, `decrement` | goes up or down by one step |
| `confirm`, `cancel` | what return and escape do in it |
| `pick` | chooses it, as an item of a menu |
| `show-alternate-ui`, `show-default-ui` | shows what it shows while the pointer is over it, and hides it again |

Another action macOS has for an element is not among its `actions`, bringing its window forward among them.

An empty action is `argument_refused`. A point off the screen of a simulator is `argument_refused`, and one may be off a window, where an item of an open menu can be. It is `device_refused` where no element at the point offers the action, where the application answers that it did not do it or does not answer, and where the action is the application's own and it gives the element more than one of that name.

## Interactions

On which device an operation takes a window is in [DIGIT-24](../DIGIT-24/SPEC.md#naming-a-window). A window has to be [shown](../DIGIT-24/SPEC.md#a-window-that-is-shown) to take a key or text, and does not for an action. It is [told that it is key](../DIGIT-24/SPEC.md#what-a-window-is-told) around a key and text.

## Alternatives considered

- **`type-text` for this.** It taps the keys a person sees and finds every character on one before it types. Here there are none to tap and no character is refused, so the name would promise what does not happen.
- **Setting the value of a field through accessibility.** What the field shows and what the application holds come apart: a field was seen to show the text while its application was never told of it.
- **Giving a field the keyboard as part of entering text.** Which field is the caller's to say, and a click or a key does it.
- **Reading back what was entered.** A field may format what it takes or hide it, and one whose application was never told reads back right.
- **An action by the element's place in the tree.** The tree is read again for the action, and a place in it means another element once a row is added above. A point is what every other operation takes.
- **`press` on a simulator.** There it does what a tap does: on iOS 27.0 a button that another view covers was not pressed by it either. A simulator does not say which elements take it, so Digit would give in `actions` what the device did not say. What VoiceOver's double tap does in a view that gives that a meaning of its own cannot be asked for.
- **An operation of its own for the actions of an application.** One question, what an element says it can do, would have two answers by device.
- **The first of two actions an application gives one name.** Nothing says which of the two is meant.
- **Holding a key down in a window, by [phases](../DIGIT-9/SPEC.md#phases).** A window has the keyboard only while an operation on it goes on, so a key left down between two would be down in a window that no longer has it.

## Notes

**Note.** An application answers that it did an action before what it leads to is done, and one was seen to answer so for a value it had not taken. Whoever needs to know what came of an action reads the window again.

**Note.** An application that did not answer may have done the action, as one may that opens a dialog and answers nothing until it is closed. Whoever is refused so reads the window before asking again.

**Note.** On iOS 27.0, an element inside another offers the actions of the outer one as well as its own, and a row of a table the actions that swiping it shows, under their titles. Where the application gives both elements an action of one name, the inner one has two of that name, and neither is done.

**Note.** On iOS 27.0, a button of a web page was seen to offer no action, not even the one the application gave its web view. It takes a tap.

**Note.** On iOS 27.0, what a simulator said of an application that did not answer in time was what it says of one that answered that it did not do the action, so the refusal does not tell the two apart. The application that was refused so did the action all the same.

**Note.** On macOS 27.2.1, `show-menu` opened a context menu in a window that was behind and left it open, with its items among the window's elements, and `press` on one chose it. `press` on a pop-up button and then on an item of its menu did as well. `press` on a button in a sheet did what the button does, where a click did not reach it.

**Note.** On macOS 27.2.1, text and a key sent to a window that was behind with a sheet on it reached the field of the sheet that had its keyboard. So `insert-text` and `press-key` are not refused there.

**Note.** On macOS 27.2.1, text entered this way in Korean and English came out as written in a SwiftUI field, in a field of a web view and in Chrome, each behind another application, and an emoji did in the field of the web view.
