# DIGIT-18: The command line and the session

Status: accepted
Supersedes: DIGIT-8
Release: 0.5.0

## Summary

Each operation is a command of `enact device` that does one thing to one device and exits. A session is one command that does many: it takes a command a line from standard input, through one connection to the device, and answers each with one line of JSON. Three signals stop a command, and it does the same for each.

## Motivation

The usual caller is a program. It has to read an answer without parsing prose, and tell its own mistake from the device's. Each command opens the device anew, which costs more than most of what the commands do, and a caller that acts many times or reacts to what it sees pays that at every step.

A command is also stopped from outside, and what it has down on the device then has to be let go of. A terminal that closes stops what runs in it by a signal of its own, SIGHUP. A command that let go only at an interrupt or a termination could leave a finger or a key down on the device when its terminal is closed, and no one would be there to be told.

## Rules

### A command

A command that acts on a device takes `--udid <udid>` ([DIGIT-22](../DIGIT-22/SPEC.md#naming-a-device)). It prints what it answers in a plain form, or as JSON with `--json` where it has the option, and prints nothing where it answers nothing.

Words are spelled as [DIGIT-13](../DIGIT-13/SPEC.md#its-own-words) spells them, a point as `<x>,<y>`, and a frame as `<x>,<y>,<width>,<height>`.

| status | when |
|---|---|
| 0 | the operation was done |
| 1 | it was not |
| 64 | the command line does not read, or the operation was [`argument_refused`](../DIGIT-13/SPEC.md#failure) |

A command that does one thing to a device lets go of what it has down where [a signal stops it](#signals-that-stop-a-command), and exits 1. A session exits 0 where its lines ended or a signal stopped it, whatever its lines were answered, and 1 where whoever reads its answers was gone first, or where something could not be let go of.

### Signals that stop a command

SIGINT, SIGTERM and SIGHUP stop a command, and a command does the same for each. SIGHUP differs in two things:

- A command that was started with SIGHUP ignored, as `nohup` starts one, goes on ignoring it.
- A SIGHUP that comes after a SIGHUP is not a second signal, and does nothing.

A command that makes, starts or ends a device, and one that only names a device or lists them, has nothing to let go of. A signal ends it at once, as the system ends a command.

Any other command that was stopped may still have something to finish. What a second signal does then is by the command:

| command | a second signal |
|---|---|
| one that does one thing to a device, as [the session](#the-session) carries them | ends it at once |
| `session` | ends it at once, with the line in hand not waited for |
| one that [records or streams](../DIGIT-25/SPEC.md) until it is stopped | does nothing, and what the command writes is closed |

**Note.** The shell and the terminal can each send a SIGHUP as the terminal closes, so two come at nearly the same time for one closing. Were the later one a second signal, it would end the command while it lets go of what it has down.

### The session

`session --udid <udid>` reads lines from standard input until it ends, until [a signal stops it](#signals-that-stop-a-command), or until whoever reads its answers is gone.

A line is a command with its arguments, without `--udid`, split and quoted into words as a shell does. A blank line is passed over and answered with nothing.

A session carries every command that does one thing to a device, `capabilities`, `permissions` and `request-permission` among them. It does not carry the ones that make, start or end a device, nor the ones that run until they are stopped, nor the ones that only name a device or list them. Its standard input is its lines, so a command that would read `-` from it is refused, and its text is written on the line.

Lines are done one at a time, and answered in the order they came, each by one line of JSON:

- `{"result": <value>}`, with what the command answers, as `--json` prints it where it has the option, else as a JSON string or number, or `null` where it answers nothing;
- `{"error": {"kind": <kind>, "detail": <text>}}`, with [the kind of the failure](../DIGIT-13/SPEC.md#failure). A line that does not read is `argument_refused`.

A line that fails does not end the session. A line that a signal stopped did not fail, and is answered with nothing. When the session ends, what its lines left down is let go of ([DIGIT-9](../DIGIT-9/SPEC.md#phases)).

Sessions, commands, recordings and streams run beside each other on one device, but for the videos that [a simulator](../DIGIT-25/SPEC.md#one-video-at-a-time) and [a Mac](../DIGIT-26/SPEC.md#beside-other-work) do not make at once. Keeping their input apart is the callers'.

## Interactions

Each command is given in the spec of what it does, [DIGIT-4](../DIGIT-4/SPEC.md), [DIGIT-5](../DIGIT-5/SPEC.md), [DIGIT-9](../DIGIT-9/SPEC.md) to [DIGIT-12](../DIGIT-12/SPEC.md), [DIGIT-16](../DIGIT-16/SPEC.md), [DIGIT-20](../DIGIT-20/SPEC.md) to [DIGIT-25](../DIGIT-25/SPEC.md) and [DIGIT-27](../DIGIT-27/SPEC.md).

## Alternatives considered

- **A server with a protocol of its own.** The commands would be spelled a second time, and every caller would need a client.
- **Fractions of the screen for a place.** Whoever calls a command reads frames in points from `describe-ui`, and would have to divide by a size that has to be read first.
- **SIGHUP left to end a command as the system has it.** It would end at once, with what it has down left down.
- **SIGHUP stopping a command that was started to ignore it.** Whoever started it so asked for it to outlive its terminal.

## Notes
