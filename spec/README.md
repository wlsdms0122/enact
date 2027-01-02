# The enact specification

This is where what is decided about enact is kept. Whatever is built or done for enact follows it, and nothing that work does adds to it. Where a decision lands a cost on the work, or where it cannot be measured, the spec that makes the decision says so in a **Note.**, so whoever does the work next is told rather than left to find it.

**This describes enact 0.10.1.**

## What enact is

enact is an automation engine for iOS devices and the Mac it runs on, in two parts, each with a series of its own. **Digit** gives what can be done to a device and read from it, one operation at a time ([`digit/`](digit/DIGIT-13/SPEC.md)). **Enact** carries out a procedure written down as a scenario on a device, deterministically and with no language model in the loop, and says what happened ([`enact/`](enact/ENACT-1/SPEC.md)).

- **Enact is built on Digit, and Digit does not know it.** Digit has users of its own, who drive a device and write no scenario, and it changes when what a device can do changes. So a spec of ENACT links to DIGIT, and a spec of DIGIT names nothing of ENACT.
- **Digit has no policy.** It gives a capability as it is, in its own words, and reads nothing into what it answers ([DIGIT-13](digit/DIGIT-13/SPEC.md)).
- **Enact is an engine and not a test runner.** Checking is one use of it. It reports how a run ended and which statements failed, and what counts as success is the reader's: a macro succeeded if it completed, a check succeeded if nothing failed ([ENACT-10](enact/ENACT-10/SPEC.md)).
- **It observes the screen and does not control it.** The screen is free to change between any two statements, so whatever waits, repeats or judges reads the screen again rather than assume it ([ENACT-15](enact/ENACT-15/SPEC.md), [ENACT-7](enact/ENACT-7/SPEC.md)).
- **The language is not its own.** A scenario is a [Warp](https://github.com/wlsdms0122/warp-runtime-swift) module in Warp's [YAML notation](https://github.com/wlsdms0122/warp-frontend-yaml). Enact lends it a vocabulary, the verbs that touch a device, and adds nothing to the language ([ENACT-2](enact/ENACT-2/SPEC.md), [ENACT-3](enact/ENACT-3/SPEC.md)).
- **What is not known is refused.** A name, an argument or a type that does not fit is refused before a device is touched, and nothing enact was given is dropped in silence ([ENACT-3](enact/ENACT-3/SPEC.md#refusal)).
- **The device is an argument.** A scenario does not know which device it runs on, only the application it talks to, which it is handed as it is any other input ([ENACT-17](enact/ENACT-17/SPEC.md)).
- **What a procedure is for is the user's.** Which screens an application has, how to find a thing in one and what a result means is built on the two and is in neither ([ENACT-1](enact/ENACT-1/SPEC.md)).

## How the specification works

The specification is a record of decisions, kept as specs. A spec is not rewritten once it is decided. When what it decides has to change, a new spec replaces it, and the old one stays where it was: what held before is still there to read, it is plain that it no longer holds, and the spec that replaced it says what holds instead. So the specification is also the project's history, and it can be read in the order things were decided.

A spec belongs to a series. A series is a folder that holds a `TEMPLATE.md`, and the template gives the series' prefix, the fields a spec's head may write and the sections every spec holds. `spec/` is a series itself when it holds a template, and each folder in it that holds one is a series too. Beside its series, `spec/` holds this page and the review in [`review/`](review/README.md), and nothing else.

A spec is a folder `<PREFIX>-N/` in its series: its `SPEC.md`, and beside it, in folders, the resources only that spec needs, such as the cases that measure it. What the project uses everywhere, its tools and its code, is not a spec's to hold. `<PREFIX>-N` is the spec's key and names it across the specification. N is the next number free in the series when the spec is drafted, it is never used again, and it says nothing else about the spec.

A `SPEC.md` opens with `# <PREFIX>-N:` and its title, then the fields its template declares, in the template's order. Status is always written:

- **`draft`**: proposed, not decided. It is changed freely and nothing is held to it. A draft that is not accepted is deleted.
- **`accepted`**: decided. A draft is accepted when it meets [the acceptance criteria](review/CRITERIA.md), which a review checks one by one.

Every `SPEC.md` holds every section of its template, in order, and a section with nothing to say is left empty.

**How a rule is written.** A rule gives a form whole, the way a drawing gives a part's dimensions and not only its material. What a name, a spelling, a field or a layout may be is a grammar or a table, and the prose beside it says what each part means. A rule says what a thing is. It is not written against the one input that raised it: that input is a case, and why the form is what it is goes in a **Note.**

**What a sentence claims.** A spec is read by whoever will hold work to it, so each sentence shows what it is: something the work must do, the reason for it, or what the reason rests on. What enact decided is stated as certain, because deciding made it so. What enact learned and did not decide, by measuring, by observing something it does not control, by being told, is stated with the certainty it has and no more, with enough of where it came from that a reader can judge how far it reaches. Nothing that was only observed stands where a requirement belongs. A number in a requirement is one the work meets on every machine, so what the machine decides, how long a thing takes or how much memory it holds, is not written as one: a requirement on cost says how the cost grows, a reason that rests on cost gives it against another way's, as a ratio, and what was read off one machine is kept outside the spec.

**Supplement or supersede.** An accepted spec is supplemented in place while what it decides stays as it was: its prose made clearer, its resources added to or corrected. Where it has cases, that means every case keeps its answer. A change to what it decides is not a supplement. It is a new spec that replaces the old one whole and says so on the line after its status, `Supersedes: <KEY>, <KEY>`, naming specs of any series. Nothing replaces part of a spec. A spec is superseded when an accepted spec names it under `Supersedes`, and when that spec is accepted, the superseded one says so on its own head, `Superseded-By: <KEY>`, so whoever opens it sees at once that it no longer holds. Its text is not touched. The two always agree: a spec writes `Superseded-By` exactly when accepted specs name it under `Supersedes`, and names each of them once. Until enact's first release, an accepted spec is changed in place even when what it decides moves.

**Release.** When enact is released, each spec accepted since the release before says on its head which release it entered, `Release: <release>`, so whoever opens it sees when its rules began to hold. The line is written when the release is cut, and a draft has none. The repository's tags stay the record of what each release held, and a spec stopped holding at the `Release` of the spec that superseded it.

A draft makes the changes it needs in accepted specs beside it, before it is reviewed: a supplement in place, and a spec whose decision moves named under its `Supersedes`. The review reads the draft with those changes.

enact as it stands is every accepted spec that no accepted spec supersedes, the live set. Which specs those are is worked out from the heads and never written down. The specification is kept the way spec-series keeps one, and its tools check and write what this page decides without judgement.

Whoever drives a device without a scenario reads DIGIT and needs no more, in the order of its numbers. Whoever writes scenarios reads ENACT in the order of its numbers, and DIGIT where a verb links to the operation it is.

## Conformance

A spec may be measured. Where its rules can be checked, its cases hold them, and whether the work conforms is a fact a run prints and never a judgement. Where they cannot be checked, the review judges the spec by its text alone.

**must / must not** are requirements. **refuses** means the implementation raises an error naming what was wrong and produces nothing else: no partial result, no best guess.

**Note.** A paragraph opening with **Note.** is not a requirement. It says what a rule is for, what an implementation is likely to get wrong, or what the rule would cost written another way. It may give the evidence a rule rests on, with the conditions it was gathered under. Removing every one of them removes nothing the work is held to, and no case measures one.

The cases are the rules written as data. A case has a name, a note saying which rule it measures and how, an input, and what is expected of it: an answer, or a refusal at a stage. One case breaks one rule, and its note says which. A runner reads each case, gives its input to the implementation, and compares what comes back with what is expected. An implementation that pins a version of this specification conforms to it when it passes the cases of every live spec at that version.

Both series are judged by their text alone. Most of their rules are about what a device does, which no case written as data can hold without one, and the rules that need no device are held by the tests of the repository, which are the implementation's.
