# Working on the compiler

The production compiler is Herbert source compiled by the committed Linux/x86-64
seed. The source is maintained as ordered stage files under `stack/compiler/`;
`stack/native_compile_fragment.herb` is the tracked assembled artifact consumed
by the existing self-hosting, native and historical gates. This is explicit
source composition, not a module system or a new bootstrap path.

| Source unit | Responsibility |
| --- | --- |
| `frontend_vm.herb` | Shared lexer/parser, diagnostic support, VM and AST/bytecode machinery |
| `types_and_inference.herb` | Native diagnostics, types, signatures and inference |
| `metadata.herb` | Bytecode validation, typed stack analysis and per-instruction metadata |
| `hosted_emitter.herb` | Hosted instruction layout, native runtime and ELF emission |
| `routes.herb` | Top-level dispatch (`nc_drive`): the `ast-dump` route, the refusal of any other `-- emit:` route by name (ERR 443), and the hosted compile |
| `driver.herb` | `main`: reads stdin and calls `nc_drive` |

The order is declared once by `COMPILER_SOURCES` in the Makefile. Concatenation
adds no separators, banners or rewritten newlines. The initial split reproduces
the prior complete source exactly. This matters: compiler source locations can
be embedded in emitted diagnostic paths, so even moving unchanged code can
change a seed. Stage files need not compile independently and share function
names through the assembled program. Some stages remain large; this establishes
maintainable boundaries without claiming that the whole compiler is modular.

## Editing and qualification

Edit the appropriate stage file, then run `make compiler-source` to refresh the
assembled source. `make compiler-source-check` rejects any mismatch; `make check`
includes it. Membership checking also rejects missing, duplicate or unlisted
`.herb` stage files and symlinks within the stage directory; declared units must
be regular non-symlink files. Checks never silently regenerate the artifact and hide a stale or
manually edited copy. `compiler-source` retains the previous assembled file in a fresh
`stack/.compiler-source.*` directory when it changes that file, and reports the
path. Inspect both sets of edits before rebuilding; this preserves a mistaken
direct edit for recovery. Failed composition candidates are retained and named.
The seed remains independently pinned by its checksum. `make check` checks
composition, and so does the aggregate `make verify-local`.

