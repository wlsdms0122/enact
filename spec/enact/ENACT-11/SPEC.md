# ENACT-11: The commands on scenarios

Status: accepted
Superseded-By: ENACT-20
Release: 0.2.0

## Summary

`enact` runs, checks and shows scenarios, answers a query of a look and writes drafts. This spec gives how a scenario is named to these commands, what they print and how they exit.

## Motivation

The usual caller of enact is another program. It has to tell a scenario that failed from one that could not be read and from its own mistake in calling, without reading prose.

## Rules

### The commands

| command | what it does |
|---|---|
| `enact run <scenario>` | carries it out on a device ([ENACT-17](../ENACT-17/SPEC.md)) and prints the report |
| `enact check <scenario>` | reads and builds it, as a run does first, and touches no device |
| `enact graph <scenario>` | prints each scenario it reaches, with the scenarios that one calls, and which verbs that act on a device or read it its `main` can reach |
| `enact eval <Module.query> --look <file>` | answers [a query](../ENACT-10/SPEC.md#asking-of-a-look) of the look in a file, as JSON |
| `enact draft` | writes a scenario from what is done to a device ([ENACT-18](../ENACT-18/SPEC.md)) |

`check` is not a second checker: it is the same reading and building a run begins with. `graph` says what a scenario can reach and is no assessment of risk.

`run`, `check`, `graph` and `eval` take `--path <folder>`, as often as there are folders to search ([ENACT-2](../ENACT-2/SPEC.md#finding-a-scenario)), and `eval` needs one.

### Naming a scenario

`<scenario>` is read by its shape.

| shape | what it names |
|---|---|
| `-` | the text on standard input |
| holds a `/`, or ends in `.yaml` or `.yml` | that file, as given and never searched for |
| anything else | the scenario that declares this name, found in the search list, which is then required |

A file and a text on standard input run under the name their text declares, or where it declares none, the file's name without its ending, or `-`. One that is there and cannot be read, or is not UTF-8, is a scenario that does not read.

### Options of a run

| option | what it does |
|---|---|
| `--udid <udid>` | the device, `booted` where it is left out |
| `--input <name>=<text>` | an input, the option written once for each, and each name once |
| `--stop-at <address>`, `--stop-before <address>` | a stop, one of the two |
| `--out-dir <folder>` | where screenshots, recordings and evidence land. A folder of the system's temporary directory where it is left out |
| `--keep-caught-evidence` | keeps the evidence of failures a `try` caught |
| `--verbose`, `-v` | prints every statement, and not only the failures and what they were inside |
| `--json` | prints the report as one line of JSON, and not in the plain form |
| `--report` | also writes the whole record to the out dir as `report.json`, with a counter where that is taken. `reportPath` says where, or `lostReport` why it could not be |
| `--stream` | also writes the journal's events to standard error as they happen, one JSON object a line |

Standard output holds the report and nothing else.

### Exit status

| status | when |
|---|---|
| 0 | the command did what it was asked. For `run`, the run completed, nothing failed, and the record `--report` asks for was written |
| 1 | it did not: a run that failed, was aborted or was refused, or whose record could not be written, a scenario that does not read or build |
| 64 | the command line itself does not read: an option it does not have, a file that is not there, a name with no search list. So does one that gives an operation what is [`argument_refused`](../../digit/DIGIT-13/SPEC.md#failure). A statement of a run that is refused so fails the run, which is 1 |

The status of a run is this command's reading of the report, for a shell. The report judges nothing.

## Interactions

`enact device` stands beside these commands and is Digit's ([DIGIT-18](../../digit/DIGIT-18/SPEC.md)). The statuses are the same.

## Alternatives considered

- **An option that says what success is.** The caller has the report, and says it over that.

## Notes
