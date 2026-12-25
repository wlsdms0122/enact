# ENACT-1: Digit, Enact and what is above them

Status: accepted
Release: 0.2.0

## Summary

enact is two things, one built on the other. [Digit](../../digit/DIGIT-13/SPEC.md) gives a device's capabilities as they are. Enact gives what a scenario needs of them: verbs, a run and a record. This spec says what is Enact's to decide, so that where a new capability belongs is read off its role.

## Motivation

A capability asked for by one caller can be put in any layer that reaches the device, and each place makes a different promise. A finger that can be held down is a fact about a device. That a press must land on the element it was aimed at is a scenario's need. That three taps on a keypad enter an amount is one application's. Without a line between them, the needs of whoever asked first settle in the lowest layer, and every later caller works around them.

## Rules

### What is Enact's

- the verbs a scenario writes, over Digit's operations ([ENACT-3](../ENACT-3/SPEC.md));
- how a scenario is found, read and built ([ENACT-2](../ENACT-2/SPEC.md));
- a run of one on one device ([ENACT-17](../ENACT-17/SPEC.md)), and the record of it ([ENACT-10](../ENACT-10/SPEC.md)).

It does not say what a run was for or whether it succeeded.

### What is below

Enact reaches a device through Digit alone, and gives a scenario nothing of a device that Digit does not. What Digit decides is not decided again here: a spec of this series links to it.

The language of a scenario, and what carries it out, is Warp's, and is not restated here either.

### What is above

What the screens of an application are, how to find a thing in one, and what a result means belongs to whoever writes the scenarios. enact gives the material for it and none of it.

### The modules

| module | what it is | knows |
|---|---|---|
| Digit | the operations on a device | the platform's frameworks |
| DigitCLI | the commands of `enact device` | Digit |
| EnactWarp | the vocabulary: the verbs, their types, and what a run lends them | Digit, Warp |
| Enact | the engine: reading, building, running and reporting | EnactWarp, Digit, Warp |
| EnactCLI | the commands on scenarios | all of them |

A module names nothing of a module above it, and a spec of Digit's names none of this series.

## Interactions

## Alternatives considered

- **Device commands over the engine.** Every use of a device would then hold it and keep a record. A caller with a hand on the device needs neither, and Digit would have a policy.
- **Verbs with an application's sense in them**, such as entering an amount. Each is made of the verbs there are, by whoever knows the application.
- **One series for both.** Whoever drives a device without a scenario would read what a verb adds to an operation as a rule of the operation.

## Notes
