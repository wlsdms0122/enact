# ENACT-10: The record

Status: accepted

## Summary

The journal is what a run did, written as it does it: each statement of the scenario, how it ended and what it returned. The report is the journal printed when the run is over. A failure is charged to the statement it happened in, once, with what the screen showed then.

## Motivation

A run that dies partway is the one somebody has to read. If the record were put together at the end it would be lost with the run, and if a failure were charged to every statement it passed through, or a verb's insides stood among the scenario's own statements, the one line that matters would be hard to find.

## Rules

### Statements

The record is the scenario's statements. A statement is recorded when the body it stands in is a scenario's, a procedure's or a closure's, so what a verb of the library does inside is not.

A statement holds the statements that ran under it, through the procedures it called. The ones a round of a `repeat` or of a loop ran are held under that round.

A statement's address is the names of the recorded statements down to it, joined with `/`, as `login/name`. A statement with no name is addressed by its position, `[2]`, counted from 0. A `set` is named by what it sets, so two statements may have one address.

### The journal

The journal writes an event as each thing happens, an object whose `event` names it.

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
| `outcome` | [how the run ended](../ENACT-9/SPEC.md#how-a-run-ends) |
| `failures` | the addresses of the statements a failure is charged to |
| `durationMs` | how long it took |
| `steps` | the statements |
| `result` | what `main` returned, for a run that finished |
| `recordings`, `lostRecordings` | where each recording landed, and each that could not be closed, as its `path` and the `reason` |
| `refused`, `detail` | why a run was refused, or what aborted it |
| `stop` | `at`, `before` and `reached`, for a run given one |
| `reportPath` | where the report was written, when it was |

A step is an object of these, and those that do not apply are left out.

| field | value |
|---|---|
| `id`, `path` | the statement's name and its address |
| `kind` | the procedure it called, by its qualified name, `Enact.tap` or `Login.main` |
| `status` | `ok` or `failed`. One that a return, a break or a stop left is `ok` |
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

The statement charged keeps the evidence: a `screenshot`, a `look`, the screen as a scenario would have read it, and a `summary` of that look: its `headings`, `buttons` and `fields`, each by its label, or by its value where the label is empty. The first two are files in the out dir, `failed-<address>.png` and `.json` with `-` for each `/`, and with a counter as [ENACT-8](../ENACT-8/SPEC.md#files) gives one. A statement that was interrupted keeps none.

A failure that a `try` caught is still `failed` in the record. Its charge is taken back, and its evidence is removed with it unless the run keeps the evidence of caught failures.

### Asking of a look

The look a failure left can be asked what a scenario would have asked of it. A query is a public, const and isolated procedure of one `Enact.Screen`. It is answered from the file with no device ([ENACT-11](../ENACT-11/SPEC.md#the-commands)).

## Interactions

Which file a recording lands in is [ENACT-8](../ENACT-8/SPEC.md)'s.

## Alternatives considered

- **A field `ok`.** One run is a success to a macro that only had to finish and a failure to a check that had to find nothing.
- **Recording what a verb does inside.** The record would change with the library while the scenario stayed the same.

## Notes
