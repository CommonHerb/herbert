# Herbert

New to programming? [Learn Herbert](docs/LEARN.md) takes you from your first line to a working TV timing sheet.

Herbert is a programming language that is fully its own. Its compiler is written in Herbert, rebuilds itself byte for
byte from the committed seed (`bootstrap/seed/gen1.seed`), and writes both standalone x86-64 Linux ELF programs and
freestanding x86-64 UEFI PE32+ images by itself, with no assembler, linker, C library or foreign runtime. It is built to
make programs that get used—and now boots its own 64-bit bare-metal kernel (`machine/`, [docs/MACHINE.md](docs/MACHINE.md)).
[ROADMAP.md](ROADMAP.md) has the long plan: first a language worth choosing, then the language things get built in,
then its own operating system. The earlier 2026 operating-system experiments are separate and kept at git tag
`os-experiments-2026-11-09`.

## A first program

On Linux/x86-64, put this in `hello.herb`:

```herbert
func main():
    let days = ["Monday": 8, "Tuesday": 6]
    do set(days, "Wednesday", 9)
    for day, hours in days: do print(day, ": ", hours, " hours") end
    do print("longest first: ", falling(values(days)))
end
```

In a fresh checkout, open a terminal in the folder that holds this page. Paste this line once to check the
compiler and build Forge, Herbert's own build tool.

```sh
(cd bootstrap/seed && sha256sum -c gen1.seed.sha256) && cp bootstrap/seed/gen1.seed build-boot && chmod +x build-boot && ./build-boot < tools/forge_boot.herb > /dev/null && chmod +x a.out && mv a.out forge && ./forge all
```

Run `./build/forge install` there. Follow its advice if it mentions `PATH`. Then, in the folder where you saved the file, type

```sh
herbert run hello.herb
```

It prints:

```text
Monday: 8 hours
Tuesday: 6 hours
Wednesday: 9 hours
longest first: [9, 8, 6]
```

