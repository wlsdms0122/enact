# ENACT-10: The record

Status: accepted
Release: 0.2.0

## Summary

The journal is what a run did, written as it does it: each statement of the scenario, how it ended and what it returned. The report is the journal printed when the run is over. A failure is charged to the statement it happened in, once, with what the screen showed then.

## Motivation

A run that dies partway is the one somebody has to read. If the record were put together at the end it would be lost with the run, and if a failure were charged to every statement it passed through, or a verb's insides stood among the scenario's own statements, the one line that matters would be hard to find.

## Rules

### Statements

The record is the scenario's statements. A statement is recorded when the body it stands in is a scenario's, a procedure's or a closure's, so what a verb of the library does inside is not.

A statement holds the statements that ran under it, through the procedures it called. The ones a round of a `repeat` or of a loop ran are held under that round.

A return, a break or a continue under which no statement runs, a verb's own included, is not recorded, and neither is a statement it leaves that would hold nothing: what a return says is returned by the statement that called its body.

A statement's address is the names of the scenario's statements it ran under, outermost first, and its own, joined with `/`, as `login/name`. A closure's statements stand under the statement that called it. A statement with no name is addressed by its position in its body, `[2]`, counted from 0. A `set` is named by what it sets, so two statements may have one address.

The statements are those of the document the notation is read into, so a shorthand is addressed as what it stands for.

| written | read as | addresses |
|---|---|---|
| a parameter with a `default` | a statement of the parameter's name at the head of the body, one for each in the order of the parameters | `app`, and after one such parameter the first statement written is at position 1 |
| `result` | a return at the end of the body | `[n]`, `n` being how many statements stand before it |
| `cases` | a conditional, each arm after the first in the `else` of the one before | `x` of the first arm is `[n]/x`, of the second `[n]/[0]/x`, of the third `[n]/[0]/[0]/x`. An `else` arm stands beside the arm before it |
| `let: walk` over an `each` `as: one` | a conditional holding the array, `one`, and the loop, `walk`, whose every round begins with `one`, then the `index` where it is named | `[n]`, `[n]/one`, `[n]/walk`, `[n]/walk/one`, and `x` of the body `[n]/walk/x` |

### The journal

The journal writes an event as each thing happens, an object whose `event` names it. A statement begins in it when the first statement under it runs, a verb's own included, and where none does, when it ends.

| event | fields |
|---|---|
| `run_begin` | `scenario`, `device` |
| `step_begin` | `path` |
| `step_end` | `path`, `status`, `ms`, and `kind`, `failure` and `rescued` where they apply |
| `run_end` | `outcome`, `failures`, `durationMs`, and `detail` where it applies |
| `run_end` of a run that was refused, which has no `run_begin` | `scenario`, `device`, `outcome`, `refused`, `detail` |

### The report

| field | value |
|---|---|
| `scenario`, `device` | what ran and where |
| `outcome` | [how the run ended](../ENACT-17/SPEC.md#how-a-run-ends) |
| `failures` | the addresses of the statements a failure is charged to |
| `durationMs` | how long it took |
| `steps` | the statements |
| `result` | what `main` returned, for a run that finished |
| `recordings`, `lostRecordings` | where each recording landed, and each that could not be closed or that the device ended, as its `path` and the `reason` |
| `refused`, `detail` | why a run was refused, or what aborted it |
| `stop` | `at`, `before` and `reached`, for a run given one |
| `reportPath` | where the report was written, when it was |
| `lostReport` | why it could not be written, where it was asked for and was not. The rest of the report says how the run went, whether or not it was written |

A step is an object of these, and those that do not apply are left out.

| field | value |
|---|---|
| `id`, `path` | the statement's name and its address |
| `kind` | the procedure it called, by its qualified name, `Enact.tap` or `Login.main`. Where it called several, as one in another's arguments, the last it entered |
| `status` | `ok` or `failed`. One that a return, a break, a continue or a stop left is `ok` |
| `ms` | how long it took |
| `returned` | what it returned |
| `failure` | its `kind` ([ENACT-3](../ENACT-3/SPEC.md#failure)) and `detail` |
| `evidence` | what the screen showed when it failed |
| `steps`, `rounds` | what ran under it, a round being its `index`, counted from 0, and its `steps` |
| `rescued` | that a `try` in it caught the failure of a statement under it |

A value is written as JSON: a struct as an object of its fields, and an enum as an object of its case alone, holding what the case carries, `{"up":{}}`.

There is no field that says a run was good. What counts as success is the reader's.

### Failures and evidence

A failure is charged to the innermost statement it happened in, whose address is added to `failures`. The statements it leaves on its way out are `failed` and are charged with nothing.

The statement charged keeps the evidence: a `screenshot`, a `look`, the screen as a scenario would have read it, and a `summary` of that look: its `headings`, `buttons` and `fields`, each by its label, or by its value where the label is empty. The first two are files in the out dir, `failed-<address>.png` and `.json` with `-` for each `/`, and with a counter as [ENACT-8](../ENACT-8/SPEC.md#files) gives one. A statement that was interrupted keeps none. On a Mac the evidence is of one window, and [which one it is, and when there is less of it or none](../ENACT-16/SPEC.md#evidence-on-a-mac), is ENACT-16's.

A failure that a `try` caught is still `failed` in the record. Its charge is taken back, and its evidence is removed with it unless the run keeps the evidence of caught failures.

### Asking of a look

The look a failure left can be asked what a scenario would have asked of it. A query is a public, const and isolated procedure of one `Enact.Screen`. It is answered from the file with no device ([ENACT-11](../ENACT-11/SPEC.md#the-commands)).

## Interactions

Which file a recording lands in is [ENACT-8](../ENACT-8/SPEC.md)'s.

## Alternatives considered

- **A field `ok`.** One run is a success to a macro that only had to finish and a failure to a check that had to find nothing.
- **Recording what a verb does inside.** The record would change with the library while the scenario stayed the same.

## Notes
