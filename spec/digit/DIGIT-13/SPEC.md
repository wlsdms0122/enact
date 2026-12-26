# DIGIT-13: What Digit is

Status: accepted
Supersedes: DIGIT-1
Release: 0.5.0

## Summary

Digit gives what can be done to a device, an iOS device or the Mac it runs on, and read from it, one operation at a time, in its own words and with no policy. What an answer means and what to do next is its caller's.

## Motivation

Whoever drives a device needs the same few things of it, whatever they drive it for: a person's hand in another window, a script, a procedure written down. If the layer that reaches the device decided what a screen means or what to try next, it would decide it for all of them. And if it answered in the words of the framework under it, each of them would be written again when that framework changes.

None of that depends on which device it is. Much of what is done with a computer is done on a Mac, in the windows of applications no iOS device runs, and an operation given for an iOS device alone reaches none of them. A second layer for the Mac beside this one would name, read and refuse the same things a second time, and whoever drives both would hold two of everything.

## Rules

### No policy

Digit reads nothing into what it returns. What a tree, a state or a failure means is the caller's.

An operation may wait and try again for what it needs to finish itself: the keys a software keyboard redraws or a hardware keyboard keeps away, a keyboard language an application has yet to take ([DIGIT-5](../DIGIT-5/SPEC.md)), an accessibility read the service did not answer, a booted device whose screen does not answer yet ([DIGIT-14](../DIGIT-14/SPEC.md)), an application that was asked to quit ([DIGIT-15](../DIGIT-15/SPEC.md#applications-on-a-mac)). What an application does in answer to an operation is the caller's to wait for.

### Its own words

Digit takes and answers in words of its own. The names, the codes and the types of the framework it drives a device through are not among them, so another way to the same device keeps the same operations.

A word is spelled in lower case with hyphens: `apple-pay`, `secure-field`.

### The screen

A place on the screen is given in points, from the top left of the screen as it is turned.

On a Mac the screen of an operation is the window the operation names ([DIGIT-15](../DIGIT-15/SPEC.md#naming-a-window)), and what this series says of the screen is said of that window.

### Failure

An operation that fails is one of two kinds.

| kind | what happened |
|---|---|
| `argument_refused` | what it was given does not fit: a value outside its range, a word that is none, text that is empty where text is needed, or input that what is already down, or what another operation has, does not allow ([DIGIT-9](../DIGIT-9/SPEC.md#what-is-down)). Nothing was done |
| `device_refused` | the device did not do it, or does not have what was named |

An operation its caller stopped did not fail, and is of neither kind.

## Interactions

Whoever builds on Digit is not known to it. No spec of this series names what is built on it.

## Alternatives considered

- **Answers with a meaning**, such as whether a screen has finished loading. It depends on the application, which Digit does not know.
- **The displays of a Mac as its screen.** A place on a display names whatever is in front there, so whoever works in a window that another covers would first have to bring it forward, over what the person at the Mac is doing. A place on a display is also another place in the window once the window is moved.

## Notes
