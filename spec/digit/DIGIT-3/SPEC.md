# DIGIT-3: Reading the screen

Status: accepted
Superseded-By: DIGIT-20
Release: 0.2.0

## Summary

A read of the screen gives its size and the tree of the elements on it, as accessibility tells them. The element that answers at one point can be read alone.

## Motivation

What to do to a device next is chosen by what its screen shows, and a picture of it says that only to a person.

## Rules

### An element

| field | value |
|---|---|
| `id`, `label`, `value` | what accessibility gives the element, and none where it gives nothing. A `value` given as a number is its text, and one given as a flag is `1` or `0` |
| `role` | what kind of element it is: `alert`, `bar`, `button`, `container`, `field`, `heading`, `image`, `key`, `link`, `map`, `picker`, `progress`, `secure-field`, `slider`, `text`, `toggle`, `unknown` or `web` |
| `frame` | where the screen shows it, whichever way the screen is turned: `x`, `y`, `width` and `height` in points. All four are 0 for an element accessibility gives no finite frame, as it can one off the screen |
| `enabled` | whether it takes a press |
| `actions` | the accessibility actions it offers |
| `children` | the elements inside it |

The rail of a slider is the frame of the innermost `slider` inside it, or its own where there is none. The value of one says where its thumb stands, most often as a percentage.

The status bar of the system is left out of the tree.

### What another process draws

On a simulator, what another process draws inside the application, as the content of a web view, is not in the application's own tree. A read finds it by asking for the element at points 100 apart over the screen, and where any is found, over the screen again at points 20 apart. Each element found this way follows the application's own elements, in rows from the top, with none inside another. One smaller than the grid can be missed.

### Commands

| command | prints |
|---|---|
| `describe-ui --udid <udid> [--point <x,y>] [--json]` | the tree of the screen, or the element that answers at a point. In JSON, an array of the elements at its top, each an object of the fields above without an `id`, a `label` or a `value` that is none. It is empty where nothing answers. A point off the screen is refused |
| `describe-screen --udid <udid> [--json]` | the size of the screen, in JSON an object of `width` and `height`. A point at the width or the height is off the screen |

## Interactions

A read of the screen of a simulator turns application accessibility on ([DIGIT-14](../DIGIT-14/SPEC.md#application-accessibility)). How a window of a Mac is read is [DIGIT-15](../DIGIT-15/SPEC.md#reading-a-window).

## Alternatives considered

- **Finding an element by criteria.** Which element is meant is the caller's to say, and it has the whole tree to say it over.

## Notes

**Note.** A read is far dearer than a touch, and a deeper tree or another process's content makes it dearer.
