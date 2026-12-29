# Verifying Herbert

From the root of a fresh Linux x86-64 checkout, check the seed and build Forge once.

```sh
(cd bootstrap/seed && sha256sum -c gen1.seed.sha256) && cp bootstrap/seed/gen1.seed build-boot && chmod +x build-boot && ./build-boot < tools/forge_boot.herb > /dev/null && chmod +x a.out && mv a.out forge && ./forge all
```

Then run `./build/forge verify-local`. After `./build/forge clean`, run `./forge all` to restore the tool.
[Building Herbert](docs/BUILDING.md) explains the two executables and the settings.

A claim about Herbert counts when a run shows it, and each command proves only what it runs. `./build/forge verify-local` runs
every check below but `./build/forge stress`; CI runs them all, `./build/forge stress` beside the others. Each check is a Herbert program
the committed seed builds, and **the comment at the top of its source says what it holds and how**; the cases say it in
their names:
`grep -a '^case ' checks/language.cases` (`-a`, since the files hold raw bytes). This page says which to run, and what
none of them would notice.

| Command | Holds | Source |
| --- | --- | --- |
| `./build/forge check` | every tracked file that is not `.herb` is in `BOOTSTRAP-ALLOWLIST`, and the reverse; the assembled compiler source is exactly its stage files | `checks/scans.herb`, `tools/forge.herb` |
| `./build/forge answers` | the compiler rebuilds the seed byte for byte; every case, a program with its right answer or its exact refusal | `checks/run.herb` |
| `./build/forge stress` | the cases again, by two compilers whose own runs and whose programs overwrite what they free: one collects at every request for memory while little is in use; the other, over the files that make most, fills rooms as any program does. What the collector gives up too early. No part of `./build/forge verify-local`, for it takes a quarter of an hour; `./build/forge stress-part`, a minute, is, over `checks/memory.cases` and `checks/functions.cases` | `checks/heap_stress.herb`, `checks/heap_tight.herb`, `tools/forge.herb` |
| `./build/forge cli` | how the compiler reads its source, publishes `a.out` and fails; its memory on a few large shapes; the order of a program's functions; that the runner finds a compiler that misbehaves and guards each case's files, descriptors and stack; that `./build/forge program` builds the everyday library's first program, which names your own file and its line when it stops | `checks/cli.herb` |
| `./build/forge command` | the `herbert` command: what it gives a program, what it says of each thing that is wrong, that it writes over nothing but a program of its own, also when something appears there meanwhile, and leaves nothing behind when the disk, Linux or the compiler fails it; that every example builds by its name alone, and that the compiler knows the files of the library. Also `./build/forge install` (including `walker`), `./build/forge uninstall` and the builds, evidence and refusals of [`./build/forge program`](docs/BUILDING.md) in a temporary checkout and linked worktree | `checks/herbert.herb` |
| `./build/forge walker` | [Walker](docs/WALKER.md) (`.walk`), the first sister language, and [Wireboard](examples/wireboard.md): first proves `walker-check --plant-c01` exits RED on the planted branch-reassignment fault, then holds `let`/`var` invariance, match-subject locking, flat and recursive sum types, exhaustive `match` and `when` guards, `|>` pipelines, `check ... else`, first-class function values, multi-file `.walk` and `.herb` modules, Stage-2 `.walk` line remapping, seed SHA-256 verification, the programs in `examples/walker/`, installed `bin/walker` execution, and Wireboard's CLI `--summary`, `880x540` `--card` PNG export, and headless `Xvfb` X11 window drawing, resize, filtering, show pinning, clipboard copy and live reload | `checks/walker.herb`, `checks/wireboard.herb`, `tools/walker.herb` |
| `./build/forge shotbox-check` | [Shotbox](examples/shotbox.md) pack validation, safe-title boundaries, PNG pixels, PCM samples, batch manifest and byte comparisons, desk layouts and control handlers. On a private Xvfb display it compares window pixels with an offscreen proof, resizes and sends input. The live part reports a skip if Xvfb cannot start. | `checks/shotbox.herb`, `checks/shotbox_controls.walk`, X11 helpers from `checks/wireboard.herb` |
| `./build/forge tae-v-check` | [TAE V](examples/tae_v.md) CLI (`--help`, `demo-reel`, `info`, `frame`), AVI/FLAC/WAV/JPEG/PNG loading, companion `cover.jpg` rendering, offscreen 1040x660 and 720x460 UI proofs, malformed-file refusals, pure-Walker transport/loop/control unit checks, and live headless Xvfb playback, pause, frame step, scrub, A/B loop, volume/mute, track switch, 760x480 resize, PNG snapshot and clean exit | `checks/tae_v.herb`, `checks/tae_v_logic.walk`, X11 helpers from `checks/wireboard.herb` |
| `./build/forge audio` | `lib/audio.herb` PulseAudio native protocol v35 client against a private pure-Herbert stand-in `AF_UNIX` server in `$TMPDIR`: parameter validation, cookie/socket discovery, auth, stream open/cork/flush/volume/mute/drain/close, hardware-synced playback position, mid-stream disconnect handling and `audio.play` without touching live speakers | `checks/audio.herb` |
| `./build/forge machine` | Stage 3 ([docs/MACHINE.md](docs/MACHINE.md)): compiles `machine/kernel.herb` with `herbert build --target=uefi` to PE32+ `BOOTX64.EFI`, emits a pure-Herbert GPT + FAT32 ESP disk image (`tools/fat_esp.herb`), verifies MBR/GPT CRCs/FAT32/payload, boots headlessly in `/usr/bin/qemu-system-x86_64` + OVMF with QMP over `AF_UNIX`, verifies all seven UEFI-to-bare-metal milestones through `ExitBootServices` and physical GC init, injects hardware PS/2 keystrokes via QMP `send-key` (`gc`, advancing `ticks`, `mem`, `echo stage3`), parses QMP `screendump` P6 PPM across banner/panel/console regions, verifies clean ACPI `poweroff` and exact-PID reaping, and runs planted-fault self-checks | `checks/machine.herb`, `tools/fat_esp.herb` |
| `./build/forge notes-events` | Notes without a display. Queued keys, clicks, scrolling and resize events, the drawing requests for selections and the scroll bar, and the files and recovery copies each tab writes | `checks/notes_events.herb` |
| `./build/forge hands` | Runs `notes-events`, then Notes, Rundown, Scope, Maze and First steps on a hidden display, keys pressed for real. The bytes on disk, Notes' tabs, Find selection and changing lines, Scope's rows and light, movement in First steps, and no crash, hang or leak | `checks/hands.herb` |
| `./build/forge seeds` | the seed maker replaces the seed only when it may, and leaves it alone otherwise | `checks/seeds.herb` |
| `./build/forge helper` | Scope's helper answers only whom it should, never stalls, grows or dies | `checks/helper.herb` |
| `./build/forge syscalls` | how `fwriter` handles short transfers, interruptions, a name taken once and a failed close, when both libraries sync a save, and which calls Scope's helper makes on each socket | `checks/syscalls.herb` |
| `./build/forge unicode` | the Unicode table generator, its refusals and the grapheme test reader on small local examples, and the committed table's pins, license and ranges | `checks/unicode.herb` |
| `./build/forge player` | the everyday programs' command lines; snake, countdown and prompter used at a terminal, and the terminal left as it was, with nothing running behind; the sizes Scope shows, however large. Chat from a browser and a terminal on loopback, including refusals, a restart and a full room | `checks/player.herb` |
| `./build/forge learn` | every named file, command, answer, refusal, conversation and drawn page in [docs/LEARN.md](docs/LEARN.md), in order, on a terminal and a hidden display of its own | `checks/learn.herb` |

