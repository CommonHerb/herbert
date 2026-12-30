# Walker (`.walk`) — Herbert's First Sister Language

Walker (`tools/walker.herb`, command `walker`, file extension `.walk`) is Herbert's first sister language.
It is written entirely in Herbert, lowers `.walk` programs to nominal Herbert source, and compiles freestanding
Linux x86-64 ELF executables directly through Herbert's compiler and committed seed (`bootstrap/seed/gen1.seed`) —
with zero Python, zero shell, zero C library, and zero outside tools.

Walker keeps every Herbert value type, builtin, and `lib/*.herb` unit, and adds tagged algebraic sum types (`type`),
exhaustive `match` with `when` guards, immutable-by-default `let` vs mutable `var` with locked nominal types and
match-subject locking, `= expr` and `= match` functions, left-to-right `|>` pipelines, and `check ... else` guard
clauses.

---

## 1. Building, Installing, and Running `walker`

From a Herbert checkout root:

```sh
./build/forge walker          # builds ./build/walker + ./build/wireboard, proves walker-check --plant-c01
                              # exits RED, runs all Walker checks GREEN, and runs all Wireboard
                              # CLI, 24-bit RGB PNG card, and headless Xvfb X11 checks GREEN
./build/forge wireboard       # builds ./build/wireboard from examples/wireboard/*.walk via ./build/walker
./build/forge shotbox         # builds the broadcast graphics desk and CLI
./build/forge shotbox-check   # checks Shotbox media, desk controls, and the live headless Xvfb window
./build/forge tae-v           # builds TAE V, the sovereign audio/video media player
./build/forge tae-v-check     # checks TAE V CLI, codecs, Walker controls, and live headless Xvfb playback
./build/forge install         # installs herbert, walker, compiler, and lib/*.herb under ~/.local
                              # (or pass PREFIX=/path; ./build/forge uninstall removes them)
```

Commands supported by `walker` (or `./build/walker`):

```sh
walker run   FILE.walk [ARGS...]        # compiles and runs in place via execveat
walker build FILE.walk [[to] OUTPUT]    # writes a standalone x86-64 Linux ELF binary
walker check FILE.walk                  # runs Stage-1 + Stage-2 checking without writing a binary
walker emit  FILE.walk                  # writes lowered nominal Herbert source to standard output
```

- **Installed & checkout toolchain discovery:** `walker` resolves `/proc/self/exe` through symlinks. When `compiler`
  and `lib/` sit beside the resolved `walker` binary (as in `PREFIX/lib/herbert/` after `./build/forge install` or in
  `build/` after `./build/forge walker`), `walker` uses them directly from any directory on the machine without flags.
  When `<exe_dir>/lib` is absent, `walker` checks `HERBERT_LIB`. When run as `./build/walker` before `build/compiler`
  exists, or when `--herbert ROOT` is given, `walker` verifies `bootstrap/seed/gen1.seed.sha256` in pure Herbert
  (`lib/sha256.herb`) before invoking `gen1.seed`.
- **Safe output publication & `-- line:` source mapping:** `walker build` refuses to overwrite plain text files, directories,
  symlinks, or non-Herbert binaries (replacing only nothing or a freestanding Herbert ELF binary), `walker run` deletes
  its private temporary folder before `execveat`, and lowered `.herb` output carries `-- line: <file>.walk <line>` pragmas
  so both Stage-2 compile-time diagnostics (`<file>.walk:<line>`) and runtime faults (`get` bounds, division by zero,
  OOM, and stack overflow; hosted `stop(...)` keeps its `<program>: <message>` prefix) report exact `<file>.walk` file and line numbers natively.

[Shotbox](../examples/shotbox.md) is a four-module example. Follow a cue from JSON through the `Template`
sum in `shot_types.walk`, the canvas and audio pipelines in `shot_render.walk`, and the `Action` match
shared by the keyboard and mouse in `shot_desk.walk`.
[TAE V](../examples/tae_v.md) is a four-module sovereign audio/video media player in Walker combining
`lib/audio.herb`, `lib/avi.herb`, `lib/flac.herb`, `lib/mp3.herb`, `lib/jpeg.herb`, `lib/png.herb`,
`lib/wav.herb`, and `lib/x11.herb`.

---

## 2. Herbert Baseline, Types, and Multi-File `.walk` / `.herb` `use`

