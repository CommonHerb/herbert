# Herbert roadmap

Herbert is a language, fully its own, for building programs its owner actually runs. It is worked on over decades
and nothing here has a date. The plan has four stages, in order.

## 1. A language worth choosing (complete)

The compiler is written in Herbert and rebuilds itself byte for byte from its committed seed. Stage 1 closed the
language's basics on purpose so an ordinary small tool costs about what it would in Python:

- real text, loops, negative numbers, decimals, records, maps, function values and modules;
- automatic memory reuse and errors that point at the right line;
- an everyday library (files, text, CSV, JSON, dates and times, terminal windows and chance), a beginner's guide
  ([docs/LEARN.md](docs/LEARN.md)) and real programs built on it, including [Rundown](examples/rundown.md).

The checks and build tool moved too. Herbert's tests were written in Python and shell; since 2026-11-25 they are all
written in Herbert (`python-checks-2026-11-25` keeps the old ones), and [Forge](docs/BUILDING.md) replaced `Makefile`
and `make`: the compiler rebuilds itself exactly, a folder of programs gives the right answers, and the applications
are checked where a fault would cost their user something.

## 2. The language things get built in (foundation complete)

When its owner has an idea, Herbert is the first tool reached for. Stage 2's core foundation is in place:

- **The network, pictures, sound and media:** IPv4 DNS, TLS 1.3 and 1.2, HTTP/HTTPS, feeds and a local HTTP server;
  2D RGBA pictures, PNG and JPEG; PCM synthesis, WAV, FLAC, MP3, AVI and live Linux speaker audio over
  PipeWire/PulseAudio; Unicode tables and multi-script bitmap glyphs.
- **Compiler and first sister language:** a register-tracked x86-64 emitter and word/SIMD runtime, and
  [Walker](docs/WALKER.md) (`.walk`), a front end written in Herbert that translates into Herbert and compiles through
  Herbert's one compiler. Proven structural features piloted in Walker — tagged sum types, exhaustive `match`, explicit
  parameter and return types, and module privacy — graduate into core Herbert's single compiler alongside hex/binary
  literals, narrow types, and checked hardware layouts, while Walker stays the lean experimental front end (`|>`
  pipelines, expression bodies, `check ... else` guards) lowering cleanly onto those native primitives.
- **Working programs:** [TAE V](examples/tae_v.md), [Shotbox](examples/shotbox.md), [Wireboard](examples/wireboard.md),
  [Chat](examples/chat.md), multi-tab [Notes](examples/notes.md), [Rundown](examples/rundown.md) and
  [Scope](examples/scope.md). Further desktop tools and programs for the owner's other projects wait for new ideas on
  demand.

## 3. Herbert's own machine (now)

An operating system of its own, started fresh in the grown language and built toward running a real computer with no
C, assembly files, external assembler or linker. A freestanding UEFI/PE32+ compiler target, physical-memory arenas,
hardware and interrupt primitives, and a graphical 64-bit kernel ([docs/MACHINE.md](docs/MACHINE.md)) already boot and
pass headless verification under QEMU/OVMF via `Forge`. From here, Stage 3 advances along one unhurried spine toward
true bare-metal self-hosting before spare-hardware bring-up:

- **Core language, compiler and portable libraries:** graduate the structural language and layout features above into
  Herbert's one compiler, lift compiler scaling limits, split pure byte and format libraries away from Linux behind
  target-selected platform interfaces, and move large audio/video handling onto bounded-memory streaming I/O.
- **Modern x86-64 kernel, storage and USB input:** build Herbert's own 4-level W^X page tables, guarded kernel stacks
  with 64-bit TSS/IST fault handling, ACPI/APIC/PCIe support, PCIe block storage with a small crash-safe copy-on-write
  filesystem (alongside the UEFI FAT32 boot partition), and xHCI USB keyboard and mouse input.
- **Hardware-isolated tasks, on-OS self-hosting and real hardware:** run Ring-3 isolated Herbert tasks with private
  heaps, guard pages, and shared pixel surfaces; self-host the compiler, `Forge`, and everyday programs (`Notes`,
  `Rundown`) directly on bare metal under QEMU; and then qualify and bring the self-hosting system up on a spare
  physical x86-64 box.

The first kernel experiments, from 2026, are kept whole at the tag `os-experiments-2026-11-09`; this stage does not
resume them.

## 4. The world

The long dream: a system that is also a simulated world, in the line of small personal systems like Oberon.

## What stays true

- No foreign compiler, language runtime or graphics library goes into Herbert programs. Linux, its desktop display
  server and drivers are host services accepted while running on Linux, and left behind on Herbert's own machine.
- Old programs may break when the language changes; the programs here are updated in the same change, and every old
  compiler stays in history.
- A claim counts when a run shows it.
