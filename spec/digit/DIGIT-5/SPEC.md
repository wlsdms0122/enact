# DIGIT-5: Keys, buttons and text

Status: accepted
Release: 0.2.0

## Summary

Text goes into a device in three ways: tapped on the keys of the software keyboard, pressed as keys of a hardware keyboard, or put on the pasteboard and pasted. A hardware button is pressed by its name. A key is named the same way wherever Digit takes or gives one.

## Motivation

A hardware key types by one layout at a time, so text of more than one script cannot be pressed key by key as it reads, and a field that formats as it is typed into behaves differently when text is pasted. Whoever stands for a person needs the keyboard a person sees. What each way costs and what it cannot do differ, so each is an operation of its own. And some of what a person does to a device is on no screen: its buttons.

Whoever types on a keyboard in more than one language switches between them in the middle of a line. A key pressed with no keyboard attached cannot follow that: an application already running keeps the layout it typed by before, so `r` after a switch to Korean is still `r` until the application is launched again. An attached keyboard follows it, and takes the software keyboard off the screen, which someone else is typing on. So which of the two a key is pressed on has to be the caller's to say.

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

A key is a place on the keyboard, named by what it types in the US layout. What it types on the device is [by a language](#the-hardware-keyboard), so the key `r` types ㄱ where that is Korean.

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
- The keyboard is left on the one it was found on, however the typing ends. Where no keyboard that switches to another is on the screen by then, as once a return took the keyboard away, it is left as it is.

Every character is found on a key before the first is typed. It is `argument_refused`, typing nothing, where the text is empty, or a character is on no keyboard of the device, or is a jamo the keyboard would compose into the character before it.

It is `device_refused` where no software keyboard is on the screen, or where a tap leaves every field of the application as it was. Where the first tap changes no field the application's tree shows, as in a web page, the taps are made without that check.

What the keyboard itself does with its keys stays in the text, as a period for two spaces.

### The hardware keyboard

`set-hardware-keyboard --udid <udid> connected|disconnected` connects or disconnects the hardware keyboard of the device. A connected one keeps the software keyboard away.

A [connection](../DIGIT-9/SPEC.md#what-is-down) that has given `connected` presses its keys on a keyboard of its own, attached to the device. It is attached before the first finger, key or button the connection puts down after that, or the first language it sets, and stays until the connection gives `disconnected` or ends, whatever another connection gives. A connection that has not given `connected` presses its keys with no keyboard attached, and so does one whose toolchain gives a simulator no keyboard to attach. Given `connected` again it keeps the keyboard it has, and where the device does not take `disconnected` the keyboard stays. Either `connected` or `disconnected` lets go of the keys the connection has down first. Where the keyboard cannot be attached for another reason, what needed it is `device_refused` and nothing is put down or set.

`set-keyboard-language --udid <udid> <language>` sets the language of the hardware keyboard, and so the layout its keys type by and how the device composes what they type. The language is a tag of BCP 47, such as `ko`, `en-US` or `zh-Hans`, read in any case. It is `argument_refused` where it is empty, and `device_refused` where the device does not take it. Which languages a device takes, and what it makes of a text that is no such tag, is the device's, and a tag is not shortened to one it might take.

The operation is done once an application types by the language, and no one is told when that is. So Digit lets the last key of the connection rest before it tells the device the language, and gives the application in front time to take it before it answers.

What a key types follows from whether a keyboard is attached:

- On an attached keyboard it types by the language the connection set last, in an application already running and in the field being typed into too. Where the connection set none it types by the one the device has, which an application may not have taken.
- With none attached, an application launched after the language was set types by it, and one already running may keep a layout it typed by before.

A key that switches languages by itself, as `caps-lock` does, is the exception: what an application does with a language set after one is its own.

### The pasteboard

`set-pasteboard --udid <udid> <text>` puts text on the pasteboard, and is `device_refused` where the pasteboard does not read it back. `-` in place of the text reads it from standard input. `read-pasteboard --udid <udid>` prints the text on it.

## Interactions

A key and a button can be held down ([DIGIT-9](../DIGIT-9/SPEC.md)). A key pressed in a window of a Mac, and which keys a Mac has, is [DIGIT-17](../DIGIT-17/SPEC.md#pressing-a-key).

## Alternatives considered

- **Taking a key by the name another vocabulary gives it**, such as the `code` a browser tells or the number a desktop does. Which vocabulary a caller has is the caller's, and a key would have two names. They also cross: the `Delete` of UI Events is `forward-delete` here, and `delete` is its `Backspace`.
- **Following the language of the machine Digit runs on.** Which language a keyboard has is its caller's to choose, and that machine's keyboard is not the device's.
- **Attaching a keyboard for every key**, whatever `set-hardware-keyboard` was told. A return pressed between two taps on the software keyboard would take it off the screen.
- **Pressing every key with no keyboard attached.** An application would keep the layout it typed by before until it is launched again, and a person who switches languages while typing would see the wrong letters.
- **The language as an option of `set-hardware-keyboard connected`.** Being connected and having a language change apart, and the option would mean nothing beside `disconnected`.
- **Typing into an element given to the operation**, tapping it first and reading the text back. Whether the text is right depends on the field: one formats what is typed and another hides it.
- **Typing by hardware keys alone.** It types one layout at a time, and takes the software keyboard off the screen that a person would see.

## Notes

**Note.** Every key of the keyboard page of USB HID that the W3C's UI Events gives a `code` has a name here.

**Note.** On a device where the software keyboard has never been shown, its first showing stands behind an introduction until `Continue` is tapped, and typing fails until then.

**Note.** What a key types was measured on iOS 26.5, 27.0 and 27.2. A device never told a language types by the US layout. An application in front takes a language some time after the device is told it, and drops one told too soon after a key. One that was not in front may not have taken it by the answer. `caps-lock` on an attached keyboard switches at once between English and another language the device has a keyboard for, and an application then sometimes dropped the language set next, so a caller that passes `caps-lock` on does not set a language as well. A language set before a keyboard was attached was mostly followed once one was, and sometimes not. With no keyboard attached, neither another field nor a key that switches languages changed the layout, though how an application composes may change, so one that first typed Korean types loose jamo once English is set.

**Note.** A language whose keyboard the device does not have is added to its keyboards and stays there when another is set. A region or a script may keep a tag from being taken, as `zh-Hans` is and `zh-CN` is not, and one that is refused leaves the keyboards as they were.

**Note.** The device takes its hardware keyboard for disconnected once a keyboard attached to it is gone, or once input is first given to it after a boot, whatever `set-hardware-keyboard` told it. No operation tells which it is. So whoever switches languages while typing keeps one session for it. The toolchains whose simulators take no keyboard are those before Xcode 27.

**Note.** A tap per key is slow. Pasting is the fast way, and the way for text no keyboard of the device types.
