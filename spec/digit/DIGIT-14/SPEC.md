# DIGIT-14: Devices

Status: accepted
Supersedes: DIGIT-2
Superseded-By: DIGIT-22
Release: 0.5.0

## Summary

A device is a simulator or the Mac Digit runs on. It is named by its udid, and held by one owner at a time through a lock file that any program can take. A simulator is made and ended by commands, and one that has been booted answers a read of its screen. The Mac is there already, and does the operations given here by permissions that are `enact`'s own.

## Motivation

There have to be devices, and each has to have a name, before anything can be done to one. Two programs that act on one device at once interleave their input, and neither can tell. A device read before its screen answers can stay unable to name its frontmost application until it boots again. These are facts about the device that every caller meets, and none can repair them from outside.

A Mac is a device in the same sense: two programs that press in it at once interleave too, and each needs a name and a lock they agree on. It differs in that nobody makes it, a person may be at it, and it does only some of what a simulator does, so which operations it has must be told before one is tried. macOS also lets nothing reach another application until the person permits it. Were that left to whatever program a caller happens to be, one operation would work from one and fail from the next, and neither would be told why.

## Rules

### Naming a device

A device is named by its udid. `booted` names the simulator that is booted, and is refused where that is none or more than one. `mac` names the Mac that Digit runs on, whose udid is its hardware UUID, in upper case with its hyphens. `resolve --udid <udid>` prints the udid an argument names.

### The device set

| command | what it does | prints |
|---|---|---|
| `list [--json]` | nothing | every device, the Mac after the simulators |
| `create --name <name> --device-type <type> [--runtime <runtime>] [--json]` | adds a simulator. The type and the runtime are named as `simctl` lists them, and without a runtime it is the newest the type runs | the device |
| `clone --udid <udid> --name <name> [--json]` | adds a copy of a simulator that is shut down, with what is installed on it | the copy |
| `delete --udid <udid>` | removes a simulator and everything on it | |
| `boot`, `reboot --udid <udid>` | boots it, and returns once its screen answers a read. It fails where the screen does not answer in time | |
| `shutdown --udid <udid>` | shuts it down | |
| `erase --udid <udid>` | returns it to a clean state | |
| `capabilities --udid <udid> [--json]` | nothing | the operations the device supports, by their names. In JSON, an array of them. Those of a device that folds are among them for one that is not booted, since only a booted one tells whether it folds |

`clone` and `delete` given the Mac are `argument_refused`.

A device in JSON is an object of these.

| field | of a simulator | of the Mac |
|---|---|---|
| `kind` | `simulator` | `mac` |
| `udid` | its udid | its hardware UUID |
| `name` | its name | the name the Mac has in its settings |
| `osVersion` | the system it runs | `macOS` and the version, its third number left out where it is 0, as `macOS 27.2` and `macOS 27.2.1` |
| `state` | one of `creating`, `shutdown`, `booting`, `booted`, `shutting-down` and `unknown` | `booted` |

### What a Mac supports

