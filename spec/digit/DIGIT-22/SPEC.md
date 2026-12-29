# DIGIT-22: Devices

Status: accepted
Supersedes: DIGIT-14
Release: 0.7.0

## Summary

A device is a simulator or the Mac Digit runs on. It is named by its udid, and held by one owner at a time through a lock file that any program can take. A simulator is made and ended by commands, and one that has been booted answers a read of its screen. The Mac is there already. A device allows Digit control and capture, or does not: a simulator always does, and a Mac as the person at it decides. Digit tells which it allows, and can have that person asked for one.

## Motivation

There have to be devices, and each has to have a name, before anything can be done to one. Two programs that act on one device at once interleave their input, and neither can tell. A device read before its screen answers can stay unable to name its frontmost application until it boots again. These are facts about the device that every caller meets, and none can repair them from outside.

A Mac is a device in the same sense: two programs that press in it at once interleave too, and each needs a name and a lock they agree on. It differs in that nobody makes it, a person may be at it, and it does only some of what a simulator does, so which operations it has must be told before one is tried. macOS also lets nothing reach another application until the person permits it. Were that left to whatever program a caller happens to be, one operation would work from one and fail from the next, and neither would be told why.

It is the person's to permit, and only the program that is to be permitted can have macOS ask that person. A caller that could not have `enact` do so would be left to tell the person which list to open and which file to add to it. A caller that could not ask what is permitted would learn it by trying an operation and reading why it was refused, which no more than the wording of a detail tells from any other refusal, and would by then have done what comes before it.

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
| `permissions --udid <udid> [--json]` | nothing | [the permissions](#the-permissions-of-a-device), and whether the device allows each |
| `request-permission --udid <udid> [<permission>]` | [has the person asked](#asking-for-a-permission) for one of them | the permission |
| `capabilities --udid <udid> [--json]` | nothing | the operations the device supports, by their names. In JSON, an array of them. Those of a device that folds are among them for one that is not booted, since only a booted one tells whether it folds |

`clone` and `delete` given the Mac are `argument_refused`.

`capabilities` prints what is done to a device or read from it, `boot`, `reboot`, `shutdown` and `erase` among them. It prints none of `list`, `resolve`, `create`, `clone`, `delete`, `lock-path`, `session`, `capabilities`, `permissions` and `request-permission`. Of these `create`, `clone` and `delete` are a simulator's, and the others are for every device.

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
| windows and menus ([DIGIT-24](../DIGIT-24/SPEC.md)) | `list-windows`, `describe-ui`, `describe-screen`, `screenshot`, `list-menu`, `choose-menu` |
| the video of a window ([DIGIT-26](../DIGIT-26/SPEC.md)) | `record-video`, `stream-video` |
| the pointer ([DIGIT-16](../DIGIT-16/SPEC.md)) | `click`, `drag-pointer`, `scroll` |
| keys, text and accessibility ([DIGIT-27](../DIGIT-27/SPEC.md)) | `press-key`, `insert-text`, `perform-action` |
| [applications](../DIGIT-23/SPEC.md#applications) | `launch-app`, `activate-app`, `terminate-app`, `app-state`, `list-apps`, `open-url` |
| [the pasteboard](../DIGIT-5/SPEC.md#the-pasteboard) | `set-pasteboard`, `read-pasteboard` |

The spec that gives an operation says which devices support it. One whose spec names no device, and that is not in this table, is a simulator's alone, and one in the table is a simulator's as well unless its spec says that it is a Mac's alone. An operation a device does not support is `device_refused`.

### Holding a device

A device is held by an exclusive `flock(2)` lock on its lock file, taken without waiting and never by unlinking the file. `lock-path --udid <udid>` prints the file, `<udid>.lock` in the lock folder, which is `~/.config/digit/lock` or the folder the environment variable `DIGIT_LOCK_DIR` names. The udid is resolved first, so `booted` and the udid it names lock one file, and so do `mac` and the hardware UUID. Whoever takes the lock makes the folder and the file where they are missing.

A Mac has one lock, whichever of its windows is worked in.

No operation of Digit holds the device or asks whether it is held. Who may act on a device, and when, is for whoever shares it to arrange, through the lock.

### Application accessibility

`app-accessibility --udid <udid>` prints `enabled` or `disabled`, and `set-app-accessibility --udid <udid> enabled|disabled` sets it. A read of the screen turns it on where it is off, and leaves it on. These are a simulator's.

### The permissions of a device

A device allows Digit each of these, or does not.

| permission | what it is |
|---|---|
| `control` | to read the screen and give it input |
| `capture` | to take pictures and videos of the screen |

Which operations need which is given for each kind of device.

`permissions` answers each of them, in the order above, and whether the device allows it, as the system of the device tells when `permissions` asks. In plain form it is a line for each: the permission, one or more spaces, and `granted` or `not-granted`. In JSON it is an array of objects of these.

| field | value |
|---|---|
| `permission` | the permission |
| `granted` | `true` where the device allows it, else `false` |

They are what a device allows Digit. What a simulator allows an application on it is another thing, and [`set-privacy`](../DIGIT-23/SPEC.md#permissions) sets it.

A simulator always allows both, and no operation on it is refused for a permission.

### The permissions of a Mac

A Mac allows what the person at it has permitted in its settings. macOS gives a permission to one program: `control` is its Accessibility, and `capture` its Screen Recording, of the `enact` executable. They are not those of the program that started it, as a terminal: that program needs none, and one it has is not `enact`'s.

Of the operations [above](#what-a-mac-supports) these need one, and the others none. What another operation needs is given by the spec that gives it.

| permission | operations that need it |
|---|---|
| `control` | `list-windows`, `describe-ui`, `describe-screen`, `list-menu`, `choose-menu`, `click`, `drag-pointer`, `scroll`, `press-key`, `insert-text`, `perform-action` |
| `control` and `capture` | `screenshot`, `record-video`, `stream-video` |

An operation is `device_refused`, and nothing is done, where the Mac does not allow a permission it needs at the time the operation is asked for. Its detail names each permission that is missing.

What a Mac [supports](#what-a-mac-supports), and so what `capabilities` prints, is the same whether or not it allows them.

**Note.** This keeps out a program that does not go through enact. It does not keep out one that can run `enact`, which drives the Mac by these permissions as any caller does. Which programs may run it is not Digit's to decide.

**Note.** On macOS 27.2.1 an executable that is no application, signed with a Developer ID, was given Accessibility in the settings of the Mac, and then listed windows, read one and gave it input. Another, signed so as well, was given Accessibility and Screen Recording, and took a picture and a video of a window. Not measured: whether one that is signed ad hoc can be given either of the two, and whether one that is running is told at once that a permission was turned on or off.

**Note.** On macOS 27.2.1 the settings of the Mac have Accessibility, the permission, under Privacy & Security as Device Control and Data Access, and Screen Recording as Screen & System Audio Recording. These names are macOS's, and another version can have others.

**Note.** Not measured: whether macOS asks the person before `read-pasteboard` gives what another application copied.

### Asking for a permission

`request-permission` has the system of the device ask the person at it to allow one permission it does not allow: the one that is named, or without a name the first in the order above. Its answer is that permission, the one it had the system ask for, and says nothing of what the person was shown. Where the device allows the one that is named, or without a name both, nothing is asked and it answers nothing.

It does not wait for the person, and it is done once the system was told, whatever the person does.

Nothing else Digit does has the system ask for one of these permissions.

**Note.** The functions macOS has for it return no word of whether the person was shown a question. On macOS 27.2.1 one command that asked for both permissions and ended had the person shown one question, for `control`. `capture`, asked for by itself afterwards, had a question of its own. Not measured: whether macOS shows a question again for a permission the person was asked for before and left off.

## Interactions

What a read of the screen answers is [DIGIT-20](../DIGIT-20/SPEC.md).

## Alternatives considered

- **Every operation taking the lock.** Whoever holds the device does its work through these operations, and would be shut out by its own.
- **Waiting for a device that is held.** How long is worth waiting is the caller's to know, and one that waits can take the lock itself.
- **`booted` for the Mac as well.** A Mac that runs Digit is always on, so one booted simulator would already be more than one device, and `booted` would name none.
- **The permissions given to whatever runs `enact`.** For a command started in a terminal that is the terminal, and everything else started there would then have them too.
- **An operation that has the person asked for what it needs.** A Mac is often worked with nobody at it. Whether someone is there to be asked is the caller's to know.
- **Waiting until the person has turned it on.** How long a person takes is not Digit's to bound, and a caller that waits can read `permissions` again.
- **Permissions read without naming a device.** What is allowed is the device's to say, and the program and the device being on one Mac is only how it is today.
- **The names macOS has for its permissions**, as Accessibility. They are of the framework under Digit and not [its own words](../DIGIT-13/SPEC.md#its-own-words), macOS has changed them, and no other device has them.
- **A simulator that answers with no permission, or is refused.** It does allow both, and a caller that is handed any device would have to know its kind to read the answer.
- **A lock for each window.** The pasteboard and the state of an application are one for the whole Mac, so two owners of two windows would still meet. What it costs is that two procedures do not run side by side on one Mac.

## Notes

**Note.** An application serves the elements of its screen only while the accessibility setting is on, and one already serving them was seen to keep serving them after it is turned off. The setting is left on because a process started later, as one that draws a web view's content, serves its elements only if the setting is on when it starts.

**Note.** The lock keeps programs apart and not a person. Whoever is at the Mac goes on using it while it is held.

**Note.** For a command started in a terminal, macOS looks at the permissions of the terminal. That it looks at `enact`'s own rests on a way macOS has not published, so a release of macOS can take it away. On macOS 27.2.1 the executable of an application, which the person had permitted as that application in the settings of the Mac, had no permission when started from a terminal as usual, and had its own when started this way.

**Note.** On macOS 27.2.1 a program built again, signed as before and put in the same place, kept the permissions it had. Not measured: whether it keeps them where the place is another, or the signature, as that of a program signed ad hoc is each time it is built. A new `enact` may have to be permitted again there.
