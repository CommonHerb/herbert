# Working on the compiler

The production compiler is Herbert source compiled by the committed Linux/x86-64
seed. The source is maintained as ordered stage files under `stack/compiler/`;
`stack/native_compile_fragment.herb` is the tracked assembled artifact consumed
by the existing self-hosting, native and historical gates. This is explicit
source composition; the compiler's own source has no part lines and no `use`.

| Source unit | Responsibility |
| --- | --- |
| `frontend_vm.herb` | Lexer, checked parser, AST and bytecode machinery |
| `names.herb` | The files of a source, what a name means in each, constants, and what a running program says of a line |
| `types_and_inference.herb` | Types, signatures and inference |
| `core.herb` | The words for arrays, maps, order and text (`print`, `rising`, `[1, 2]` and the rest): which are the language's in a program, and what a call of one is |
| `core_text.herb` | The functions that do them, as text; made of `stack/core.herb` by `tools/core_text.herb`, never edited |
| `heap_text.herb` | The collector, as text; made by the same tool of `stack/heap.herb` and `stack/heap_pace.herb`, never edited |
| `metadata.herb` | Bytecode validation, typed stack analysis and per-instruction metadata |
| `hand.herb` | Register-tracked operand hand, callee-saved loop homes, cold-code splitting and x86-64 instruction encoding |
| `hosted_emitter.herb` | Single-pass native code generation, runtime helpers, dynamic heap startup, low-level/ISR/EFI codegen, and ELF64 emission |
| `pe_uefi.herb` | Freestanding x86-64 UEFI PE32+ emission (`--target=uefi`), `.reloc` base relocations, `efi_main` prologue, and COM1 serial/halt freestanding runtime |
| `decimals.herb` | Numbers with a point: how one is read, what an operator on numbers works in, the `DECIMAL_` instructions, and the block of machine code that does their sums |
| `routes.herb` | Top-level dispatch (`nc_drive`): the `ast-dump` route, the refusal of any other `-- emit:` route by name (ERR 443), and the hosted compile |
| `explain.herb` | What the compiler says when it refuses a program: the table of words, the file, the line and its mark, blocks and their ends, near names |
| `driver.herb` | `main`: parses optional `--target=uefi`, `--library=DIR`, and `--alias-from`/`--alias-to` pairs from `/proc/self/cmdline`, reads stdin, and calls `nc_drive` |

The order is declared once by `stages` in `tools/forge.herb`. Concatenation
adds no separators, banners or rewritten newlines. The initial split reproduces
the prior complete source exactly. This matters: compiler source locations can
be embedded in emitted diagnostic paths, so even moving unchanged code can
change a seed. Stage files need not compile independently and share function
names through the assembled program. Some stages remain large; this establishes
maintainable boundaries without claiming that the whole compiler is modular.

## Editing and qualification

Edit the appropriate stage file, `stack/core.herb` or `stack/heap.herb`, then run `./build/forge compiler-source`
to refresh `core_text.herb`, `heap_text.herb` and the assembled source. `./build/forge compiler-source-check` rejects any mismatch; `./build/forge check`
includes it. Membership checking also rejects missing, duplicate or unlisted
`.herb` stage files and symlinks within the stage directory; declared units must
be regular non-symlink files. Checks never silently regenerate the artifact and hide a stale or
manually edited copy. `compiler-source` retains the previous assembled file in a fresh
`stack/.compiler-source.*` directory when it changes that file, and reports the
path. Inspect both sets of edits before rebuilding; this preserves a mistaken
direct edit for recovery. Failed composition candidates are retained and named.
The seed remains independently pinned by its checksum. `./build/forge check` checks
composition, and so does the aggregate `./build/forge verify-local`.

