# DIGIT-19: Recordings, streams and recorded input

Status: accepted
Supersedes: DIGIT-7
Superseded-By: DIGIT-25
Release: 0.5.0

## Summary

What a device shows, logs and is given can be kept or watched while it happens: its screen once, as a video or as a stream, its log, and each input it takes, whoever gave it. All but the first run until they are stopped.

## Motivation

What a device did between two reads of its screen is in no read. A person or a program that watches wants the screen as it changes, and one that asks later what happened wants it kept. What a person does on a device is as much a fact about it as what its screen shows, and no other operation tells it.

A recording runs until it is stopped, and closing the terminal it runs in is one way it is. A video that was not closed then would keep the next from being recorded.

## Rules

### The screen and the log

| command | what it writes |
|---|---|
| `screenshot --udid <udid> --output <file> [--format png\|jpeg]` | the screen, once. PNG where the format is left out |
| `record-video --udid <udid> --output <file>` | the video of the screen |
| `record-log --udid <udid> --output <file> [--predicate <predicate>]` | what `log stream` prints on the device, only the lines the predicate holds of where it is given |
| `stream-video --udid <udid> [--format h264\|fmp4] [--fps <fps>] [--output <file>]` | the screen as it changes, to standard output or a file |

The last three run until [a signal stops them](../DIGIT-18/SPEC.md#signals-that-stop-a-command) and close what they write before they exit. One that the device ends, as one that shuts down does, fails the command, with what was written until then kept. `stream-video` ends as well once a write of it fails or, to standard output, once whoever reads it is gone, and either fails the command. However it ends, what the device streams is stopped before what is written is closed. How long the end of a stream waits for whoever reads it is in [DIGIT-21](../DIGIT-21/SPEC.md#ending).

A file that is there is written over. `stream-video` and `record-input` leave it as it was where the device does not start what they write. A path that is a folder, or a new file in no folder that can be written in, is `argument_refused`, and for `record-video` and `record-log` so is any file in a folder that cannot be written in. A video of which nothing was written, or whose file could not be finished, fails the command.

`stream-video` writes `h264`, an Annex B elementary stream, where the format is left out, and `fmp4` is the same video in fragmented MP4. A frame is sent each time the screen changes, or `--fps` a second, a positive number, where it is given. Without `--output` it is refused where standard output is a terminal.

### One video at a time

A simulator records one video at a time, whichever program records it. A log is kept beside a video and beside other logs, and a stream beside all of them.

Whoever records a video holds `<udid>.video.lock` in [the lock folder](../DIGIT-22/SPEC.md#holding-a-device) while it does, and keeps the file `<udid>.video.open` beside it until the video is known to be closed, which it is once its stream has stopped, whether or not its file could be finished. Where that file is left, the next video is refused, with where the file is, until it is removed.

### Recorded input

`record-input --udid <udid> [--output <file>]` writes one JSON object a line for each input the device is given, until [a signal stops it](../DIGIT-18/SPEC.md#signals-that-stop-a-command). A person's input and one Digit sent are told alike.

| `kind` | fields | what it tells |
|---|---|---|
| `gesture` | `names`, `time`, `duration`, and `point`, `element` and `application` where the device tells them | a touch the device recognized |
| `key` | `key`, `modifiers` | a key of a hardware keyboard, named as [DIGIT-5](../DIGIT-5/SPEC.md#naming-a-key) names it. A shift that the character already says is left out of `modifiers`. A function key is `function`, since the device does not say which |
| `button` | `button` | the home button, `home`. No other button is told |
| `activation` | `bundle_id` | an application coming to the front |
| `orientation` | `orientation` | the interface turning, named as `set-orientation` takes it, and as the device does where it is none of those |

Of a gesture:

- `names` are what the device recognized it as, such as `tap`, `long press` and `swipe up`;
- `time` is when it began, in seconds since 1970, and `duration` how long it lasted, in seconds;
- `point` is where it began, an object of `x` and `y`;
- `element` is what accessibility answered there, the innermost element, and `application` the application's tree as it was then, each as [`describe-ui`](../DIGIT-20/SPEC.md#commands) writes an element, without an `expanded`, a `help` or an action, which the device does not tell here.

A touch that moved is told by the direction in its name. Where it ended is not told.

A recording that the device ends, as one that shuts down does, fails the command. So does one that a write fails in, and one to standard output that whoever reads it has left, which end then as a stream does. However one ends, what whoever reads it has not taken yet is given for 2 seconds, and where some of it is still not taken then, the command fails. Only a simulator's input can be recorded.

## Interactions

`screenshot` of a window of a Mac is [DIGIT-15](../DIGIT-15/SPEC.md#reading-a-window), and `record-video` and `stream-video` of one are [DIGIT-21](../DIGIT-21/SPEC.md).

## Alternatives considered

- **Reading the pointer over the simulator's window.** It would tell where a person clicked and not what the device took, and it would miss every input from anywhere else.

## Notes

**Note.** A video lives only in the connection that opened it, and one left open by a program that is gone can be closed by nothing but a reboot, which is why the next is refused rather than tried.

**Note.** The input is told by the UI test recorder of the Xcode that is installed, which does not tell where a stroke ended. It takes a gesture of two fingers for a swipe of one. It tells an input a moment after it was given, so one given just before the recording is stopped may not be told.
