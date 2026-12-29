# DIGIT-26: The video of a window

Status: accepted
Supersedes: DIGIT-21
Release: 0.9.0

## Summary

`record-video` and `stream-video` take a window of a Mac. The video is the pictures of the window from moment to moment, at one size. It goes on wherever the window is, holds its last frame while the Mac is locked, and ends when the window is gone. One process at a time makes them.

## Motivation

What a window did between two reads of it is in neither. An animation that stutters, a panel that flashes and closes, a drawing that is redrawn twice are told by no `describe-ui` and by no number of screenshots, each of which costs more than a frame lasts. On a simulator the screen can be recorded and streamed ([DIGIT-25](../DIGIT-25/SPEC.md)), and on a Mac nothing can.

A window is not a screen, though. It changes its size, is minimized, goes to another Space and closes while its Mac goes on, and a person may lock the Mac while it is recorded. What the video then holds has to be one answer.

macOS gives its captures to one process of a program at a time, and cuts off the one it gave them to before. A second command that records or streams would so end the first one's video, which nobody asked for, or neither would begin. The second has to be told instead.

## Rules

### Commands

| command | what it writes |
|---|---|
| `record-video --udid <udid> --window <number> --output <file>` | the video of the window |
| `stream-video --udid <udid> --window <number> [--format h264\|fmp4] [--fps <fps>] [--output <file>]` | the window as it changes, to standard output or a file |