For a real compiler change, follow `VERIFYING.md`: qualify behavior and faults,
run `./build/forge reseed` (which proves the self-hosting fixpoint and gives every
case of `./build/forge answers`), then `./build/forge verify-local`, and then `./build/forge stress`, a quarter of an hour,
which every change to the compiler or the collector needs and `./build/forge verify-local` runs only a part
of; `./build/forge cli` holds the compiler's peak memory, time and stack on the shapes it was once too greedy
on. When a change should leave
the programs that do not use it byte for byte as they were, show that with
`./build/forge answers COMPILER=/absolute/new SAME=/absolute/old` (the committed seed may
be named as the old): its last line counts the programs both compilers built
and those that differed. `./build/forge reseed` cannot show this: its fixpoint holds
only the machine code the compiler's own program is made of, so emitter code
written only for other programs (a rewrite of the emitter's bytes included) is
held by this comparison and by what the cases' programs do. Expected output changes
require independently justified expectations: a case's answer is written from
the guide, never regenerated from the compiler being checked.

`./build/forge reseed` runs the seed maker, the Herbert program `tools/reseed.herb`, which
the committed seed builds. It checks the seed against its checksum before running
it, has the seed compile the source and the new compiler compile it again,
requires both compiles to end cleanly (status 0, the `0` marker, nothing on
standard error, a Linux x86-64 program) and to give the same bytes, the new
compiler's within 128 MiB, and holds a changed compiler to every case of
`./build/forge answers` outside `checks/rebuild.cases` (whose one case, building the
committed seed, a new compiler cannot pass) before it replaces anything. It refuses when the seed,
its checksum or the source changed while it ran; after a refusal it keeps its
work folder and says where it is. The seed and its checksum are replaced one
after the other; a run cut off between the two leaves a mismatch every build
detects, with the new checksum in `bootstrap/seed/.reseed.new-*` and the old pair
in the work folder. Use one writer. This does not replace `./build/forge verify-local` or
establish independent seed provenance. `./build/forge seeds` checks the seed maker itself
([VERIFYING.md](../VERIFYING.md)). The steps are set out at the top of
`tools/reseed.herb`.

## What a refusal says, and how to add one

Every word said to the person whose program is refused is a row of one table, `say_catalogue` in `explain.herb`: the
numbers it serves, a sign for where the mark goes, a pattern, and the words.

```
"204 + & & -- write 'and' in place of '&&'\n",
"404 -- there is no '{a}' here; did you mean '{b}'?\n",
```

What a sign and a pattern may be is said above the table, whose rows stand in groups of 64 at most (the most one
`concat` takes: a full one is split). `refuse(source, code, place, texts)` prints the first row
whose pattern fits the texts, the source line and its mark, and ends the compiler. It never comes back, so `return
refuse(...)` fits a function of any type. A place is a line times 65,536 plus a column; every token and node carries
one, and the bytecode keeps lines alone. In a source made of files the file's number, from 1, stands above the line: 2^32
times it in a line, 2^48 times in a place (32 bits are left for a line). So two lines are the same
only in one file, and only what counts or shows a line takes the file off (`line_file`, `line_number`): `say_line` and
`say_block`, which find the file's text and its path in the source itself. The later stages refuse only what the compiler
itself did wrong: `nc_fail` has no source to show, and so names no file; `nc_fail_at`, for what has a place, names it and
shows the line.

A name that another file makes is written `PART`, a byte 1 and `NAME` in the texts too, as it is in the tree (below); the
words then have `PART.NAME`, or `NAME` when the line they are about is in that file (`say_spoken`). A record of the
program's own file is given its file for this as well (`name_with_file`), since another file may have one of that name; a
byte 2 stands in front of that, for its file's name need not be one word.

To add a message:

1. Take the rule's number, or the next free one for a new rule. Another way to word a rule is that number plus 1,000,
   2,000 and so on; what is shown is always the last three digits. A new number of the parser needs a last row that fits
   whatever stands there, and joins the numbers that the case `messages, table` goes through.
2. Put the row above every wider row that would also fit. For what the parser refuses, the texts are the tokens around
   the place, so most messages about how a program is written are a row and no code; for a new question, the parser stops
   with `err_refuse(cx, code, at)`, `at` being the token it cannot go on with. Elsewhere, call
   `refuse_word(pool, code, place, word)`. For a value of a wrong type call `nc_misfit(cx, code, node, kid, got, want)`,
   which blames the caller, or the function when it is certain that this uses the parameter as it was given
   (`say_uses`), and shows the call that brought a decimal which goes wrong only in a sum of it (`say_brought`, which
   follows the value itself up through the calls, by `say_point_maker`, and of a tuple the part that is read; a name is
   followed to its `let` only where it can hold no other value, which is `say_replaced`); what to do about it is a row
   numbered 6, held against the value's type (or what `say_what` calls the value), the word and the type that belongs
   there.
3. Take out or mend every row your change makes false: search the table for the words you replace. What the library does
   under a name of its own, `text.middle` for `center`, is a row of `say_library_rows`: 419 for a call, and 1484 for a
   name asked of a file of the library, `random.choice`. A new builtin
   or word goes into `say_builtins` too, written as it is called: near names and the refusals of a wrong call are read
   from there. A public function that comes to `lib/`, or to a table of `lib/README.md`, goes into `say_pages`, which no hint names
   a step from (`./build/forge command` holds it, skips `private func` helpers, verifies every listed API is public, and
   says the row it wants). What a word takes, when more than one type will do, is a number of its own beside the types
   (`nc_core_wants`), with its name and, in `say_kinds`, its kinds. For a word of the core that is not all:
   `nc_core_takes` says how many values it takes, `nc_core_only_answers` whether it only gives an answer (left out there,
   it escapes both 472 and 477 without a sign), and `say_takes` which kinds of value show that a mistake is the caller's.
4. Show it by a case in `checks/messages.cases`, and read what comes out as someone who has never programmed.

A good message says what is wrong, then what to do, and gives the text to write when it can. It uses the guide's words
(a name, text, a number, `end`, a block), never ours (token, operand, expression, invalid). It marks the place to
change, not the place where the compiler noticed; a second place is shown only when it explains the first. It is true in
every program the row fits: a hint that is wrong costs more than none, so where a row cannot be sure it says only what
is wrong. It fits on two lines of a screen 80 letters wide, `line 123: ` and the number included, a long name or
type aside.

## Files, names and constants

`files_read_and_parse` (`names.herb` & `frontend_vm.herb`) takes the source apart at its part lines (recording any column-1
`-- line: [PATH] N` pragmas in `File.line_map`), lexes every file (including `0x`/`0b`/`_` numeric literals), runs
`lex_commas` and cross-file record pre-scanning, and parses each file in a **single checked AST-building pass** (preserving
structural `ERR 2xx` priority ahead of `ERR 442` via `Check.class_mix_place`). String-literal AST nodes store the decoded
raw byte string directly in `atoms[0]` (eliminating per-byte `text_atoms` blowup while `ser_dump` keeps `-- emit: ast-dump`
byte-identical). Once parsing succeeds, token arrays are released and `say_tokens` lazily re-lexes only on error.
`names_settle` then gives every name in the pool its meaning, using resizing power-of-2 hash tables (load factor 0.75) in
`Names.heads`, `Pool.buckets`/`next_link`, and `HeapMaps.buckets`/`next_link` to support up to `nc_poly_max_instances = 65536`
function instances and `file_limit = 16383` files. After that no stage knows of files:

- Each `File` carries its raw `path`, normalized `canon` (without `.herb`), `leaf` (last segment without `.herb`), and
  `uses: array((string, int))` mapping local aliases to target file indices so `use folder/part` and `use PATH as ALIAS`
  work and same-leaf files in distinct directories coexist without `ERR 3483`. A function or record that a part makes is
  mangled as `LEAF\x01NAME` when `leaf` is unique, or `\x02CANON\x01NAME` when `leaf` is shared; what the program's own file
  makes keeps its name. A call has that name, and so have a type and a function or record named as a value (`names_name`,
  `names_dot`), unless a local in reach has the name. Where an unqualified call stands inside the reach of a local of the
  same name, the file's top-level name is carried behind the local's (`names_call`) so inference can try the local first and
  still reach the file's function when the local holds a plain value.
- Top-level `private` declarations (`private func`/`record`/`constant`) are recorded in `Names.priv`: visible inside their
  declaring file, refused across files with `ERR 485`, and omitted from cross-file typo suggestions.
- A call that names nothing in its file is a word of the language, `.find` for `find`. One that is still nothing gets the
  name it would have in its own file, and is refused if the program comes to it (419).
- A constant is worked out here, and where it is used its value stands, as a node like that of one written out, with the
  constant's name behind the number for the refusals. The nodes of an expression stand behind what they are made of, so one
  pass over them gives each its value (`const_work_out`); and a constant waits for those it needs in an array
  (`const_settle`). So neither a long row of constants nor a deep one takes the compiler's stack. The compiler's own
  numbers are the language's: `a + b` in `const_operator` is the one it stands for, and so is it in `decimal_work`, where
  the decimals of a constant are worked out, as text.
- What a name must not be is refused here for every function, also one that nothing calls.

**In the running program** a line is a 35-bit packed integer (`run_line`: 14-bit file index up to `16,383` times `2^21`
plus the 21-bit line up to `2,097,151`), loaded via 64-bit `put_number` in `nc_emit_fault_route` / `nc_emit_heap_trap_line`
and stored as one full 64-bit word per safepoint in `nc_heap_table` (`heap_line`). `logical_line_of` maps physical lines
through `File.line_map` (from `-- line: [PATH] N`) for both compile-time `say_block` banners (keeping physical excerpts)
and runtime `run_line` / `names_carried`. The origin files are numbered in the order the compiled functions meet them, and
their leaves are the program's first text, a line each (`names_carried`): a file of which nothing is compiled is not there.
Two pieces of code take the number apart, `nc_emit_place_helper` in the fault block and `core_stop_in_file` in the core. A
single-file source with no external `-- line: PATH N` origin has the plain line and neither of the two. Behind the program's
texts, on an 8-byte word (and in front of `nc_heap_table` when the program takes heap), stands `nc_func_table`: for every
emitted function, 24 bytes holding its 64-bit code offset, its `func` line's 64-bit `run_line`, and its 64-bit source order
`place_line` (numbering only the files kept by `names_carried`, and `0` for the core and the collector). At startup
`nc_emit_stack_setup` sets aside 16 KiB at the top of the stack and installs the one-shot `SIGSEGV` handler
`nc_emit_stack_handler` on it: a hardware fault within 64 KiB below the stack pointer (up to the alternate stack) gathers up
to 64 user frames (across up to 65,536 raw frames, including `[rsp]` when a prologue faults on `push rbp`, and unwinding
through `nc_emit_heap_doorway`'s frame) through `nc_func_table` and reports a full stack at the earliest-in-source repeating
user function (or the innermost user function when none repeats yet, via `nc_emit_place_helper` when made of files), while
any other bad address or an external `SIGSEGV` (`si_code <= 0`) re-raises signal 11.

## How types are found

`nc_verify_ast` types the parsed program (`types_and_inference.herb`, the part marked INFERENCE). A function is compiled
once for each list of parameter types it is called with, a `Copy` each time. `nc_infer_visit` walks one copy's
statements in order, starting with `main`. A statement that calls a copy nobody has visited has it visited there and
then, and is typed again (`nc_infer_own_stmt`), so what a call gives back is mostly known where it is needed.
An `if` or loop does this for its header before its body. A statement whose inner statements have visited all the new copies needs no second pass.

**A function that gives nothing** has a result like any other, `nc_type_nothing`: a bare `return` gives it, and so does
the end of the body when a path comes there (`nc_infer_gives`). No value may be of it: `nc_infer_value` refuses the call
(440), behind a `return` too, and only `do` asks `nc_infer_call`, which may. What stands behind such a call may show that
the function does give a value elsewhere, and lacks a `return` (406). So the first such call is kept (`Infer.asks`), each
counts from there on as one that comes back with a value nobody knows, and 440 is told when all is typed and nothing else
was wrong. Until then a copy may also give some value (`nc_type_some`), or hand on what such a call gave
(`nc_type_handed_on`), which is no value; no program that is compiled has either. And a function that is given what
nobody knows is typed with an unknown parameter, for it may be one that never comes back. To the later stages nothing is
an int, and the int is 0, so they know nothing of it; a `main` that gives nothing ends in `process_exit` (`emit_ret`).

**A type is built once and found again by its number.** A record's type is entered as soon as another type names it,
and gets its fields' types when its own declaration is checked (`nc_records_check`), for one of them may be an array of
it. So what builds a type from its text calls itself for the brackets that stand there and no further, and those are
3,000 at most. The array that the later stages know a record as is entered before its item too (`nc_type_erase_new`).
What goes through the whole of a type must end on one that leads back to itself, and never calls itself, for records may
hold one another in a long row, and inference may make a type of any depth. It takes the types in the order they were
entered and keeps the answer by entry (`nc_type_width`, `nc_type_refs`, `nc_type_can`, `nc_type_erase`): the parts of an
array or a tuple are entered before it, and only a record may hold what comes later. Or it has a list of the parts still
to come (`nc_type_reached`, `nc_roots_add`, `nc_heap_items`). Whether a record would hold one of its own kind whole (447)
is asked of the declarations alone (`nc_record_whole`), so the answer does not turn on the order of the fields.

**A type comes only from what makes a value**: a literal, `new_array`, a record, a builtin, a parameter, or what a
function gives back. A use only checks: `x % 2` wants an int, and says nothing about `x`. One thing alone can be
missing, what a function gives back, until a `return` of it has been typed. Until then a call of it is **unknown** (type
0), and so are a part taken from it, a tuple that holds it, and a sum of it and an int, which may be a decimal
(`nc_infer_numbers`). An unknown type passes every check and decides nothing.

```herbert
func pick(n):
    if n > 0: return pick(n - 1) end
    return "news"
end
```

The first `return` is unknown and says nothing; the second says that `pick` gives a string. The copies that waited for
that are visited once more, to check what they made of it. **Once known, a type never changes.** So two known types that
disagree are a mistake in the program, refused where they meet, and the work ends: only a result that has become known
brings a visit. Where they meet may be a right function that was handed a wrong type: the refusal then marks the call
that did it (`nc_misfit`; a copy keeps the call it was made for).

A path ends at a `return`, `break` or `continue`, at `process_exit`, at a `while true:` with no `break` of its own, and
at a call that waits, for its result or for an argument's type (`cx.ended`, and `cx.dead` for the path that led to an
arm or a loop's body). A later visit may find it going on, with a type nobody knew of. So after an `if` that no path is
known to come out of, nothing is said of any local (`nc_infer_join`), and a `return`, `break` or call that no path is
known to come to counts for nothing (`nc_infer_reached`).

A copy is **live** once a path from `main` is known to come to a call of it (`Copy.live`); one that only code behind a
`stop` calls is typed and left out of the program. In it a path counts for its own function, so its returns, its calls
and what its loops leave are held as anywhere; but what waits for a path from `main` waits there too
(`nc_infer_comes`): the `print` beside `main`'s value (474), the letter that comes round a loop (473), the names after
a loop (430), and the word that never gets its value (477), which is told at the end for live copies alone. A call that
makes a copy live has it visited again.

What is still unknown at the end waits for a call that never comes back (or reads an array that is always empty,
`nc_func_traps`): the value is never made, and `drop_dead_code` takes out the code that would use it. It runs only for
a copy marked `cut`, with such a call or a `process_exit` on one of its paths, and for one in which a last `do` was
made a tail call. Which instruction `==` is, that `get` and `count` of a text are `index` and `length`, and which
operators work on decimals, the metadata scan decides from the types on its own stack, which the code itself makes.

**The words of the core.** `print`, `find`, `keys` and most of the everyday words are not reserved, so a call of one is
renamed `.find` before inference, when no function of its file has the name (`names_call`): no source can spell a
full stop there. Few are instructions; the rest are functions in Herbert, `stack/core.herb`, which the compiler carries
as text. The first call that needs one, or the first map, has that text parsed behind the program (`nc_core_open`), and
from there on its functions are like any others: one copy for each list of types, and nothing of what is not called. So a
program without them is the same bytes as if they were not there. Which function a word calls, its types say
(`nc_core_pick`), in each copy anew; `same`, `before` and `put` for a tuple or a record are written as text on the spot,
one for each type (`nc_core_shape`); `same` for a record asks first whether the two are one and the same, which they are
when they lie in one place (`core_place`), since nothing moves. A map is a record of the core's, of four arrays and a
count, whose key and value types are put in where it is made. A key that is taken out leaves a key and a value that hold
nothing (`core_blank`: every word of them is 0), which nobody reads again; `core_rebuild` alone closes such gaps, and
takes smaller arrays when most of the places are gaps. A record that can hold others of its own kind would have
`put` call itself as deep as the tree goes, so there it only notes the record and where in the text it belongs, and one
loop with a list of its own on the heap writes them out, and stops at one that comes again inside itself, which it knows
by its place too (`nc_core_put_kin`, `core_walk`). Two things follow for whoever changes this:

- Nobody has seen the core's lines. A function of it that can stop the program takes the line of the call as one
  parameter more, which lowering adds, and a refusal inside one is told at the call that led there (`say_own_place`).
- The older words `get`, `count`, `slice` and `set`, and `==`, may be an instruction in one copy of a function
  and the core's in another. Such a call is marked (`nc_core_mark`), and lowering looks in the copy.

Which calls never come back is known only at the end, so there one is refused that is a value of a word which only gives an
answer (477, `nc_core_never_answers`).

The pieces of `print` and `concat` are typed one by one, and what each is in this copy, a text, a number or something
that the core writes, is noted in two masks (`nc_infer_pieces`; a decimal is in both). Text and numbers are one
instruction, so `print("n = ", n)` opens no core, and `print("hello")` takes no heap.

**Function values.** A user function named without brackets has a type of its own (`nc_func_kind_base + fn`, below
`nc_copy_kind_base`), with no children, width 1, zero heap references (`nc_type_refs`), and `nc_type_can == 0` so neither
the function nor a tuple holding it can be written out, compared or ordered. A higher-order function receives a `Copy`
per concrete function type it is handed, and calling a local or parameter of that type resolves directly to `fn`
(`nc_infer_user_call`), specializing polymorphic callees per call site; arrays and maps refuse function-holding items
before any container type is interned (`nc_infer_array`). After inference, `nc_type_erase_new` erases every function type
to `nc_type_int` (`emit_expr` pushes `0` for a top-level function's name), so lowering, metadata and the collector treat
the dummy word as a plain integer and never chase `0` as a heap address, even inside tuples beside heap strings and
arrays.

**Decimals.** A decimal is one word, its digits and a power of ten; `decimals.herb` says how, at its top. Lowering gives
`a + b` and `a < b` the instruction they have for ints, and the metadata scan makes `DECIMAL_SUM` of it when a side is a
decimal, with which sides are ints. `/` is always one but in `floor(a / b)`, whose division carries a mark, and the line
of the `floor` when that is not its own (`run_lines` makes it one of the running program, like all others): of two ints
that is the division of ints. To the collector a decimal is a number, whatever its word looks like (`nc_type_refs`), and
none of these instructions takes heap. The sums are one block of machine code in the fault block (`has_faultable` 6 and
7), and only in a program that has one. In `nc_emit_decimal_code` each run of bytes stands under the instructions it is,
by their names in Intel's notation; whoever changes one writes both, and then `nc_decimal_at`, which says where each
routine starts, and `nc_decimal_block_len`. The compiler's own source works on decimals in one place alone, for those of
constants (`decimal_work`), so `./build/forge reseed` says next to nothing of the block: `checks/decimals.cases` does.

**A byte of text** is an int, but for one use: as a piece it is refused (473). `decimal(n)` as a
piece has words of its own for one (492), so it is refused once the type of `n` is known (`nc_infer_needless`). Only a name can be known to hold one
(`nc_type_byte`, which no value has), and a call that a copy gives one (`Copy.byte`). A name that comes to hold a byte in
a loop's body holds one in the next pass, so the body is typed again, and a `while`'s condition, the one case where that is
needed. Which names those are is kept (`Infer.letters`): a loop inside another is typed again with it, and to find
them anew each time would double the work with every loop around it.

**The order of functions.** Inference meets the copies in an order of its own. They are numbered and emitted in call
order (`nc_in_call_order`): `main`, then the copies `main` calls in the order the calls stand, then what those call. That
order comes from the program alone, so a change to inference moves no byte of a program it types as before.

## How memory is handed back

A program that takes heap carries a collector, `stack/heap.herb`, ordinary Herbert that the compiler compiles behind the
program's own functions (`nc_heap_join`). An instruction that takes heap moves r14 up to at most r15. When there is no
room it calls the **doorway** (`nc_emit_heap_doorway`), which calls `heap_need`: a hole among what is free, or more of the
heap, or a collection first. Nothing moves and no value carries anything for it.

The heap state (`xmm15`) stores parameterized arena bounds (`heap_base`, `marks_base`, `seen_base`, `pins_base`,
`rows_base`, `flags`, `gc_count`, `live_granules`, `envp_ptr`, and `image_base`). On hosted Linux (`flags == 0`),
startup reserves 1.5 MiB of state/metadata and an initial 32 MiB heap arena via `MAP_FIXED_NOREPLACE`, then grows the
heap in place on demand up to 3.5 GiB (or `HERBERT_HEAP_BYTES`), reallocating bitmaps and unmapping old ones so live
pointers never move and initial `VmSize` stays small. On freestanding UEFI (`--target=uefi`, `flags == 1`), `efi_main`
initializes a 1 MiB zero-filled `.bss` early heap inside `.data` via `heap_init_physical`, and `heap_use_physical`
switches cleanly to a physical RAM arena discovered from the UEFI memory map with zero Linux syscalls. `heap_reach` and
`heap_reach_bytes` skip addresses outside `[heap_base, heap_base + cap_bytes)`, keeping static strings and
pre-switch boot objects immortal.

When `--target=uefi` is selected, `nc_core_parse` substitutes freestanding `core_chance` (`cpu_rdtsc()`) and
`core_stop_said` (COM1 `stderr_write` + `process_exit`), `nc_heap_join` supplies freestanding no-syscall heap growth
stubs, `op_push_str` and fault/root tables use RIP-relative / RVA-relative addressing (subtracting `state[71]`
`image_base` during stack walks), reachable Linux-only syscalls are refused (`ERR 499`), and `pe_uefi.herb` writes a
3-section page-aligned PE32+ image (`.text`, `.data`, `.reloc`) directly with no external linker or `objcopy`.

The first collection comes when 128 MiB have been **handed out**, and `heap_pace` says when the next does. What is
handed out is room, and input counts as well. A block of more than 32 KiB has a room of its own size; a smaller one
takes up to 1 MiB, for itself and those behind it, and what is left over at the end of that counts too: so a program
whose own texts and records come to a little less than 128 MiB may collect. One that never does pays 16 to 50 KB in its
file, the collector and the table below (86 for the compiler itself), the steps of 8 bytes in which everything is made,
and two tests each time `buffer_address` gives an address to keep (below). One that collects pays for each thing it
keeps, each time: the guide has the figures (Memory).

What the program can still reach is found from its **roots**, the words of the open functions' frames that refer to the
heap. The metadata scan knows the type of each word at each instruction, so it notes them at each place where a
collection can begin (`Roots`): an instruction that takes heap, or a call. A place is noted as the instruction finds the
stack, so what an instruction works on stays on the stack until it has its room. The emitter gives each place that can
lead to a collection a row in a table behind the program's texts, under the address that the call there comes back to
(`nc_heap_places`, `nc_heap_table`; the layout is at the top of `stack/heap.herb`).

For whoever changes this:

- **A new instruction that takes heap** joins `op_takes_heap` (`frontend_vm.herb`) and gets its room from
  `nc_emit_heap_alloc`. One that is not in the list has no place, and the compiler ends itself on the first program that
  uses it (`ERR 498`) rather than write one that loses what it holds. Which functions can lead to a collection is worked
  out from the places, so there is no second list.
- **A new slot for a value no name stands for** needs nothing more than the store that fills it: the scan types it as it
  types any other. A slot gets its first value at one place in the code; where two paths meet, the roots they share rest
  on that, and a second first value is `ERR 498` too. When its block ends it is no root any more (`op_forget`,
  `nc_roots_forget`). That is too long for a value that nobody can name again, so say which of two it is: no root at all,
  by the store's second operand, as what a `do` threw away and the tuple that a `let` of two names takes apart; or
  forgotten behind its use, as the addresses held for a call of Linux are.
- **An address is no root.** `buffer_address` straight in a call of `linux_syscall6` is good for the call: where a value
  behind it can collect, a slot of its own holds the bytes until the call has come back (`emit_syscall`, and the forget
  behind the call). Anywhere else it pins the bytes for the whole run (`heap_pin`), and so does growing a buffer whose
  address was given out: the old bytes stay where they were. The code looks at the pins itself before it calls
  `heap_pin`, so an address that is taken again costs two tests (`nc_emit_buffer_address`).
- **A word that refers to nothing is 0**, and the collector passes it over (`heap_reach`). Only `core_blank` makes one,
  for the place in a map that a key was taken out of.
- **Many values can hold one long text**, or parts of it, in any order. What lies in the stretch that was marked last is
  done with at once, and any other goes by way of rows of bits, one above the other, that say what is marked already
  (`heap_fill`): so each takes a few steps, however long the text is.
- **Input** is read into what was never handed out, so it never collects (`heap_rest`).
- **A program that ends out of memory** names the line that asked: the table has the line of each place, and `heap_line`
  goes up the frames to the first that is not in the core's own text (`nc_emit_heap_full`).
- `./build/forge stress` builds a compiler with `checks/heap_stress.herb` in place of `stack/heap_pace.herb`: its programs collect at
  every request while little is in use, and overwrite what they free. It is the check that finds a root left out. There no
  block leaves room for the next, so a second one, with `checks/heap_tight.herb`, holds what becomes of a room.

## Metadata stage contract

`nc_analyze_program(pool, prog, sig)` consumes emitted bytecode and the copies'
signatures (each one's parameter types, each one's result). `prog.0` holds
functions, `prog.1` strings and `prog.2` the main index. Each function carries
bytecode in field 4, NEW_ARRAY type metadata in field 5 and source-line metadata
in field 6; both metadata arrays must match the instruction count, and the code
must end in RET, or in the branch back of an endless loop. It returns `(error, metas, has_input, has_heap)`; on nonzero
error, the partial metadata is not valid emission input. Each successful
function has one `FunctionMeta` record, produced by `nc_build_one_meta`. Layout
is in flattened machine words, not source parameter counts. Types, bytecode
opcode numbers and function layouts are supplied by the preceding stages; the
following hosted emitter consumes the result.

The metadata walk advances through instruction positions in order. Each
successful instruction contributes exactly one entry to each of `tuple_meta`,
`call_meta` and `heap_meta`, including a default entry when that
opcode does not use that stream. Consumers index by instruction position.
A call or tuple operation must never shift later entries. Never rebuild an
instruction-count array merely to change one entry: that is work that grows with the
square of the function.

Control-flow edges go forward, but for a loop's unconditional branches back to
its top (its body's end and each `continue`): merging the state that arrives there
into the one recorded when the walk passed the top must leave the recorded one as it
was (the body's own locals are unknown there and stay so). Conditional branches
snapshot the operand stack and local types at their target; short-circuit branches
retain their boolean on the taken edge and pop it on the expression-evaluation edge.
At each instruction, merge only reachable predecessors. A local is definitely
initialized only if every reaching predecessor initializes it. Unconditional
BR and RET have no fallthrough; a returning arm cannot contaminate the types of
the continuing arm. The shared `stmt_ends_return` predicate recognizes `return`,
`break`, `continue`, an endless loop (`is_endless`) and exhaustive nested conditionals of
them: neither inference nor lowering looks at what follows one in its body. What follows
`process_exit` or a call that never comes back both do look at, and `drop_dead_code` takes
it out before the scan: a RET stands behind each of the two, and the scan gives it the
function's own result.

A `do f(x)` that is the last thing a function does is made a tail call after lowering, when
neither gives anything: `return_last_calls` puts a RET in the place of the store behind the
call, wherever nothing but the function's end follows.

Branch snapshots are separate from frame layout. Each local slot records its
stored types for layout even when its path returns before the final instruction;
that slot still needs storage. The existing supported rebinding rules keep its
flattened width stable: every `let` allocates a fresh slot, and so do a `for`'s names
and its hidden items, next and stop; scope exit never reuses a slot, and assignments
resolve a binding whose declaration dominates the store.
So a `for` keeps a little more on the stack than the same `while` (one function that calls
itself from inside the loop: 104 bytes a call against 88); measure the stack again after
converting a loop in a function that recurses.
Frame layout takes the last stored type under those invariants; any future slot
reuse must revisit layout width validation rather than assuming that remains
safe. The unknown type ID marks an uninitialized local; every value on the stack
has a whole type, but in a function that never comes back, whose own result is
unknown.
No per-instruction stack/local snapshot table is built:
states are saved on branch edges. This is a forward join pass, not a fixed-point
algorithm for backward branches, and does not eliminate the existing copying
cost when a local-type array is updated.

`nc_fail` says that the compiler broke a rule of its own and exits with status 1.
Nominal nonzero-status paths must likewise stop before appending or consuming
failed metadata; partial arrays have no successful-layout contract. Do not
backfill them or emit an image after an error. Changes to tuple,
call or heap layouts need nontrivial controls in those categories, exact compiler
status/stream checks, emitted-byte comparisons where bytes should stay fixed,
and realistic resource measurements. A successful scalar example alone does
not qualify these interfaces.

The fields of a successful function's `FunctionMeta` record, in layout order, are:

| Field | Meaning |
| --- | --- |
| `pwords`, `ret`, `retw` | Flattened parameter words, return type, return words |
| `bases`, `widths`, `local_words` | Local bases, local widths, total local words |
| `sret_word`, `scratch_base`, `max_sret` | Hidden return-pointer slot, call-result scratch base, maximum result scratch words |
| `roots` | What the collector must know: the places where a collection can begin, and the roots at each (How memory is handed back) |
| `tuple_meta` | Per-instruction tuple metadata |
| `call_meta` | Per-instruction call metadata |
| `max_stack` | Maximum operand-stack words |
| `input_kind` | Input kind: 0 none, 1 clogger, 2 stdin_read |
| `heap_meta` | Per-instruction heap metadata |
| `has_heap` | Heap-use flag |

Dense stream indices are bytecode instruction positions, never source-token or
machine-code byte offsets. Tuple entries are `(wholeTupleWords, selectedStartWord,
selectedWords)` with default `(0 - 1, 0 - 1, 0 - 1)` (each word is all 64 bits set). Call entries are `(argWords, retWords,
kind)`, where kind 0/1 means scalar/hidden-return-pointer call and 2/3 the respective
tail-call forms; their default is zero. A program's call of a word of the core is
never one of the last two: such a word may end the program for want of memory, and
the line of the call stands in the table for this function's frame alone. Heap
entries are `(kind, elemWords, elemType)`, with kinds 1 array creation, 2 get, 3 add
and 4 buffer creation;
buffer creation is `(4,0,0)` and the default is zero. There is no later patching.
Stream construction is linear in instruction count; tail-call checking precomputes per-function `branch_targets: array(bool)`
once per function in `nc_build_one_meta` so `nc_is_tail_call` checks branch targets in O(1).

A source map is not proof that another maintainer can repair a stage, and a
successful narrow repair does not establish understanding of the whole compiler
or stack.
