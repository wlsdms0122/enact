# DIGIT-24: The windows, menus and applications of a Mac

Status: accepted
Supersedes: DIGIT-15
Release: 0.8.0

## Summary

On a Mac an operation that reads or touches the screen names a window by its number. The windows are listed, one is read and pictured as a screen is, and the menus of an application are read and chosen from by their titles. All of it leaves the pointer, the application in front and the person's typing as they were.

## Motivation

A Mac shows many windows of many applications at once, one over another. An operation that says only where on the screen it acts cannot say which of them it means, and cannot reach one that another covers. A read of everything on the displays would answer with the windows of whoever else is working there. The menu bar is in no window at all, so what an application offers only there, as `Export…` often is, could not be reached by any operation on one.

A Mac is also used by a person while a program works on it. A program that moves the pointer or brings its application forward takes the Mac out of that person's hands, and one that did so only sometimes could never be left to run.

## Rules

### Naming a window

`list-windows` is a Mac's alone. `list-windows --udid <udid> [--bundle-id <id>] [--json]` prints the windows of every application, or of the one named, and none where that one has none or is not running. An empty bundle id is `argument_refused`. An application that does not answer, or whose windows macOS does not tell apart, is left out of the windows of every application, and is `device_refused` where it is the one named. A window is what accessibility gives as a window of an application. In JSON each is an object of these.

