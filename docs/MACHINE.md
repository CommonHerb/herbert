# Herbert's Own Machine (Stage 3)

Stage 3 is Herbert running directly on 64-bit x86-64 hardware without Linux, a C runtime, an assembler, a linker, or an
external disk image tool. Herbert's own compiler emits a relocatable UEFI PE32+ image (`BOOTX64.EFI`), Forge's own
disk-image emitter packs it into a GPT + FAT32 EFI System Partition (`machine.img`), and the kernel takes over the
machine after UEFI `ExitBootServices` using Herbert's own garbage collector, interrupts, hardware drivers, and graphical
framebuffer console.

Stage 3 is built fresh in the grown Herbert language.

## Building and verifying

On Linux x86-64 with `qemu-system-x86` and `ovmf` installed:

```sh
./build/forge machine-image   # writes build/BOOTX64.EFI and build/machine.img
./build/forge machine         # builds, packs, boots in headless QEMU + OVMF, and verifies
```

- `herbert build --target=uefi machine/kernel.herb to build/BOOTX64.EFI` compiles the kernel directly through the
  `herbert` command. `herbert check --target=uefi FILE` checks a freestanding program without writing an output.
  `herbert run --target=uefi` is refused because a UEFI image does not run as a Linux process.
- `./build/forge program SOURCE=my.herb TARGET=uefi OUTPUT=build/my.efi` builds a standalone PE32+ UEFI image from
  Forge.
- `./build/forge machine` is part of `./build/forge verify-local` and runs on every push in `.github/workflows/check.yml`.

## Bootable disk image (`tools/fat_esp.herb`)

`tools/fat_esp.herb` writes `build/machine.img` in pure Herbert with no `mkfs.fat`, `mtools`, or `sgdisk`:

- **Protective MBR** at LBA 0 (`0xEE` partition, `0x55AA` signature).
- **Primary and Backup GPT** headers and 128-entry partition arrays with IEEE 802.3 CRC-32 checksums, declaring a
  1 MiB-aligned EFI System Partition (`C12A7328-F81F-11D2-BA4B-00A0C93EC93B`).
- **FAT32 file system** (backup boot sector, FSInfo sector, dual FAT tables, 8.3 directories) containing
  `/EFI/BOOT/BOOTX64.EFI`.

The resulting `.img` boots directly in QEMU + OVMF (both split `OVMF_CODE_4M.fd` + `OVMF_VARS_4M.fd` pflash and unified
`OVMF.fd`) and matches standard UEFI removable/fixed media layout.

## Boot sequence and kernel layout

The Stage-3 kernel lives under `machine/` and shares `lib/glyphs.herb` (OS-independent 5x7 multi-script bitmap glyphs
and UTF-8 decoding) with hosted desktop programs:

| File | Role |
| --- | --- |
| `lib/glyphs.herb` | Pure bitmap glyph tables (Latin, Greek, Cyrillic, symbols, box-drawing) and UTF-8 scalar decoder; zero OS dependencies |
| `machine/boot_uefi.herb` | Locates UEFI Graphics Output Protocol (GOP), checks `SetMode` status, queries `GetMemoryMap` using runtime `DescriptorSize`, picks an aligned physical RAM arena for the collector, validates retry maps cleanly, and completes `ExitBootServices` |
| `machine/cpu_idt.herb` | Installs a clean 64-bit GDT (`0x08` code, `0x10` data), 256-entry 64-bit IDT, remaps the dual 8259A PIC to vectors `32..47`, and registers a compiler-checked zero-heap interrupt handler (`on_interrupt`) |
| `machine/drivers.herb` | Probes COM1 16550A UART (`0x3F8`, safely no-oping when absent), drives 100 Hz PIT timer (`0x40`/`0x43`, IRQ0), 8042 PS/2 Set-1 keyboard ring buffer (`0x60`/`0x64`, IRQ1), and QEMU ACPI `poweroff` (`0x604` / `0xB004`) |
| `machine/console_gfx.herb` | RAM backbuffer and 64-bit MMIO GOP blit (`BGRX` and `RGBX`, honoring `PixelsPerScanLine` with unsigned physical address bounds), Stage-3 header banner, status pills, multi-script panel, interactive shell, and zero-heap CPU exception & runtime panic banners |
| `machine/kernel.herb` | Top-level entry (`main`) registering the zero-heap on-screen panic hook (`cpu_set_panic_hook`), wiring UEFI handoff, physical GC init, interrupts, graphical console, and the atomic `cpu_cli()` -> recheck -> `cpu_sti_hlt()` PS/2 + serial event loop |

After `ExitBootServices` returns `0`, UEFI firmware is no longer called:

1. COM1 prints deterministic milestones (`[HERBERT-STAGE3] uefi-entry`, `gop=...`, `memmap ...`,
   `exit-boot-services=ok`, `gc-init=ok`, `idt-pic-pit-kbd=ok`, `ready`).