For a real compiler change, follow `VERIFYING.md`: qualify behavior and faults,
run `make reseed` (which proves the self-hosting fixpoint and gives every
case of `make answers`), then `make verify-local`; `make cli` holds the
compiler's peak memory, time and stack on eleven shapes it was once too greedy on. When a change should leave
the programs that do not use it byte for byte as they were, show that with
`make answers COMPILER=/absolute/new SAME=/absolute/old` (the committed seed may
be named as the old): its last line counts the programs both compilers built
and those that differed. `make reseed` cannot show this: its fixpoint holds
only the machine code the compiler's own program is made of, so emitter code
written only for other programs (a rewrite of the emitter's bytes included) is
held by this comparison and by what the cases' programs do. Expected output changes
require independently justified expectations: a case's answer is written from
the guide, never regenerated from the compiler being checked.

`make reseed` runs the seed maker, the Herbert program `tools/reseed.herb`, which
the committed seed builds. It checks the seed against its checksum before running
it, has the seed compile the source and the new compiler compile it again,
requires both compiles to end cleanly (status 0, the `0` marker, nothing on
standard error, a Linux x86-64 program) and to give the same bytes, the new
compiler's within 128 MiB, and holds a changed compiler to every case of
`make answers` outside `checks/rebuild.cases` (whose one case, building the
committed seed, a new compiler cannot pass) before it replaces anything. It refuses when the seed,
its checksum or the source changed while it ran; after a refusal it keeps its
work folder and says where it is. The seed and its checksum are replaced one
after the other; a run cut off between the two leaves a mismatch every build
detects, with the new checksum in `bootstrap/seed/.reseed.new-*` and the old pair
in the work folder. Use one writer. This does not replace `make verify-local` or
establish independent seed provenance. `make seeds` checks the seed maker itself
([VERIFYING.md](../VERIFYING.md)). The steps are set out at the top of
`tools/reseed.herb`.

## How types are found

`nc_verify_ast` types the parsed program (`types_and_inference.herb`, the part marked INFERENCE). A function is compiled
once for each list of parameter types it is called with, a `Copy` each time. `nc_infer_visit` walks one copy's
statements in order, starting with `main`. A statement that is the first to call a copy has it visited there and then,
and is typed again (`nc_infer_own_stmt`), so what a call gives back is mostly known where it is needed.

**A type comes only from what makes a value**: a literal, `new_array`, a record, a builtin, a parameter, or what a
function gives back. A use only checks: `x + 1` wants an int, and says nothing about `x`. One thing alone can be
missing, what a function gives back, until a `return` of it has been typed. Until then a call of it is **unknown** (type
0), and so are a part taken from it and a tuple that holds it. An unknown type passes every check and decides nothing.

```herbert
func pick(n):
    if n > 0: return pick(n - 1) end
    return "news"
end
```

The first `return` is unknown and says nothing; the second says that `pick` gives a string. The copies that waited for
that are visited once more, to check what they made of it. **Once known, a type never changes.** So two known types that
disagree are a mistake in the program, refused where they meet, and the work ends: only a result that has become known
brings a visit.

A path ends at a `return`, `break` or `continue`, and at a call that waits, for its result or for an argument's type
(`cx.ended`, and `cx.dead` for the path that led to an arm or a loop's body). A later visit may find it going on, with a
type nobody knew of. So after an `if` that no path is known to come out of, nothing is said of any local
(`nc_infer_join`), and a `return`, `break` or call that no path is known to come to counts for nothing
(`nc_infer_reached`).

What is still unknown at the end waits for a call that never comes back (or reads an array that is always empty,
`nc_func_traps`): the value is never made, and `drop_dead_code` takes out the code that would use it. Which instruction
`==` is, the metadata scan decides from the types on its own stack, which the code itself makes.

**The order of functions.** Inference meets the copies in an order of its own. They are numbered and emitted in call
order (`nc_in_call_order`): `main`, then the copies `main` calls in the order the calls stand, then what those call. That
order comes from the program alone, so a change to inference moves no byte of a program it types as before.

## Metadata stage contract

`nc_analyze_program(pool, prog, sig)` consumes emitted bytecode and the copies'
signatures (each one's parameter types, each one's result). `prog.0` holds
functions, `prog.1` strings and `prog.2` the main index. Each function carries
bytecode in field 4, NEW_ARRAY type metadata in field 5 and source-line metadata
in field 6; both metadata arrays must match the instruction count, and the code
must end in RET. It returns `(error, metas, has_input, has_heap)`; on nonzero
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
instruction-count array merely to change one entry: the runtime's bump allocator
keeps every discarded copy for the compiler process's lifetime.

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
`break`, `continue` and exhaustive nested conditionals of them: neither inference
nor lowering looks at what follows one in its body. What follows a call that never
comes back both do look at, and `drop_dead_code` takes it out before the scan.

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

The live `nc_fail` emits a diagnostic and exits the process with status 1.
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
| `stacks` | Legacy empty stack array (not a per-instruction snapshot stream) |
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
tail-call forms; their default is zero. Heap entries are `(kind, elemWords,
elemType)`, with kinds 1 array creation, 2 get, 3 add and 4 buffer creation;
buffer creation is `(4,0,0)` and the default is zero. There is no later patching.
Stream construction is linear in instruction count. The pre-existing tail-call
check separately scans the function body for each candidate; this does not claim
linear complexity for the full pass or compiler, or control-flow fixed-point
verification.

A source map is not proof that another maintainer can repair a stage, and a
successful narrow repair does not establish understanding of the whole compiler
or stack.
