# DIGIT-20: Reading the screen

Status: accepted
Supersedes: DIGIT-3
Release: 0.5.0

## Summary

A read of the screen gives its size and the tree of the elements on it, as accessibility tells them. Beside what an element is and where it stands, it says the state the device tells of it, as whether it is selected or open. The element that answers at one point can be read alone.

## Motivation

What to do to a device next is chosen by what its screen shows, and a picture of it says that only to a person.

Much of what a screen shows is the state its elements are in: which tab is chosen, whether a section is open, what an empty field asks for. A caller that is not told has to press and see what changes, or guess from a picture. Which items of a menu are marked, and the text that shows while a pointer rests over an element, cannot be had without a pointer that rests there or a menu that is opened. A guess of Digit's own would be worse, since the caller could not tell it from what the device said.

What an element is decides what to do to it. A scroll bar, the line that divides two parts, a stepper and the thumb of a slider are each used in another way, and as `unknown` they could not be told from one another.

## Rules

### An element

| field | value |
|---|---|
| `id`, `label`, `value` | what accessibility gives the element, and none where it gives nothing. A `value` given as a number is its text, and one given as a flag is `1` or `0` |
| `role` | what kind of element it is, [one of these](#the-role-of-an-element) |
| `frame` | where the screen shows it, whichever way the screen is turned: `x`, `y`, `width` and `height` in points. All four are 0 for an element accessibility gives no finite frame, as it can one off the screen |
| `enabled` | whether it takes a press |
| `selected` | whether it is selected, as a tab or a row of a list is |
| `expanded` | whether what it opens and closes is open, as that of a section or a list that drops down is |
| `placeholder` | the text a field shows while it is empty |
| `help` | the text that says what it is for, as what shows while a pointer rests over it does |
| `mark` | what an item of a menu is marked with, as `✓` |
| `actions` | the [accessibility actions](../DIGIT-27/SPEC.md#accessibility-actions) it offers |
| `children` | the elements inside it |

`selected`, `expanded`, `placeholder`, `help` and `mark` are what the device says, and none where it does not say, or says an empty text. None is not `false`: it says that the device does not tell. Digit works none of them out from another field or from what is inside the element. How each is read is given for [a simulator](#the-state-of-an-element-on-a-simulator) and for [a window of a Mac](../DIGIT-24/SPEC.md#reading-a-window).

The rail of a slider is the frame of the innermost `slider` inside it, or its own where there is none. The value of one says where its thumb stands, most often as a percentage.

The status bar of the system is left out of the tree.

### The role of an element

Which elements are of a role is given for [a simulator](#the-role-of-an-element-on-a-simulator) and for [a window of a Mac](../DIGIT-24/SPEC.md#reading-a-window). The two do not name the same elements alike everywhere: a pop-up button and a radio button are a `button` on a simulator, and a `picker` and a `toggle` in a window.

| `role` | the element |
|---|---|
| `alert` | an alert, and on a simulator a sheet or a popover |
| `bar` | a bar of controls, as a tab bar, a navigation bar or a toolbar |
| `button` | a button, an item of a menu among them |
| `container` | what groups others, as a list, a row, a scroll view or a group |
| `field`, `secure-field` | takes text, the second one hiding it |
| `heading` | a heading |
| `image` | an image |
| `key` | a key of a software keyboard |
| `link` | a link |
| `map` | a map |
| `picker` | chooses one of several values, as a wheel or a date picker |
| `progress` | shows how far something is, or that it goes on |
| `scroll-bar` | shows which part of its content a scroll view shows, and moves it |
| `separator` | the line between two parts of a window or a view, whether it can be moved or not. The line between two items of a menu is a `button`, as they are |
| `slider` | sets a value along a rail |
| `stepper` | sets a value one step up or down at a time |
| `text` | shows text |
| `thumb` | the part of a slider or a scroll bar that stands for its value |
| `toggle` | is on or off |
| `web` | the page of a web view |
| `unknown` | any other |

### The role of an element on a simulator

The role is by the first row that holds one of the traits accessibility gives the element.

| trait | `role` |
|---|---|
| `SecureTextField` | `secure-field` |
| `TextEntry`, `SearchField`, `TextArea`, `IsEditing` | `field` |
| `KeyboardKey`, `DeleteKey` | `key` |
| `Link`, `Visited` | `link` |
| `Toggle` | `toggle` |
| `Adjustable` | `slider` |
| `PickerElement` | `picker` |
| `Button`, `PopupButton`, `RadioButton`, `TabButton`, `BackButton`, `MenuItem`, `LaunchIcon`, `FolderIcon` | `button` |
| `Alert` | `alert` |
| `TabBar`, `StatusBarElement` | `bar` |
| `Map` | `map` |
| `WebContent` | `web` |
| `Image` | `image` |
| `Header`, `Footer` | `heading` |
| `StaticText` | `text` |

Where no row holds, it is by the type accessibility gives, and a type in no row is `unknown`.

| type | `role` |
|---|---|
| `StaticText`, `Text`, `GenericElement` | `text` |
| `Heading` | `heading` |
| `Image` | `image` |
| `Slider` | `slider` |
| `TextField` | `field` |
| `SecureTextField` | `secure-field` |
| `Button` | `button` |
| `Link` | `link` |
| `Switch`, `Toggle` | `toggle` |
| `ProgressIndicator`, `ActivityIndicator` | `progress` |
| `Alert`, `Sheet`, `Dialog`, `Popover` | `alert` |
| `NavigationBar`, `TabBar`, `Toolbar`, `StatusBar` | `bar` |
| `ScrollBar` | `scroll-bar` |
| `Splitter` | `separator` |
| `Stepper`, `Incrementor` | `stepper` |
| `ValueIndicator` | `thumb` |
| `Map` | `map` |
| `WebView` | `web` |
| `Key`, `Keyboard` | `key` |
| `Picker`, `PickerWheel`, `DatePicker` | `picker` |
| `Application`, `Group`, `Window`, `Other`, `ScrollView`, `ScrollArea`, `Table`, `CollectionView`, `Cell`, `TableRow`, `Outline`, `SplitGroup`, `LayoutArea`, `LayoutItem`, `TabGroup`, `Grid`, `SegmentedControl` | `container` |

### The state of an element on a simulator

| field | value |
|---|---|
| `selected` | `true` where the device says that the element is selected, and none otherwise |
| `expanded` | `true` where the device says that what the element opens is open, and none otherwise |
| `placeholder` | what the application gives as the field's placeholder |
| `help` | what the application gives as the element's hint |
| `mark` | none |

**Note.** A simulator says that an element is selected by a trait, and of one without the trait it does not say whether it could be. On iOS 26.5 it answered that an element was not open for every element that was not, a line of text and a closed section alike, and for the open sections of a SwiftUI list as well. On iOS 27.0 the icons of the home screen answered so too. So `false` is never given here, and none is all that is known.

**Note.** On iOS 26.5 an empty field gave its placeholder as its `value` too, so `placeholder` tells whether the text in a field is only what it asks for: the two are alike then, or somebody typed the same.

### What another process draws

On a simulator, what another process draws inside the application, as the content of a web view, is not in the application's own tree. A read finds it by asking for the element at points 100 apart over the screen, and where any is found, over the screen again at points 20 apart. Each element found this way follows the application's own elements, in rows from the top, with none inside another. One smaller than the grid can be missed.

### Commands

| command | prints |
|---|---|
| `describe-ui --udid <udid> [--point <x,y>] [--json]` | the tree of the screen, or the element that answers at a point. In JSON, an array of the elements at its top, each an object of the fields above without those that are none. It is empty where nothing answers. A point off the screen is refused |
| `describe-screen --udid <udid> [--json]` | the size of the screen, in JSON an object of `width` and `height`. A point at the width or the height is off the screen |

## Interactions

A read of the screen of a simulator turns application accessibility on ([DIGIT-22](../DIGIT-22/SPEC.md#application-accessibility)). How a window of a Mac is read is [DIGIT-24](../DIGIT-24/SPEC.md#reading-a-window).

## Alternatives considered

- **Finding an element by criteria.** Which element is meant is the caller's to say, and it has the whole tree to say it over.
- **`false` where the device does not say.** An element that cannot be selected and one that could be and is not would read alike, and so would a device that tells and one that does not.
- **A state of every kind in one list of words**, as `selected` and `expanded` among an element's traits. A word that is not in it would not say whether the device said no or said nothing.
- **Whether a mark means on.** An application marks an item with what it likes, a dash for some of several among them. What a mark means is the application's.
- **Whether an element has the keyboard.** What is told of it is not to be relied on, as [a note](#notes) says, and a caller would take a wrong answer for a right one.
- **Roles by what is done to an element**, as one for all that is dragged. What can be done differs by the application, and the kind of the element does not.

## Notes

**Note.** A read is far dearer than a touch, and a deeper tree or another process's content makes it dearer.

**Note.** On macOS 27.2.1, in a window that was behind, the field that text would go to said it did not have the keyboard, the application named no element that had it, and in a list of SwiftUI the cell of every row said it did. Only a web view told it right.
