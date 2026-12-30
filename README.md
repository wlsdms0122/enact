# enact

Two things in one binary:

- **Scenarios.** Runs a procedure written in YAML (a scenario) on an iOS device or on the Mac it runs on, deterministically and with no LLM in the loop, and reports what happened.
- **Device control.** `enact device <op>` drives a device directly, one operation at a time (tap, describe-ui, record-video, …), through Digit, the same device-control module the scenarios stand on.

A scenario is a [Warp](https://github.com/wlsdms0122/warp-runtime-swift) module written in Warp's YAML notation ([warp-frontend-yaml](https://github.com/wlsdms0122/warp-frontend-yaml)).

**What is decided about enact is in [its specification](spec/README.md)**: what enact is, what each verb and command takes and does, and why. This page says how to build it and start using it. Code comments state facts about the code.

```
enact run <scenario> --udid <udid>     # perform. plain by default, --json for one JSON line
enact run <scenario> --udid mac        # on this Mac, by the verbs of its windows
enact run … --input amount=1000        # an input of the scenario's main, read as its declared type
enact run … --verbose                  # every statement, not only the failures and what held them
enact run … --report                   # + the whole record as report.json in --out-dir
enact run … --stream                   # + journal events as NDJSON on stderr, live
enact run … --stop-at <address>        # carry out up to a statement and end there, e.g. login/name
enact run … --stop-before <address>    # end before a statement, carrying out nothing of it
enact run … --keep-caught-evidence     # keep the evidence of a failure a try caught, which goes by default
enact eval <Module.query> --path <dir> --look <failed.json>   # a query of a screen against a look a failure left, no device
enact check <scenario>                 # read and build only, no device: the same code as a run's first moment
enact graph <scenario>                 # the scenarios it reaches, and what each calls and can ask a device to do
enact library [<name>]                 # what a scenario can be written with: the verbs, what each takes, and the types
enact device <op> --udid <udid>        # direct device ops (tap, describe-ui, …)
enact device stream-video --udid <udid> | ffplay -f h264 -
                                       # the screen live
enact device record-video --udid mac --window <number> --output <file>
                                       # the video of one window of this Mac until Ctrl-C; never end it with SIGKILL
enact device session --udid <udid>     # one device op per stdin line (tap --point 200,400), a JSON line back;
                                       # touch, key and button hold what they press from line to line
enact device record-input --udid <udid>
                                       # the input the device is given, a person's included, a JSON line each
enact draft --udid <udid> --output <draft.yaml>
                                       # a session whose operations are also written as a scenario draft
enact draft --udid <udid> --output <draft.yaml> --record-input
                                       # the input the device is given, written as a scenario draft until Ctrl-C
```

`<scenario>` is a file path, the name a scenario declares, found under `--path`, or `-` for standard input ([ENACT-20](spec/enact/ENACT-20/SPEC.md#naming-a-scenario)).

## A first scenario

```yaml
name: OpenGeneral
uses: [Enact]
procedures:
  main:
    access: public
    failing: anything
    body:
      - value: { call: { procedure: launch_app, arguments: { bundle_id: "com.apple.Preferences" } } }
      - let: general
        value: { call: { procedure: wait_for, arguments: { where: { closure: { parameters: [ one: Enact.Snapshot ], result: { of: { ref: one.label }, is: General } } } } } }
      - value: { call: { procedure: tap, arguments: { on: { ref: general } } } }
```

```sh
enact run open-general.yaml --udid <udid>
```

A first draft can also be written by doing the procedure once, by lines or by hand:

```sh
{ echo "launch-app --bundle-id com.apple.Preferences"; sleep 8; echo "tap --point 201,406"; } |
  enact draft --udid <udid> --output settings-walk.yaml
enact draft --udid <udid> --output settings-walk.yaml --record-input
```

| to know | read |
|---|---|
| what can be done to a device, and `enact device` | [DIGIT-4](spec/digit/DIGIT-4/SPEC.md) to [DIGIT-27](spec/digit/DIGIT-27/SPEC.md) |
| how a scenario is written, found and calls another | [ENACT-2](spec/enact/ENACT-2/SPEC.md), [ENACT-3](spec/enact/ENACT-3/SPEC.md) |
| the verbs | [ENACT-5](spec/enact/ENACT-5/SPEC.md) to [ENACT-8](spec/enact/ENACT-8/SPEC.md), [ENACT-13](spec/enact/ENACT-13/SPEC.md) to [ENACT-15](spec/enact/ENACT-15/SPEC.md), [ENACT-19](spec/enact/ENACT-19/SPEC.md), [ENACT-21](spec/enact/ENACT-21/SPEC.md) |
| how a run ends and what its report says | [ENACT-10](spec/enact/ENACT-10/SPEC.md), [ENACT-17](spec/enact/ENACT-17/SPEC.md) |
| the commands on scenarios, and drafts | [ENACT-20](spec/enact/ENACT-20/SPEC.md), [ENACT-18](spec/enact/ENACT-18/SPEC.md) |

## On a Mac

`--udid mac` is the Mac enact runs on. A scenario works there in windows and not on a screen: `windows` gives them, `look_at` reads one, and a verb such as `click` acts in the window its element was read in. The pointer and the application in front stay as they were ([ENACT-21](spec/enact/ENACT-21/SPEC.md)).

```yaml
- let: open
  value: { call: { procedure: windows, arguments: { bundle_id: com.example.notes } } }
- let: save
  value: { call: { procedure: wait_for_in, arguments: { window: { ref: "open[0]" }, where: { closure: { parameters: [ one: Enact.Snapshot ], result: { of: { ref: one.label }, is: Save } } } } } }
- value: { call: { procedure: click, arguments: { on: { ref: save } } } }
```

An element says its state where the Mac tells it: `selected`, `expanded`, the `placeholder` of a field, the `help` that shows under a resting pointer and the `mark` of an item of a menu. Where it does not tell, the field is none, which is not `false` ([DIGIT-20](spec/digit/DIGIT-20/SPEC.md#an-element)).

An element does an action it offers by `perform_action`, on a simulator as on a Mac: what its `actions` name, which are those the application names and on a Mac also those macOS has, as `press` and `show-menu` ([DIGIT-27](spec/digit/DIGIT-27/SPEC.md#accessibility-actions)).

What the pointer draws, selects or carries is one press of a button: `drag_pointer` goes through two points or many, and `pointer_gesture` takes the moves and rests it is given.

`record_of` keeps the video of a window while its body runs ([ENACT-19](spec/enact/ENACT-19/SPEC.md)). It goes on while the window is covered, minimized or on another Space, and holds while the Mac is locked ([DIGIT-26](spec/digit/DIGIT-26/SPEC.md#what-becomes-of-the-window)).

A device allows enact `control`, to read the screen and give it input, and `capture`, for pictures and videos, or does not. A simulator always allows both. A Mac allows what the person at it has turned on for the `enact` executable itself, and not for the terminal that starts it ([DIGIT-22](spec/digit/DIGIT-22/SPEC.md#the-permissions-of-a-mac)). A run without one it can need is refused before it starts, as `permission_missing`. `enact device permissions --udid mac` tells what is allowed, and `enact device request-permission --udid mac` has macOS ask the person for the first that is not.

## Building

The repository is an open-package: `manifest.toml` names what it can run, and `open-package` with no command lists it.

```
open-package set-up          # bake idb's libraries into package/Frameworks, once per toolchain
open-package build           # package/.build/release/enact
open-package test
open-package embed-library   # after editing lib/
open-package lint            # the style of the files this branch changes
```

`open-package lint` needs [plumb](https://github.com/wlsdms0122/plumb), its `plumb-diff` and the style it is linted by, `plumb-jsilver`, on `PATH`. What the repository tells it, which plugin it is judged with and where the sources stand, is in `plumb.toml`. `plumb-diff fix develop --plugin "$(command -v plumb-jsilver)"` mends what plumb can mend in the same files.

## The library

`lib/` is embedded in the binary by `tool/embed-library.sh`, which writes `package/Sources/EnactWarp/Vocabulary/Library.swift`. A test holds the two to the same texts, so a file edited without running the script is a red test.

- `Enact.yaml`, the library. Its verbs and the types beside it are the module `Enact` a scenario uses.
- `Enact.interface.warpt`, the types the natives module declares, and `Native.interface.warpt`, its natives, the module `Native` only the library uses. Each native is named as the verb that calls it, so a scenario using it would read every verb as two. The natives module is made from the two files: a native takes, gives and fails as its declaration says, and its Swift names only where it reads each argument, which the module refuses where it differs from the declaration.