`herbert build hello.herb` makes a program of it that stays, `hello`, and `herbert check hello.herb` only looks for
mistakes. `./build/forge install` puts the command in `~/.local/bin`; without it, `./build/forge herbert` makes `./build/herbert`, which does
the same. [docs/BUILDING.md](docs/BUILDING.md) has the rest of it, and [the language guide](docs/LANGUAGE.md) starts with
programs like this one. A program may be made of several files, and use those in `lib/`
([lib/README.md](lib/README.md)): for a small tool of your own start with
[the everyday library](lib/README.md#the-everyday-library): files, arguments and options, text, spreadsheets, dates and times,
JSON, the terminal's window and chance.

## Walker, the first sister language

[Walker](docs/WALKER.md) (`.walk`) is Herbert's first sister language: a front end written in Herbert (`tools/walker.herb`)
that lowers `.walk` files to Herbert and compiles them through Herbert's one compiler to standalone Linux x86-64 programs.
It shares every Herbert type and `lib/*.herb` unit, and adds tagged sum types (`type`), exhaustive `match` with `when`
guards, immutable `let` alongside mutable `var`, `= expr` and `= match` functions, `|>` pipelines, and `check ... else`
guards. `./build/forge install` installs `walker` right beside `herbert` (and `./build/forge walker` builds `./build/walker`
and `./build/wireboard` and runs their check suites); [examples/walker.md](examples/walker.md) walks through six `.walk`
programs in `examples/walker/`, and [Wireboard](examples/wireboard.md) (`examples/wireboard/*.walk`) is a full desktop and
terminal newsroom wire desk written in Walker.

## The programs here

```sh
./build/forge notes && ./build/notes ~/my-notes.txt
./build/forge rundown && ./build/rundown
./build/forge wireboard && ./build/wireboard
./build/forge shotbox && ./build/shotbox list examples/shotbox/sample_pack.json
./build/forge tae-v && ./build/tae-v
./build/forge maze && ./build/maze
./build/forge first-steps && ./build/first-steps
./build/forge scope && ./build/scope
```

- [Notes](examples/notes.md) edits UTF-8 files up to 4 MiB each in tabs. It has selection, the desktop clipboard,
  undo, Find, Go to line, careful saves and crash-recovery copies. Keep your notes outside this checkout. Notes writes
  its recovery and rescue copies beside the file it opens (`.herbert-notes-*/`, `herbert-rescue-*.txt`); the
  repository ignores those names in case you do not.
- [Rundown](examples/rundown.md) lets a news producer plan a show, time the scripts, rehearse and take each row on air.
- [Wireboard](examples/wireboard.md) is a newsroom wire and winter-storm desk written in [Walker](docs/WALKER.md): it reads
  RSS, Atom and JSON feeds (or opens its built-in ten-story storm desk offline), filters by category or `/` search, stars
  stories for the show, copies rundown slugs to the X11 clipboard, and prints terminal `--summary` tables or `--card` PNG
  wire cards.
- [Shotbox](examples/shotbox.md) turns a graphics rundown into numbered PNG stills, optional WAV cues and a JSON
  manifest. Preview lower thirds, breaking banners, tickers and slates in the Walker desktop or export them headlessly.
- [TAE V](examples/tae_v.md) is a sovereign desktop and CLI audio/video media player written in [Walker](docs/WALKER.md).
  It plays AVI (Motion JPEG / RGB with PCM or MP3 audio), MP3, FLAC, WAV, PNG and JPEG using pure-Herbert codecs and
  PulseAudio/PipeWire native protocol v35 audio, with a live waveform, 24-band spectrum and dual VU audio console,
  A/B looping, frame stepping, PNG snapshots and a built-in broadcast demo reel.
- [Maze](examples/maze.md) is a small game played on an editable text map.
- [First steps](examples/first_steps.md) is the first, smallest window: one character to move.
- [Scope](examples/scope.md) is a window to leave open: this computer's name, how busy its processor is and
  how much memory is in use, read again once a second, and whether each of the owner's other computers answers,
  checked every 5 seconds.
- [The word counter](examples/wordcount.md) counts lines, words and bytes on standard input, and is a good first
  program to read.
- [Snake](examples/snake.md) is the old game, in a terminal: `./build/forge snake && ./build/snake`.
- [Election](examples/election.md) adds up precinct results and prints who leads each race, by how much, and how much
  of the vote is in: `./build/forge election && ./build/election examples/election.csv`.
- Small tools for a newsroom: [overdue](examples/overdue.md) says which records requests nobody has answered yet,
  [feedsheet](examples/feedsheet.md) makes a spreadsheet of a news feed, [weather](examples/weather.md) makes sentences of
  the weather service's files, [countdown](examples/countdown.md) fills a terminal with the time left, and
  [prompter](examples/prompter.md) rolls a script up it.
- [Knock](examples/knock.md) asks whether a computer answers at an IPv4 address and port (`./build/knock 127.0.0.1 22`).
- [Chat](examples/chat.md) shares a room for messages and snippets between browsers and Linux terminals on a
  trusted home network. Try it on this computer with `./build/forge chat && ./build/chat serve 127.0.0.1:8090 ~/desk-chat.json`.
- [The rundown sheet](examples/rundown_sheet.herb) times a show, story by story; its first comment says how to run it.

The windowed programs need an X11 or XWayland desktop: Herbert speaks the X11 protocol itself, and no graphics library or
foreign runtime is linked in. Linux and the desktop's display server and drivers are the host services Herbert relies on.

## What it cannot do yet

- Numbers have an end: a whole one takes 64 bits, and past the largest comes the smallest; a decimal keeps 16 digits.
- `==` compares numbers, true/false values, text, and tuples and records of them, but not arrays or maps.

Every rule and limit, with its error number, is in [the language guide](docs/LANGUAGE.md); its G items are the ones
people hit first. The editor's own limits are in [the Notes guide](examples/notes.md).

## Stage 3: Herbert's own machine

[docs/MACHINE.md](docs/MACHINE.md) covers Stage 3: Herbert's freestanding `--target=uefi` compiler target, pure-Herbert
GPT + FAT32 bootable disk image builder (`tools/fat_esp.herb`), and fresh 64-bit graphical bare-metal kernel (`machine/`).
After UEFI `ExitBootServices`, the kernel owns the machine directly—running Herbert's garbage collector on discovered
physical RAM, driving the GOP framebuffer with shared multi-script bitmap glyphs (`lib/glyphs.herb`), and handling
100 Hz PIT timer (IRQ0), PS/2 keyboard (IRQ1), and COM1 serial I/O in an interactive bare-metal console.

```sh
./build/forge machine-image   # builds build/BOOTX64.EFI and bootable GPT+FAT32 build/machine.img
./build/forge machine         # builds, packs, boots headlessly in QEMU + OVMF, and verifies via QMP + serial + PPM
```

## The documents

- [docs/LANGUAGE.md](docs/LANGUAGE.md): the language, its builtins, input and output, errors, limits and examples;
  enough to write correct Herbert from.
- [docs/WALKER.md](docs/WALKER.md): Walker (`.walk`), Herbert's first sister language, its `walker` command and its
  sum types, exhaustive `match`, `let`/`var` rules, pipelines and `check ... else` guards.
- [docs/MACHINE.md](docs/MACHINE.md): Stage 3 — Herbert's freestanding UEFI target, pure-Herbert ESP disk images,
  64-bit bare-metal kernel, and headless QEMU + OVMF verification.
- [docs/BUILDING.md](docs/BUILDING.md): the `herbert` and `walker` commands, and building a program without them.
- [docs/COMPILER.md](docs/COMPILER.md): the compiler's source stages and how to change it.
- [docs/UNICODE.md](docs/UNICODE.md): UTF-8 text, grapheme boundaries and the bitmap font.
- [lib/README.md](lib/README.md): the support libraries (the everyday one, Linux, X11, text).
- [VERIFYING.md](VERIFYING.md): the tests, what each proves, and CI.
- [ROADMAP.md](ROADMAP.md): where the project is going.
- [bootstrap/seed/README.md](bootstrap/seed/README.md): the committed seed and re-seeding.

## Layout

- `stack/`: Herbert source of the compiler (`stack/compiler/` and `stack/core.herb`, assembled into
  `stack/native_compile_fragment.herb`), and the older interpreter and VM fragments the checks run.
- `lib/` and `examples/`: the support libraries and the programs.
- `bootstrap/seed/`: the committed compiler and its checksum.
- `checks/`: the checks, written in Herbert, and their cases: programs with their right answers.
- `machine/`: Stage-3 freestanding 64-bit UEFI-to-bare-metal kernel (`boot_uefi`, `cpu_idt`, `drivers`, `console_gfx`, `kernel`).
- `tools/`: `forge_boot.herb` and `forge.herb`, the build tool, `fat_esp.herb`, the pure-Herbert GPT + FAT32 ESP image
  emitter, `herbert.herb`, the command, `walker.herb`, Walker's
  compiler and command, `scan.herb`, the allowlist scanner, `reseed.herb`, the seed maker, and `core_text.herb`, which
  makes a part of the compiler's source of another. No C, Python or shell source is left.
- `BOOTSTRAP-ALLOWLIST`: every tracked file that is not `.herb`, checked by `./build/forge check`.

A claim about Herbert counts when a check shows it; start with
[VERIFYING.md](VERIFYING.md) before changing behavior.
