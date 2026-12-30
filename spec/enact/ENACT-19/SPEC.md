# ENACT-19: Recording a window

Status: accepted
Release: 0.6.0

## Summary

`record_of` keeps the video of a window of a Mac while a body runs.

## Motivation

`record` is of a screen, which a Mac does not have, so a scenario on a Mac keeps no video. A failed run is the one it is wanted for, and there a scenario has only a picture of the end.

## Rules

| verb | arguments | what it keeps |
|---|---|---|
| `record_of` | `window: Enact.Window`, `name: String?`, `body: () throws -> some Result` | [the video of the window](../../digit/DIGIT-26/SPEC.md) |

It is a span as [`record`](../ENACT-8/SPEC.md#verbs) is, and what is said there of the body, of what landed, of what was lost and of the files holds of it. It lands as `<name>.mp4`, under `video` where the name is left out. It may stand inside another `record_of`, of the same window or of another, since a run is one process, which makes [any number of videos at once](../../digit/DIGIT-26/SPEC.md#beside-other-work).

`body` begins once the first frame is taken. One that could not start runs no body and is `recording_failed`, as where the window is not there, the Mac is locked, or [another process makes the videos](../../digit/DIGIT-26/SPEC.md#beside-other-work) of the Mac. Where a permission it needs was turned off while the run went on, it is `device_refused` ([ENACT-17](../ENACT-17/SPEC.md#refusing-a-run)).

A window that closes inside the body ends its video, which is then in `lostRecordings`, and the body goes on. After a body that went well the call is `recording_failed`.

It is [of a window](../ENACT-21/SPEC.md#the-device-a-verb-is-for), where `record` is of a screen.

## Interactions

It may fail with anything, as `record` may, since it runs what it is handed ([ENACT-3](../ENACT-3/SPEC.md#failure)).

## Alternatives considered

- **An optional window on `record`.** It could ask for the operations of both devices and be refused on both.

## Notes
