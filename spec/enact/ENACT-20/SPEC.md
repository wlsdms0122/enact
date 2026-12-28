# ENACT-20: The commands on scenarios

Status: accepted
Supersedes: ENACT-11
Release: 0.8.0

## Summary

`enact` runs, checks and shows scenarios, tells what a scenario can be written with, answers a query of a look and writes drafts. This spec gives how a scenario is named to these commands, what they print and how they exit.

## Motivation

The usual caller of enact is another program. It has to tell a scenario that failed from one that could not be read and from its own mistake in calling, without reading prose.

That program often has the binary and nothing else. What a scenario is written with, each verb and what it takes, is in the binary already, and a caller that cannot ask for it has to guess a name and learn from a refusal that it is none. Which release's specification to read it cannot know either.

A device is the argument of a run. One that is left out would have to be some device, and which one that is changes with what else is on the machine and never is the Mac.

## Rules

### The commands

| command | what it does |
|---|---|
| `enact run <scenario>` | carries it out on a device ([ENACT-17](../ENACT-17/SPEC.md)) and prints the report |
| `enact check <scenario>` | reads and builds it, as a run does first, and touches no device |
| `enact graph <scenario>` | prints each scenario it reaches, with the scenarios that one calls, and which verbs that act on a device or read it its `main` can reach |
| `enact library [<name>]` | prints [what a scenario can be written with](#the-library), or the one of that name |
| `enact eval <Module.query> --look <file>` | answers [a query](../ENACT-10/SPEC.md#asking-of-a-look) of the look in a file, as JSON |
| `enact draft` | writes a scenario from what is done to a device ([ENACT-18](../ENACT-18/SPEC.md)) |

`check` is not a second checker: it is the same reading and building a run begins with. `graph` says what a scenario can reach and is no assessment of risk.

`run`, `check`, `graph` and `eval` take `--path <folder>`, as often as there are folders to search ([ENACT-2](../ENACT-2/SPEC.md#finding-a-scenario)), and `eval` needs one.

`enact --version` prints the release the binary is of, as `0.8.0`.

### The graph as JSON

`graph --json` prints an array, one object for each scenario in the order of the plain form.

| field | value |
|---|---|
| `scenario` | the scenario's name |
| `calls` | the names of the scenarios it calls, sorted |
| `verbs` | the verbs its `main` can reach, sorted |

### The library

`library` prints the declarations of the module `Enact` as they stand in the binary: its public procedures, which are the verbs, the compositions and the questions of a look, in the order the library has them, and its types after them by their names. It reads no scenario and touches no device, and adds nothing to what is declared.

In plain form a procedure is a line of `const` and `isolated` where it is declared so, its name, its parameters and what it returns, and a type is a line of its name and what it holds. Given a name, spelled as a scenario writes it, it prints that one alone, and of a procedure also its description, the hint of each parameter and what it fails with. A name the library does not declare is refused, with status 64.

`library --json` prints an object of `procedures` and `types`, each an array, and given a name the array it is in holds that one and the other is empty.

| of | field | value |
|---|---|---|
| a procedure | `name`, `description` | as declared |
| | `const`, `isolated` | `true` where it is declared so, and left out where it is not |
| | `parameters` | an array of objects of `name`, `type`, and where they are declared `default` and `hint` |
| | `returns` | the type, left out where it returns nothing |
| | `failing` | an array of the kinds it can fail with, or `anything` |
| a type | `name` | as declared |
| | `fields` | of a struct, an array of objects of `name` and `type` |
| | `cases` | of an enum, an array of objects of `name`, and `fields` where the case carries some, as those of a struct |

A type and a default are texts, written as a scenario writes them. A parameter that has a `default`, or whose type ends in `?`, may be left out.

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
| `--udid <udid>` | the device, which is required |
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

- **`check --json`.** Whether a scenario reads and builds is the status, and why it does not is a text for whoever mends it.
- **`library` listing verbs alone.** What a scenario waits and searches with are compositions and questions, and what a verb takes is a type. A list without them would leave each to be guessed still.
- **`library` with examples, or with which verb to use.** How a procedure is best written is its writer's.
- **`booted` where the device is left out.** It names a simulator, so a scenario of a Mac would be started on one, and which simulator is booted changes under the caller.
- **An option that says what success is.** The caller has the report, and says it over that.

## Notes
