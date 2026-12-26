# DIGIT-9: Input that is held down

Status: accepted
Release: 0.2.0

## Summary

A device's input is what is down on it: fingers, keys and buttons. Every input operation changes that and nothing else. A whole gesture puts something down and lets go of it before it ends. A phase does one half, so what it put down stays down until another lets go. Digit keeps what is down, refuses what does not fit it, and lets go of all of it when the connection that put it there ends.

## Motivation

A whole gesture has to be known before it begins. A hand on a device is not: where the finger goes next depends on what the screen did under it, and a key or a button is held for as long as the hand holds it. With whole gestures alone, nothing that follows a hand can be built on Digit, whatever it is for.

Putting a finger down without lifting it makes a new way to fail. The device reads a finger put down where one already is as that one moved, so two callers of one finger, or one that forgot it, would do something neither asked for and be told it went well. Whoever sends the input is the only one who can know what is down, so the layer that sends it keeps it.

The device also treats a touch that came from beyond the edge of the screen as the system's: the swipe that goes home and the one that brings Notification Center begin there. It is told so with the touch, and does not work it out from where the touch is. A path that starts at the bottom edge and is sent without saying so is scrolled by the application, although whoever gave the path gave all there is to say.

## Rules

### What is down

Digit keeps, for each connection to a device, the fingers, the keys and the buttons it has put down and not let go of. Every operation that gives input goes through it, a whole gesture and the taps of [`type-text`](../DIGIT-5/SPEC.md#typing-text) included.

- A thing is down from when its down is tried until its up has been sent. Where a down fails its up is tried at once. One whose up failed is still down, and can be let go of again.
- A whole operation lets go of all it put down and of nothing else, however it ends.
- An operation that needs the finger is refused while a finger is down, or while another operation has it. The finger of a whole gesture is moved and lifted by the gesture alone.
- An operation that puts a key or a button down is refused while that one is down: for `press-key`, the key, each modifier and the shift its name takes. `type-text` is refused while any key is down.

A refusal is `argument_refused`, and nothing is sent.

### Phases

| command | what it does |
|---|---|
| `touch --udid <udid> --phase down\|move\|up --point <x,y> [--second-point <x,y>]` | puts a finger down, moves it or lifts it, or two together |
| `key --udid <udid> --phase down\|up --key <key>` | puts a key down or lets it go |
| `button --udid <udid> --phase down\|up <button>` | the same for a hardware button |
| `release-input --udid <udid>` | lets go of everything its connection has down, each whatever became of the others, and fails where one could not be let go of. It does nothing where nothing is down, and is done though its caller was stopped |

- A touch is a `down`, any number of `move`s and an `up`, and a key or a button is a `down` and an `up`. A phase out of its order is refused, and so is one with another number of fingers than went down.
- A key is named as [DIGIT-5](../DIGIT-5/SPEC.md#naming-a-key) names one, a modifier and the keys on the right among them. A name that takes shift, such as `A` or `!`, is two keys and is refused.
- A `down` and a `move` are answered once they are sent, and an `up` once the device has had time to take it. A whole gesture is answered as its `up` is.

Everything that needs nothing that is down goes on beside it, a read of the screen among them.

What is down is let go of when the connection ends: when a session ends, by the end of its lines, a signal, or a reader of its answers that is gone, and when a phase given as a command of its own has been done. A finger let go of lifts at the last point it was sent, without coming to rest there. A session that could not let go of something exits 1.

### The edge of the screen

A finger that is to move comes from beyond the edge of the screen where it goes down at 20 points or less from that edge, or beyond it, as the screen is turned. It does so until it lifts, and the device is told with every phase of the touch. Where that holds of two edges it is the nearer, and the top or the bottom where both are as near. It is so of a `swipe`, a `drag`, a `gesture` and a touch in phases of one finger, whose path is the caller's, and no argument says it. A tap, a long press, the keys of `type-text` and the thumb of a slider are where they are, and come from no edge.

### Holding a button

`long-press-button --udid <udid> <button> [--duration <seconds>]` holds a button down for a duration, bounded as [a gesture's](../DIGIT-4/SPEC.md#gestures) is, 1 second where it is left out, and lets it go. What the device does with it is its own: a side button pressed locks the screen, and one held does not.

## Interactions

[DIGIT-4](../DIGIT-4/SPEC.md) says what each whole gesture is, and [DIGIT-5](../DIGIT-5/SPEC.md) what a key and a button are. A session is what keeps a connection from one line to the next ([DIGIT-18](../DIGIT-18/SPEC.md#the-session)). A button of a Mac's pointer is kept as these are ([DIGIT-16](../DIGIT-16/SPEC.md#what-is-down)).

## Alternatives considered

- **An option that names the edge.** A swipe is where it begins and where it ends. An option beside the two would let them disagree, and every path recorded from a device would have to be given one.
- **Keys by the number of their usage in HID.** The number is a word of the framework under Digit, and a key would have two names.
- **One finger at a time, by its own command.** Two fingers sent one after the other are at one moment in places they never were together.

## Notes

**Note.** The 20 points take in the bar the system draws at the bottom edge, which is where a hand reaches for the gesture. A touch in phases that turns out to be a tap there reaches the application's control as it does when the device is told nothing.

**Note.** The first input of a connection also opens the way it is sent by, which takes far longer than the input.