Every Herbert value type and library works directly in `.walk`:
- Primitive types: `int` (signed 64-bit; decimal `1_000_000`, hexadecimal `0xFF` / `0X1a_2B` / `0xFFFF_FFFF_FFFF_FFFF`,
  and binary `0b1111_0000` / `0B1010_0101` literals with full unsigned 64-bit hex/binary range and optional single `_`
  digit separators; malformed literals refused with `ERR 118`, >64-bit overflow with `ERR 103`), `decimal` (fixed-point
  decimal, e.g. `2.5` or `1_234.567_8`, formatted with `places(d, 2)`), `bool` (`true`, `false`), `string` (immutable
  byte/UTF-8 text; string conversion via `show(x)` or `concat(...)`), `buffer` (`new_buffer()`, `extend(b, ...)`,
  `freeze(b)`). (All five primitive types are built into the language; do not write `use decimal` or `use int`.)
- Compound types:
  - `array(T)`: literals `[1, 2]` or empty `new_array(T)`; operations `count(xs)`, `get(xs, i)`, `set(xs, i, v)`, `add(xs, v)`, `remove(xs, i)` (removes and returns item `i`), `has(xs, v)`.
  - `map(K, V)` (`K` is `int` or `string`): literals `["a": 1, "b": 2]` or empty `new_map(K, V)`; operations `get(m, k)`, `get(m, k, default)`, `set(m, k, v)`, `remove(m, k)` (removes and returns value for `k`), `has(m, k)`, `keys(m)`.
  - Tuples (2 or more elements): type `(int, string)`, value `(10, "ok")`, fields `.0`, `.1`, or destructured `let a, b = pair`.
  - Records (2 or more fields): block form or inline form:
    ```
    record Span:
        line: int
        col: int
    end

    record Tally(live_count: int, urgent_count: int)
    ```
  - First-class **function values**: pass a bare function (`desk_slug`) or module function (`text.trim`) to another
    function, store it in a variable or tuple, return it, call it (`fn(x)`), or pipe into it (`x |> fn()`).
    (Function parameters taking a function value leave the parameter type unannotated: `func apply_it(fn, s: string) -> string = fn(s)`.)
- Comments start with `--` and require whitespace around `--` when following code on the same line (`let x = 1 -- note`).
  Identifiers starting with `__` are reserved by the Walker compiler.
- Loops and conditionals:
  - `if cond: ... elif other: ... else: ... end`
  - `while cond: ... end`
  - `for i in 0 until n: ... end`, `for item in xs: ... end`, `for i, item in xs: ... end`, `for k, v in mp: ... end`
  - `break`, `continue`, and `pass` (explicit no-op statement inside a branch or `match` arm).
- Statements calling a void function use `do` (`do print("hi")`, `do add(xs, 1)`), or end a `|>` pipeline (`"hi" |> print()`).

### Multi-File `use` Resolution
`use` declarations stand at the top of a `.walk` file:

```
use clock, json, text, wire_rules
use Story, Breaking, format_story from wire_rules
```

For each module `M`, Walker searches in order:
1. `<M>.walk` beside the importing `.walk` file — checking and lowering `.walk` dependencies in topological order
   (refusing circular `.walk` imports) and sharing exported `type` sum types, variant constructors, `record` types,
   `constant` definitions, and `func` signatures.
2. `<M>.herb` beside the importing file, or `lib/<M>.herb` in the Herbert standard library (refusing ambiguous duplicates
   when both exist, and scanning exported `.herb` `record` definitions so sum types such as `type Reply = None | Doc(json.Json)`
   synthesize typed zero slots automatically).
3. Selective `use sym1, sym2 from M` imports bring those names into unqualified scope while keeping `M.*` qualified
   access available for both `.walk` and `.herb` modules.

Common `lib/*.herb` helpers used directly in `.walk` ([lib/README.md](../lib/README.md) documents all units):
- `text`: `text.trim(s)`, `text.upper(s)`, `text.lower(s)`, `text.split(s, sep)`, `text.split_lines(s)`, `text.words(s)`,
  `text.begins(s, p)`, `text.ends(s, p)`, `text.before(s, sep)`, `text.after(s, sep)`, `text.replace(s, old, new)`,
  `text.cut(s, cols)`, `text.left(s, cols)`, `text.right(s, cols)`, `text.is_whole(s)`, `text.whole(s)` (`int`),
  `text.is_number(s)`, `text.number(s)` (`decimal`), `text.quoted(s)`. (Builtins `count(s)`, `slice(s, i, j)`, `has(s, sub)`,
  `find(s, sub)`, `join(arr, sep)`, `show(v)`, `concat(...)`, `places(dec, digits)` need no `use`.)
