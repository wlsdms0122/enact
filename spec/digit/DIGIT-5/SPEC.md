# DIGIT-5: Keys, buttons and text

Status: accepted

## Summary

Text goes into a device in three ways: tapped on the keys of the software keyboard, pressed as keys of a hardware keyboard, or put on the pasteboard and pasted. A hardware button is pressed by its name. A key is named the same way wherever Digit takes or gives one.

## Motivation

A hardware key types by one layout at a time, so text of more than one script cannot be pressed key by key as it reads, and a field that formats as it is typed into behaves differently when text is pasted. Whoever stands for a person needs the keyboard a person sees. What each way costs and what it cannot do differ, so each is an operation of its own. And some of what a person does to a device is on no screen: its buttons.

## Rules

### Naming a key

A key is named by a word or by the one character it types.

| name | key |
|---|---|
| `return`, `enter` | return |
| `escape`, `esc` | escape |
| `delete`, `backspace` | delete, the character before the caret |
| `tab`, `space` | |
| `up`, `down`, `left`, `right` | the arrows |
| `home`, `end`, `page-up`, `page-down` | |
| `forward-delete` | the character after the caret |
| `f1` to `f24` | the function keys |
| `caps-lock`, `num-lock`, `scroll-lock`, `print-screen`, `pause`, `insert` | |
| `numpad-0` to `numpad-9`, `numpad-add`, `numpad-subtract`, `numpad-multiply`, `numpad-divide`, `numpad-decimal`, `numpad-comma`, `numpad-equal`, `numpad-enter`, `numpad-backspace`, `numpad-clear`, `numpad-clear-entry`, `numpad-paren-left`, `numpad-paren-right`, `numpad-memory-store`, `numpad-memory-recall`, `numpad-memory-clear`, `numpad-memory-add`, `numpad-memory-subtract` | the keys of the number pad |
| `lang-1` to `lang-5`, `kana-mode`, `convert`, `non-convert` | the keys that switch a language or its input |
| `intl-backslash`, `intl-hash`, `intl-ro`, `intl-yen` | the keys other layouts have and the US one does not |
| `volume-up`, `volume-down`, `volume-mute`, `power`, `context-menu`, `open`, `help`, `select`, `again`, `undo`, `cut`, `copy`, `paste`, `find`, `abort`, `props` | |
| a letter, a digit or a mark of the US layout | the key that types it, with shift where it takes shift |

A key is a place on the keyboard, named by what it types in the US layout. What it types on the device is by the layout of [the language its hardware keyboard has](#the-hardware-keyboard), so the key `r` types ㄱ where that is Korean.

Where a key has two names, both are taken and the first is given. A word is read in any case. A name that is no key is `argument_refused`.

A modifier is `command`, `control`, `option` or `shift`, the key on the left of the keyboard. The keys on the right, `right-command`, `right-control`, `right-option` and `right-shift`, are no modifiers of a press, and are named only where [a key is held down by itself](../DIGIT-9/SPEC.md#phases).

### Pressing

`press-key --udid <udid> --key <key> [--modifier <modifier>]...` holds the modifiers down, presses the key and lets it go, and lets the modifiers go, whether or not the press went through.

`press-button --udid <udid> <button>` presses a button and lets it go: `home`, `lock`, `side`, `siri` or `apple-pay`.

### Typing text

`type-text --udid <udid> <text>` taps the keys of the software keyboard on the screen, into whatever that keyboard types into.

- Each character is typed by the key labeled with it, in whichever keyboards the device has. The layers and keyboards that hold a key are found by tapping shift, the number key and Next keyboard.
- Korean is spelled with the keys of the two-set keyboard.
- A return and a tab are presses of the hardware keys.
- The keyboard is left on the one it was found on.

Every character is found on a key before the first is typed. It is `argument_refused`, typing nothing, where the text is empty, or a character is on no keyboard of the device, or is a jamo the keyboard would compose into the character before it.

It is `device_refused` where no software keyboard is on the screen, or where a tap leaves every field of the application as it was. Where the first tap changes no field the application's tree shows, as in a web page, the taps are made without that check.

What the keyboard itself does with its keys stays in the text, as a period for two spaces.

### The hardware keyboard

`set-hardware-keyboard --udid <udid> connected|disconnected` connects or disconnects the hardware keyboard. A connected one keeps the software keyboard away.

`set-keyboard-language --udid <udid> <language>` sets the language of the hardware keyboard, and so the layout its keys type by and how the device composes what they type. The language is a tag of BCP 47, such as `ko`, `en-US` or `zh-Hans`, read in any case. It is `argument_refused` where it is empty, and `device_refused` where the device does not take it. Which languages a device takes is the device's, and a tag is not shortened to one it might take. An application launched after it is set types by it. One already running may follow in part or not at all until it is launched again.

### The pasteboard

`set-pasteboard --udid <udid> <text>` puts text on the pasteboard, and is `device_refused` where the pasteboard does not read it back. `-` in place of the text reads it from standard input. `read-pasteboard --udid <udid>` prints the text on it.

## Interactions

A key and a button can be held down ([DIGIT-9](../DIGIT-9/SPEC.md)).

## Alternatives considered

- **Taking a key by the name another vocabulary gives it**, such as the `code` a browser tells or the number a desktop does. Which vocabulary a caller has is the caller's, and a key would have two names. They also cross: the `Delete` of UI Events is `forward-delete` here, and `delete` is its `Backspace`.
- **Following the language of the machine Digit runs on.** Which language a keyboard has is its caller's to choose, and that machine's keyboard is not the device's.
- **The language as an option of `set-hardware-keyboard connected`.** Being connected and having a language change apart, and the option would mean nothing beside `disconnected`.
- **Typing into an element given to the operation**, tapping it first and reading the text back. Whether the text is right depends on the field: one formats what is typed and another hides it.
- **Typing by hardware keys alone.** It types one layout at a time, and takes the software keyboard off the screen that a person would see.

## Notes

**Note.** Every key of the keyboard page of USB HID that the W3C's UI Events gives a `code` has a name here.

**Note.** On a device where the software keyboard has never been shown, its first showing stands behind an introduction until `Continue` is tapped, and typing fails until then. Nothing tells whether a hardware keyboard is connected.

**Note.** Measured on iOS 27.0: a device never told a language types by the US layout, and `caps-lock` alone brings no Korean. An application already running keeps typing by the layout it started with: neither another field, nor connecting the keyboard again, nor leaving the application and coming back, nor a key that switches languages changed it, and launching it again did. How it composes may change all the same, so an application launched with Korean types loose jamo once English is set. A language whose keyboard the device does not have is added to its keyboards and stays there when another is set. A region or a script may keep a tag from being taken, as `zh-Hans` is and `zh-CN` is not, and one that is refused leaves the keyboards as they were.

**Note.** A tap per key is slow. Pasting is the fast way, and the way for text no keyboard of the device types.
