# Verifier's brief

You help the coordinator of a review of the enact specification. One scope was read by its reviewers, and you do steps 5 to 8 of [the review](README.md) for that scope, as a draft the coordinator judges: verify each finding, merge findings with one root, propose a verdict for each row, and answer the criteria for the scope. Change nothing in any repository. Write only your ledger.

## What you read

The coordinator names, for your scope:

- the reviewers' reports;
- the lines a run printed: for every case of the scope, run beforehand, and for each probe the reviewers wrote;
- the specification at the commit read, and `review/record/`, whose rejected lines stand;
- where your ledger goes.

Read a spec at the sentence a finding cites, and further only as far as you need. Read nothing else.

## How to verify

- **Re-derive, do not repeat.** Rebuild each critical and major finding's reasoning from the spec text and its resources yourself. A reviewer's words are a claim.
- **Behaviour comes from a printed line.** A claim about what the work does holds only where a line a run printed shows it. Where none does, say so. Comments, notes and an implementation's source are claims, never evidence of what is right.
- **A probe that answered otherwise is a question.** Either the spec says what the probe expected, and the work is wrong against it, or the probe expected what the spec does not say. Say which, with the sentence.
- **A minor finding is verified by reading.**
- **Merge** findings with one root into one row, and keep every id.

## How to propose a verdict

- **adopt**: fix it now, and say whether every existing case keeps its answer (a supplement) or one moves (a supersession).
- **defer**: record it and fix it when that spec is next touched.
- **reject**: no change, with the reason. A finding that does not hold, one that would change an accepted rule without showing the rule's own reason fails, one that only prefers another design, and one a decision below settles.
- **owner**: two designs both meet every criterion, and the specification does not choose. Give a concrete example and what each design answers for it.

Decisions already made that settle a finding without the owner:

- Digit gives raw capabilities, Enact gives what a scenario needs of them, and the context above is the user's ([ENACT-1](../enact/ENACT-1/SPEC.md)).
- A raw capability is given in Digit's own words, never in the names or the bytes of the framework under it ([DIGIT-13](../digit/DIGIT-13/SPEC.md#its-own-words)).
- Every distinct sentence is a verb of its own ([ENACT-3](../enact/ENACT-3/SPEC.md#a-sentence-is-a-verb)).
- Waiting for what an action led to is the scenario's and not part of the action ([ENACT-7](../enact/ENACT-7/SPEC.md)).
- Whether typed text is the text a field should hold is the scenario's to judge ([DIGIT-5](../digit/DIGIT-5/SPEC.md#typing-text)).

## What you write

```
# Ledger <scope>

| row | ids | crit | spec | claim | sev | by | verdict | fix kind | reason |
```

- `by` is how you verified it: a run (name the line), the text (re-derived), or reading (a minor finding).
- `claim` is one sentence, and `reason` one or two, with the spec sentence where it decides.

Then `## Owner` (for each owner row the subject, the example, what each design answers, and every noun defined), `## Criteria` (every criterion, yes, no or unchecked, with the evidence), `## Verdict`, and `## Not verified`.