- `json`: `json.of(s)` / `json.read(path)` (`json.Json`), `json.try(name, s)` (`(bool, json.Json, string)`),
  `json.there(v, path)` (`bool`), `json.as_text(v, path)` (`string`), `json.whole(v, path)` (`int`),
  `json.number(v, path)` (`decimal`), `json.is_true(v, path)` (`bool`), `json.items(v, path)` (`array(json.Json)`),
  `json.names(v, path)` (`array(string)`), `json.at(v, path)` (`json.Json`), `json.written(v)` (`string`); paths use
  dot notation (`"items.0.title"`, or `""` for `v` itself).
- `program`, `files`, `clock`: `program.arguments()`, `program.lines()`, `program.input()`, `files.read(path)`,
  `files.save(path, s)`, `files.there(path)`, `clock.is_duration(s)`, `clock.duration(s)`, `clock.duration_text(secs)`.

---

## 3. Immutable `let`, Mutable `var`, `C-01` Soundness, and Match Locking

- **`let` is immutable by default:** `let` bindings, function parameters, `for` loop variables, and `match` payload
  bindings cannot be reassigned or field-mutated (`r.x = 1` on a `let r` is a compile-time error).
- **`var` declares mutable locals:** Write `var total = 0` (or `var a, b = pair`, `var st = match ...`) when a local
  variable will be reassigned or have a record field mutated.
- **Locked nominal types (`C-01` branch invariance):** Every variable keeps one fixed nominal type for its entire scope
  across `if`, `elif`, `else`, `while`, and `for`. Reassigning `var r = A(10, 99)` to a different record or sum type
  `B(30, 20)` inside any live or dead branch is refused at compile time with `<file>.walk:<line>`.
- **Match-subject locking:** While `match x: ... end` or `match box.field: ... end` is active, that mutable `var` (and
  any matched record field, even through record aliases or helper calls) is locked against reassignment and field
  mutation everywhere inside the `match` arms, including inside nested loops, conditionals, and inner `match` blocks.

---

## 4. Algebraic Sum Types (`type`), Hybrid Lowering, and Sound `==`

Declare tagged algebraic sum types with `type` (inline or across multiple lines with leading `|`):

```
-- Non-recursive: lowered to zero-allocation type-pooled flat record slots
type Shape = Circle(decimal) | Box(decimal, decimal) | Empty

-- Recursive (direct or mutual): recursive payload slots auto-box in a 1-item array
type Expr = Number(int) | Add(Expr, Expr) | Times(Expr, Expr) | Negate(Expr)
```

- **Zero-payload variants omit parentheses:** Write `Empty` or `wire_rules.Empty` (never `Empty()`). Payload variants
  take arguments (`Circle(2.5)`, `Box(3.0, 4.0)`).
- **No unguarded payload projection:** Reading fields directly off a sum value (`s.r`) is refused at compile time;
  sum payloads are unpacked exclusively through exhaustive `match`.
- **Hybrid memory layout & `==` / `!=`:**
  - Non-recursive sum types pool compatible flat slots and zero-fill unused slots on every construction, so zero heap
    arrays are allocated and `==` / `!=` compare values soundly (even after a `var` switches from a wider variant to a
    narrower variant), provided every payload type itself supports Herbert `==` (`int`, `decimal`, `bool`, `string`,
    and tuples/records/flat sums of them; not `buffer`, `array`, or `map`).
  - Direct and mutually recursive sum types automatically box recursive payload slots without manual `array(...)`
    wrapping. Comparing recursive sum types (or records/tuples containing them) with `==` / `!=` is refused at Stage 1
    with advice to write a recursive `match` equality function.

---

## 5. Exhaustive `match`, `when` Guards, and `= expr` / `= match` Functions

Functions may be written as multi-statement blocks (`func name(params) [-> RetType]: ... end`) or as concise expression
functions (`=`):