2. `heap_use_physical(gc_base, gc_bytes)` hands the discovered physical memory region to Herbert's garbage collector
   with Linux syscalls disabled (`flags = 1`).
3. Hardware IRQ0 advances the 100 Hz uptime clock and IRQ1 feeds hardware PS/2 keystrokes into the graphical console
   alongside COM1 serial input.
4. Built-in shell commands echo to both the GOP framebuffer and COM1 serial:
   - `help` — lists available commands
   - `mem` — reports UEFI physical RAM and live collector arena bounds (`[MEM]`)
   - `gc` — allocates strings, arrays, and maps on bare metal, triggers collection, verifies survival, and prints `[GC-OK]`
   - `ticks` — prints live IRQ0 timer tick count and CPU timestamp counter (`[TICKS]`)
   - `echo <text>` — prints `<text>` to screen and serial (`[ECHO]`)
   - `clear` — clears console scrollback
   - `poweroff` — triggers clean ACPI shutdown (`[HERBERT-STAGE3] poweroff`)

## Compiler support (`--target=uefi`)

- The compiler emits a 3-section, page-aligned PE32+ image (`SectionAlignment = FileAlignment = 0x1000`, `Machine = 0x8664`,
  `Magic = 0x020B`, `Subsystem = 10`, valid `.reloc` directory) with RIP-relative code/data so OVMF can relocate the
  image at any physical address.
- Entry starts at `efi_main(ImageHandle, SystemTable)`, saves boot handles (`efi_image_handle()`, `efi_system_table()`,
  `image_base()`, `image_size()`), initializes a 1 MiB early `.bss` heap inside `.data` for pre-`ExitBootServices`
  work, and calls Herbert `main()`.
- Reachable calls to Linux-only primitives (`linux_syscall6`, `stdin_read`, `clogger`, `fwriter`) are refused at
  compile time (`ERR 499`), so freestanding `.EFI` binaries emit no `syscall` instructions. `print`, `write`,
  `stderr_write`, and runtime faults write to COM1 `0x3F8` when present (skipping immediately on `0xFF` floating bus
  with a bounded THRE wait). On runtime faults (`kind = 1`) and `stop()`/non-zero `process_exit` (`kind = 2`), the
  freestanding runtime captures the diagnostic into a static `.data` buffer and invokes any zero-heap hook registered
  via `do cpu_set_panic_hook(fn)` (`fn(kind, line, msg_ptr, msg_len)`) before halting with `cli; hlt`.
- Hardware and low-level builtins (`mem_read*`/`mem_write*`, `port_in*`/`port_out*`, `cpu_*`, `efi_call`,
  `heap_use_physical`/`heap_stat`/`heap_collect_now`, and checked/narrow/unsigned integer operations) are documented in
  [docs/LANGUAGE.md](LANGUAGE.md).

## Headless QEMU verification (`checks/machine.herb`)

`./build/forge machine` runs `checks/machine.herb`, written in Herbert with no Python or shell:

1. Compiles `machine/kernel.herb` via `./build/herbert build --target=uefi`, validates the PE32+ EFI headers, packs a
   bootable GPT + FAT32 ESP image via `tools/fat_esp.herb`, and verifies MBR, Primary/Backup GPT CRCs, FAT32 BPB/FSInfo,
   and exact payload bytes.
2. Launches `/usr/bin/qemu-system-x86_64 -display none -audio none -net none -m 256M -no-reboot` with OVMF firmware,
   COM1 serial capture, and a QMP UNIX domain socket. Never opens a display window or audio device.
3. Connects to QMP over `AF_UNIX` in Herbert, waits for all seven boot milestones through `[HERBERT-STAGE3] ready`,
   injects real hardware PS/2 keystrokes via QMP `send-key` (`gc`, two spaced `ticks` commands, `mem`, `echo stage3`),
   and verifies `[GC-OK]`, advancing IRQ0 timer ticks (`t2 > t1 > 0`), `[MEM]`, and `[ECHO]`.
4. Runs QMP `screendump`, parses the binary P6 PPM framebuffer in Herbert, verifies exact GOP resolution, and checks
   multi-region graphical rendering across the header banner, multi-script panel, and interactive console.
5. Sends `poweroff` over PS/2, verifies clean QEMU exit status `0`, reaps the exact spawned QEMU PID (with QMP `quit`
   and signal fallback on failure, never `pkill`), boots `BOOTX64.EFI` a second time on `-machine q35 -serial none` to
   verify zero absent-COM1 livelock + live GOP desktop + PS/2-triggered `panic` (`stop("planted panic")`) drawing the
   red on-screen GOP panic banner, and runs planted-fault self-checks proving each judge rejects broken serial markers,
   stalled ticks, blank/corrupt framebuffers, missing panic banners, invalid PE32+ binaries, and corrupted GPT CRCs.

Pass `--save-ppm PATH` to `./build/machine-check` to keep a copy of the captured QEMU P6 PPM framebuffer, or
`--firmware bios` to force unified `/usr/share/ovmf/OVMF.fd`.