## Which to run

- **A program or a library:** `./build/forge answers`, and the checks whose programs are built from it (the lists in `recipe` in
  `tools/forge.herb`, each of which names every file that a `use` line leads to: the compiler refuses one that does not). `lib/linux.herb` and `lib/text.herb` are in nearly all: run `./build/forge verify-local`.
- For **grapheme boundaries and their table**, run `./build/forge unicode` offline. With the official data, also [rebuild and
  compare the table and run every case in GraphemeBreakTest.txt](docs/UNICODE.md#the-tables).
- **The language or the compiler:** the cases first, then the change ([docs/COMPILER.md](docs/COMPILER.md)), then
  `./build/forge reseed`, `./build/forge verify-local` and `./build/forge stress`. To try a compiler before that: `./build/forge answers
  COMPILER=/absolute/path`, and `./build/forge cli` the same way. Once the compiler's source has changed, the rebuild case fails
  until the reseed.
- **The collector** (`stack/heap.herb`, `stack/heap_pace.herb`), too, needs `./build/forge stress`, a quarter of an hour, and up
  to twice that on a busy computer. A program that passes `./build/forge answers` collects only once 128 MiB have been handed
  out, so a value lost to it can stay unseen: a new instruction that takes memory, or a value that no name holds, above
  all. `./build/forge stress-part` (a minute, in `./build/forge verify-local`) finds most of what it finds, not all.
- **A compiler change that should leave other programs alone:** also `SAME`, below.
- **A file that is not `.herb`, added, renamed or removed:** its allowlist row in the same commit, and `./build/forge check`.
- **A file of `lib/` added, renamed or removed:** its name in `say_library` (`stack/compiler/explain.herb`), from which the
  compiler says what to `use`, with a reseed; `./build/forge command` holds that list to the folder, and `say_pages` to the tables in `lib/README.md`.

Pass `COMPILER`, `SAME` and `TMPDIR` in the environment or as `NAME=value` arguments. To run a subset of
the answer cases, use, for example, `./build/forge answers ANSWERS="checks/first.cases checks/loops.cases"`.
That checks only the named files. The compiler and case paths may be absolute or relative to the checkout.

## SAME: two compilers, the same bytes

`./build/forge answers COMPILER=/absolute/new SAME=/absolute/old` compiles every case that is not refused with both, and fails
one whose programs are not the same bytes, or that the second does not build. The committed seed may be named as the
old. **The last line counts the programs compared and those that differed; a run without that line did not compare.**
`./build/forge reseed` cannot show this: it sees only the machine code the compiler's own program uses. Not compared: refusals,
and the second's marker, words and memory. A compiler from before programs were made of files refuses most cases with
`libs`, for the `use` lines in `lib/`: compare such a one on the cases of a commit before them. A second compiler that copies the
first's program, which lies in the same folder, passes: this finds mistakes, not malice.

## A new case

- Write it before the code it holds, its answer from [the language guide](docs/LANGUAGE.md) or the library's
  documented contract, **never from what the compiler gives**.
- The format is at the top of `checks/run.herb`. Basics and example programs go in `first`, the language in `language`,
  `loops`, `types`, `numbers`, `decimals`, `nothing`, `functions`, `words` (arrays, maps, order, `print`), `parts` (constants, and
  programs made of several files), and `memory` (what the collector keeps and hands out again; a case that takes more
  than some 5 seconds under `./build/forge stress` in `memory_long`), what a refusal says in `messages`, `lib/` in `libraries`,
  the older interpreters in `stack/` and the compiler's lexer in `fragments`, failures the runner must find in `planted`.
  Each file ends with its count of cases, without which the runner stops.
- The words of a refusal may be copied from the compiler; then read them as the person who made that mistake would. The
  runner holds the line shown under them to the source, so a case has the words alone, or the whole refusal where the
  place of the mark matters. Words that name no line start `program: `, or the runner fails them.
- Show that it fails, on a one-line fault planted in the code it holds.
- Give the runner a scratch folder of its own. It empties that folder before each case, including the first.
  A second compile with `--same` belongs to the same case. Each compiler and program gets only standard input,
  output and error, even when the runner started with one closed or with other files open.
- A program whose answer depends on where in the heap things lie, the distance of two addresses, a heap that is full
  or the time it takes, says so in a last line, `exact WHAT`: `./build/forge stress` leaves it out.
- A `memory` ceiling counts what the runner itself holds, about 16 MiB more for each file read before it, so put one
  only in the first file.
- A new file of cases joins `cases` in `tools/forge.herb`. A new check is written in Herbert, no Python or shell, carries
  planted failures that pass only on exactly the finding they plant (all but `./build/forge helper` do), and joins
  `verify-local` and CI.

## Reading a result

One `FAIL` line for each thing that did not give its answer, then the count. A check's own status is 0 when all
passed, 1 when something failed, and 2, with a line on standard error, when it could not do its work (never a pass).
Forge reports a failed check and exits with status 2. The answer runner leaves its work folder on failure. A passing run
removes its folder, named `herbert-` and the check, under `$TMPDIR` or `/tmp`; a failing one leaves it and says where.
Only the last case run by `./build/forge answers` leaves its source and output there. Only the Chat part of `./build/forge player` uses a folder.
`./build/forge stress` works in `build/stress`, and `./build/forge stress-part` in `build/stress-part`; both stay until `./build/forge clean`,
passed or not.

## What the checks need

- Linux on x86-64, Git and coreutils (`./build/forge command` and `./build/forge learn` start `/usr/bin/env`).
  `./build/forge hands`, `./build/forge learn`, `./build/forge walker`, `./build/forge shotbox-check` and `./build/forge tae-v-check` also need `/usr/bin/Xvfb`. `./build/forge machine` needs `/usr/bin/qemu-system-x86_64` and OVMF firmware (`/usr/share/OVMF/OVMF_CODE_4M.fd` + `OVMF_VARS_4M.fd`, or `/usr/share/ovmf/OVMF.fd`). Emulated x86-64 may be
  too slow for the time limits.
- A user who is not the administrator: some files must refuse. Umask 022, 002 or 077.
- `$TMPDIR`, if set, absolute and without a line break, on a file system that keeps ACLs and allows a position past 8
  GiB. `/proc`, `/dev/full`, `/dev/ptmx`, inotify and seccomp filters.
- `./build/forge syscalls` needs `ptrace` of a child that asks for it (`PTRACE_TRACEME`), and a file system under
  `$TMPDIR` that lets it create and link an unnamed file (`O_TMPFILE`). It also makes Linux refuse that open once
  to exercise the other way of saving. A container that blocks tracing cannot run this check.
- A hard stack limit of at least 8 MiB for the stack cases. The runner gives each compiler and program an 8 MiB
  soft limit, even on a computer that usually gives it more, or the hard limit if lower. Linux must support
  closing a range of descriptors at exec (`close_range` with `CLOSE_RANGE_CLOEXEC`).
- No hard core limit of 0: every program is started with a core limit of one byte, so that a crash goes to no crash
  reporter (0 still sends it), and a plain `ulimit -c 0` makes that impossible.
- Free ports from 47700 to 47899 and a high port on 127.88.0.9 for Chat. All connections stay on this computer.
- Private namespaces, for a seed or checksum that cannot be put in place. Ubuntu forbids them by default
  (`kernel.apparmor_restrict_unprivileged_userns` at 1): `./build/forge seeds` then says in one line that this is not checked,
  and passes. CI allows them, so there only CI shows it.

An indexer that opens files under `$TMPDIR` meanwhile makes `./build/forge seeds` fail on a good tree.

## What nothing here would notice

- **`fwriter`, the code that writes `a.out`:** damage to the registers it must give back (rbx, r12, r13) that leaves
  the caller's answer intact. `./build/forge syscalls` checks that answer, the bytes published, creation with `O_CREAT | O_EXCL`
  and mode 0644, sync before close and rename, and one close each of the temporary and the folder. It does not
  check every other flag or how hard a name is to guess.
- **A fault in the language's own `==`:** `./build/forge check`, `cli`, `seeds`, `syscalls` and `player` compare with it, so they see no
  better than the seed that built them. The runner has a loop of its own, and its cases hold `==` on long strings.
- **How it looks.** `./build/forge hands` reads pixels in parts of three windows. Look at the whole layout, the words
  themselves and where a click puts the cursor. Look too at Maze and Rundown, snake's colours and board and
  countdown's figures in a terminal.
- **How wide a terminal draws a letter:** the cases hold `text.width` to Unicode's own tables, and no terminal.
- **Saving:** a disk that is really full; whether a save reaches the disk before a power cut; in Notes, the first
  fsync of a recovery copy failing or slow; in the everyday library, a file that belongs to somebody else, rights
  changed by another program in the middle of a save, how large a file fits, a thing renamed to another disk or on a
  network disk (both are played by a call that fails), a second program taking the new name in that instant.
- **Reading, in the everyday library:** a file that goes away while a tree is walked; that a wait for input ends as
  soon as some comes.
- **Notes' clipboard:** its request counting at the exact 16-bit edges, refusals read only after 65,536 requests, a
  paste whose question the display itself holds back.
- **Scope:** its real helper, and malformed one-line replies (cases hold the verdicts).
- **Scope's helper:** refusals beyond the counts, bad address and ports `./build/forge syscalls` tries. It watches the
  flags of each accept and send in `--test` mode and checks that no socket is read, even when clients send
  bytes first. It makes the first `accept4` return `EINTR`. It does not try every way a connection can break.
- **Snake:** its speeds, WASD, a window made narrower, a full board.
- **The terminal's window, in `lib/terminal.herb`:** a program started in the background, one asked to halt while it does
  not wait for a key, a terminal that goes away, or that takes more than 20 ms to read what gives the window back while
  Ctrl-C is pressed again, how a terminal shows the cursor in a typed line behind a letter that takes two columns, a long
  paste drawn many times while it still comes (that costs time alone). How it looks. (The screens the checks keep know the
  codes this library writes, and fail a program that writes another.)
- **The clock:** that a wait goes on after the program is halted (Linux sees to it), a clock set by hand, the computer's
  own zone files beyond the one a case makes.
- **The seed maker:** a write or a sync failing while the new seed goes in; a run cut off between its two renames; one
  of its three files made a pipe or a folder during the run, or growing, or too large; a compile past its time limit;
  its own input or output closed; the runner stopped with it; two reads through one opening; its writes meeting a file
  already there; a checksum wrong in its last byte alone; a refusal said twice; a change after its last look, which is
  why it wants to be the only writer.
- **The compiler:** where on its line the mark under a refusal stands, but for the cases that hold the mark; its ERR
  439 guards but for a missing array type (`metadata.herb`); that a refusal which says the compiler broke a rule of its
  own names a line, and which of them name its file too (`nc_fail_at` does, `nc_fail` does not); the line a fault names in
  a call written over several lines, but for `floor(a / b)` of decimals; on the `ast-dump` route, line numbers and the
  middle of a large tree. The older lexer's probe has no shift, the older emitter's no slice, unconditional jump or
  string escape. That a `concat` past 4 GiB with a number in it is out of memory, and not a crash.
- **The collector:** how long one pause lasts, or any other time or size that the guide gives (Memory), and a program
  that runs for days. `./build/forge stress` holds what is kept; cases hold that what is dropped stays below 256 MiB, and six of
  `./build/forge answers` that many cuts of long texts, one text of gigabytes, many blocks in one large hole, and an address taken
  again and again do not hold a program up.
- **The words for arrays, maps and order:** how long a map (but for one whose keys differ only in their highest bits, one
  that lost nearly all its keys, and one that was large and stays small), a sort or a compile with them takes, and, but
  for one map that keeps its size and one that lost nearly all its keys, the heap they use. How long `find` and `has`
  take in a text. That a `print` of many pieces goes out in one write. What `stop` calls a program that lies in the root
  folder.
- **Decimals:** how long a sum takes, and a wrong answer that only numbers of a kind no case has would show. 598 slips
  of one instruction or one number were planted in the block of machine code, and the cases see 549. Of the other 49, 48
  changed no answer in 60,000 random sums, quotients, roundings and texts each, and one reads past a table, where it
  hangs on what lies there. When the block was made, 26 million sums and the rest were held to another language's
  decimals; no check here does that again.
- **Numbers below zero in the older interpreters** (`stack/`) but for klondike, whose case holds how it compares and prints
  them: the evaluator and the bytecode machine print them the same way, but only ever run the probe inside them. The two
  suke programs nothing builds: the compiler refuses them (ERR 404).
- **The runner:** a program wrong in its first byte, or the marker `1`, taken for good. A program starts with signals
  ignored or not as the runner was.
- **`lib/fault.herb`** fails every call it names alike. Whether it stops the 32-bit way of calling Linux is not
  checked. A call made slow, or one interruption or short transfer outside the paths watched by `./build/forge syscalls`,
  can still go unseen. That check cuts short `fwriter`'s random reads and writes and the writes of `files.save`
  and `file_io.save`. It sees the file sync before publication in both saves, and the folder sync afterwards in
  `file_io.save`.
- `folder.delete` stopping at a mount, the word counter's message for input it cannot read, and `./build/forge reseed` on the
  real checkout.
- **The `herbert` command:** what it leaves when it is itself stopped half way; a disk that is really full, or knows no
  exchange of two files (limits, and calls that Linux is told to fail, stand for these); somebody who puts a second file
  in the program's place while the first is looked at; the name that Linux shows for a program it started.
- Any program for longer than a check runs, and the compiler on arbitrary programs.
- The seed's origin: reproducing it shows consistency, not independence ([the seed guide](bootstrap/seed/README.md)).

## CI

`.github/workflows/check.yml` runs all of `verify-local` on every push and pull request, a step for each check, so the
job page shows how long each takes; and `./build/forge stress` in a job of its own beside it. It logs the versions it used, and
keeps what a failed check leaves for a while as `hosted-application-evidence`, and what a failed `./build/forge stress` leaves as
`stress-evidence`.
