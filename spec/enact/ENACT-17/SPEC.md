# ENACT-17: A run

Status: accepted
Supersedes: ENACT-9
Release: 0.5.0

## Summary

A run carries out one scenario on one device. It is refused before it touches the device where it could not be carried out, it holds the device from its first statement to its last, and it ends completed, aborted or, where it never started, refused. It can be bounded to end at a statement.

## Motivation

A scenario is one sequence, and it is not one if another's tap can land in the middle of it. One that fails forty statements in, over something that was known before the first, has left the device halfway through what it was doing.

A permission that `enact` does not have on a Mac is known before the first statement too. A scenario that launches an application and then looks at its window would have ended what was running and launched it anew before it was told that it can look at nothing.

## Rules

### Refusing a run

A run is refused, and nothing of it is carried out, for the first of these that holds.

| reason | when |
|---|---|
| `load_failed` | the scenario, or one it reaches, does not read or build, or it has no public `main` |
| `inputs_rejected` | an input is unknown, missing, or does not spell its parameter's type |
| `device_unavailable` | the device is not there, or it or its lock file cannot be opened |
| `stop_unknown` | the scenario is not known to have a statement at the address a stop names |
| `unsupported_device` | the scenario can ask the device for an operation it does not support, or for one in [a form](../ENACT-16/SPEC.md#the-device-a-verb-is-for) it does not |
| `permission_missing` | the scenario can ask the device for an operation that needs [a permission](../../digit/DIGIT-14/SPEC.md#the-permissions-of-a-mac) `enact` does not have. The detail names each one that is missing |
| `device_busy` | the device is held |

What a scenario can ask of a device is read from everything the program can reach, and not only from what would certainly run. A verb that could not work if it were reached is a defect of the program whether or not this run arrives at it.

What a run takes for its record, as [evidence](../ENACT-10/SPEC.md#failures-and-evidence), is not asked for by the scenario, and no run is refused for a permission that only this needs.

The permissions are looked at once, before the run. Where one is turned off while the run goes on, the run is not ended for it: an operation that needs it is `device_refused`, and the statement that asked for it [fails](../ENACT-3/SPEC.md#failure) as by any other failure of the device.

A run holds [the lock of its device](../../digit/DIGIT-14/SPEC.md#holding-a-device) from its first statement to its last. A device that is held is reported and not waited for. It acts on the device through one [connection](../../digit/DIGIT-9/SPEC.md#what-is-down) from its first statement to its last, so a hardware keyboard a statement connected is the one later statements press their keys on, and is gone when the run ends.

### Inputs

An input is text, read as the type its parameter of `main` declares: `true` or `false` for a `Bool`, a number for an `Int` or a `Double`, the name of a case for an enum whose case carries nothing, where the enum is the library's or the scenario's own, and the text itself for a `String`, a name the scenario gives `String`, or an `Any`. A parameter of any other type cannot be given. A parameter that is optional or defaulted may be left out.

### How a run ends

| outcome | when |
|---|---|
| `completed` | `main` returned, or the run reached the stop it was given |
| `aborted` | a failure left `main`, or the run was [interrupted](../../digit/DIGIT-18/SPEC.md#signals-that-stop-a-command) |
| `refused` | the run did not start |

There is no clean-up step. What must hold after a failure belongs to the caller.

An interrupted run starts no further operation on the device. A second signal does nothing, and the run ends once its report is written. A signal that comes before the scenario is read ends the command, with no run to report.

### Bounding a run

A run may be given one stop, the address of a statement ([ENACT-10](../ENACT-10/SPEC.md#statements)).

- `--stop-at` ends the run once that statement has completed, the first time it does. One that a return, a break or a continue leaves has completed.
- `--stop-before` ends it before that statement starts, the first time it would. Nothing of the statement reaches the device, and it is not in the record.

A run that reached its stop is `completed`, and has no result. What fails after the stop, as a recording that cannot be closed, is no failure of the run. One that never came to its stop ends as it would have, and the report says it was not reached.

A stop is taken only at an address the scenario is known to have before it runs. The statements of a closure stand where it is called, so they have a known address where the closure is handed to a verb or a procedure of the library, or is called under a name that a `let`, an `unwrap` or a parameter gives it. Those of a closure kept any other way, in a variable, inside a value or as what a call returned, have none, and neither do those of a procedure called through a contract. An address that is not known is refused with the known addresses of the statements that end in the same name.

### The device is an argument

A run is given its device and a scenario does not name one. A scenario is given the application it talks to as an input.

A command of `enact device` acts on a device whether or not a run holds it, and what it does then lands in the middle of the run. Keeping the two apart is the caller's.

An application's logged-in state is kept as a device: one logged in once and shut down is [cloned](../../digit/DIGIT-14/SPEC.md#the-device-set) for each run.

## Interactions

What the run leaves behind is [ENACT-10](../ENACT-10/SPEC.md).

## Alternatives considered

- **Refusing only what certainly runs.** The same program would be refused or not by the values it was given.
- **A missing permission as `unsupported_device`.** The device does have the operation. One is mended by another device or another scenario, and the other by the person turning the permission on.
- **A verb that saves and restores an application's login.** The keychain is one database for the whole device, so one application's login cannot be lifted out of it alone.
- **A clean-up section that runs after a failure.** It would run on a device in a state nobody described, and its own failure would have to be reported beside the first.

## Notes