| field | value |
|---|---|
| `window` | its number, an integer. It names the window for as long as the window is there |
| `bundleID` | the application's bundle id, left out where it has none |
| `title` | its title, left out where it has none |
| `frame` | where it stands, its title bar included: `x`, `y`, `width` and `height` in points, from the top left of the Mac's main display |
| `minimized` | whether it is minimized |
| `shown` | whether it is [shown](#a-window-that-is-shown) |
| `keyWindow` | whether it is the [key window](#what-a-window-is-told) of its application |

An application has one key window or none, whether or not it is in front. The keys a person presses go to it only while its application is in front, which is the one [`app-state`](#applications-on-a-mac) says is `foreground`. So `keyWindow` alone does not say where a person types.

The windows that are [shown](#a-window-that-is-shown) come first, from the front to the back, and the others after them, by their numbers from the least.

**Note.** On macOS 27.2.1 accessibility did not give a window that was on another Space, though macOS still knew its number. Once the person left the Space it was on, `list-windows` left it out, and to read it, picture it, send it input or have an element of it do an action was refused. The detail says that such a window may be on another Space. Not measured: whether it is given again, by the same number, once that Space is shown again.

**Note.** On macOS 27.2.1 windows on a second display, which reached further up than the main one and stood to its right, were read and given input, and every point of them was where it was meant. Not measured: what `frame` says of such a window.

**Note.** On macOS 27.2.1 two windows of one application with one frame were told apart: each number gave its own window's elements, and a click went to its own window.

`describe-ui`, `describe-screen`, `screenshot`, `click`, `drag-pointer`, `scroll`, `press-key`, `insert-text` and `perform-action` take the window as `--window <number>`, and so does any other operation whose spec says that it does. On a Mac each of these is `argument_refused` without it. On a simulator one that [a simulator supports](../DIGIT-22/SPEC.md#what-a-mac-supports) as well is `argument_refused` with it. A number that is no window's is `device_refused`.

Where more than one thing refuses an operation on a window, it is refused for the first of these:

1. an argument that does not fit whatever the window is;
2. [a permission](../DIGIT-22/SPEC.md#the-permissions-of-a-mac) that is missing;
3. a key a Mac does not have;
4. the Mac being locked;
5. a window that is not there;
6. one that is not [shown](#a-window-that-is-shown);
7. a point off it;
8. [a sheet](../DIGIT-16/SPEC.md#operations) on it;
9. [other input](#what-a-window-is-told) that is not done;
10. the person's keys going to another window of its application.

### Reading a window

The top left of a window is the top left of its frame, and its size is the size of its frame. `screenshot` gives the window alone, without its shadow and without the windows that cover it. A sheet on the window is in the picture, and an open menu is not. Any number of processes picture windows at once, beside each other and beside [a video](../DIGIT-26/SPEC.md). A picture macOS does not give within 10 seconds is `device_refused`.

**Note.** Not measured: whether a popover or a drawer is in the picture.

`describe-ui` answers the elements inside the window that macOS gives, the window itself not among them, and asks at no points for others. Each has the fields of [an element](../DIGIT-20/SPEC.md#an-element), by these rules:

- `id` is its identifier. `label` is its description, or its title where the description is none or empty.
- `enabled` is true where macOS does not say.
- `selected`, `expanded`, `placeholder`, `help` and `mark` are the values of the attributes below, and none where the element does not give the attribute among [its own](#the-state-of-an-element).
- `role` is by the table. A subrole is looked for before a role, and what is in no row is `unknown`.
- `actions` are its [actions](../DIGIT-27/SPEC.md#accessibility-actions).

| `role` | role or subrole macOS gives |
|---|---|
| `bar` | `AXToolbar` |
| `button` | `AXButton`, `AXMenuButton`, `AXMenuItem` |
| `container` | `AXBrowser`, `AXCell`, `AXColumn`, `AXDrawer`, `AXGrid`, `AXGroup`, `AXLayoutArea`, `AXLayoutItem`, `AXList`, `AXMenu`, `AXOutline`, `AXPopover`, `AXRadioGroup`, `AXRow`, `AXScrollArea`, `AXSheet`, `AXSplitGroup`, `AXTabGroup`, `AXTable` |
| `field` | `AXComboBox`, `AXTextArea`, `AXTextField` |
| `heading` | `AXHeading` |
| `image` | `AXImage` |
| `link` | `AXLink` |
| `picker` | `AXColorWell`, `AXDateTimeArea`, `AXPopUpButton` |
| `progress` | `AXBusyIndicator`, `AXLevelIndicator`, `AXProgressIndicator`, `AXRelevanceIndicator` |
| `scroll-bar` | `AXScrollBar` |
| `secure-field` | the subrole `AXSecureTextField` |
| `separator` | `AXSplitter` |
| `slider` | `AXSlider` |
| `stepper` | `AXIncrementor` |
| `text` | `AXStaticText` |
| `thumb` | `AXValueIndicator` |
| `toggle` | `AXCheckBox`, `AXDisclosureTriangle`, `AXRadioButton`, and the subrole `AXSwitch` |
| `web` | `AXWebArea` |

A sheet, a drawer, a popover and an open menu, the `AXSheet`, `AXDrawer`, `AXPopover` and `AXMenu` of macOS, are not windows here. Each is among the elements of the window where macOS gives it inside the window, and lies over the window: what is under it does not answer, and the frames of what it is inside, the window's among them, do not bound it.

The elements at a point of a window are these, in reading order, which gives each element before the ones inside it:

- where the frame of anything that lies over the window holds the point, or that of an element directly inside it does, the last such in reading order, and of the elements inside it those whose frame holds the point, as does the frame of every element between the two;
- anywhere else in the window, the elements whose frame holds the point, as does the frame of every element they are inside;
- anywhere else, none.

The one that answers at the point is the last of them. `describe-ui` refuses no point of a window for being off it.

**Note.** This is worked out from the tree, so it is the same for a window that is covered or minimized. Beside what is said to lie over a window, an element drawn over another without being inside it can answer in the other's place, or the other in its place.

**Note.** macOS draws what lies over a window in a window of its own, which is why it can reach out of the window it is given in. On macOS 27.2.1 the menu of an element, opened in a window that was behind, was given inside that element and hung out of its frame. The frame of the menu itself was empty and thousands of points away, while those of its items were where they were drawn.

### The state of an element

| field | attribute macOS gives |
|---|---|
| `selected` | `AXSelected` |
| `expanded` | `AXExpanded`, or `AXDisclosing` where the element has no `AXExpanded` |
| `placeholder` | `AXPlaceholderValue` |
| `help` | `AXHelp` |
| `mark` | `AXMenuItemMarkChar` |

An answer counts only for an attribute that the element lists among those it has.

A row, an `AXRow`, that says it is not disclosing is `false` in `expanded` where macOS says that its `AXDisclosing` can be set, and none where it cannot.

**Note.** On macOS 27.2.1 an item of a menu, and a separator between two, answered 0 for each of these flags, and its list held none of them. Asked without the list, each item would be one that is not selected.

**Note.** A row that opens nothing says it is not disclosing as a closed one does. In an outline of AppKit and in a list of SwiftUI on macOS 27.2.1, `AXDisclosing` could be set in a closed row that opened something, and not in a row that opened nothing.

**Note.** On macOS 27.2.1 a tab and a radio button of AppKit and of SwiftUI had no `AXSelected`, and said which of them was chosen by their `value`, `1` or `0`. A tab of a web page said both. A row of a list said `selected` in AppKit and SwiftUI, and every element of a web page did, one that nobody can select being `false`.

**Note.** `help` is the only way to what shows while the pointer rests over an element, since no operation rests it there.

### A window that is shown

A window is shown where it is on a display's current Space, not minimized, and its application is not hidden. One that other windows cover is shown.

`click`, `drag-pointer`, `scroll`, `press-key` and `insert-text` are `device_refused`, and send nothing, where their window is not shown. The other operations on a window need only that it is there.

While the Mac is locked, `list-windows`, every operation that takes a window and `choose-menu` are `device_refused`, and nothing is read or sent.

**Note.** Only a minimized window was seen not to take the five. On macOS 27.2.1 a window whose application was hidden was listed, and an element of it did an action. Not measured: whether such a window would take the five.

**Note.** On macOS 27.2.1, while the Mac was locked, accessibility gave no window: the application itself stood where each window would, and again among its own children, so a read that followed the children would not have ended. A press sent to a window did not reach its application.

### What stays as it was

No operation on a window or a menu moves the pointer or brings an application to the front, and none changes where the keys a person presses go. What an application does by itself in answer, as one that comes forward when a button of it is pressed, is the application's.

**Note.** Not measured: whether what a person types while an operation goes on stays apart from what the operation sends.

### What a window is told

An application answers some input only in its key window, the one it takes as having the keyboard. So where the window of a `click`, `drag-pointer`, `scroll`, `press-key` or `insert-text` is not the key window of the application in front, Digit sends its application this with the input, in this order:

1. that the window is key;
2. for `click` and `drag-pointer`, one press and release of the left button, with no modifier, at the point -10000,-10000 of the window, which is far outside it;
3. the input;
4. that the window is no longer key.

All of it goes to that application alone.

Each of the five is `argument_refused`, and sends nothing, while another of the five of its connection is not done. The fourth of the one that ends first would take the keyboard from the window the other is still sending to.

Where another window of the application in front is its key window, the person's keys go to that one, and to tell the application otherwise would take them away. The five are then `device_refused`, and nothing is sent.

Input is sent only while the person's keys go where they went when the operation started: to the window, to its application with no key window, or to another application. Once they go anywhere else, what is down is let go of, nothing more is sent, and the operation is `device_refused`. That the window became key by the first of the four is no such change, and that the Mac was locked is one. It is looked at before each thing that is sent, but for what only lets go of something that is down, and while the input waits, as it does through a rest of a drag, no more than a tenth of a second after the look before it, beside what a look itself takes. Where any of the third was sent before a failure, the detail says that part of the input was.

The fourth takes back what the first did, and is sent however the input ended, on a Mac that was locked meanwhile as well. It is not sent once the person's keys have come to the application from another, or to another of its windows: which window is key is then the person's doing.

**Note.** Whoever is refused so and asks for the whole input again gives the first part of it twice. The window says what it took.

**Note.** An application that comes to the front by itself in answer to a press takes the person's keys there, and what is left of the input is not sent.

**Note.** What only lets go is sent without a look because the input itself may have moved the person's keys, as Command-N does with the window it opens, and was then done as asked.

**Note.** Between a look and what is sent after it the person's keys can still go elsewhere. What is sent then is one thing, as a character is, and not the rest of a text. Where they go and come back between two looks, it is not seen.

**Note.** On macOS 27.2.1 Digit was told of another application in front as soon as its windows were, asked every 15 milliseconds. A long text stopped partway when the person came to its window, and when they left it, and went on when they went from one other application to another. One in a window that was behind stopped partway when the Mac was locked, and none of what was left came once it was unlocked.

**Note.** Not measured: whether a key the person presses is lost where an application in front is told that another of its windows is key and then told back.

**Note.** The press outside is input nobody asked for. On macOS 27.2.1, in a window with a web view that was behind another application, the first press after the window was told it is key only woke it, and a press outside was taken so in its place. An application that reads a press outside its window would answer it. Not measured: whether there is one that does.

**Note.** The press outside is far away because a window that can be resized takes hold of its edge from a little outside itself. On macOS 27.2.1, in such a window, a press at -1,-1 was held back about half a second and then came to the view that had been clicked meanwhile, which so was given two presses for one click. From 6 points out in both directions to 10,000 it was not, and the web view woke at every one of those places.

### Menus

An item of a menu is named by the titles that lead to it, from the menu in the menu bar to the item: `File`, `Export`, `PDF…`. The Apple menu is the Mac's and not an application's, and is in neither command. Both commands are a Mac's alone.

| command | what it does |
|---|---|
| `list-menu --udid <udid> --bundle-id <id> [--json]` | prints each item of the application's menus that opens no other menu, in the order the menus give them. A separator is left out, and so is an item with no title, with what it opens. In JSON, an object of `path`, the array of its titles, `enabled`, and `mark`, the one [the element](#the-state-of-an-element) has, left out where it is none |
| `choose-menu --udid <udid> --bundle-id <id> <title>...` | chooses the item the titles lead to |

Titles are compared exactly, and where one menu has a title twice it is the first. An empty bundle id, and `choose-menu` with no title, are `argument_refused`. `choose-menu` is `device_refused`, choosing nothing, where the application is not running, where no item is at the titles, where the item opens another menu, or where it is not enabled. It is `device_refused` as well where the application answers that it did not choose the item or does not answer. `list-menu` is `device_refused` where the application is not running.

**Note.** An application that did not answer may have done what the item does, as one may that opens a dialog and answers nothing until it is closed. Whoever is refused so reads the window before asking again.

### Applications on a Mac

The [operations on applications](../DIGIT-23/SPEC.md#applications) a Mac supports are as they are given there, with what a Mac adds:

- `launch-app` and `open-url` have macOS open the application without bringing it to the front. `activate-app` is the operation that brings one there.
- `terminate-app`, and `launch-app` for one that is running, asks the application to quit, as its Quit does. One still running after 10 seconds is left running and the operation is `device_refused`, and `launch-app` then launches nothing.
- `app-state` prints `foreground` for the application in front, the one the person's keys go to, and `background` for any other that is running.
- `list-apps` prints the applications in `/Applications`, `/System/Applications` and `~/Applications`, at any depth and none that is inside another. One with no bundle id is left out, and a link to a folder is not followed. The `installKind` of one that stands under `/System` once every link in its path is followed is `system`, and of any other `user`. None has a `dataContainer`.

Where several processes of one application run, an operation that names it by its bundle id is on the one launched last, but `terminate-app` and `launch-app` end them all, and `list-windows` gives the windows of all.

**Note.** On macOS 27.2.1 two applications of one bundle id, in two places, were running, and macOS asked to open the application brought forward the one launched first.

## Interactions

What is sent to a window is [DIGIT-16](../DIGIT-16/SPEC.md) and [DIGIT-27](../DIGIT-27/SPEC.md). Which operations a Mac has is in [DIGIT-22](../DIGIT-22/SPEC.md#what-a-mac-supports), and so are [the permissions](../DIGIT-22/SPEC.md#the-permissions-of-a-mac) they need.

## Alternatives considered

- **Naming a window by its title.** Two windows can have one title, and a title changes with what the window shows.
- **The window in front where none is named.** Which one that is changes under a program while a person works, and a press would land in the person's window.
- **Bringing a window forward before input.** It is `activate-app` for whoever wants it. Built into every input it could not be left out.
- **Ending an application at once, as a simulator does.** What a person has not saved in it would be gone.
- **Telling an application in front that another of its windows is key, and then that the first is again.** What the person types in between would go to the wrong window.
- **Going on with input after the person came to the window or left it.** What the person types there would be mixed with it. In a window that was left the application could drop the rest, and the operation would be answered as done.
- **A picture of a window while the Mac is locked.** macOS gave one, of the window as it was then. Whoever locks a Mac takes what is on it to be out of sight.
- **A picture of a window that accessibility does not give.** One might be had by the number alone, as of a window on another Space. Then a window could be pictured where it cannot be read, and what a caller saw in the picture it could neither find nor touch.
- **Menus as elements of a window.** They are in none, and an application with no window has them too.
- **`expanded` as `false` for every row that says it is not disclosing.** A caller that looks for what it can open would be given every row there is.
- **`expanded` from the elements inside.** A closed section and an empty one hold the same.

## Notes

**Note.** macOS has no published way to give input to a window that is behind, nor to tell one window that it is key. Digit uses ones that are not published, so a release of macOS can take them away. What reads a window's elements and its picture is published, and what tells its number for certain, which application is in front and what brings one process of several forward is not, or no longer is.

**Note.** On macOS 27.2.1, a window behind, one that was covered and one that was minimized were all read, and their pictures showed them as they were then, a change made after minimizing included. Input reached the first two. The window was one made for this, of SwiftUI with a web view in it. Input to it, to an AppKit window, to Calculator and to Chrome, each behind another application, neither moved the pointer nor changed the application in front.

**Note.** What a web page holds can be missing from the first read of its window and there in a later one. A caller that looks for something in a page reads again.
