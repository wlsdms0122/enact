# ENACT-7: Waiting and scrolling

Status: accepted
Release: 0.2.0

## Summary

A scenario waits by looking again until what it waits for holds, and holds still. `repeat` is that loop, `wait_for` is it over the elements of a look, `scroll_to` is it with a drag in each round, and `sleep` waits for time alone and says why.

## Motivation

An action returns when the device has taken it, not when the application has answered. What the answer is, and how long is worth waiting, only the scenario knows. A wait built into every action would guess both, and an element caught while it is still moving is pressed where it no longer is.

## Rules

### Repeating

`repeat(timeout: Double, debounce: Double?, body: () throws -> some Result, until: (some Result) throws -> Bool)` runs `body` round after round, with a short pause between rounds, until `until` holds of what a round returned, and returns it.

- With `debounce`, what held must also come back the same for that many seconds.
- `timeout` is read between rounds. No round begins once that many seconds have passed, and it is then `timed_out`. A round that began in time runs to its end, however long that is, and what it returned is taken.
- `timeout` and `debounce` are positive, and `argument_refused` where they are not.

### Waiting for an element

`wait_for(where, timeout: Double = 10, debounce: Double = 0.5)` looks until a look holds elements that `where` holds of, and the same ones, unchanged, for `debounce` seconds, and returns the first in reading order. `where` is a `const isolated (Enact.Snapshot) -> Bool`. An element of a look may be beyond what the screen shows of its container, and one that has to be in view is asked of `fully_visible` or brought there by `scroll_to`.

```yaml
- let: save
  value: { call: { procedure: wait_for, arguments: { where: { closure: { parameters: [ one: Enact.Snapshot ], result: { of: { ref: one.label }, is: Save } } } } } }
- let: press
  value: { call: { procedure: tap, arguments: { on: { ref: save } } } }
```

### Scrolling to an element

`scroll_to(where, on: Enact.Snapshot, direction: Enact.Direction, timeout: Double = 30, debounce: Double = 0.5)`, with the `where` of `wait_for`, drags inside the snapshot `on` until an element that `where` holds of is shown whole in it and stays put, and returns the first in reading order. Each round in which none is:

- where the tree holds matches inside `on` whose frames have a width and a height, `drag_toward` the first of them;
- where it holds none such, `drag_on` in `direction`.

`on` keeps its place in the tree while its content scrolls. An element about as large as what `on` shows, or larger, is never shown whole and runs to `timed_out`.

### Waiting for time

`sleep(sec: Double, because: String)` waits `sec` seconds. `because` says what the wait is for, and a blank one, or a `sec` that is negative or longer than a year, is `argument_refused`.

### Waiting from the shell

No command waits. A wait from the shell is a scenario on standard input:

```sh
enact run - --udid <udid> <<'EOT'
name: Wait
uses: [Enact]
procedures:
  main:
    access: public
    failing: anything
    body:
      - value: { call: { procedure: wait_for, arguments: { where: { closure: { parameters: [ one: Enact.Snapshot ], result: { of: { ref: one.label }, is: Send } } }, timeout: 5 } } }
EOT
```

## Interactions

A round of a `repeat` is recorded as one ([ENACT-10](../ENACT-10/SPEC.md#statements)). The drags are [ENACT-5](../ENACT-5/SPEC.md#verbs)'s. `wait_for` and `scroll_to` in a window of a Mac are [ENACT-16](../ENACT-16/SPEC.md#waiting-and-scrolling-to-an-element)'s.

## Alternatives considered

- **Scrolling by swipes.** A list that is flung can carry the element past the screen before the next look.
- **A command that waits.** What counts as there, and for how long, is a scenario's to say, and it would be said a second time in options.

## Notes
