# ENACT-8: Recording a span

Status: accepted
Release: 0.2.0

## Summary

In a scenario a recording is a span: it begins, runs a body and ends when the body does, however the body went. What it kept is in the out dir and in the report.

## Motivation

A recording lives only in the connection that opened it, so one that a later statement had to close would be lost with any failure between the two. A failed run is the one a recording is wanted for.

## Rules

### Verbs

| verb | arguments | what it keeps |
|---|---|---|
| `record` | `name: String?`, `body: () throws -> some Result` | the video of the screen |
| `record_log` | `name: String?`, `predicate: String?`, `body: () throws -> some Result` | the log, as [`record-log`](../../digit/DIGIT-19/SPEC.md#the-screen-and-the-log) writes it |
| `screenshot` | `name: String?`, returns `String` | the screen at one moment. It returns where it was saved |

`record` and `record_log` run `body` inside the recording, close the recording when the body is done, however it went, and return what the body returned. A failure of the body goes on as it was.

- A recording that landed is in the report's `recordings`, also where the body failed.
- One that could not be closed, or that the device ended, is in `lostRecordings` with why, and leaves no empty file. After a body that went well the call is `recording_failed`.
- One that could not start runs no body and is `recording_failed`: a predicate `log stream` cannot parse, or a `record` inside a `record`, since a simulator records [one video at a time](../../digit/DIGIT-19/SPEC.md#one-video-at-a-time).

### Files

What is kept lands in the out dir as `<name>.mp4`, `<name>.log` and `<name>.png`, under `video`, `log` and `shot` where the name is left out. Where the file is already there it is `<name>-1`, then `<name>-2`, so no two writes land on one file.

A name is a single file name, and one that is blank, `.` or `..`, or holds a `/`, is `argument_refused`. An out dir that cannot be written to is `device_refused`.

## Interactions

Recordings and lost recordings are part of the report ([ENACT-10](../ENACT-10/SPEC.md#the-report)).

## Alternatives considered

- **A pair of verbs that start and stop a recording.** A failure between the two leaves the recording open and loses it.

## Notes