A simulator and a Mac both support the two. What [DIGIT-25](../DIGIT-25/SPEC.md#the-screen-and-the-log) says of them holds of a window, with what is said here. The window is [named](../DIGIT-24/SPEC.md#naming-a-window) as for `screenshot`, both need the permissions `screenshot` needs, and both are refused, with nothing written, where a `screenshot` of the window would be, for the same reason, and then where [another process makes videos](#beside-other-work).

### A frame

A frame is the picture [`screenshot`](../DIGIT-24/SPEC.md#reading-a-window) gives of the window at that moment: the window alone, without its shadow, what covers it or the pointer.

The first frame is the window as it is when the command begins, whether or not it changes after that. After it a frame is added each time the picture is another than the last, no more than 60 a second, or `--fps` a second where that is given, the last one again where nothing changed.

Where the Mac gives or encodes fewer, or whoever reads a stream takes fewer, frames are left out and none is given late. What is left out is a picture that a later one replaced, or at `--fps` a frame whose time has passed. The last picture is not left out: it is given again until it is in the video or the video ends. Frames are in the order of the moments they are of, and none is of a moment before the one ahead of it.

A recorded video lasts until it is stopped, its last frame shown until then, so a window that stood still for ten seconds is a video of ten seconds. No video has sound.

### The size of a video

A video has one size, that of its first frame in pixels, a side of an odd number of pixels being one less, and none less than 2. Where macOS encodes no video that large, it is scaled down, its shape kept, to the largest that macOS does encode.

A window that changes its size, or goes to a display with other pixels, is drawn from the top left of the frame, as many pixels large as a `screenshot` of it on the display where the video began would be. Where it is then larger than the frame it is scaled down, its shape kept, until all of it is in the frame. So in a video that is itself scaled down, a window that becomes smaller is scaled down less than it was in the first frame, or not at all. What it does not cover is black, and what is see-through in it is seen over black.

### What becomes of the window

| the window | the video |
|---|---|
| is covered, is minimized, is on another Space, is of an application that is hidden, or was only taken off the screen by its application | goes on |
| is of a Mac that is locked | holds its last frame, and goes on with the window once the Mac is unlocked |
| is no longer there, as one that was closed or whose application ended | is ended by the device, which [fails the command](../DIGIT-25/SPEC.md#the-screen-and-the-log) with what was written kept |

The device ends it as well where macOS ends the capture, as when the person stops it.

No frame is of a time macOS said the Mac was locked.

**Note.** On macOS 27.2 a capture gave no frame of a window that was minimized or whose application was hidden, and gave them again within 0.1 seconds of its coming back, while a picture taken by itself was of the window as it was then. So the video goes on by pictures taken one after another for as long as the capture gives none, and has fewer frames meanwhile. The first frame is such a picture too.

**Note.** On macOS 27.2 the capture did not stop at a lock: frames and pictures went on showing the window as it changed. That the video holds is Digit's doing, for the reason a [`screenshot`](../DIGIT-24/SPEC.md#a-window-that-is-shown) is refused then. Not measured: how long after a lock macOS says so.

**Note.** On macOS 27.2 a window that was closed while its application ran did not end the capture, which only gave no more frames. Digit looks for itself whether the window is there. It goes by the Spaces macOS says the window is on: one that was closed was on none, and one only taken off the screen was on its own. macOS has no published way to ask that, so a release of macOS can take it away, and no video of a window then starts.

**Note.** A capture that the person stops fails the command though nothing went wrong, since whoever started the command did not ask for it to end and has a shorter video than it takes itself to have.

### Beside other work

One process at a time records and streams the windows of a Mac. It makes any number of videos at once, of one window or of several, and it is the one from the start of its first video until it exits, whether or not a video of it still goes on. What any other process asks for meanwhile is `device_refused`, and no video that goes on is touched by it. The process holds `<udid>.video.lock` in [the lock folder](../DIGIT-22/SPEC.md#holding-a-device) while it is the one.

A video that macOS does not start is refused, and one it stops encoding fails. The file that marks a video of [a simulator](../DIGIT-25/SPEC.md#one-video-at-a-time) open is a simulator's alone.

A [`screenshot`](../DIGIT-24/SPEC.md#reading-a-window) of the window is taken beside a video, whichever process asks for either.

**Note.** On macOS 27.2.1 a process that asked for a capture stayed connected to what gives them until it exited. When another process of the same program asked, the connection of the first was cut, and it connected again by itself, which cut the other's. A video that went on failed, two that started together never began, and what had been asked for when a connection was cut was not answered. Three captures in one process went on beside each other, and so did one of a program with another name.

A video is no [input](../DIGIT-24/SPEC.md#what-a-window-is-told). It goes on beside input to the window, whoever gives it, needs no window that is [shown](../DIGIT-24/SPEC.md#a-window-that-is-shown), and [leaves what is the person's as it was](../DIGIT-24/SPEC.md#what-stays-as-it-was).

### Starting

What macOS does not answer within 10 seconds while a video starts fails the video, and nothing is written. [A signal that stops the command](../DIGIT-18/SPEC.md#signals-that-stop-a-command) meanwhile ends it without waiting for the answer.

### Ending

[The signals that stop a command](../DIGIT-18/SPEC.md#signals-that-stop-a-command) end it. The capture is stopped first, then every frame taken is encoded, then what is written is closed, and only then does the command exit. It is so however the video ends. One that ends by a failure to write it is closed with what was written before, and given up only where it cannot be closed.

An end waits for nobody but the encoder of macOS:

- A capture that macOS has not stopped within 2 seconds is left to itself, and nothing more is taken from it.
- A frame that was not written by the time it was due is not made up for.
- What a stream has encoded and nobody has taken yet is given for 2 seconds after its encoder is closed. Where some of it is still not taken then, the command fails, and what was given can end in the middle of a frame.

A stream of a simulator ends so as well: once the simulator has stopped streaming, what nobody has taken yet is given for 2 seconds, and where some of it is still not taken then, the command fails.

No more than 30 frames of a stream wait to be taken. While as many do, a frame is left out before it is encoded, so what is given stays whole and can be played on from there.

A recorded video that macOS has taken no frame of for 30 seconds, though one waited to be taken, ends as one that could not be written.

No command exits while macOS is encoding for it. Where macOS has not closed a recorded video 30 seconds after it was asked to, the video is given up: macOS is told to drop it, and the command fails once macOS has. Where macOS does not come back from encoding or from dropping it, the command does not exit.

**Note.** SIGKILL leaves none of this done. A Mac restarted by a kernel panic in the memory of its video encoder 3 seconds after a process that was encoding was killed. That process had given the encoder pixels in a format it does not take, and whether the kill, the format or both were the cause is not known. Three recordings of a simulator killed later did not repeat it. Whoever starts a video stops it by a signal it can answer, and leaves alone one that does not exit.

## Interactions

| | a simulator | a window of a Mac |
|---|---|---|
| the formats, `--fps`, the signals, what is kept | the same | the same |
| when a frame is sent without `--fps` | the screen changes | the picture of the window changes |
| the size | the screen's | the first frame's |
| what ends it from outside | the device is no longer booted | the window is no longer there, or macOS ends the capture |
| what makes it hold | nothing | a locked Mac |
| at once | one recorded, any number streamed | any number of either, by one process |

## Alternatives considered

- **Ending the video when the window changes its size.** A window that opens a side panel is what a video is for, and it would be cut there.
- **A video whose size follows the window's.** A file has one size, and a stream that changed its own would have to be opened again by whoever reads it.
- **The video ended by a locked Mac.** It is the person's doing and passes. Work left to run would lose its video.
- **The window recorded while the Mac is locked.** `screenshot` is refused then, for a reason that holds of a frame as well.
- **The video held while the window is on another Space, as `screenshot` is refused there.** A `screenshot` is refused for want of the window among those accessibility gives. A video has found its window when it began, and macOS goes on giving its pictures.
- **A frame each time macOS gives one.** It gives some 58 a second of a window that stands still, and says of each that all of it changed.
- **A video given up as soon as macOS is slow to close it.** Whoever recorded it would lose it to a busy disk.
- **A stream that waits for whoever reads it.** A reader that has stopped reading and has not gone would keep the command from ending, and whoever then kills it does so while macOS may be encoding.
- **Encoded frames thrown away where too many wait.** Each is encoded against the one before it, so all after it would be broken until the next that stands by itself.
- **A stream ended where its reader is behind.** One that pauses, as a player does, would lose it.
- **Exiting though macOS is still encoding.** The command would return in time, and end as a killed one does.
- **One video at a time on a Mac, as on a simulator.** macOS gives one process as many as it asks for, and a program may record two windows beside each other.
- **A second process that waits for the first.** How long the first goes on is known to neither, and a command that waits looks like one that hangs. Whoever wants to wait asks again.
- **The lock let go of when a video ends.** The process is still connected then, and the next one's video would be cut off by it.
- **A program with a name of its own for each video.** It rests on how macOS tells programs apart, and the person at the Mac would be asked for the permission of each.
- **The pointer in the video.** The one there is the person's. Input to the window moves none.
- **A video of the display.** It would hold the windows of whoever else is working there.

## Notes

**Note.** On macOS 27.2 sixteen captures of one window ran at once in one process, each with some 50 frames a second, and four videos of 1280 by 800 pixels were encoded at once. Asked about sizes up to 8192 by 8192 pixels, macOS refused none, and a video of 4096 by 2560 was encoded. Not measured: from what size macOS refuses one, whether it encodes more than four at once, what a frame holds of a window that went to a display with other pixels, and whether a sheet or a popover on the window is in a frame.

**Note.** On macOS 27.2 a window that was captured had a mark of macOS in its title bar, in place of its buttons, and the mark was in the frames. The pictures taken one by one, of the first frame and of a window that was minimized or hidden, did not have it. Not measured: whether a click where the buttons were reaches them meanwhile.

**Note.** macOS may show the person that the screen is being recorded, and may ask from time to time whether that is still permitted. Digit does neither. Not measured: when it does, and whether macOS ends a capture when the person takes the permission back.

**Note.** The recorder macOS has for a capture (`SCRecordingOutput`) ends its recording when the capture is configured anew and gives no say over single frames, by the SDK's own description. A video that holds while the Mac is locked is therefore written from the frames.
