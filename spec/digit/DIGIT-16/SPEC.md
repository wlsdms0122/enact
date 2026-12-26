# DIGIT-16: The pointer

Status: accepted
Release: 0.5.0

## Summary

The pointer of a Mac clicks a window with one of its buttons, drags with one held through any number of steps, and scrolls. Each is a whole operation at points of the window, and the pointer the person sees stays where it is.

## Motivation

The gestures of [DIGIT-4](../DIGIT-4/SPEC.md) are a finger's. A finger has no second button, no count of clicks and no wheel, and one that moves across content scrolls it, where a pointer that moves with its button held selects text, moves a thing or resizes one. To press a second button, select a word by a double click, extend a selection with shift or draw a line that turns without letting go there is no gesture to send, and a `drag` that meant one thing on one device and another on the next would be no word at all.

## Rules

### Operations

| command | what it does | where left out |
|---|---|---|
| `click --udid <udid> --window <number> --point <x,y> [--button <button>] [--count <count>] [--modifier <modifier>]...` | presses a button and lets it go at the point, `count` times in a row, as one click, a double click or a triple click | `left`, 1 |
| `drag-pointer --udid <udid> --window <number> --from <x,y> --step <step> [--step <step>]... [--button <button>] [--modifier <modifier>]...` | presses a button at `from`, takes each step in the order given with the button held, and lets it go right after the last, at the point the pointer is then at | `left` |
| `scroll --udid <udid> --window <number> --point <x,y> --by <dx,dy> [--modifier <modifier>]...` | turns the wheel over the point | |

The three are a Mac's alone.

- A button is `left`, `right` or `middle`. A count is 1, 2 or 3.
- A modifier is [one of the four](../DIGIT-5/SPEC.md#naming-a-key), held from before the first press, or the first turn of the wheel, until after the last release or turn.
- `dx` and `dy` are whole points, each from -10,000 to 10,000 and not both 0. A positive `dy` asks for what is below what is shown, and a positive `dx` for what is to its right, whichever way the person has set scrolling to go.
- Every point is in the window: from 0 up to its width and its height, which are off it.
- A step is [a step of a gesture](../DIGIT-11/SPEC.md#rules), `<x,y,seconds>` or `<seconds>`, taken by the pointer in place of the finger. How many there are and what bounds them is as it is there. A drag of one step that moves is a straight line, and one in which the pointer never moves is a button held in one place.

What breaks any of these is `argument_refused`, and nothing is sent.

While a sheet is on the window, each of the three is `device_refused`, and nothing is sent. What is in the sheet is reached by [`perform-action`](../DIGIT-17/SPEC.md#accessibility-actions).

What else is at the points is not read, and nothing is refused for it. An operation is answered once all of it is sent.

**Note.** A sheet is a window of its own to macOS, and the pointer is sent to the window that is named. On macOS 27.2.1 a click sent to a window at a button of the sheet on it did not reach the button, and would have been answered as done. A popover and an open menu are windows of their own as well, and a click at one is not refused: to know of one, everything in the window would have to be read before each click. On macOS 27.2.1 a click at an item of an open menu was answered as done, and closed the menu and chose nothing. Not measured: what a click at a popover does.

**Note.** On macOS 27.2.1 a click of the right button in a window that was behind opened a context menu that closed at once, it is thought because the window is then told that it is no longer key. The way to open one and have it stay is `perform-action` with `show-menu`.

**Note.** Not measured: whether a window with a sheet on it would take a turn of the wheel.

**Note.** Not measured: whether a drag that ends outside its window is taken, in another window or in none. The drags that were measured stayed inside.

**Note.** On macOS 27.2.1, in a window that was behind, a drag by which an application lets a thing be carried was taken by the place in the same window it was let go over. A drag from a corner of a window resized the window. One from its title bar moved nothing and was answered as done.

**Note.** Not measured: whether the way a person has set scrolling to go turns what is sent to a window.

### What is down

A button of the pointer is kept as [what is down](../DIGIT-9/SPEC.md#what-is-down) is. It is let go of however the operation that pressed it ends, at the last point it was sent, and [no other input](../DIGIT-15/SPEC.md#what-a-window-is-told) of its connection goes to a window before that.

## Interactions

A window has to be [shown](../DIGIT-15/SPEC.md#a-window-that-is-shown) to take any of these, and is [told that it is key](../DIGIT-15/SPEC.md#what-a-window-is-told) around them.

## Alternatives considered

- **Leaving a window key while a menu a click opened in it is open.** The operation would end with the window told that it is key and nobody to take that back.
- **`tap`, `drag` and `swipe` for the pointer.** A drag of a finger leaves content where the stroke did, and one of the pointer mostly moves no content. One name would be two operations, and a caller could not tell from what a device supports which it would get.
- **A drag from one point to another, and one in steps beside it.** The first is the second with one step, so one thing would be asked for in two ways.
- **A rest that every drag ends with.** An application that has to see where a thing is held before it is let go of needs one, and one that draws does not. Which it is, the caller knows and writes as a step.
- **Moving the pointer over a place without a press.** No way was found that an application takes as the pointer resting over it while the pointer stays where it is. A caller would be told it was done, and nothing would show.
- **The button held in phases**, as [a finger](../DIGIT-9/SPEC.md#phases) can be. A window is told that it is key only while an operation on it goes on, so a button left down between two would be down in a window that is no longer key.
- **How far to scroll in lines or notches.** How much one is belongs to the person's settings and to each application.

## Notes

**Note.** macOS can hand an application several moves of the pointer as one, where it is slower to take them than they come, so a corner the pointer passes without a rest may be drawn cut. That was not seen here and is not measured.

**Note.** How far content moves for a `scroll` is the application's. It may stop at an end, or move by whole rows.

**Note.** On macOS 27.2.1 a web page that was sent a drag was told of no held button while the pointer moved. A page that asks which buttons are held during a move, as one that draws may, can take the drag for none.
