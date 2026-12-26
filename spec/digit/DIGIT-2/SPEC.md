# DIGIT-2: Devices

Status: accepted
Superseded-By: DIGIT-14
Release: 0.2.0

## Summary

A device is named by its udid, made and ended by commands, and held by one owner at a time through a lock file that any program can take. A device that has been booted answers a read of its screen.

## Motivation

There have to be devices, and each has to have a name, before anything can be done to one. Two programs that act on one device at once interleave their input, and neither can tell. A device read before its screen answers can stay unable to name its frontmost application until it boots again. These are facts about the device that every caller meets, and none can repair them from outside.

## Rules

### Naming a device

A device is named by its udid. `booted` names the device that is booted, and is refused where that is none or more than one. `resolve --udid <udid>` prints the udid an argument names.

### The device set

| command | what it does | prints |
|---|---|---|
| `list [--json]` | nothing | every device |
| `create --name <name> --device-type <type> [--runtime <runtime>] [--json]` | adds a device. The type and the runtime are named as `simctl` lists them, and without a runtime it is the newest the type runs | the device |
| `clone --udid <udid> --name <name> [--json]` | adds a copy of a device that is shut down, with what is installed on it | the copy |
| `delete --udid <udid>` | removes a device and everything on it | |
| `boot`, `reboot --udid <udid>` | boots it, and returns once its screen answers a read. It fails where the screen does not answer in time | |
| `shutdown --udid <udid>` | shuts it down | |
| `erase --udid <udid>` | returns it to a clean state | |
| `capabilities --udid <udid> [--json]` | nothing | the operations the device supports, by their names. In JSON, an array of them. Those of a device that folds are among them for one that is not booted, since only a booted one tells whether it folds |

A device in JSON is an object of `udid`, `name`, `osVersion` and `state`, one of `creating`, `shutdown`, `booting`, `booted`, `shutting-down` and `unknown`.

### Holding a device

A device is held by an exclusive `flock(2)` lock on its lock file, taken without waiting and never by unlinking the file. `lock-path --udid <udid>` prints the file, `<udid>.lock` in the lock folder, which is `~/.config/digit/lock` or the folder the environment variable `DIGIT_LOCK_DIR` names. The udid is resolved first, so `booted` and the udid it names lock one file. Whoever takes the lock makes the folder and the file where they are missing.

No operation of Digit holds the device or asks whether it is held. Who may act on a device, and when, is for whoever shares it to arrange, through the lock.

### Application accessibility

`app-accessibility --udid <udid>` prints `enabled` or `disabled`, and `set-app-accessibility --udid <udid> enabled|disabled` sets it. A read of the screen turns it on where it is off, and leaves it on.

## Interactions

What a read of the screen answers is [DIGIT-3](../DIGIT-3/SPEC.md).

## Alternatives considered

- **Every operation taking the lock.** Whoever holds the device does its work through these operations, and would be shut out by its own.
- **Waiting for a device that is held.** How long is worth waiting is the caller's to know, and one that waits can take the lock itself.

## Notes

**Note.** An application serves the elements of its screen only while the accessibility setting is on, and one already serving them was seen to keep serving them after it is turned off. The setting is left on because a process started later, as one that draws a web view's content, serves its elements only if the setting is on when it starts.