| of | operations |
|---|---|
| windows and menus ([DIGIT-15](../DIGIT-15/SPEC.md)) | `list-windows`, `describe-ui`, `describe-screen`, `screenshot`, `list-menu`, `choose-menu` |
| the video of a window ([DIGIT-21](../DIGIT-21/SPEC.md)) | `record-video`, `stream-video` |
| the pointer ([DIGIT-16](../DIGIT-16/SPEC.md)) | `click`, `drag-pointer`, `scroll` |
| keys, text and accessibility ([DIGIT-17](../DIGIT-17/SPEC.md)) | `press-key`, `insert-text`, `perform-action` |
| [applications](../DIGIT-6/SPEC.md#applications) | `launch-app`, `activate-app`, `terminate-app`, `app-state`, `list-apps`, `open-url` |
| [the pasteboard](../DIGIT-5/SPEC.md#the-pasteboard) | `set-pasteboard`, `read-pasteboard` |

The spec that gives an operation says which devices support it. One whose spec names no device, and that is not in this table, is a simulator's alone, and one in the table is a simulator's as well unless its spec says that it is a Mac's alone. An operation a device does not support is `device_refused`.

### Holding a device

A device is held by an exclusive `flock(2)` lock on its lock file, taken without waiting and never by unlinking the file. `lock-path --udid <udid>` prints the file, `<udid>.lock` in the lock folder, which is `~/.config/digit/lock` or the folder the environment variable `DIGIT_LOCK_DIR` names. The udid is resolved first, so `booted` and the udid it names lock one file, and so do `mac` and the hardware UUID. Whoever takes the lock makes the folder and the file where they are missing.

A Mac has one lock, whichever of its windows is worked in.

No operation of Digit holds the device or asks whether it is held. Who may act on a device, and when, is for whoever shares it to arrange, through the lock.

### Application accessibility

`app-accessibility --udid <udid>` prints `enabled` or `disabled`, and `set-app-accessibility --udid <udid> enabled|disabled` sets it. A read of the screen turns it on where it is off, and leaves it on. These are a simulator's.

### The permissions of a Mac

macOS lets a program reach other applications only where the person at the Mac has permitted it. The permissions Digit's operations need are those of the `enact` executable. They are not those of the program that started it, as a terminal: that program needs none, and one it has is not `enact`'s.

Of the operations [above](#what-a-mac-supports) these need one, and the others none. What another operation needs is given by the spec that gives it.

| permission | operations that need it |
|---|---|
| Accessibility | `list-windows`, `describe-ui`, `describe-screen`, `list-menu`, `choose-menu`, `click`, `drag-pointer`, `scroll`, `press-key`, `insert-text`, `perform-action` |
| Accessibility and Screen Recording | `screenshot`, `record-video`, `stream-video` |

An operation is `device_refused`, and nothing is done, where `enact` does not have a permission it needs at the time it is asked for. Its detail names each permission that is missing. Digit does not have macOS ask the person for one.

What a Mac [supports](#what-a-mac-supports), and so what `capabilities` prints, is the same whether or not `enact` has them.

**Note.** This keeps out a program that does not go through enact. It does not keep out one that can run `enact`, which drives the Mac by these permissions as any caller does. Which programs may run it is not Digit's to decide.

**Note.** On macOS 27.2.1 an executable that is no application, signed with a Developer ID, was given Accessibility in the settings of the Mac, and then listed windows, read one and gave it input. Not measured: whether it can be given Screen Recording there, whether one that is signed ad hoc can be given either, and whether one that is running is told at once that a permission was turned off.

**Note.** Not measured: whether macOS asks the person before `read-pasteboard` gives what another application copied.

## Interactions

What a read of the screen answers is [DIGIT-20](../DIGIT-20/SPEC.md).

## Alternatives considered

- **Every operation taking the lock.** Whoever holds the device does its work through these operations, and would be shut out by its own.
- **Waiting for a device that is held.** How long is worth waiting is the caller's to know, and one that waits can take the lock itself.
- **`booted` for the Mac as well.** A Mac that runs Digit is always on, so one booted simulator would already be more than one device, and `booted` would name none.
- **The permissions given to whatever runs `enact`.** For a command started in a terminal that is the terminal, and everything else started there would then have them too.
- **A lock for each window.** The pasteboard and the state of an application are one for the whole Mac, so two owners of two windows would still meet. What it costs is that two procedures do not run side by side on one Mac.

## Notes

**Note.** An application serves the elements of its screen only while the accessibility setting is on, and one already serving them was seen to keep serving them after it is turned off. The setting is left on because a process started later, as one that draws a web view's content, serves its elements only if the setting is on when it starts.

**Note.** The lock keeps programs apart and not a person. Whoever is at the Mac goes on using it while it is held.

**Note.** For a command started in a terminal, macOS looks at the permissions of the terminal. That it looks at `enact`'s own rests on a way macOS has not published, so a release of macOS can take it away. On macOS 27.2.1 the executable of an application, which the person had permitted as that application in the settings of the Mac, had no permission when started from a terminal as usual, and had its own when started this way.

**Note.** On macOS 27.2.1 a program built again, signed as before and put in the same place, kept the permissions it had. Not measured: whether it keeps them where the place is another, or the signature, as that of a program signed ad hoc is each time it is built. A new `enact` may have to be permitted again there.
