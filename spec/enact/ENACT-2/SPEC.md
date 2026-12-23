# ENACT-2: Scenarios

Status: accepted
Release: 0.2.0

## Summary

A scenario is a Warp module written in Warp's YAML notation. It is known by the name its text declares, it calls another scenario by that name, and a run starts from its public procedure `main`. Scenarios are found in the folders a command names and nowhere else.

## Motivation

A procedure worth keeping is made of others: signing in, reaching a screen, entering an amount. If a call named a file, moving the file would break every caller, and if a search reached folders nobody named, one text would run differently on two machines.

## Rules

### A scenario

A scenario declares its `name`, writes the modules it uses under `uses:`, and declares procedures. The modules are `Enact`, which holds the verbs and their types ([ENACT-3](../ENACT-3/SPEC.md)), `Standard`, which is Warp's, and any scenario it uses.

A run starts from the public procedure `main`, whose parameters are the scenario's inputs. A scenario without one is a module that others call: it builds, and a run refuses it.

```yaml
name: Transfer
uses: [Enact]
procedures:
  main:
    access: public
    parameters:
      - app: { type: String, default: "com.example.app" }
      - account: String
    returns: String
    failing: anything
    body:
      - let: open
        value: { call: { procedure: launch_app, arguments: { bundle_id: { ref: app } } } }
      - let: seen
        value: { call: { procedure: look } }
      - let: send
        value: { call: { procedure: tap, arguments: { on: { ref: "seen.elements[3]" } } } }
    result: { ref: account }
```

Everything else about the text, its statements, its expressions and what a procedure declares it may fail with, is the notation's.

### Calling another scenario

A scenario that writes `uses: [Login]` calls the public procedures of the scenario that declares `name: Login`, as `Login.main`, and names its types, as `Login.Account`. Every scenario the search finds is a module it may use, so the build refuses a name, an argument or a type that does not fit, as it does in any call.

A scenario reaches the ones it uses and the ones those use, whether or not it calls them. These are read and built with it, and no other text of the search list has a part in it. Where a text is refused for a name of a scenario the search finds and the text does not write under `uses:`, the refusal says to write it there.

A text that does not read as a scenario, or declares `Enact`, `Native` or `Standard`, is no module. It is refused where it is run or used, and nowhere else, in its own file. A used name that is not found is refused where the text writes it. Where a name is not found, run or used, the refusal gives each file of the search list that cannot be read, is not UTF-8 or is no YAML, with why, since the name such a file declares is not known.

A text that declares no name is no module either, so no scenario uses it. A file or a text on standard input is run without one, under the name [ENACT-11](../ENACT-11/SPEC.md#naming-a-scenario) gives it. That name is the run's alone: a scenario that declares the same one is another, which the text may reach.

### Finding a scenario

The search list is every folder given with `--path`, in order. A bare name and a used scenario are found in it and nowhere else. The folder of a file that is run is not in it.

- Every file ending in `.yaml` or `.yml` under a folder of the list, at any depth, is found under the name its text declares, whatever the file and its folders are called.
- A hidden file or folder is passed over.
- A symbolic link to a folder is not followed, so what is in that folder is found only where the folder is itself in the list. A folder of the list may be named by a link, and a link to a file is that file.
- A folder of the list that is not a folder is refused.
- A file reached twice, from two folders of the list or as the file that is run, is one scenario.
- A name that two files declare is refused where it is run or used.

## Interactions

How a command names the scenario it starts from is [ENACT-11](../ENACT-11/SPEC.md#naming-a-scenario).

## Alternatives considered

- **A notation of enact's own.** Every rule of a language would have to be made again, and a scenario could not be read by anyone who knows Warp.
- **Finding a scenario by its file's name.** The name would be in two places, and where a file is put would decide what a call means.
- **Searching the folder of the file that is run.** One text would then find different scenarios by how it was named on the command line.

## Notes
