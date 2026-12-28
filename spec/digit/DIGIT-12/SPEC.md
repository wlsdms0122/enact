# DIGIT-12: The angle of the hinge

Status: accepted
Release: 0.4.0

## Summary

A device that folds turns its hinge to any angle, and is asked for the angle it last told of.

## Motivation

[`set-hinge`](../DIGIT-23/SPEC.md) folds a device or opens it flat. What an application shows on a device half open, and what it does while the device opens, is at none of the two. A caller that follows a hand, as a slider for the hinge does, gives one angle after another and has to know where the hinge is before the first.

## Rules

| command | what it does | what it answers |
|---|---|---|
| `set-hinge-angle --udid <udid> <degrees>` | has the device turn its hinge to the angle, 0 closed and 180 flat | nothing |
| `hinge-angle --udid <udid>` | nothing | the angle the device last told of, in degrees |

- An angle below 0 or above 180 is `argument_refused`, and nothing is sent.
- `set-hinge-angle` is answered once the device has taken the angle, while the device still turns to it. It fails where the device does not take it within 10 seconds, as [`set-hinge`](../DIGIT-23/SPEC.md#settings) does.
- It waits for no screen. Which screen an angle between the two brings up is the device's to say.
- A device that does not fold supports neither.

## Interactions

[`set-hinge`](../DIGIT-23/SPEC.md) folds the device or opens it from whatever angle the hinge is at, and waits for the screen that brings up.

## Alternatives considered

- **An angle as another value of `set-hinge`.** That command promises a screen, and with an angle it would promise none. One command would mean two things by what it was given.
- **Waiting until the hinge is at the angle.** A caller that follows a hand would be behind it, and the device does not tell of the end of every turn.
- **An answer as soon as the angle is sent**, as [a move of a touch](../DIGIT-9/SPEC.md#phases) has. An angle is not taken as fast as a hand gives them, and the answer is what tells the caller that the next can go.

## Notes

**Note.** A caller that sends the newest angle each time it is answered keeps up with a hand; one that sends every angle of a drag falls behind it. On an iPhone Duo simulator with iOS 27.2, an angle sent while the hinge still turned took the place of the one before.

**Note.** The same simulator told of the angle as it turned and not of the one it stopped at, so at rest between 0 and 180 the angle read was a few degrees short of the one set. At 0 and at 180 it was exact.
