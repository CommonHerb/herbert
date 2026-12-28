# Walker example programs

Six small programs written in [Walker](../docs/WALKER.md) (`.walk`), Herbert's first sister language.
Each lowers to Herbert and builds through the committed seed into a standalone x86-64 Linux program,
sharing `lib/` with ordinary `.herb` files.

Build Walker from the checkout root (`./build/forge walker`), or install it alongside `herbert`
(`./build/forge install`), then run any example below with `walker run` (or `./build/walker run`).

- **`examples/walker/tree.walk`** — recursive algebraic sum type (`Expr`) with automatic recursive boxing and `= match` evaluation:
  ```sh
  walker run examples/walker/tree.walk
  ```
- **`examples/walker/gate.walk`** — turnstile state machine using `when` pattern guards and left-to-right `|>` pipelines:
  ```sh
  printf 'open\nkey\nopen\ncross\nclose\nopen\ncross\n' | walker run examples/walker/gate.walk
  ```
- **`examples/walker/shape_sheet.walk`** — flat type-pooled sum type (`Circle | Box | Empty`), `check ... else` input guards and decimal geometry:
  ```sh
  printf 'circle | 2.0\nbox | 10.0 | 4.5\nempty\ncircle | 1.5\n' | walker run examples/walker/shape_sheet.walk
  ```
- **`examples/walker/rundown_desk.walk`** — newsroom rundown timing sheet over `lib/clock.herb`, `type Cue`, `|>` formatting pipelines and `check ... else`:
  ```sh
  printf 'TARGET|4:30\nLIVE| cold open: river bridge | 0:35\nPKG| dvořák | water rate vote | 2:15\nNOTE| standby live truck 2\nBREAK| 1:30\n' \
    | walker run examples/walker/rundown_desk.walk
  ```
- **`examples/walker/wire_alert_fsm.walk`** — editorial alert state machine (`Idle | Draft | Verified | Sent | Killed`) that refuses unverified publication:
  ```sh
  printf 'PITCH | Council approves bridge bond | 3\nPUBLISH\nPRIORITY | 1\nCONFIRM | City Hall bureau\nPUBLISH\nKILL | too late\n' \
    | walker run examples/walker/wire_alert_fsm.walk
  ```
- **`examples/walker/wire_desk.walk` + `examples/walker/wire_rules.walk`** — two-file `.walk` program importing sum types, inline records, `when` guards and a first-class slug-formatting function across modules:
  ```sh
  printf 'BREAKING | bridge vote passes | 1\nBRIEF | weather clear tonight\nKILL | duplicate wire advisory\nBREAKING | late sports score | 4\n' \
    | walker run examples/walker/wire_desk.walk
  ```

`./build/forge walker` checks every example above on valid and rejected inputs as part of `checks/walker.herb`.