```
func clean_slug(raw: string, max_w: int) -> string =
    raw |> text.trim() |> text.cut(max_w) |> text.upper()

func step(gate: Gate, action: string) -> Gate = match gate:
    Locked when action == "key" => Ready(0)
    Locked => gate
    Ready(n) when action == "open" => Open(n)
    Ready(_) => gate
    Open(n) when action == "close" => Ready(n)
    Open(n) when action == "cross" => Open(n + 1)
    Open(_) => gate
end
```

`match` works in all five positions:
1. Statement: `match cue: ... end` (each `=>` arm holds one or more statements; use `pass` for a no-op arm)
2. Binding: `let out = match s: ... end` or `var out = match s: ... end`
3. Assignment: `out = match s: ... end`
4. Return: `return match s: ... end`
5. Function body: `func f(x: T) -> R = match x: ... end`

### Pattern Rules, `when` Guards, and `else =>`
- Variant patterns may be written unqualified (`Word(w) =>`) or module-qualified (`tok.Word(w) =>`), with optional
  leading `|` before arms. Use `_` inside a variant pattern (`Package(_, _, secs)`) to ignore individual payload slots.
  Binding names inside a pattern may not duplicate each other or shadow an outer local variable in the same function.
- **No bare `_ =>` catch-all arm:** Writing `_ =>` as a whole arm pattern is refused at compile time so new variants are
  never silently swallowed. Either cover every variant explicitly or write `else =>` (`else => pass` in statement `match`).
  A redundant `else =>` after all variants are already covered unconditionally, or an unreachable arm after `else =>`,
  is also refused.
- **Guarded arms (`when COND`):** `COND` must have type `bool`. Because a guard can evaluate to `false` at runtime,
  guarded arms never count as unconditional coverage — every variant must still have an unguarded arm or `else =>`.

---

## 6. Left-to-Right Pipelines (`|>`) and `check ... else` Guards

- **Pipelines (`|>`):** `lhs |> f(a, b)` passes `lhs` as the first argument (`f(lhs, a, b)`). The right-hand side of
  `|>` can be a local function (`clean(20)` or bare `clean`), a module function (`text.trim()` or `text.trim`), a
  first-class function value (`fn()`), or a payload variant constructor (`Circle()`, `wire_rules.Brief()`):
  ```
  let tag = raw |> text.trim() |> text.upper() |> Headline()
  gate |> describe() |> print()
  do (line |> append_log(buf))
  ```
  Void calls in the middle of a pipeline, or value-producing pipelines left unused as a statement, are refused at compile time.
- **Non-fallthrough guard clauses (`check COND else EXIT`):**
  ```
  check clock.is_duration(s) else stop("bad duration in: ", line)
  check raw != "" else continue
  check n >= 0 else return -1
  ```
  `COND` must be `bool`, and the `else` action is statically verified to exit the current path (`return`, `break` or
  `continue` inside a loop, or a diverging call: `stop(...)`, `process_exit(...)`, `linux.fail(...)`, `linux.die(...)`,
  `program.usage(...)`).

---

## 7. RED-First `C-01` Verification (`./build/forge walker`)

`./build/forge walker` builds `walker` and `walker-check` (`checks/walker.herb`) and enforces two gates in order:
1. `./build/walker-check --plant-c01` activates the historical tuple-erasure + discarded branch-environment fault,
   observes the wrong runtime output `20\n` in place of `30\n`, and **must exit `1` (`RED`)** (Forge fails closed if
   this gate ever exits `0`).
2. `./build/walker-check` verifies the `C-01` bite witness automatically and runs all **220** language, numeric-literal
   (`0x`/`0b`/`_`), `-- line:` runtime-fault accuracy, multi-file, Stage-2 line-remapping, seed-checksum, example,
   adversarial regression, and installed-mode checks (`GREEN`, exit `0`).
3. `./build/wireboard-check` (`checks/wireboard.herb`) compiles [Wireboard](../examples/wireboard.md)
   (`examples/wireboard/wire_types.walk`, `wire_feed.walk`, `wireboard.walk`) with `./build/walker` and runs all **31**
   end-to-end CLI (`--help`, `--summary`, RSS/Atom/JSON Feed parsing, malformed-input refusals), `880x540` RGBA PNG
   summary card (`--card`), and headless `Xvfb` X11 desktop checks (`960x620` window drawing, `640x400` adaptive resize,
   category and `/` live filters, show pinning, X11 `CLIPBOARD` rundown copy, `R` live reload, and clean exit).
