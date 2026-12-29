# Herbert application support

These are Herbert files with no `main`, for programs to use: `use text, files` at the top of a file, and the
[`herbert` command](../docs/BUILDING.md) finds them, and what they need themselves. What a program does not
call adds nothing to it. A program calls their functions with the file's name in front, `text.split(s, ",")`; inside its own
file each is called without it. A
refusal, and a program that stops, name the file and the line in it, a unit's or your own.

For most programs (a report, a sorter, a clock, a small game) start with [the everyday
library](#the-everyday-library): its arguments, files, text, tables, dates and times, JSON, the terminal's window and
chance, in calls that stop by themselves and say why.

- `linux.herb`: fixed byte buffers and endian fields; bounded file/environment
  reading; startup command-line arguments and their count; printing all of a buffer, and ending the program with a
  last line or an error message; numbers in digits, below zero too; hostname; monotonic clock;
  polling one descriptor or several at once; complete socket transfers with
  partial-transfer, EINTR, EOF, broken-peer and deadline handling; and the system calls and flags the programs here
  use most, by name (`linux.open`, `linux.read`, `linux.statfs`, `linux.socket`, `linux.o_cloexec()`, ...). Files are
  written by name with `files.herb`, and the time of day is `clock.herb`'s. Its functions are tabled [below](#linuxherb).
- `text.herb`: text in and out, [tabled below](#textherb): a string read by lines, by the fields between a separator,
  by words, or whole as a number; trimmed, cut to its first letters, made capitals; columns filled with a
  text, by the room it takes on a screen, or with a number; a span of a buffer read for a byte, a field or a number
  with the 2^63 check; and text and numbers written into a fixed buffer at an offset. And, for [the everyday
  library](#the-everyday-library), text looked for in a text and replaced, taken apart into arrays of pieces, lines, words
  or letters, parted into lines that fit a width, set in a table, and made in columns, small letters, with commas or for a
  web page; and numbers with a point. Requires `linux.herb`. Used by the everyday programs, knock, Scope and Scope's
  helper, by the `herbert` command, the seed maker, the allowlist scanner and the checks, and by `net.herb`,
  `figures.herb` and the everyday units, which need it.
- `files.herb`: files by name, whole: read as text or as lines, saved whole or not at all, added to, looked for,
  listed, and checksummed, [tabled below](#filesherb); folders made, things renamed, the home folder. A file it cannot
  read or write ends the program with a line that names the file and the reason, or gives that line to a program that
  must go on. Requires `linux.herb`, `text.herb` and `sha256.herb`.
- `program.herb`: what a program is given, its arguments, its options and what is typed or piped into it,
  [tabled below](#programherb). Requires `linux.herb`, `text.herb` and `files.herb`.
- `random.herb`: chance: a fair number below another, one thing picked, an array shuffled, and the same run again from
  the same seed, [tabled below](#randomherb). Requires `linux.herb`. Used by snake.
- `csv.herb`: tables as spreadsheets save them, [tabled below](#csvherb): read into rows, a column found by its name, a
  number read from a cell, and written so that a spreadsheet opens them. Requires `linux.herb`, `text.herb` and
  `files.herb`. Used by election, overdue and feedsheet.
- `clock.herb`: dates, times of day and lengths of time, [tabled below](#clockherb): read, written and worked with as
  whole numbers; the date and the time here, summer time and all; moments in feeds, mail and HTTP headers, and waiting. Requires
  `linux.herb` and `text.herb`. Used by the rundown sheet, overdue, feedsheet, weather, countdown, prompter and snake.
- `terminal.herb`: a program that takes over the terminal's window, [tabled below](#terminalherb): keys one by one, a
  whole page drawn at a time, a line typed in it, a menu, and the window given back however the program ends; and, for
  any program, words in colour that stay out of files, and how wide the window is. Requires `linux.herb`, `text.herb`
  and `clock.herb`. Used by snake, countdown, prompter and overdue.
- `json.herb`: JSON, the format feeds and web services speak, [tabled below](#jsonherb): a file or a text read whole and
  asked by paths (`"items.0.title"`), put into, and written. For bad input `json.try` gives a
  reason and lets the program go on. Requires `linux.herb`, `text.herb` and `files.herb`. Used by feedsheet and weather.
- [`canvas.herb`](#canvasherb) draws pixels, shapes and letters, cuts out or resizes a picture, and
  exchanges pixels with X11. Pure Herbert with no other library dependency.
- [`png.herb`](#pngherb) reads and saves PNG pictures using `canvas`, `files` and `inflate`.
  See [chart](../examples/chart.md) for a spreadsheet turned into a picture.
  `./build/forge program SOURCE=examples/chart.herb SUPPORT=pictures` includes the everyday and picture libraries.
- [`jpeg.herb`](#jpegherb) reads sequential JPEG pictures and saves baseline JFIF files.
  It uses `canvas`, `files`, `linux` and `text`. Included in `SUPPORT=pictures` and `SUPPORT=media`.
- [`sound.herb`](#soundherb) makes, shapes, filters and mixes mono and stereo samples in memory.
  It needs `linux.herb` and `text.herb`.
- [`wav.herb`](#wavherb) reads and saves WAVE files using `files`, `linux`, `sound` and `text`.
  See [chime](../examples/chime.md) for a cue made from note names.
  `./build/forge program SOURCE=examples/chime.herb SUPPORT=sound` includes the everyday and sound libraries.
- [`audio.herb`](#audioherb) plays signed 16-bit PCM directly to a local Linux PulseAudio or PipeWire
  (`pipewire-pulse`) `AF_UNIX` server over PulseAudio native protocol v35, with non-blocking streaming,
  pause/resume, flush, volume/mute and hardware-synced playback position. Uses `files`, `linux`, `sound`
  and `text`. Included in `SUPPORT=sound` and `SUPPORT=media`.
- [`flac.herb`](#flacherb) reads FLAC tags and audio and saves 16-bit FLAC files.
  Included in `SUPPORT=sound` and `SUPPORT=media`.
- [`mp3.herb`](#mp3herb) inspects and decodes MPEG-1, MPEG-2 and MPEG-2.5 Layer III (`.mp3`) audio into
  a `sound.Clip` using `files`, `linux`, `sound` and `text`. Included in `SUPPORT=sound` and `SUPPORT=media`.
- [`avi.herb`](#aviherb) reads AVI pictures on demand and writes Motion JPEG with optional PCM audio.
  It uses `canvas`, `files`, `jpeg`, `linux`, `sound` and `text`. Included in `SUPPORT=media`.
- [`web.herb`](#webherb) fetches pages and JSON over HTTPS or HTTP. Use `web.page` and `web.page_json`
  for a single request, or keep a `web.new()` client to reuse its buffers. See [weather](../examples/weather.md)
  and [feedsheet](../examples/feedsheet.md).
- [`feeds.herb`](#feedsherb) reads RSS, Atom and JSON Feed into the same kind of story.
  [Headlines](../examples/headlines.md) puts the latest stories on a page for a phone.
- [`server.herb`](#serverherb) serves HTTP/1.1 on a trusted home network. See [signup](../examples/signup.md)
  for forms. The connection is unencrypted.
- The client uses [DNS](#dnsherb), [HTTP](#httpherb), [gzip and zlib](#inflateherb), [TCP](#wireherb),
  [TLS](#tlsherb), [certificates](#certsherb), [hashes](#hashherb), [authenticated encryption](#aeadherb)
  and [elliptic curves](#curvesherb). The `herbert` command follows `use` lines. For a manual build,
  `./build/forge program SOURCE=examples/weather.herb SUPPORT=web` includes the everyday and web libraries.
- `sha256.herb`: SHA-256 (FIPS 180-4), the checksum that pins the compiler's seed, [tabled below](#sha256herb): the 32
  bytes worked out from any span of a buffer, and their 64 hex digits as the tool `sha256sum` prints them. A `Sha256`
  record (`sha256.new()`, once) holds the standard's tables and the room one checksum needs. Requires `linux.herb`. Used
  by the seed maker (`tools/reseed.herb`) and its checks, and by `files.checksum`.
- `folder.herb`: a folder a program makes for its own work, and the removing of it, [tabled below](#folderherb).
  `folder.own` makes a new folder, named for the process, that only its owner may look in, and keeps open the folder
  it made it in. `folder.delete` removes one name inside an open folder with everything under it and reaches nothing
  outside: it takes one name, never a path, works through the folders' own descriptors and never follows a link, so
  a link found on the way is removed as the link it is, and it does not enter a folder where something is mounted
  (a disk, a share, or another folder shown there a second time). Requires `linux.herb`. Used by the
  `herbert` command, the seed maker and the checks `checks/herbert.herb`, `checks/seeds.herb`, `checks/scans.herb` and
  `checks/cli.herb`.
- `child.herb`: running another program to its end, [tabled below](#childherb): in a folder, with arguments, its
  input from a file, its output and error output to files or to this program's own, a time limit, no environment
  and a core limit of one byte (no core file, and no crash reporter). It answers how the program ended (an exit
  status, a signal, the time limit, or that it could not be started) and its peak memory. Requires `linux.herb`. Used
  by the `herbert` command, the seed maker and the checks `checks/herbert.herb`, `checks/seeds.herb` and
  `checks/scans.herb`; the check runner and the other checks
  carry their own forms of it.
- `fault.herb`: making chosen system calls fail on purpose, for checks, [tabled below](#faultherb). Requires
  `linux.herb`. Used only by checks: cases and `checks/helper.herb`.
- `stage.herb`: a terminal of its own for a check, and a program on it, [tabled below](#stageherb). Requires `linux.herb`
  and `text.herb`. Used only by checks: the cases of `terminal.herb`.
- `net.herb`: strict dotted IPv4, port and time-limit parsing, and a TCP knock:
  answered, refused, no answer, unreachable or a named error, within a time
  limit, never sending a byte, the socket closed on every path. A `Net` record
  (`net.new()`, once) holds the state and every buffer a knock uses.
  Addresses only, no names. `net.knock` waits for the
  answer; `net.start`, `net.check`, `net.time_left` and `net.give_up` knock without
  waiting, for a program that must keep going meanwhile. `net.start_reading`
  knocks without waiting too and, once the connection is taken, reads what the
  computer sends into the Net's fixed 256-byte reply buffer, never waiting,
  until it closes the connection, 256 bytes have come or the time limit
  passes. `net.sockaddr` fills a sockaddr_in; `net.put_address` writes an
  address in the dotted form `net.ipv4` reads at an offset, and
  `net.add_address` adds it to a buffer's end. Requires `text.herb`. Used by
  knock, Scope and Scope's helper.
- `figures.herb`: a computer's figures, [tabled below](#figuresherb): its
  processor and memory counts from `/proc/stat` and `/proc/meminfo`, and the
  first line of a name file, read a byte at a time through one fixed 4096-byte
  chunk, only the first 1 MiB of a file looked at, with a `figures.Scan` record
  (`figures.new_scan()`, once); how full the
  disk holding a path is (`statfs`, worked out as `df` does, in a `figures.Disk`);
  the drive's and the processor's temperatures from Linux's hwmon files, found
  once at startup (`figures.Heat`), with the drive's limits and colour bands; and
  the one line Scope's helper sends them in (`herbert-scope 2 CPU MEMORY DISK
  DRIVE`, a part `unavailable` when it cannot be read, the drive `none` with no
  drive sensor; Scope still reads version 1, the first two parts alone):
  `figures.reply_put` writes it, `figures.reply_read` reads either version
  strictly. Requires `text.herb`. Used by Scope and Scope's helper, so the two
  work out the figures with the same code.
- `x11.herb`: local display/authentication, a fixed-size window by default, server pixmap,
  keyboard mapping and key/focus/close events, rectangle/ellipse requests and
  presentation. X11 itself remains an external desktop service. Its supported
  profile and limitations are documented in the first-steps guide. A connection
  is an `X11` record. Its `c.state` holds the descriptor, server ids and
  flags. The original `x11.State(...)` call now makes an `x11.WindowState`
  record. `c.poll` and `c.clock` are the scratch buffers callers pass to
  `linux.poll` and `linux.clock_ms`.
  To let the window resize, call `x11.allow_resize(c, min_width, min_height)`
  after `x11.open`. After `x11.events(c)`, if `x11.resized(c)` is true, read
  `x11.width(c)` and `x11.height(c)` in pixels, call `x11.ack_resize(c)` and
  redraw the whole picture. The new pixmap has no copy of the old picture.
  `x11.enable_pointer` (opt-in, after `x11.enable_text`) adds left-button presses,
  drags and releases, scroll-wheel notches with a tick count, and an unmap marker
  (`symbol 0, state 65536`, or `x11.unmapped(c)` / `x11.ack_unmap(c)` when the
  queue is full) to the same ordered queue as key presses.
- `x11_clipboard.herb`: the desktop clipboard for that window, opt-in. It takes
  CLIPBOARD and answers other applications' requests (UTF8_STRING and
  text/plain;charset=utf-8, with TARGETS and TIMESTAMP), and asks the current owner
  for UTF-8 text with a bounded wait. Incremental transfers are refused, which
  bounds a paste to 65,504 bytes. Taking the clipboard waits for nothing;
  `x11_clipboard.owned` then asks the server, which silently ignores a claim older than
  the clipboard's last change, and is true only once the server names this window.
  If 256 keys queue first or two seconds pass, it returns false without knowing:
  the window goes on answering for the clipboard as before until the server's
  answer is read and settles it (unless the window has taken the clipboard again
  since), and the paste asks the clipboard's owner as any paste does. When that
  owner is this window, it answers its own request only once the paste has stopped
  waiting, so that paste gets no answer in time. Each paste asks for the
  text in the next of eight properties, emptied first; only an answer carrying
  that paste's time and property (or none, a refusal) counts. Until the server
  has passed this window's answers to other windows, BadWindow on ChangeProperty
  or SendEvent and BadAtom or BadMatch on ChangeProperty are ignored for every
  request sent in that span, which includes an application's own ChangeProperty
  or SendEvent there (Notes sends none that can fail); any other X11 error still
  stops the program. Call `x11_clipboard.enable` at startup and `x11_clipboard.serve` after
  each `x11.events`.
- `glyphs.herb` holds the pure OS-independent 5×7 [Latin, Greek, Cyrillic, box-drawing and symbol
  bitmaps](../docs/UNICODE.md#bitmap-letters), UTF-8 scalar decoder, and RGBX/BGRX pixel surface
  drawing routines shared by hosted X11 apps and the bare-metal Stage-3 machine.
- `pixel_text.herb` draws UTF-8 strings, buffer spans and decimal numbers to X11 windows using
  `glyphs.herb`. Each scalar takes one cell, with no temporary per-frame strings.
- `grid_map.herb`: bounded rectangular ASCII tile maps with enclosure, unique
  spawn and reachable collectible checks. Used by the maze.
- `utf8.herb`: strict scalar decoding/encoding in buffers, without normalization. Used by Notes. (A
  string is asked with `text.is_utf8`.)
- `unicode_tables.herb` and `unicode_grapheme.herb`: pinned Unicode 18 data and
  extended grapheme boundaries. Data provenance and regeneration are documented
  in [the Unicode guide](../docs/UNICODE.md).
- `unicode_display.herb` draws a whole grapheme cluster in one cell, with
  room for combining accents and a boxed marker for unavailable glyphs.
- `text_buffer.herb`: fixed-capacity UTF-8 text with byte offsets constrained to
  grapheme boundaries, whole-cluster deletion/navigation, four-column tabs and
  wrapped literal search. History retains up to 256 operations and at most
  `capacity` payload bytes, or the budget given to `text_buffer.new_with_history(capacity,
  history)`; whole oldest records are evicted to fit. `text_buffer.replace` swaps a
  span for new text as one undo step; a budget of twice the capacity holds any
  whole-text replace. All editing storage is allocated at construction and reused. Loading marks every
  boundary once; an edit re-marks only the lines it touched, and `text_buffer.row` and `text_buffer.row_offset` count rows
  from one remembered line instead of the start. With a width set (`text_buffer.wrap(t, width, every)`, either one below 1
  counting as 1), lines wider than it go on over further screen rows, breaking after the last blank that fits
  (`text_buffer.wrap_start`, `_end`, `_back`, `_ahead`, `_last`, `_position`, `_vertical`, `_file`). Rows of four lines are
  remembered, every `every`th row, in storage allocated with the rest; a long line keeps its rows while short lines come
  and go, and an edit keeps those before it. They reach the end of a line the size of the capacity when `every` times
  (width + 1) / 4, rounded up, is 576 or more (Notes: 32 × 18); past the last one remembered, lookups walk on from it
  each time. The
  state is the record `text_buffer.State` inside the
  record `Text`, which names its buffers (`t.bytes` is the logical text). Uniform LF/CRLF loads retain
  their style; internal logical bytes use LF. Save with `text_buffer.file_bytes(t)` and
  `text_buffer.file_size(t)` to preserve exact encoding and the on-disk capacity bound.
  A CRLF newline is one logical edit. Used by Notes.
- `session_recovery.herb`: descriptor-relative private Notes session directories
  and reusable atomic plain-text checkpoints. Copies persist until explicit user
  cleanup; reopening never adopts the original document. `session_recovery.reset(r)` ends
  a session so the next checkpoint starts a new one beside whichever document it
  names. `session_recovery.new(capacity)` keeps the relative path in `r.2`, a
  128-byte buffer ending the name with a NUL. While opening, the name is
  `.herbert-notes-<process>-<number>`. There is room for 114 bytes before
  `/recovery.txt` and its NUL, and even two 19-digit numbers take the folder
  name only to 54 bytes. When names are taken, `session_recovery.save` tries
  up to 32 in a row. If all are taken it returns `-17` and the next save
  starts at the next number. See the Notes guide.
- `file_io.herb`: open a bounded regular file and save through an exclusive
  temporary file and atomic rename in its opened directory. Detected external
  changes are refused, with one exception a caller asks for: `file_io.recheck(f)`,
  run before a save, reads the document's status again through the opened
  directory, puts its current permission bits in `f.state.mode` (whenever that
  stat works, also before a refusal), and adopts a change of the permission bits
  alone, with the change time that goes with it, so the save keeps the new bits.
  A change time that moved with the bits as recorded (a permission changed and
  changed back) is still refused. It reads nothing for a document not yet on
  disk, or after a save whose check after the rename failed (the baseline
  unconfirmed): there `file_io.save`'s own recovery checks the file against what it
  published, and a permission changed since is refused. A caller goes on to
  `file_io.save` only after 0 or 116 (which `file_io.save` refuses itself); any other
  result, a refusal `file_io.save` would give or an error of the stat itself, ends
  that attempt with that result, whatever permission bits were recorded. Notes
  refuses a file whose owner write bit is off only after 0 or 116; any other
  result keeps its own refusal there too.
  The limit: an outside edit that keeps the size
  and the modification time and comes with a permission change is not seen, nor
  are extended attributes set with one, and the save replaces them.
  Post-publication sync or verification failure is reported distinctly.
  An exclusive sibling rescue copy can preserve edits without replacing the original.
  The [Notes guide](../examples/notes.md) gives file and metadata limitations.
  A handle is a `File` record: `f.state` is a record in it (directory
  descriptor, last status, counts, mode), `f.bytes` holds the loaded bytes and
  `f.path` the NUL-terminated path; the stat buffers keep the kernel's layout.
  `file_io.new(capacity)` makes a handle's storage once and `file_io.load(f, path,
  count)` loads a document into it, again and again;
  `file_io.open(path, capacity)` does both from a path string. `file_io.load`
  changes the handle only once the file is one it will read, or missing (a new
  document): it checks the path (22, then 36 for a leaf over 255 bytes, so a
  path of 4096 bytes or more is 22 whatever its leaf), opens the folder, and
  stats the leaf through that folder first. A load
  refused there (a bad path, a leaf over 255 bytes, a folder missing,
  unopenable, or readable but not searchable, a symlink, not a regular file, a
  second link, another owner) leaves the handle exactly as it was, still on its
  document, and only `file_io.status(f)` says the refusal; only its scratch (the
  temp-name and stat buffers) was written. After that the handle takes the new
  folder and path, its old document gone, and only a refusal while the file is
  read is left (it cannot be opened or read, too large, changed while read):
  that leaves the handle marked existing, the bytes read so far counted
  (capacity + 1 when too large). Use the handle only after a result of 0:
  nothing marks such a refusal, and a save through it is checked as any save
  is (refused with 116 after a file that could not be opened, whose baseline
  is still the old document's; after a file refused as too large it replaces
  that file). `file_io.scan(f, scan,
  prefix)` counts the folders in the handle's folder whose names begin with
  `prefix` and keeps the newest by modification time (`file_io.scan_name(scan)`),
  listing it with getdents64 into storage that `file_io.new_scan()` allocates
  once. The 256 bytes of `scan.name` hold up to 255 bytes (Linux's limit for
  one name) and a NUL. Longer entries, links and plain files are skipped.
  Nothing inside a folder is read.
  `file_io.load_inside(g, f, folder, name)` loads one file inside one such
  folder into another handle, through descriptors, never following a symlink
  at either name. Give `folder` one plain name with a NUL inside the buffer,
  and `name` one plain name as a string, neither empty, `.`, `..` nor containing
  a slash. The string must have no NUL. The path `folder/name` must take fewer
  than 4096 bytes. These checks come first (`-22`), then the 255-byte limit
  on `name` (`-36`). Linux refuses a folder name over 255 bytes at open
  (`-36` too). The handle stays as it was on the same refusals as
  `file_io.load`. Notes uses the two at open to say that
  session copies sit beside the document.
- `../examples/first_steps.herb`: the application's position, controls and scene.

The compiler has no game/window-specific operation. Seven hosted-only primitives
provide general reusable memory and the Linux x86-64 boundary:

| Primitive | Contract |
| --- | --- |
| `buffer_length(b)` | Current logical byte count. |
| `buffer_get(b, i)` | Byte at `i`; fails with a located bounds diagnostic outside the logical length. |
| `buffer_set(b, i, byte)` | Replace an existing byte; validates index and 0..255 value, returns the byte; never grows the buffer. Aliases see the change. |
| `buffer_copy(dst, at, src, from, n)` | Move `n` bytes from `src[from..)` to `dst[at..)`, returning `n`; both spans are checked against the initialized lengths before any byte moves (destination first; a located bounds diagnostic names the first position outside the buffer); overlap-safe in both directions; never grows a buffer. |
| `buffer_fill(b, n, v)` | Append `n` copies of the byte `v` (what `n` appends would leave), returning `n`; the value is checked first (0..255, the located append diagnostic); one allocation sized to the need when the capacity is exceeded, so a fresh buffer filled once takes its size once. |
| `buffer_address(b)` | **Unsafe address** of its bytes. A buffer that has grown has them elsewhere: take it again. Straight in a call of `linux_syscall6` it is good for that call; put anywhere else it keeps those bytes for the whole run ([the guide](../docs/LANGUAGE.md)). An empty buffer's leads to nothing. |
| `linux_syscall6(n, a1, a2, a3, a4, a5, a6)` | **Unsafe** raw Linux/x86-64 system call, all arguments and the result are ints, 64 bits each. Unused arguments are normally zero. |

All seven names are reserved builtin function names. They are value expressions;
`do buffer_set(b, i, v)` discards the result, as `do` does for any call.
Existing scalar/collection behavior is unchanged. A `freeze` snapshot is still
independent of later buffer changes; it copies, so it is not a per-frame view.
Bounds diagnostics currently use the existing `get` wording and invalid byte
diagnostics the existing `append` wording.

A system call that fails gives Linux's errno with a minus sign, -4095 to -1:
ask `linux.is_error(r)`, or compare with the one you mean (`r == -2`: no such file).
Linux may modify memory at supplied addresses, and a read does not change the
buffer's logical length: allocate/initialize its full destination span first.
Raw calls and addresses can violate memory safety, terminate the process or
alter files; they are an explicit low-level escape hatch, not checked resource
handles. Higher-level helpers check the spans they expose to Linux.

`linux.bytes(n)` creates an initialized fixed-size byte buffer; the app and its
I/O routines reuse those buffers. `linux.copy` moves its span with
`buffer_copy`, so overlapping ranges are safe in either direction.

The hosted implementation owns the compiler, emitted runtime, these source
units and the application. Linux syscall services, procfs, X11/XWayland, the
desktop compositor and drivers are accepted dependencies. Existing development
and independent test tools are a different boundary. No third-party graphics
library, C/Python/Java runtime, or foreign compiler is linked into the program.

Protocol/layout references (specifications, not copied implementation code):
[Linux syscall ABI](https://man7.org/linux/man-pages/man2/syscall.2.html),
[X11 core protocol](https://www.x.org/releases/X11R7.6/doc/xproto/x11protocol.html).

The X11 text-input interface is opt-in: call `x11.enable_text(c)` once, then
call `x11.events(c)` and drain `x11.next_key(c, event)` into a caller-owned
16-byte buffer. Four little-endian u32 fields hold keysym, modifier state,
raw keycode and timestamp. The fixed 256-event queue yields to its consumer
when full; later events stay in the socket. Accepted text survives focus loss;
held movement keys clear on focus loss. `x11.ack_close(c)` lets an application
acknowledge a close request while asking about unsaved edits.

Keyboard translation uses the first two core keymap columns and ASCII
Shift/Caps Lock. `x11.text_scalar` maps Latin-1 and direct Unicode keysyms to
scalar values; applications enforce their own text policy. Legacy script-specific
keysyms, compose/IME, full XKB groups and NumLock translation are unsupported. A mapping refresh becomes active when its reply is
processed; keys received before that use the last completed keymap snapshot.
Already queued keys retain their symbols. This is not an atomic layout switch
while typing. Drawing requests flush bounded batches into the retained pixmap;
`x11.present` copies the finished frame into the window.

## The everyday library

For most programs: `files`, `program`, `text`, `random`, `csv`, `clock`, `terminal` and `json`. A
program names those that it calls, in a `use` line at its top: what they need themselves is found, and what is not called
adds nothing. This one, `raffle.herb`, reads a line for each person, `name: tickets`, prints the tickets in columns and
draws a winner. It is started with `herbert run raffle.herb < tickets.txt`:

```herbert
use linux, program, random, text

func main():
    let hat = new_array(string)
    for line in program.lines():
        let name = linux.one_line(text.trim(text.before(line, ":")))
        let tickets = text.whole(text.trim(text.after(line, ":")))
        do print(text.left(name, 12), text.right(text.commas(tickets), 6))
        for i in 0 until tickets: do add(hat, name) end
    end
    do print(text.repeat("-", 18))
    do print(random.pick(random.seeded(2026), hat), " wins")
end
```

Given `Ann: 3`, `Bo Lee: 1,200` and `Dvořák: 40`, a line each, on standard input, it prints:

```
Ann              3
Bo Lee       1,200
Dvořák          40
------------------
Bo Lee wins
```

`random.new()` in place of `random.seeded(2026)` draws afresh each time. To read a file named on the command line
instead, with `use files` as well:

```herbert
    let given = program.arguments()
    if count(given) != 1: do program.usage("TICKETS.txt") end
    for line in files.lines(get(given, 0)):
```

- **What comes in.** Standard input is `program.lines()`, or `program.input()` as one text, which `csv.of` and
  `json.of` take too: `csv.of(program.input())`. A file is `files.lines(path)`, `files.read(path)`, `csv.read(path)`
  or `json.read(path)`.
- **A stop.** A function here that cannot do its work ends the program with status 1 and one line on standard error,
  the program's own name in front: `raffle: cannot read tickets.txt: there is no such file or folder`, or
  `raffle: there is no ":" in "Ann 3"`. A program says its own the same way with the language's `do stop("no tickets
  sold")`, or with `do linux.fail(...)`, which writes a tab or an escape code in a line of a file so that one can see it
  and no terminal obeys it. Neither comes back, so nothing has to stand after it, also at the end of a function that
  gives a value. A program that must go on after a failed save can ask for the same line with
  [`files.try_save`](#filesherb).

  ```herbert
  func owner(line):
      if text.how_many(line, ':') == 1: return text.trim(text.before(line, ":")) end
      do linux.fail(concat("not name: tickets: ", line))
  end
  ```
- **When the compiler shows a line of a file in `lib/`,** a call of yours gave the function there the wrong kind of
  value, or took what it gives back for another kind. The call is marked too, [above those lines or below
  them](#function-tables). Most often a number went in where a text is wanted (`text.commas(n)` or `show(n)` makes one),
  or a mark is written the other way: a text, `","`, for `text.split`, `text.replace`, `text.before` and `text.after`;
  one byte, `','`, for `text.how_many`, `text.piece_at` and `text.nth`. Or a place, a count or a width was worked out with `/`,
  which gives a decimal: `floor(wide / 2)`.
- **What there is to call** is what the tables below list. What a file makes besides is a step of its own, which may change
  or go: the compiler never offers one, and says so when a call of one does not fit.
- **When it stops at a line,** `herbert: raffle.herb line 6: division by zero`, the file is named: it is yours, or one of the
  library's that was given something it cannot work with.
- **What a program prints** goes out with `print`, a line at a time; a long page goes out faster when it is built in a
  buffer with `extend`, `text.add_left`, `text.add_right` and `text.add_whole_right` and printed once with `linux.write_out`.
- **Text from outside,** out of a file, a feed or a file's name, may have codes in it that a terminal obeys:
  `linux.one_line(s)` is safe to print, and `linux.one_line(s) != s` asks whether it had any. Make it safe before
  measuring it or cutting it to a column, since the escapes take room. For a web page there is `text.html(s)`.
- **A text that grows** in a loop goes into a buffer. `concat` makes the whole text again each time round, which for
  many thousand lines takes seconds. So, to put the lines of a file back after a change, each
  with a plain `\n` at its end, whatever ended it before:

  ```herbert
  let page = new_buffer()
  for line in lines: do extend(page, line, "\n") end
  do files.save("todo.txt", freeze(page))
  ```
- **Money and shares.** `text.number("$1,249.50")` is 1249.5, a decimal, with or without the `$` and the comma, and
  `csv.number` and `json.number` read a cell and a value so. Sums of decimals are right to the cent up to a hundred trillion, and
  `places(total, 2)` writes one, `1249.50`; with its commas it is `text.dollars(round(total * 100))`, `$1,249.50`, which
  takes cents. The share that `part` has of `all`, once `all` is known not to be 0, is
  `concat(places(100 * part / all, 1), "%")`; shares that are each rounded may add up to 99.9% or 100.1%. That rounds
  twice, `/` to 16 digits and `places` to a tenth, and can be a tenth out once `all` is more than ten trillion. To round
  once, on the exact numbers, count the tenths as a whole number, with half of `all` put in before `floor` rounds down:
  `places(floor((1000 * part + floor(all / 2)) / all) / 10, 1)`, for a `part` from 0 up and numbers of up to nine quadrillion.
- **Cents as whole numbers** are what a map can have for a key: `text.without_point("$1,249.50", 2)` is 124950, as `csv.without_point`
  and `json.without_point` read a cell and a value, and `text.with_point(124950, 2)` is `1249.50`.
- **Below zero.** 500 - 620 is -120: `< 0` asks, and `text.commas`, `clock.duration_text`, `text.add_whole_right` and the rest
  write it with its minus sign. `text.whole`, `text.number`, `text.without_point` and what reads as they do (`csv.whole`,
  `csv.number`, `csv.without_point`, `json.whole`, `json.number`, `json.without_point`, [`program.option_whole`](#programherb)) read
  one. The span readers (`text.read_whole`, `text.read_whole_at`) read digits alone, from 0 up. A width or a count worked out below
  zero does no harm in this library ([the rule](#function-tables)); the language's own `buffer_fill` and `buffer_copy`
  stop the program. A place below zero is not the beginning: for the last 80 bytes of a text write `let at = count(s) - 80`
  and then `if at < 0: at = 0 end`.
- **Memory** that a program can no longer reach is used again, and there is nothing to write for it: a clock that writes
  date and time every second comes to some 140 MB in its first days and stays there. What a program holds at once has
  3.5 GiB in all. A file read as text takes twice its size while it is read, and its lines 16 bytes and more for each
  besides, so a file of 50,000,000 empty lines fits and one of 100,000,000 does not. A line, a piece or a word is a cut
  of its text. To keep one of each of thousands of files, copy it, `concat(line)`: the cuts leave holes between them
  that the next file does not fit into. ([The language guide](../docs/LANGUAGE.md), Memory, has the sizes and the
  times.)
- **A large file.** `files.read` takes a file of up to 1.87 GB, and `program.input` too, but from a pipe less than 1
  GiB. A program that needs 2 or 3 GB of standard input as one text writes
  `linux.input(stdin_read(), "cannot read the input\n")` in its `main`. One that only goes through its input, however
  large, reads it in steps, as [the program that reads for ever](#textherb) does. For a file that one opens it first,
  `let file = linux.open(linux.cstring(path), linux.o_cloexec(), 0)`, and reads from `file` instead of 0.

Programs written on it, to read or to start from: [election](../examples/election.md), [overdue](../examples/overdue.md)
(a spreadsheet and dates), [feedsheet](../examples/feedsheet.md) and [weather](../examples/weather.md) (JSON),
[countdown](../examples/countdown.md), [prompter](../examples/prompter.md) and [snake](../examples/snake.md) (the terminal's
window).

## Function tables

Results in parentheses are tuples, read with `.0`, `.1`, ... or given names, `let ok, value = text.read_whole(s)`; a function
that gives *nothing* is called with `do`. "-errno" is Linux's raw error, which `linux.is_error` tells from a result. A
*span* is the buffer `b` from `at` up to `stop`, `stop` not included. A *path* is a NUL-terminated buffer
(`linux.cstring(s)` makes one).

**Memory.** What a function makes is used again once the program lets go of it, so the tables say nothing of it but
where it is large. Three hold some for the whole run, for they put an address where it is kept:
[`child.put_argument`](#childherb) the argument, [`fault.ready`](#faultherb) the filter, and `file_io.save` the bytes it is
given, but only when it could not confirm the save before.

**Below zero, in every unit:** a count or a width counts as 0, so `text.first(s, -1)` and `text.repeat(s, -1)` are
empty, and in a column of width -1 a text stands as it is. A place or a piece is one that is not there, as one past the
end is: `text.nth(s, -1, ',')` is empty, `text.line_at(s, -1)` is an empty last line, and a loop that reads on from there
ends. But so many bytes of a buffer from a place must lie inside it, and so must an entry of a list kept in one
(`linux.poll_entry`, `child.put_argument`): with a number below zero they are refused, as they are past the end (the program
stops, or the answer is the function's error), and a new buffer of a size below zero stops it too. A
time to wait is no count: to `linux.poll`, `linux.poll_many` and `child.run` one below zero is no limit, so where it is
worked out, as `until - now` is, ask first whether it is still above 0. (To `clock.wait` it is no wait at all, and a
knock refuses a limit below 1.) And the places after a point that `text.without_point`, `csv.without_point` and `json.without_point` are
asked for go from 0 to 18: any other number of them stops the program.

**When a call of yours gives a library function the wrong kind of value,** the compiler marks the value in your file and
shows below it where the library uses it. For some functions it is the other way round, as when `"|"` is given
to `text.how_many` for the byte `'|'`: a line of `lib/text.herb` first, and under it your call, `'text.how_many' was called
here with (string, string)`. ERR 430 is a value of another kind than the one wanted: a number for a string, a string for
a buffer. ERR 437 is something else where a buffer is wanted, and ERR 430, 470 or 435 a buffer where a string is wanted.
ERR 490 and 494 are a decimal where an int belongs, 490 also the other way round. What the function takes out of an
array that you gave it is marked in the library first, and your call comes last: a line of `text.table` there says that
a cell is no text, or a row no array.

### linux.herb

| Function | Gives |
| --- | --- |
| `linux.is_error(r)` | true when `r` is a raw -errno (-4095 to -1) |
| `linux.largest()` | 9223372036854775807, 2^63 - 1: the largest number there is |
| `linux.die(message)` | never comes back: writes `message` (a string; include the newline) to stderr and exits 1. So `do linux.die(m)` may end a function or an arm that gives anything |
| `linux.bytes(size)` | a buffer of `size` zero bytes |
| `linux.in_range(b, offset, size)` | true when `size` bytes from `offset` lie inside `b` |
| `linux.require_range(b, offset, size)` | nothing, or stops the program with `linux: byte-buffer range is outside its allocation` |
| `linux.u16(b, o)`, `linux.u32(b, o)`, `linux.u64(b, o)` | the little-endian field at `o` |
| `linux.put16(b, o, v)`, `linux.put32(b, o, v)`, `linux.put64(b, o, v)` | nothing: stores the low bits of `v` at `o`, little-endian |
| `linux.copy(dst, offset, src, from, n)` | nothing: moves `n` bytes, overlap-safe |
| `linux.put_text(dst, offset, s)` | nothing: the bytes of string `s` into `dst` at `offset` (`text.put` also gives the offset after) |
| `linux.cstring(s)` | a path: `s` and a NUL |
| `linux.put_whole(b, offset, n)` | the offset after `n` written in digits, a minus sign first when it is below zero (the same as `text.put_whole`) |
| `linux.nul_end(b, from, limit)` | the first NUL at or after `from`, or `limit` |
| `linux.read_file(name, cap)` | (status, buffer, count): the whole file called `name`, a plain string and not a *path*, of at most `cap` bytes; status 0, -errno (-22 for a name with a NUL in it), or -27 when larger. The buffer holds the file's `count` bytes and no more: `linux.write_out(f.1)` prints it, `text.of(f.1, 0, f.2)` makes it a string for `text.line_at`. It takes `cap` bytes, however small the file |
| `linux.environment()` | the environment as a buffer, read once; it takes 1 MiB, and one that is larger stops the program |
| `linux.env(env, name)` | the value of `name` in `env`, `""` when absent or empty |
| `linux.hostname()` | the host name |
| `linux.arguments()` | (buffer, size): the command line, read once; it takes 64 KiB, and one that is longer, the program's name and a byte behind each argument counted, stops the program. [`program.arguments`](#programherb) takes any |
| `linux.argument(args, k)` | argument `k` (0 is the program) as a string, `""` when missing or empty |
| `linux.argument_count(args)` | how many arguments there are, the program included (1 when none was given) |
| `linux.clock_ms(clockbuf)`, `linux.clock_us(clockbuf)` | milliseconds, microseconds, on the monotonic clock (`clockbuf` at least 16 bytes), or -errno. It counts from no fixed moment: it is for lengths of time, never for the time of day |
| `linux.poll(fd, pollbuf, events, timeout)` | the events ready on `fd`, 0 after `timeout` ms (below zero: it waits without end; past 2^31 - 1, nearly 25 days, it is that), or -errno (`pollbuf` 8 bytes) |
| `linux.poll_entry(pollbuf, i, fd, events)`, `linux.poll_many(pollbuf, count, timeout)` | entry `i` written, `i + 1`; then how many of `count` entries are ready, 0 after `timeout` ms (as for `linux.poll`), or -errno. An entry takes 8 bytes of `pollbuf`; an `i` or a `count` it has no room for stops the program |
| `linux.send_all(fd, b, offset, count, pollbuf, clockbuf)`, `linux.read_exact(...)` | 0 once all `count` bytes moved on a connected socket within 5 s, or -errno |
| `linux.o_nonblock()`, `linux.o_cloexec()` | open's flags (reading is 0, so a file opened to read needs only these, or-ed with `\|`) |
| `linux.af_inet()`, `linux.sock_stream()`, `linux.sock_nonblock()`, `linux.sock_cloexec()`, `linux.ipproto_tcp()` | socket's numbers |
| `linux.sol_socket()`, `linux.so_reuseaddr()`, `linux.so_error()` | socket option level and names |
| `linux.msg_dontwait()`, `linux.msg_nosignal()` | send and receive flags |
| `linux.s_ifmt()`, `linux.s_ifreg()` | a stat's file-type bits and the regular file's value |
| `linux.open(path, flags, mode)` | open(2): a descriptor, or -errno |
| `linux.read(fd, b, at, count)` | read(2) into `b` at `at`: the count read, 0 at the end, or -errno |
| `linux.write_some(fd, b, at, count)` | write(2) from `b` at `at`: the count written, or -errno (`linux.write_some(1, b, 0, n)` prints `n` bytes) |
| `linux.write_all(fd, b, at, count)` | 0 once all `count` bytes are written, going on after a part or an interruption, or -errno, when some may have been; a `count` of 0 is 0 and `at` is not looked at |
| `linux.write_out(b)` | nothing: all that buffer `b` holds to standard output, with no copy; a write that fails ends the program with status 1 and no message |
| `linux.input(read, message)` | the text that was read: `linux.input(stdin_read(), message)` in `main`; a failed read ends the program as `linux.die(message)` does |
| `linux.done(text)` | writes the string `text` to standard output and ends the program with status 0, from any function; like `linux.die` it never comes back. A write that fails names the error on standard error and ends it with status 1, as `print`'s does |
| `linux.fail(message)` | `NAME: message` and a newline on standard error, NAME being the program's own, and the end of the program with status 1: the stop of an everyday program. Like `linux.die` it never comes back |
| `linux.program_name()` | the name the program was started by, without its folders |
| `linux.one_line(s)` | `s` made safe to show on one line, as `linux.fail` shows every message: a newline, a tab, a direction mark and whatever else a terminal obeys instead of showing it are written out as the language writes them, `\n` or byte by byte `\x1b`, `\xc2\x9b`, and so is a byte that is no part of a letter. What can be shown stays, so `linux.one_line(s) == s` asks whether all of it can |
| `linux.close(fd)` | close(2): 0 or -errno |
| `linux.fstat(fd, answer)` | fstat(2) into `answer` (144 bytes; st_mode is `linux.u32(answer, 24)`): 0 or -errno |
| `linux.statfs(path, answer)` | statfs(2) into `answer` (120 bytes): 0 or -errno |
| `linux.socket(domain, kind, protocol)`, `linux.connect(fd, address, size)`, `linux.bind(fd, address, size)`, `linux.listen(fd, backlog)` | socket(2), connect(2), bind(2), listen(2): a descriptor or 0, or -errno |
| `linux.accept(fd, address, size, flags)` | accept4(2): a descriptor, or -errno; `size` a 4-byte buffer set to the room in `address` first |
| `linux.send(fd, b, at, count, flags)`, `linux.receive(fd, b, at, count, flags)` | sendto(2), recvfrom(2) with no address: the count, or -errno |
| `linux.set_option(fd, level, name, b, value)`, `linux.get_option(fd, level, name, b)` | setsockopt(2), getsockopt(2) of a 32-bit option through `b` (4, 8 bytes): 0 or -errno; the value read is `linux.u32(b, 0)` |
| `linux.sleep(timespec)` | nanosleep(2) for the seconds and nanoseconds in `timespec` (16 bytes): 0 or -errno |

`linux.timeout`, `linux.transfer`, `linux.read_file_loop`, `linux.name_matches`, `linux.string_loop`, `linux.digits`,
`linux.letter_end`, `linux.letter_size`, `linux.letter_pair` and `linux.obeyed` are its internal steps.

Files are written by name with `files.save` and `files.add_to` ([files.herb](#filesherb)), which end the program when
they cannot, or with `files.try_save` and `files.try_add_to` in a program that must go on.

### text.herb

It reads two kinds of text. What `stdin_read`, `linux.argument`, `files.read` and `program.lines` give is a *string*,
or an array of them. What `linux.read` fills is a *buffer*, and a span is a part of a buffer, never of a string.

**Reading a string**

| Function | Gives |
| --- | --- |
| `text.line_at(s, at)` | (line, next): the line of string `s` from `at`, without its newline and a carriage return just before it; `next` is `count(s) + 1` when that line had no newline, so look at it before it goes into a `slice` |
| `text.piece_at(s, at, byte)` | (piece, next): `s` from `at` up to the next `byte` (`'\|'`) or the end; `next` is `count(s) + 1` after the last piece, so look at it before it goes into a `slice` |
| `text.nth(s, n, byte)` | piece `n` of `s`, from 0; `""` when there is none |
| `text.how_many(s, byte)` | how many times `byte` is in `s`, one less than its pieces |
| `text.word_at(s, at)` | (word, next): the next word; words are parted by any run of spaces, tabs, newlines and carriage returns; `""` when none is left |
| `text.trim(s)` | `s` without the spaces and tabs at either end |
| `text.first(s, most)` | the first `most` letters of `s`, none of them split; all of `s` when it has no more |
| `text.last(s, most)` | the last `most` letters of `s`, in the same way |
| `text.letter_count(s)` | how many letters `s` has |
| `text.width(s)` | how many columns of a screen `s` takes: two for a letter of Chinese, Japanese or Korean and for most emoji, also those that a second sign (U+FE0F) makes of a plain one, `⚠️` and `❤️`; none for a mark that is written above, below or on the letter in front of it (an accent typed on its own, most vowel signs of Thai), a joiner or the code of a colour that `terminal.paint` put in; one for any other. An emoji joined of several (a family, a skin tone) counts as its parts |
| `text.begins(s, p)`, `text.ends(s, p)` | true when the string `s` begins, ends with the string `p` |
| `text.read_whole(s)` | (ok, value): all of `s` as a whole number, zeros in front allowed; (false, 0) for anything else, a blank and a minus sign included, so trim a typed field first |
| `text.is_utf8(s)` | true when all of `s` is UTF-8. What a spreadsheet's plain `CSV` has for `é` is not |
| `text.read_whole_in(s, at, stop)`, `text.read_whole_in_strict(s, at, stop)` | `text.read_whole_at` and `text.read_whole_at_strict` (below) for part of a string |

Times and lengths of time are read and written by [clock.herb](#clockherb).

**Making a string**

| Function | Gives |
| --- | --- |
| `text.of(b, from, stop)` | the bytes of buffer `b` from `from` to `stop` as a string |
| `text.upper(s)` | `s` in capitals: a to z, and the letters past them in Latin, Greek, Cyrillic and Armenian that the languages of Europe use, so `Dvořák` is `DVOŘÁK`. It has as many bytes as `s`, so a place found in the one is the same place in the other; the few letters whose other form has another size stay as they are (`ß`, `ı`, `İ`), and so do the letters of Greek with the accents it had before 1982 (`ἀ`, `ῆ`), rare letters and the code of a colour |

**Taking a string apart and making one to show** ([the everyday
library](#the-everyday-library)). A *mark* is a string of one letter or more (`", "`), where a *byte* above is one byte
(`','`); an empty mark stops the program.

| Function | Gives |
| --- | --- |
| `text.split(s, mark)` | an array of the pieces of `s` between the marks, empty ones kept, one more than there are marks: `"a,b,,"` at `","` is `a`, `b`, and two empty; `""` is one empty piece |
| `text.split_lines(s)` | an array of the lines of `s`, as `text.line_at` reads them |
| `text.words(s)` | an array of the words of `s`, as `text.word_at` reads them: `count(text.words(s))` is how many |
| `text.letters(s)` | an array of the letters of `s`, each a text: `é` is one, where a `for` over `s` gives its two bytes |
| `text.place(s, mark, at)` | where `mark` first comes in `s` from `at` on, or `count(s)` when it does not, so what is there is `< count(s)`; the language's `find(s, mark)` looks from the start, and `has(s, mark)` asks whether it is in `s` at all |
| `text.last_place(s, mark)` | where `mark` last comes in `s`, or `count(s)` when it does not: with `let dot = text.last_place(name, ".")`, `slice(name, dot, count(name))` is `.txt`, and empty for a name without an ending. It is never below 0, so ask `has(s, mark)` first where the place behind the mark is wanted. A file's name without its folders, there or not, is the last piece: `let parts = text.split(path, "/")` and `get(parts, count(parts) - 1)`; take it before its ending, for a folder's name may have a point too. Stops when `mark` is empty |
| `text.replace(s, old, new)` | `s` with `new` in the place of each `old`, from the left; what it has put in is not looked at again. `s` itself stays as it was: `s = text.replace(s, old, new)`. Stops when `old` is empty |
| `text.before(s, mark)`, `text.after(s, mark)` | what stands before, after the first mark; stops when it is not in `s` |
| `text.trim_end(s)` | `s` without the spaces and tabs at its end |
| `text.is_whole(s)` | true when all of `s` is a whole number that fits in an int (-2^63 to 2^63 - 1), with commas at its thousands (`1,500`, `-1,500`), where `text.commas` puts them, or with none |
| `text.whole(s)` | that number; stops when it is not one, or too large. Where a program can name the line, it asks `text.is_whole` first; for a cell of a table there is `csv.whole` |
| `text.is_number(s)` | true when all of `s` is a number, with a point in it or none: `1,249.50`, `-30.25`, `.5`, `880`. A `$` in front (`$1,249.50`, `-$30.25`) is passed over; `48%` and `(30.25)` are none, nor is one of 10^143 or more |
| `text.number(s)` | that number, a decimal, rounded to 16 digits when it has more; stops when it is none. Every decimal reads back from its own text; for a cell of a table there is `csv.number` |
| `text.without_point(s, places)` | the same number to the nearest with `places` digits behind its point, as an int without the point: cents with 2, tenths with 1. A half goes away from 0. `places` must be from 0 to 18 or the program stops |
| `text.with_point(n, places)` | the other way: `1249.50` for 124950 and 2, `-0.05` for -5 and 2 |
| `text.dollars(cents)` | cents as money is written: `$1,249.50` for 124950, `-$0.05` for -5 |
| `text.lower(s)` | `s` in small letters, the letters `text.upper` knows; a Greek `Σ` at a word's end is `ς` by [Unicode’s rule](../docs/UNICODE.md), so `Α.Σ.` becomes `α.ς.` and `ΑΣ’Α` becomes `ασ’α` |
| `text.key(s)` | what `s` is when capitals do not count, for telling whether two names are the same, `text.key(a) == text.key(b)`, or for counting by name in a map, `do set(votes, key, get(votes, key, 0) + 1)` with `let key = text.key(name)`: `DVOŘÁK` and `Dvořák` have one key. Accents and blanks count, and `ß` is not `ss` ([how](../docs/UNICODE.md)). Show the name itself and not its key |
| `text.commas(n)` | `n` with its commas: `1,234,567`, `-1,234`; of a decimal too, in front of its point: `1,234,567.8` |
| `text.counted(n, one, many)` | a count with its word: `text.counted(n, "file", "files")` is `1 file`, `0 files`, `2,000 files` |
| `text.repeat(s, n)` | `s` `n` times over; stops when that could never be held |
| `text.left(s, width)`, `text.right(s, width)` | `s` with spaces after it (a name), before it (a figure), to `width` columns as `text.width` counts them; a longer `s` is whole |
| `text.middle(s, width)` | `s` in the middle of a column, the odd space behind it; a longer `s` is whole |
| `text.cut(s, width)` | `s` when it fits `width` columns, or else what leaves room for a `…` behind it, so that one sees that it was cut: `text.left(text.cut(name, 20), 20)` is a column that no name breaks |
| `text.table(rows, sides)` | an array of lines, one for each of `rows`, an array with an array of cells for each, every cell a text (`show(n)` or `text.commas(n)` makes one of a number): every column as wide as its widest cell, two spaces between two, none at a line's end. `sides` has a letter for each column, `l` where the cells stand at its left and `r` where they stand at its right, as figures do: `"lrr"`; a column it says nothing of is at the left, and any other letter stops the program. Cells may be painted. A tab or a line break is a space, including Next Line, Line Separator and Paragraph Separator. CR LF counts once |
| `text.wrapped(s, width)` | an array of lines up to `width` columns wide. A width below one counts as one. A two-column letter stands alone if only one column is available. Lines break between words where possible, cutting a word that cannot fit. Blanks at a break fall away, colour codes stay, and a tab becomes one blank. The original line ends stay |
| `text.quoted(s)` | `s` as a stop shows a text: in quote marks, cut after 60 letters, and with what is in it written as the language writes it, a quote mark `\"`, a newline `\n`, an escape code `\x1b` |
| `text.html(s)` | `s` made safe to stand in a web page, in its text or in the quote marks of a tag: `&`, `<`, `>`, `"` and `'` written as HTML wants them. It makes no address and no script safe |

**Adding to a buffer's end**

| Function | Gives |
| --- | --- |
| `text.add_left(b, s, width)` | the new length of buffer `b`; the string `s` added at the left of a column of `width`, as `text.width` counts, the spaces after it; a longer `s` is whole |
| `text.add_right(b, s, width)` | the same with `s` at the column's right, the spaces before it |
| `text.add_whole_right(b, n, width)` | the same with the number `n` in digits at the column's right, as figures stand |
| `text.add_to(out, s)`, `text.add_span(out, b, from, count)`, `text.add_whole(out, n)` | nothing: `s`, `count` bytes of buffer `b`, or `n` in digits added to the end of `out` |

**Reading a span of a buffer**

| Function | Gives |
| --- | --- |
| `text.up_to(b, at, stop, byte)` | the first `byte` from `at`, or `stop`: a line of a buffer ends at `text.up_to(b, at, stop, '\n')`, and a carriage return before that newline is still in it (`text.line_at` drops it, this does not) |
| `text.skip(b, at, stop)` | the first byte from `at` that is not a blank, or `stop` |
| `text.field(b, at, stop)` | (start, after): the next run of bytes that are not blanks; (stop, stop) when none is left. Only spaces and tabs part these, not a newline and not a separator: for `\|` it is `text.up_to` here, `text.piece_at` or `text.nth` for a string |
| `text.read_whole_at(b, at, stop)` | (ok, value, next): the digits from `at`, zeros in front allowed; `next == stop` when the span is all number. ok false with no digit or past 2^63 - 1, `next` then being the digit that did not fit: look at ok before reading on |
| `text.read_whole_at_strict(b, at, stop)` | the same, refusing a zero in front of another digit (`07`) |
| `text.starts(b, at, stop, s)` | true when the bytes of string `s` come at `at` |
| `text.is_exactly(b, at, stop, s)` | true when the span is exactly `s` |
| `text.is_digit(byte)`, `text.is_blank(byte)` | true for `0` to `9`; true for a space or a tab |
| `text.fits(value, digit)` | true when `value * 10 + digit` is below 2^63 |

**Writing at an offset**, into a buffer that already has the room (`linux.bytes(n)`; past its end, or in an empty
`new_buffer()`, the program stops with `linux: byte-buffer range is outside its allocation`)

| Function | Gives |
| --- | --- |
| `text.put(b, at, s)` | the offset after string `s`, written at `at` |
| `text.put_whole(b, at, n)` | the offset after `n` in digits |
| `text.put_padded(b, at, n, width)` | the offset after `n` with zeros in front to `width` digits (`07`) |

`text.gap`, `text.continues`, `text.past_letter`, `text.previous_letter`, `text.letter_end`, `text.letter_number`,
`text.letter_width`, `text.fitting`, `text.step`, `text.emoji_sign`, `text.code_step`, `text.fold`, `text.folds`,
`text.add_letter`, `text.range`, `text.among`, `text.from_hex`, `text.wide_letters`, `text.joining_marks`,
`text.digit_count`, `text.column_count`, `text.spaces`, `text.case_letter`, `text.put_case`, `text.ends_word`,
`text.letter_back`, `text.beside_has_case`, `text.case_ignorable`, `text.with_case`, `text.small_behind`,
`text.letter_capital`, `text.zeros_before`, `text.wrap_break`, `text.wrap_part`, `text.only`, `text.table_cell`,
`text.plain_cell`, `text.table_break`, `text.search`, `text.marked`, `text.read_without_point`, `text.read_decimal`, `text.power`,
`text.is_grouped` and `text.kept` are its internal steps.

A letter is a UTF-8 code point: é is one, an accent typed on its own one more, an emoji one (a flag two).
Each byte outside a whole letter counts as one letter too, in a list, a count or a cut. A `width` is
never letters but the columns that they take on a screen, so that what stands behind them stays in line: Japanese names
too, and words that are painted. How wide a letter is drawn is each terminal's own affair, and some differ over a few
signs: `⚠️` takes two columns here, and one in GNOME's terminals. What works it out adds some 10,600 bytes to a program
that sets a column, 4,300 of them two tables made from [Unicode's](../docs/UNICODE.md).

Whether `p` stands at `at` in `s` is `text.begins(slice(s, at, count(s)), p)`.

A table, whatever its cells hold:

```herbert
use text

func main():
    let rows = [["COUNTY", "VOTES", "SHARE"], ["Ashby", "5,612", "71.3%"], ["Bell, North", "1,322", "16.8%"], ["Peña", "940", "11.9%"]]
    for line in text.table(rows, "lrr"): do print(line) end
end
```

```
COUNTY       VOTES  SHARE
Ashby        5,612  71.3%
Bell, North  1,322  16.8%
Peña           940  11.9%
```

All lines, fields or words at once come from `text.split_lines`, `text.split` and `text.words`. To step through them one at a
time, keeping none, lines are walked with `while at < count(s)`, for a newline at the end starts no line; fields with
`<=`, or an empty last one is lost. This one prints each field of a line, cut to a column, and how many letters it has:

```herbert
use linux, text

func main():
    let s = "A1|cold open| Dvořák at the museum |"
    let out = new_buffer()
    let at = 0
    while at <= count(s):
        let field = text.piece_at(s, at, '|')
        at = field.1
        do text.add_left(out, text.upper(text.cut(text.trim(field.0), 12)), 14)
        do text.add_whole_right(out, text.letter_count(field.0), 4)
        do extend(out, "\n")
    end
    do linux.write_out(out)
end
```

```
A1               2
COLD OPEN        9
DVOŘÁK AT T…    22
                 0
```

**A program that reads for ever** (a pipe, a socket) keeps what it reads in one buffer. A line made a string with
`text.of` is the plain way to go on; the fast one is to go over the buffer by positions. This one reads lines
`name|number` from standard input for as long as they come, and makes nothing new but each name, once it is safe to show:

```herbert
use linux, text

-- One line of input, from at up to stop: name|number.
func row(out, input, at, stop):
    if stop > at and buffer_get(input, stop - 1) == '\r': stop = stop - 1 end
    let bar = text.up_to(input, at, stop, '|')
    let n = text.read_whole_at(input, bar + 1, stop)
    if not n.0 or n.2 != stop:
        do stderr_write("votes: a line that is not name|number\n")
        return
    end
    do shorten(out, 0)
    do text.add_whole_right(out, n.1, 8)
    do extend(out, "  ", linux.one_line(text.of(input, at, bar)), "\n")
    do linux.write_out(out)
end

func main():
    let input = linux.bytes(256)
    let out = new_buffer()
    do buffer_fill(out, 300, 0)
    let have = 0
    while true:
        let got = linux.read(0, input, have, buffer_length(input) - have)
        if linux.is_error(got): do linux.die("votes: cannot read standard input\n") end
        if got == 0:
            if have > 0: do row(out, input, 0, have) end
            return
        end
        have = have + got
        let at = 0
        let stop = text.up_to(input, 0, have, '\n')
        while stop < have:
            do row(out, input, at, stop)
            at = stop + 1
            stop = text.up_to(input, at, have, '\n')
        end
        have = have - at
        do buffer_copy(input, 0, input, at, have)
        if have == buffer_length(input): do linux.die("votes: a line is longer than 255 bytes\n") end
    end
end
```

`Lee|87` comes out as `      87  Lee`. The last line may come without a newline, a line may come in two reads, and
the carriage return of a line that ends CR LF is taken off by hand. The column writers take a string or a number, not a
span: here the name goes last on its row, where it needs no column. To put a name in a column, give
`linux.one_line(text.of(input, at, bar))` to `text.add_left`.

**Tenths in a column**: `votes` of `total`, in percent, for a total of up to ten trillion (above that, [Money and
shares](#the-everyday-library) has the exact form). A program that runs once writes
`text.right(places(100 * votes / total, 1), 6)`. For one that goes on, `b` is made once, `let b = linux.bytes(24)` before
the loop, and a row then takes nothing from the heap:

```
    do shorten(b, 0)
    let stop = extend(b, places(100 * votes / total, 1))
    if stop < 6: do buffer_fill(out, 6 - stop, ' ') end
    do text.add_span(out, b, 0, stop)
    do extend(out, "%\n")
```

A line made of strings and numbers is shorter with the language's own `extend` and `concat` ([the language
guide](../docs/LANGUAGE.md), Text). The `text.put` writers are for a buffer written at fixed offsets and for a padding
width the program works out. A line is built by passing each writer's result on, then printed:

```herbert
use linux, text

func main():
    let line = linux.bytes(64)
    let at = text.put(line, 0, "up ")
    at = text.put_whole(line, at, 2)
    at = text.put(line, at, " days, 6:")
    at = text.put_padded(line, at, 5, 2)
    at = text.put(line, at, "\n")
    do linux.write_some(1, line, 0, at)
end
```

prints `up 2 days, 6:05`.

### files.herb

Paths are strings, of at most 4,095 bytes. Every function but the three that give the line back stops the program when it
cannot do its work, and names the file and the reason. The path comes first: a line of text given in its place, with its
line break, is refused as the name of a new file. A path with the byte 0 in it, where Linux would cut it short and find
another file, is refused everywhere.

| Function | Gives |
| --- | --- |
| `files.read(path)` | all of the file as text, byte for byte; a link is followed. Any size that the heap still has room for twice, so 1.87 GB at most; past that it stops and says so, or the program ends out of memory |
| `files.lines(path)` | an array of its lines, without their newlines (or a carriage return just before one), and without the byte order mark, three bytes nobody sees, that a spreadsheet may put in front of the first |
| `files.save(path, s)` | nothing: the file is now `s`, whole or not at all: `s` goes into a new file in the same folder, onto the disk, and then takes the name in one step. What it keeps and where it stops is below |
| `files.add_to(path, s)` | nothing: `s` at the end of the file, which is made when it is not there. `s` brings its own `\n`. Programs that add with this go one after another; where Linux gives no lock for that (some network disks), it stops and adds nothing. Stops at a link, a folder and a file this user may not write. When only a part of `s` fits, the stop says that a part is in the file: it stays there, since taking it out could take another program's text with it. A file it had to make stays too |
| `files.try_save(path, s)`, `files.try_add_to(path, s)` | the same two for a program that must go on: `""` when it is done, and else the line that would have ended the program, `cannot save notes.txt: the disk is full`. Keep it, `let why = files.try_save(...)`, and look: under `do` nobody sees that nothing was saved |
| `files.save_trouble(path)` | that line without a save, or `""` when one would go well as things are: to ask before a long piece of work, or before much is typed. Nothing is there afterwards that was not. A full disk shows only when `s` is written. It is about a save: an adding to a file that is there already goes well also in a folder where no file can be made. For an adding there is no such question, only `files.try_add_to` |
| `files.there(path)` | true when a file or folder is there, false when nothing is, as for an empty name; stops when Linux will not say |
| `files.names(path)` | an array of the names in the folder, in no order (`rising` puts them in one): files, and folders and links too, which `files.read` or `files.save` may stop at. To work through files, take `files.under` |
| `files.kind(path)` | what is there: `"file"`, `"folder"`, `"link"` wherever it leads, `"other"` (a pipe, a device) or `"nothing"`, as for an empty name; stops when Linux will not say |
| `files.under(path)` | an array of `files.Found` (`path`, `size` in bytes), one for each plain file in the folder and the folders inside it, in no order; links, and what goes away or becomes a link meanwhile, are left out, and only `path` itself may lead through a link. A folder it may not read stops it, and so does one too deep: each folder on the way down stays open, and Linux as a rule lets a program have 1,024 files open. A path of more than 4,095 bytes is given too, but nothing here opens a file by it |
| `files.checksum(path)` | the file's SHA-256 checksum, 64 hex digits; read in steps, so a file of any size (about 15 MB a second) |
| `files.make_folder(path)` | nothing: the folder is there, with those above it that were not. One that is there already stays as it is. Stops when something else has the name, and at a line break in a new one, as a save does |
| `files.rename(path, to)` | nothing: the file or folder at `path` is at `to` now. `to` is a path as the first is: `files.rename("box/old.txt", "box/new.txt")` leaves it in `box`, and `"new.txt"` alone would move it out, to the folder the program was started in. It may go to any folder of the same disk. Nothing is ever written over: when something is at `to`, both stay as they were and it stops. It stops at a line break in a new name, as a save does |
| `files.home()` | the home folder of whoever started the program, as `/home/ann`, for a file that the program keeps: `concat(files.home(), "/.blocks-best")`. Stops when the variable `HOME` does not say |

**What a save keeps.** An old file's owner, group and permissions, those given to people by name (an ACL) too; a second
name (a hard link) keeps the old bytes. Not kept: other marks a program may have hung on the file (extended attributes).
Because it is a new file that takes the old one's place, a save stops, where `files.add_to` would go on, in a folder
this user may not write in and at a file that belongs to someone else or to a group this user is not in, for the new one
could not be theirs. It stops too at a link, a folder, anything else that is not a plain file, and a file this user may
not write.

The old file's owner, group and permissions are read once `s` is on the disk, and looked at again just before the new
file takes the name. When another program has changed them between the two, or has taken the file away, or has made one
where there was none when the save began, the save stops and leaves that as it is. After the last look there is still an
instant, a few calls to Linux long, in which such a change is not seen and is lost. What another program writes into the
old file during a save is lost in any case: the file is what the last save made it.

After a stop the old file is as it was, and nothing is left beside it; also not when the program is stopped half
way, by Ctrl-C or `kill -9`, but for the instant between the new file's getting a name and its taking the old one's
place. On a disk that has no files without a name (some network and USB disks) a program stopped half way leaves
`.herbert-save-NUMBERS.tmp`.

A folder that cannot be made, a name that cannot be changed and a file that cannot be read end the program also when it
has a window open: save first what must not be lost. A file that perhaps cannot be read is tried with
[`linux.read_file`](#linuxherb), whose status is 0 or an error that `files.reason` puts into words. A name with the
byte 0 in it gives -22 before any file is opened.

A program that keeps a file of its own, and goes on when that cannot be:

```herbert
use files, program

func main():
    let best = concat(files.home(), "/.best-score")
    let why = files.save_trouble(best)
    if why != "": do print("Your points will not be kept: ", why) end
    let more, points = program.ask("How many points? ")
    if not more: return end
    why = files.try_save(best, points)
    if why == "": do print("Kept.") else: do print("Not kept: ", why) end
end
```

`files.take(fd, name)` is `files.read` for a descriptor already open, `files.unmarked(s)` is `s` without a byte order
mark, and `files.reason(error)` the words for a raw -errno. `files.new_reason`, `files.unmade`, `files.cannot`,
`files.refuse`, `files.fail`, `files.unfit`, `files.path`, `files.look`, `files.facts_kind`, `files.size`, `files.open`,
`files.await`, `files.target`, `files.no_signal`, `files.folder_of`, `files.put`, `files.save_steps`, `files.meanwhile`,
`files.self`, `files.people`, `files.rights`, `files.same`, `files.permit`, `files.list`, `files.walk` and
`files.digest` are its internal steps.

### program.herb

| Function | Gives |
| --- | --- |
| `program.arguments()` | an array of what was typed after the program's name |
| `program.usage(wants)` | never comes back: `usage: NAME wants` on standard error, status 1 |
| `program.options(page)` | a `program.Options`: what was typed after the name, read by the lines of the help page (below). Its field `rest` is an array of the words that are no option, in order |
| `program.given(asked, "--sort")` | whether that option was typed |
| `program.option(asked, "--kind", other)` | the text that stood behind it, or `other` when it was not typed |
| `program.option_whole(asked, "--top", other, least, most)` | the whole number behind it, with commas or without, or `other`; stops at anything but one from `least` to `most` |
| `program.help(asked)` | never comes back: the page on standard output, status 0, for somebody who asked for it. To say that something was left out there is `program.usage` |
| `program.lines()` | an array of all the lines of standard input, up to its end, as `files.lines` gives a file's; a second call finds none left |
| `program.input()` | all of it as one text, for `csv.of`, `json.of` or `text.words`; without the byte order mark in front |
| `program.ask(prompt)` | (more, line): prints `prompt` (to standard output, so into the file when that goes to one) and waits for one line; (false, "") at the end of the input. A byte order mark in front of the line is dropped. What comes after the line is still there to read |
| `program.piped()` | true when standard input is a file or another program, false at a keyboard |

**Options** are told once, as the lines of the help page, and the program reads them by it. `largest.herb`:

```herbert
use files, program, text

func main():
    let asked = program.options([
        "largest FOLDER: the largest files in it, and in the folders inside it",
        "",
        "  --top N         how many to show; 10 unless you say",
        "  --ending END    only files whose names end so: --ending .jpg",
        "  --names         their names alone",
        "  --help          this page"
    ])
    if count(asked.rest) != 1: do program.usage("FOLDER   (largest --help says more)") end
    let top = program.option_whole(asked, "--top", 10, 1, 1000)
    let found = new_array(files.Found)
    let sizes = new_array(int)
    for file in files.under(get(asked.rest, 0)):
        if text.ends(file.path, program.option(asked, "--ending", "")):
            do add(found, file)
            do add(sizes, file.size)
        end
    end
    for i, file in falling(found, sizes):
        if i == top: break end
        if not program.given(asked, "--names"): do write(text.right(text.commas(file.size), 14), "  ") end
        do print(file.path)
    end
end
```

- **A line that begins with a dash and a name** tells of an option: its name, one blank and a word in capitals when
  something must stand behind it, then two blanks or more, and what it is for. An option has one name, so no
  `-o, --out FILE`, and what belongs behind it cannot be left out, so no `[FILE]`; a bracket inside the word, `N[KMG]`,
  is a part of it. The other lines only stand on the page; one that carries an example on begins with a word.
- **What may be typed:** `largest --top 20 photos`, `largest photos --top=20`. A value that begins with a dash needs the
  `=`, `--ending=-small.jpg`, or it is taken for an option typed wrong. But `-` alone and a number below zero, `-5`, are
  no options and need none. Nor is what follows a lone `--` an option, whatever it looks like. A whole number may have
  commas at its thousands.
- **`--help`, `-h` and `help` as the only word** print the page and end the program with status 0, whether the page tells
  of them or not; a page may have an `-h` of its own. A file that is called `help` is given as `./help`.
- **What is wrong ends the program** in words: `largest: there is no option --tpo; did you mean --top?`, an option that is
  there twice, one that lacks what belongs behind it, and one with something behind it that takes nothing. So does a slip
  of the program's own: a line that cannot be read, or an option it asks for and the page does not have.

Standard input that cannot be read stops the program with the reason. So do the three that read it when they would wait
for the keyboard while the window is taken over: there it is [`terminal.ask`](#terminalherb). `program.seen`,
`program.bad_line`, `program.dashes`, `program.told`, `program.place`, `program.dashed`, `program.take`, `program.no_option`,
`program.apart` and `program.asked` are its internal steps.

### random.herb

| Function | Gives |
| --- | --- |
| `random.new()` | a `Random` with a seed from Linux, another each time, kept in its field `seed` |
| `random.seeded(seed)` | a `Random` whose every number the seed settles: the same seed, the same run |
| `random.below(r, n)` | a number from 0 up to `n`, `n` left out, each as likely as any other; stops when `n` is below 1 or past 2^62 |
| `random.pick(r, a)` | one of the things in the array `a`; stops when it is empty |
| `random.shuffle(r, a)` | nothing: `a` itself put in another order, each as likely as any other |

For games, samples and draws, never for a password: whoever knows the seed knows the run. `random.bits` is its
internal step.

**The rule,** so that a program in another language can have the same run, and which stays as it is: the numbers are
SplitMix64's, 64 bits each, the seed being its first state. `random.below(r, n)` takes the next one without its two
lowest bits, `x >> 2`, takes another as long as it is not below the last multiple of `n` up to 2^62, and gives
`x % n`. `random.pick` is the item at `random.below(r, count(a))`. `random.shuffle` goes from the last place down to the
second, and lets each item change places with the one at `random.below(r, place + 1)`.

### csv.herb

Tables as spreadsheets save them. The first row names the columns. This program reads `results.csv`, with a column
`County` and a column `Votes` and whatever else, prints the votes of each row and adds them up:

```herbert
use csv, linux, text

func main():
    let t = csv.read("results.csv")
    let county = csv.column(t, "county")
    let votes = csv.column(t, "votes")
    let total = 0
    for i, row in t.rows:
        do print(text.left(linux.one_line(get(row, county)), 14), text.right(text.commas(csv.whole(t, i, votes)), 8))
        total = total + csv.whole(t, i, votes)
    end
    do print(text.left("Total", 14), text.right(text.commas(total), 8))
end
```

```
Ashby            5,612
Bell, North      1,322
Peña               940
Total            7,874
```

With `1.204` for a county's votes it prints the rows before that one and stops: `tally: results.csv, row 3: "Votes" is
"1.204", and a whole number is wanted there`.

| Function | Gives |
| --- | --- |
| `csv.read(path)` | the table in the file, a `csv.Table`: `names`, an array of the texts in the first row that has anything in it, and `rows`, an array with an array of cells for every row after it |
| `csv.of(s)` | the same from the text `s`: `csv.of(program.input())` is what is piped in, and `csv.of("county,votes")` a new table without rows. Stops at the name of a file, `results.csv` |
| `csv.there(t, name)` | whether there is a column of that name, for a program that asks before it adds one; stops when there are two |
| `csv.column(t, name)` | the place of the column of that name, for `get(row, place)`; blanks round the name and capitals (as `text.key` compares them) make no difference, so `Σ`, `σ` and `ς` are one name, as `A` and `a` are. Stops when there is none, and says which there are, or when there are two. Ask once, before the loop |
| `csv.whole(t, i, place)` | the whole number in row `i` of `t.rows`, as [`text.whole`](#textherb) reads it, blanks round it aside; its stop names the file, the row and the column, and it stops for a row or a column that is not there |
| `csv.number(t, i, place)` | any number there, a decimal, as `text.number` reads it |
| `csv.without_point(t, i, place, places)` | the same as `text.without_point` reads it: `csv.without_point(t, i, paid, 2)` is an amount in cents |
| `csv.where(t, i)` | where row `i` of `t.rows` was read, for a stop of your own: `results.csv, row 7`, the number a spreadsheet shows beside it, and `results.csv, new row 1` for one added since. The number alone is `get(t.numbers, i)`, for a row that was read. Both go by the place, so ask before rows are taken out or put in another order |
| `csv.save(path, t)` | nothing: the table as the whole of the file, new or in place of an old one, [as `files.save` does it](#filesherb). Stops, and leaves the old file as it is, at a row with more cells than there are names, at a name or a row that is not in UTF-8, at two columns of one name (as `csv.column` compares them), when no column has a name, and at a `t.mark` that is none of the three |
| `csv.written(t)` | the same as a text, to print or to send on |

Names and rows are arrays like any others, so a column is added by a name and a cell for every row, and a row by its
cells in order. A program that adds a column and saves the file finds it there the next time, so it asks first. To add to
a file that is there, read it, add to `t.rows` and save it:

```herbert
    if not csv.there(t, "in"):
        do add(t.names, "in")
        for row in t.rows: do add(row, "") end
    end
    let place = csv.column(t, "in")
    for row in t.rows: do set(row, place, "yes") end
    do csv.save("checked.csv", t)

    let best = csv.of("county,votes")
    do add(best.rows, ["Ashby", show(5612)])
    do csv.save("best.csv", best)
```

- **What it reads.** Cells in quote marks, with commas, line breaks and doubled quote marks in them; lines that end in LF,
  CR LF or CR; the byte order mark. Commas, semicolons or tabs, by the first row: a tab outside quote marks means tabs,
  more semicolons than commas mean semicolons. A cell is text, kept letter for letter: `001` stays `001`, and blanks stay
  too (`text.trim` takes them off).
- **Rows.** A row shorter than the names gets empty cells, so `get(row, place)` always finds one: a spreadsheet may leave out
  the commas behind a row's last word. So a comma forgotten between two cells shows only in what is then in the wrong
  one. Cells behind the last name are let go when there is nothing in them but blanks, for a spreadsheet may write commas
  too many as well. Rows with nothing in them but blanks are left out, and counted by `csv.where`.
- **A file cut off** on its way, or while another program was writing it, is found when the last row has too few cells
  and no line end behind it: that stops. One cut inside its last cell, or right behind a row, looks whole.
- **Numbers where semicolons part the cells.** People who save such files write 3,5 for three and a half, so `3,500` could
  be either, and `csv.whole`, `csv.number` and `csv.without_point` stop at a comma there.
- **Where it stops,** with the file and the row, rather than guess: a quote mark that is never closed, something behind a
  closing one, a blank in front of one (`Council, "Lee, Ann"`), something in a cell behind the last name, letters that are
  not UTF-8 (Excel's plain `CSV` has them: save it as `CSV UTF-8`), a file with nothing in it.
- **A title above the names** is taken for the names; `csv.column` then stops and shows it. **A file without names** loses
  its first row to `t.names`. Put them in front: `csv.of(concat("name,tickets\n", files.unmarked(files.read(path))))`,
  with the mark the file has between them.
- **Dates** in an American spreadsheet are written `12/18/2026`, and [`clock.us_date`](#clockherb) reads them.
- **What it saves** has the mark it was read with (`t.mark`: `","`, `";"` or `"\t"`; set it to change it), quote marks
  only where they are needed, and the byte order mark when there is a letter past ASCII, without which Excel shows `é` as
  `Ã©`. What a spreadsheet makes of a cell is its own doing: it shows `001` as 1, and works out what begins with `=`.
- **Read again,** what was saved is the same table, whatever its cells hold, but for three things a file cannot say. A
  row with nothing in it but blanks is left out, a row shorter than the names has empty cells, and one column alone
  shows no mark, so its `t.mark` is `","` again and `3,500` in it a whole number.

A row of five cells takes some 310 bytes besides the text, which is held twice: 135,000 rows, a file of 5 MB, take 52 MB.
`csv.parse`, `csv.line_ends`, `csv.next`, `csv.nothing_to`, `csv.cell`, `csv.single`, `csv.mark`, `csv.mark_name`,
`csv.refuse`, `csv.row`, `csv.called`, `csv.look`, `csv.figure`, `csv.need`, `csv.unfit`, `csv.made`, `csv.put` and
`csv.is_plain` are its internal steps.

### clock.herb

Dates, times of day and lengths of time, and the clock on the wall. This one times a show backwards. It reads a line for
each story, its length and its name, and says when each must start so that the show ends when it is told to:

```herbert
use clock, linux, program, text

func main():
    let given = program.arguments()
    if count(given) != 1: do program.usage("END < STORIES") end
    let lines = program.lines()
    let at = clock.time(get(given, 0))
    for line in lines: at = at - clock.duration(text.before(line, " ")) end
    for line in lines:
        do print(text.right(clock.time_text(at), 10), "  ", linux.one_line(text.after(line, " ")))
        at = at + clock.duration(text.before(line, " "))
    end
    do print(text.right(clock.time_text(at), 10), "  OFF THE AIR")
end
```

Given `:20 COLD OPEN`, `2:10 MINE FIRE LATEST`, `3:15 WEATHER` and `:40 GOODNIGHT`, a line each,
`herbert run backtime.herb 6:58:30PM < show.txt` prints:

```
6:52:05 PM  COLD OPEN
6:52:25 PM  MINE FIRE LATEST
6:54:35 PM  WEATHER
6:57:50 PM  GOODNIGHT
6:58:30 PM  OFF THE AIR
```

All three are whole numbers, so `+`, `-` and `<` do the work:

- **A date** is the number of a day. `date + 7` is a week on, and
  `do print(clock.date("2027-05-11") - clock.today(), " days")` says how many are left.
- **A time of day** is seconds after midnight. **A length of time** is seconds. `end - runs` is when to start, and if
  that is before midnight, or after the next, it still comes out as the clock shows it then, up to 100 hours either way:
  from there on it is taken for a slip, and stops the program. How long it is from one time to another that may be past
  midnight is `(end - start) % 86400`.

| Function | Gives |
| --- | --- |
| `clock.today()`, `clock.time_of_day()` | the date, and the time of day, here |
| `clock.stamp()` | both as text, `2026-12-23 18:30:00`, for a line of a log |
| `clock.date(s)` | the date written `2026-12-23`; stops when `s` is not one |
| `clock.date_from(year, month, day)` | the same by its numbers; stops at one no calendar has, such as 2027, 2, 29 |
| `clock.year(date)`, `clock.month(date)`, `clock.day(date)` | its parts, as numbers |
| `clock.us_date(s)` | the date written `12/18/2026`, the month first, as in the United States; `2/3/27` too: a year of two digits is taken as Excel takes it, 00 to 29 for 2000 to 2029 and 30 to 99 for 1930 to 1999. Stops when `s` is not one |
| `clock.weekday(date)`, `clock.month_name(month)` | `Wednesday`, and `December` for 12; stops when `month` is not from 1 to 12 |
| `clock.days_in(year, month)` | how many days that month has, 29 for February 2028. Give a year from 1000 to 9999 and a month from 1 to 12. Anything else stops the program |
| `clock.date_text(date)`, `clock.long_date(date)` | `2026-12-23`, and `Wednesday, December 23, 2026` |
| `clock.short_date(date)` | `Wed Dec 23`, for a list |
| `clock.time(s)` | the time of day written `6:30 PM`, `6:30:15 p.m.`, `6 PM`, `18:30` or `18:30:00`; stops when `s` is not one, and `018:30` is none: an hour has two digits at most. Without AM or PM it is the 24-hour clock, so `6:30` is in the morning |
| `clock.time_text(time)`, `clock.time_24(time)` | `6:30 PM` (`6:30:15 PM` when there are seconds), and `18:30:00`, always eight letters, for a column |
| `clock.duration(s)` | the length written `1:30`, `:30` or `1:02:30`, in seconds; stops when `s` is not one. `1:30` is a minute and a half |
| `clock.duration_text(seconds)` | `1:30`, and from an hour on `1:02:30`; `-0:35` below zero |
| `clock.is_date(s)`, `clock.is_us_date(s)`, `clock.is_time(s)`, `clock.is_duration(s)` | true when `s` is one, for a program that names the line itself |
| `clock.moment(s)` | the moment that feeds and web services write as `2026-12-23T23:30:00Z` or `2026-12-23T18:30:00-05:00`, in seconds since 1970; the difference of two is how long lies between. Stops when `s` is not one, and when it does not say its zone |
| `clock.is_moment(s)` | true when `clock.moment(s)` would accept `s`, including a mail or HTTP date with a zone |
| `clock.moment_now()` | the moment it is now, in the same count: `clock.moment_now() - clock.moment(s)` is how many seconds ago a story went up, and `clock.moment(s) > clock.moment_now()` whether an embargo still holds |
| `clock.at(moment)` | (date, time of day) here at that moment: the story of `23:30:00Z` went up at 6:30 PM in New York |
| `clock.wait(seconds)` | nothing, after that many seconds; at once for 0 and below |
| `clock.wait_until(time)` | nothing, when the clock here next shows `time`, as an alarm clock does: at once if it shows it now, tomorrow if it has just been. In a loop it wants a second's wait behind the work: *Every day at six*, below |
| `clock.milliseconds()` | a count of thousandths of a second: how long a thing took is one taken after it less one taken before. By itself it means nothing |

- **12/18/2026** is for `clock.us_date`. `clock.date` refuses it, since in most countries the day comes first: whoever
  writes the program knows where its dates are from, and the date itself does not say. To write one back so:
  `concat(clock.month(date), "/", clock.day(date), "/", clock.year(date))`.
- **More of the calendar,** with the numbers alone: `date % 7` is the day of the week, 0 for Sunday, so `date - date % 7`
  is the Sunday of its week; `date - clock.day(date) + 1` is the first of its month; and
  `text.after(clock.long_date(date), ", ")` is `December 23, 2026`.
- **Every day at six.** The clock shows a time for a whole second, so a loop that only waited for it
  would go round thousands of times in that second:

  ```herbert
      while true:
          do clock.wait_until(clock.time("6:00 PM"))
          do files.add_to("log.txt", concat(clock.stamp(), "  on the air\n"))
          do clock.wait(1)
      end
  ```
- **One for the other.** A time or a length given where a date is wanted ends the program, and so does a date given where
  a time of day is: `rundown: 739973 was used as a time of day, and is the date 2026-12-23`. So does a moment given for
  either; `clock.at` makes both of one. It goes by how large the number is, so there are slips it cannot see:
  - a length from 101:21:18 to 1014:27:39 given for a date, and a moment of the first weeks of 1970: up to January 5 for a
    time of day (from December 27 on), and then up to February 12 for a date.
  - a moment beside `clock.time_of_day()`, which is the time of day: `clock.moment(s) > clock.time_of_day()` holds for ever, and
    `clock.moment_now()` is what is meant.
  - `2:10` read by `clock.time`, which makes ten past two in the morning of it. A length is read by `clock.duration`.
  - `date + 3600`, which is a day ten years on, and `clock.duration_text` of a date or of `later - earlier`, for days are
    not seconds.
- **Shown as it is** a date is only a number, 739973, and a time of day too: `clock.date_text` and `clock.time_text` make
  text of them.
- **The years** are 1000 to 9999, by today's calendar all the way back.
- **Blanks** around a date or a time are refused, as `text.read_whole` refuses them: `text.trim` first.
- **The nights the clocks change.** What the clock shows is right on the second. But a day is always counted as 86,400
  seconds, so times worked out across the change are an hour off. `clock.wait_until` is right on those nights too; a time
  that is skipped (2:30 in March) comes an hour later.
- **Where "here" is:** what the variable `TZ` says (`TZ=Europe/London herbert run rundown.herb`), or else the computer's own zone.
  A `TZ` that names no zone ends the program.

Its internal steps are the names not in the table.

**Mail and web dates.** `clock.moment` also reads dates as written in mail and HTTP headers (RFC 5322
and RFC 9110). A numeric offset or one of `GMT`, `UT`, `UTC`, `Z`, `EST`, `EDT`, `CST`, `CDT`, `MST`,
`MDT`, `PST` and `PDT` gives the zone. The weekday may be left out. A two-digit year falls in 1950–2049.
This prints `2026-12-24 9:40:34 AM` in New York.

```herbert
use clock

func main():
    let s = "Thu, 24 Dec 2026 09:40:34 -0500"
    if clock.is_moment(s):
        let date, time = clock.at(clock.moment(s))
        do print(clock.date_text(date), " ", clock.time_text(time))
    end
end
```

### terminal.herb

A program that takes over the terminal window: keys one by one, a whole page drawn at a time, a line typed in it, a menu.
And, in any program, words in colour and the window's width. Whatever way the program ends, the window is given back as
it was. This one walks about. It draws a page, waits for a key, changes something and draws again, as every such program
does:

```herbert
use terminal, text

func main():
    let screen = terminal.open()
    let x = floor(screen.wide / 2)
    let y = floor(screen.high / 2)
    let key = ""
    while key != "q":
        do terminal.draw(screen, concat(text.repeat("\n", y), text.repeat(" ", x), terminal.paint("@", "bold yellow")))
        key = terminal.key(screen)
        if key == "up" and y > 0: y = y - 1 end
        if key == "down" and y < screen.high - 1: y = y + 1 end
        if key == "left" and x > 0: x = x - 1 end
        if key == "right" and x < screen.wide - 1: x = x + 1 end
    end
    do terminal.close(screen)
    do print("Good-bye")
end
```

**While the window is taken over only `terminal.draw`, `terminal.ask` and `terminal.menu` show anything:** what is printed
with `print` comes out when it has been given back. A page is ordinary text, with a newline after each line: put it
together with `concat`, or with `extend` in a buffer made once. There is no cursor to move and nothing to wipe; what the
new page does not have is gone.

A game or a clock also goes on when no key is pressed. It says until when it waits, and moves when that moment has come;
a key pressed before then does not put it off:

```herbert
use clock, terminal, text

func main():
    let screen = terminal.open()
    let x = 0
    let next = clock.milliseconds() + 200
    let key = ""
    while key != "q":
        do terminal.draw(screen, concat(text.repeat(" ", x), "o"))
        key = terminal.key_until(screen, next)
        if key == "":
            x = (x + 1) % screen.wide
            next = clock.milliseconds() + 200
        end
    end
end
```

Its next moment is counted from now, not from the last one: a loop that is always behind its moment never hears a key.

| Function | Gives |
| --- | --- |
| `terminal.open()` | takes the window over and gives a `Terminal`, whose fields `wide` and `high` say how many columns and lines it has now. Stops when there is no terminal, and when it is taken over already |
| `terminal.draw(screen, page)` | nothing: `page`, text or a buffer, on the whole window. Lines too long for it are cut, and so are those below its last: [`text.wrapped`](#textherb) parts a text into lines that fit. Drawn over the old page in one piece, so nothing flickers |
| `terminal.key(screen)` | the next key, as text, however long it takes: the letter itself (`"a"`, `"é"`, `" "`), or its name: `"up"`, `"down"`, `"left"`, `"right"`, `"enter"`, `"escape"`, `"tab"`, `"backspace"`, `"delete"`, `"home"`, `"end"`, `"page up"`, `"page down"`; or, for Ctrl with a letter, `"ctrl-s"`, `"ctrl-z"` and so on, [but for five](#ctrl). Also `"resize"` when the window has another size, or the program was halted and goes on |
| `terminal.key_until(screen, moment)` | the same, but `""` once it is that moment, as [`clock.milliseconds()`](#clockherb) counts: 1000 of them are a second. A key that is waiting by then is for the next call |
| `terminal.ask(screen, prompt)` | (more, line), as `program.ask` gives it: the line typed in the window, up to Enter, which may be empty; (false, "") when Escape is pressed. It stands on the line of the page that is `prompt` and nothing more, in colour or not, or at the bottom when there is none. Left, Right, Home and End go along it, Backspace and Delete take a letter out. A tab between two letters, as when cells of a spreadsheet are pasted, is a blank. The page drawn last stays in sight, also when the window gets another size meanwhile; of one longer than 500 lines that many are kept, or as many as `high` said when it was drawn, if that is more. The program stands still until then, a clock on its page too. A long text that is pasted shows when all of it has come |
| `terminal.menu(screen, title, choices)` | the place in the array `choices`, from 0, of the one taken with the arrows and Enter; -1 when Escape is pressed. It starts at the first one, every time it is called, so it is for taking one thing and not for marking many. Longer than the window, it moves along. Stops when there is nothing to choose from |
| `terminal.close(screen)` | nothing: the window as it was, and then what the program printed meanwhile. For a program that goes on after it: one that only ends need not call it |
| `terminal.paint(s, style)` | `s` in a style of plain words: `"red"`, `"bold green"`, `"white on red"`. The colours are black, red, green, yellow, blue, purple, cyan, white and grey. Any other style stops the program: `""`, `"red on"`, two colours for one thing. It needs no `terminal.open`, and then gives plain `s` when standard output is no terminal; `""` stays `""` |
| `terminal.shows()` | whether what the program prints is seen in a terminal's window, true, or goes to a file or another program, false. No `terminal.open` is needed |
| `terminal.width()` | how many columns that window has now, for a program that only prints; 80 when there is none. In a window taken over it is `screen.wide` |

A form: each question stands in the page, and the line is typed behind it.

```herbert
use terminal

func main():
    let screen = terminal.open()
    let page = "A new clip\n\n"
    let answers = new_array(string)
    for question in ["Name:   ", "Length: ", "Reel:   "]:
        do terminal.draw(screen, concat(page, question, "\n\nEnter: go on   Escape: leave"))
        let more, answer = terminal.ask(screen, question)
        if not more: do process_exit(0) end
        page = concat(page, question, answer, "\n")
        do add(answers, answer)
    end
    do terminal.close(screen)
    do print(join(answers, ", "))
end
```

A list to pick from. This one shows what is in the folder where it is started, and then the text of the file taken:

```herbert
use files, linux, terminal

func main():
    let names = rising(files.names("."))
    let shown = new_array(string)
    for name in names: do add(shown, linux.one_line(name)) end
    let screen = terminal.open()
    let at = terminal.menu(screen, "Which file?", shown)
    do terminal.close(screen)
    if at < 0: do stop("nothing was picked") end
    do write(files.read(get(names, at)))
end
```

The menu gives a place, and `get(names, at)` is the name itself, whatever was shown for it. Take names from `files.names`
or `files.under` and never from lines, such as `ls` prints: a name may have a line break in it (`linux.one_line` shows it
as `\n`), and one half of it may be the name of another file.

- **How it ends.** At its own end, at a stop, at a fault, at Ctrl-C and when it is asked from outside to stop, the window is
  put back, and whoever started the program sees the same exit status or signal as without all this. `terminal.open`
  sees to it: the program goes on in a new process, and the one that was started waits for it and puts things right. Only
  a `kill -9` of that one leaves the window as it is; type `reset` then.
- <a id="ctrl"></a>**Ctrl-C is no key.** It ends the program, also one stuck in a loop, so save what must be saved before you
  ask for a key. Ctrl with any other letter is told, Ctrl-Z and Ctrl-S too, which act on nothing here, but for four that are
  told as other keys, since a terminal may send the same for both: Ctrl-H is `"backspace"`, Ctrl-I `"tab"`, Ctrl-J and
  Ctrl-M `"enter"`. A line's end pasted from Windows, a carriage return and a newline, is one `"enter"`, and so is Enter
  with Ctrl-J as the next key, however late.
- **Halted from outside** (`kill -TSTP`), the program gives the window back the next time it waits for a key, and halts.
  `fg` lets it go on: it takes the window over again, and the next key is `"resize"`, for the page is gone. `kill -STOP`,
  which no program sees coming, leaves the window as it is; type `reset` then too.
- **What is printed meanwhile,** by a stop too, comes out when the window has been given back. There is room for 1 MiB of
  it and a little more: a `print` that does not fit ends the program with status 1, and a line says so. Output that
  goes to a file or another program goes there at once.
- **Files and pipes.** Keys and page go by the terminal itself, so standard input and output are free for lists and
  results. Read what is piped in before `terminal.open`, or after it; but `program.ask` and `program.lines` stop when they
  would wait for the keyboard of a window that is taken over. `terminal.paint` gives plain `s` when standard output is not
  a terminal, so a report has colours on the screen and none in the file. While the window is taken over it always paints:
  paint what belongs on the page after `terminal.open`.
- **Another size.** `"resize"` needs no line of its own in a loop that draws, waits and draws again. After it, `wide` and
  `high` are the new ones. `terminal.ask` and `terminal.menu` see to it themselves.
- **What a page may hold.** Colours, and tabs, which become spaces. Every other byte that a terminal would obey shows as a
  `?`, and the letters behind it as themselves, so a file with a strange name cannot wipe the window. Each byte outside a
  whole UTF-8 letter shows as one `?` too. A letter takes as many columns as [`text.width`](#textherb) gives it.
- **Columns.** The codes of a colour take no room in a column: `text.left(terminal.paint(name, "red"), 14)` is as wide as
  `text.left(name, 14)`. But `text.first` and `text.letter_count` count them as the letters they are: cut first, then paint.
- **Keys not told** (F1, Alt, the mouse) are passed over whole. Ctrl with a sign or a digit is what the terminal makes of
  it: nothing, the sign itself, or another key, as Ctrl-[ is Escape and Ctrl-? often Backspace. Shift or Ctrl held with an
  arrow changes nothing.

`terminal.take`, `terminal.is_terminal`, `terminal.held`, `terminal.ours`, `terminal.seen`, `terminal.control`, `terminal.place`,
`terminal.split`, `terminal.give_back`, `terminal.least`, `terminal.measure`, `terminal.send`, `terminal.byte`,
`terminal.drop`, `terminal.whole_key`, `terminal.escape`, `terminal.named`, `terminal.draw_again`, `terminal.fill`, `terminal.lay`,
`terminal.columns`, `terminal.without_breaks`, `terminal.no_style`, `terminal.colour`, `terminal.line_of`, `terminal.plain`,
`terminal.letter_start`, `terminal.move` and `terminal.typed` are its internal steps.

### json.herb

JSON, the format that feeds and web services speak. This prints the stories of a saved feed and how long each one runs:

```herbert
use clock, json

func main():
    let feed = json.read("feed.json")
    do print(json.as_text(feed, "title"))
    for story in json.items(feed, "items"):
        let by = "staff"
        if json.there(story, "authors.0.name"): by = json.as_text(story, "authors.0.name") end
        do print(clock.duration_text(json.whole(story, "seconds")), "  ", json.as_text(story, "title"), " (", by, ")")
    end
end
```

Given this as `feed.json`:

```json
{"title": "Two Rivers News at Six",
 "items": [{"title": "Council votes 4\u20133", "seconds": 95, "authors": [{"name": "Ana Dvořák"}]},
           {"title": "Snow by morning", "seconds": 40, "authors": null}]}
```

it prints:

```
Two Rivers News at Six
1:35  Council votes 4–3 (Ana Dvořák)
0:40  Snow by morning (staff)
```

A **path** is the names in objects and the places in lists, from 0, with a dot between: `items.0.authors.0.name`. It starts
at the value given with it, and `""` is that value itself. A story from `json.items` is a value like the whole feed is,
so the same functions ask it. When nothing is at the path, or another kind of thing than was asked for, the program
stops: `headlines: feed.json: there is no "titel" in items.0, which is an object with title, seconds, authors`.

| Function | Gives |
| --- | --- |
| `json.read(path)` | the JSON in the file at `path`: a `Json`, `v` below |
| `json.of(s)` | the JSON in the text `s`; `json.of(program.input())` is what is piped in, and `json.of("{}")` and `json.of("[]")` are a new object and a new list |
| `json.named(name, s)` | as `json.of(s)`, with the source called `name` in later messages |
| `json.try(name, s)` | `(true, value, "")` or `(false, empty, why)` with a reason on one safe line. Later questions can still stop the program |
| `json.try_within(name, s, most, until)` | also limits the total names and values to `most` and stops reading at `until` by `linux.clock_ms`. Zero for either means no such limit |
| `json.as_text(v, path)` | the text there, or a number the way it is written, `72.40` |
| `json.whole(v, path)` | the whole number there; `5.0` and `1e3` are whole, `72.4` stops the program |
| `json.number(v, path)` | the number there, a decimal: `72.4`, and 5.0 for `5`; 16 digits of it, and `1e400` is too large and stops the program |
| `json.without_point(v, path, places)` | the number there to the nearest with `places` digits after its point, without the point, [as `text.without_point` gives it](#textherb): of `72.46`, 72 with 0 places, 7246 with 2 (cents) |
| `json.is_true(v, path)` | true when `true` is there, false when `false` is |
| `json.items(v, path)` | an array of the values in the list there, or in the object there, to go through with `for` |
| `json.names(v, path)` | an array of the names in the object there, in the order of its `json.items` |
| `json.there(v, path)` | whether there is a value at `path`; `null`, JSON's word for no value, is none. Ask it first where one may be missing. A name asked of a list with something in it (`authors.name`) stops the program all the same: that is a slip in the path |
| `json.kind(v, path)` | `"text"`, `"number"`, `"list"`, `"object"`, `"bool"` or `"null"` |
| `json.at(v, path)` | the value there, to ask further: `let now = json.at(all, "properties.periods.0")` |
| `json.put_text(v, name, s)` | nothing: the text `s` goes in at the end of `v`, its quotes and line ends written as JSON has them |
| `json.put_whole(v, name, n)`, `json.put_number(v, name, x)` | nothing: the same with the whole number `n`, with `x`, a decimal or a whole number |
| `json.put(v, name, value)` | nothing: the same with any other value: one made here, one from a file that was read, or one written out, `json.of("true")`, `json.of("null")`. Not a bare `40`, `12.99` or `"Ann"`: those go in with the three above |
| `json.save(path, v)` | nothing: `v` as the whole of the file, on one line, [as `files.save` does it](#filesherb) |
| `json.written(v)` | the same as a text, to print or to send on; of what was read, the numbers and texts are as they stood in the file |

**Making.** Start with an empty object or list, or with one that was read, and put things in at its end; a list's things
have no name, so theirs is `""`. This keeps every score of a game, and begins the file when there is none:

```herbert
    let scores = json.of("[]")
    if files.there("scores.json"): scores = json.read("scores.json") end
    let new = json.of("{}")
    do json.put_text(new, "name", "Ann")
    do json.put_whole(new, "points", 40)
    do json.put(scores, "", new)
    do json.save("scores.json", scores)
    do print(count(json.items(scores, "")), " scores so far")
```

- **What is there stays.** An object has each name once, so a second `json.put` of one stops the program. To change a
  value, or to put it in where it may not be there yet, make the object anew without it, and put it in last:

  ```herbert
      let old = json.read("settings.json")
      let new = json.of("{}")
      let values = json.items(old, "")
      for i, name in json.names(old, ""):
          if name != "volume": do json.put(new, name, get(values, i)) end
      end
      do json.put_whole(new, "volume", 7)
      do json.save("settings.json", new)
  ```

  The values come from `json.items`, by their place, and not by their names from `json.at`: a name may be empty, and
  as a path that is the whole object.
- **What went in is a copy.** Fill a list or an object before it goes into another: to put more into it afterwards stops
  the program, because the other would not have it. Only a whole document can be put into, not a part of one.
- **A name with a dot in it** needs nothing special: in `{"main.py": {"size": 2}}` the path is `main.py.size`. The
  longest name that fits is taken, and no other tried: with `a.b` and `a` both in an object, `a.b.c` looks inside `a.b`
  alone (`json.at(json.at(v, "a"), "b.c")` is the other way). When an object that was read has one name twice, a path
  leads to the last, and `json.names` and `json.items` show both. A thing whose name is empty is reached from
  `json.items`.
- **Text** comes out as UTF-8, whatever escapes it was written with. A byte order mark in front of a file is passed over.
  Half of a `\u` pair, which a feed that cuts an emoji in two leaves behind, comes out as � (U+FFFD). A file that is not
  UTF-8 stops the program at the byte.
- **Memory.** 50 MB of stories take some 150 MB of the 3.5 GiB and half a second, a list of 25 million bare numbers 1
  GB, and `json.items` 56 to 72 bytes more for each value it gives. Asking for one number, for `true`, or whether a
  value is there takes none, `json.at` 40 bytes, and a text only when it is written with a backslash in it. (Where names
  of an object on the way are written so, up to four times the longest of them comes on top, once.) A document may be
  nested as deep as it likes. Looking a name up, or putting one in, goes through the names of its object: to visit all
  of a large object use `json.names` and `json.items`. When more has been put into a document, the next question reads
  all of it again: ask first and put afterwards, not in turns by the thousand.

Its internal steps are the names not in the table.

**When the text might be bad.** This prints `4` and then reports the missing value at column 11.
Check the result before asking for a field.

```herbert
use json

func main():
    for s in ["{\"count\": 4}", "{\"count\": }"]:
        let ok, v, why = json.try("report.json", s)
        if ok: do print(json.whole(v, "count")) else: do print(why) end
    end
end
```

### sha256.herb

| Function | Gives |
| --- | --- |
| `sha256.new()` | a `Sha256`: the standard's tables and the room one checksum needs |
| `sha256.of(s, data, from, count)` | nothing: works out the checksum of the `count` bytes of `data` from `from` (which must lie inside `data`) and keeps it in `s` |
| `sha256.hex(s)` | the checksum last worked out, as a string of 64 hex digits (`0`-`9`, `a`-`f`) |
| `sha256.put_hex(s, out, at)` | the offset after those 64 digits, written into `out` at `at` |
| `sha256.byte(s, i)` | byte `i`, 0 to 31, of the checksum last worked out |

`sha256.four`, `sha256.turn` and `sha256.block` are its internal steps, and `sha256.start` and `sha256.finish` the two
ends of a checksum taken in steps, as `files.checksum` takes it. The checksum of a file read with
`linux.read_file`:

```herbert
use linux, sha256

func main():
    let file = linux.read_file("bootstrap/seed/gen1.seed", 16777216)
    if file.0 != 0: do linux.die("cannot read the file\n") end
    let s = sha256.new()
    do sha256.of(s, file.1, 0, file.2)
    do print(sha256.hex(s))
end
```

### folder.herb

| Function | Gives |
| --- | --- |
| `folder.own(under, stem)` | (status, path, name, dirfd): a new folder `under/stem-NUMBER` (strings) that only its owner may look in, NUMBER being the process's, then with `-2` to `-20` after it when the name is taken. `dirfd` is the folder at `under`, open (it may be reached through a link): `folder.delete(dirfd, linux.cstring(name))` takes the new folder away again. Status 0, or -errno with both strings empty and the same -errno for `dirfd` (-17 when twenty are in the way) |
| `folder.open(path)` | a descriptor for the folder at `path`, or -errno; a link, even to a folder, and anything that is not a folder are -20 |
| `folder.delete(dirfd, name)` | 0 once what is called `name` inside the open folder `dirfd` is gone, a folder with everything under it, or -errno, some of it perhaps removed by then. `name` is a path of one name: an empty name, `.`, `..` and a name with a slash are -22, a `dirfd` that is not a descriptor -9, a name that is not there -2, folders more than 100 deep -40, and a folder where something is mounted is left with all that is in it, -18 |
| `folder.is_dots(b, at)` | true when the NUL-terminated name at `at` in `b` is `.` or `..` |

`folder.delete_at` is its internal step.

### child.herb

| Function | Gives |
| --- | --- |
| `child.new()` | a `Child`: the room Linux answers in. `c.none` is the empty path, for a folder or a file not given; `c.peak` is the last program's peak memory in KiB as Linux reports it, which is for holding a program to a ceiling of tens of MiB or more: it is often 0 for a very small program |
| `child.new_arguments(count)` | room for `count` arguments, the program's own name the first |
| `child.put_argument(argv, i, value)` | nothing: makes the path `value` argument `i` of `argv` (what is appended to `value` afterwards is not seen); an `i` that `argv` has no room for stops the program. `value` stays for the whole run, its length and some 40 bytes: a program that starts others for years makes the arguments that stay the same once |
| `child.run(c, folder, path, argv, input, output, errors, seconds)` | (how, value) once the program at `path` has ended: (0, its exit status), (1, the signal that ended it; 14 is the time limit of `seconds`, 0 or below for none), (2, 0) when it could not be started, (3, 0) when its folder could not be entered or a file opened, (4, 0) when Linux made no new process. `folder`, `input`, `output` and `errors` are paths or `c.none`; `folder` is entered first, so the others are looked up from there. The caller's own standard input, output and error may be closed |

`child.point` and `child.high` are its internal steps.

### fault.herb

Makes chosen system calls fail on purpose, for checks, with a Linux seccomp filter: a short list of instructions
Linux runs at every system call, answering "give this error instead" or "go on". Its header says what it assumes and
what it cannot do (no "only the second time", no record of the calls made). Requires `linux.herb`. Used by the cases
in `checks/libraries.cases` that make a save, a rescue copy, a checkpoint, the compiler's `fwriter` and a knock meet a
failed call, and by `checks/helper.herb`, which fails the helper's accepts.

| Function | Gives |
| --- | --- |
| `fault.new()` | a `Fault` that fails nothing yet (it stops a program that calls Linux the 32-bit way) |
| `fault.fail(f, number, error)` | 0, or 0 - 22 when `error` is past 4095 or `f` is full: every call `number` gives `error` and is not done (error 0: gives 0, not done) |
| `fault.fail_equal(f, number, error, arg, value)` | the same, only when argument `arg` (0 to 5) is exactly `value`, all 64 bits |
| `fault.fail_above(f, number, error, arg, value)` | the same, only when argument `arg` is above `value`, unsigned (a descriptor above 2: any but the first three) |
| `fault.ready(f)` | the address of the finished filter; rules may be added after and it called again. The filter stays for the whole run, some 4 KB for each new `Fault` |
| `fault.start(program)` | 0 or -errno: the filter is on this program, for good, and for everything it starts |

`fault.put` and `fault.room` are its internal steps. A filter sees an argument's whole 64-bit register, while Linux
reads an `int` argument from its low half only: a call made with a 32-bit move (such as `AT_FDCWD`, -100, in
`fwriter`) shows the filter 4294967196, so an equal test on `0 - 100` does not match it.

### stage.herb

A terminal of its own for a check, and a program on it: the check presses the keys and sees the page as a person would,
an accent typed on its own with its letter. Requires `linux.herb` and `text.herb`. Used only by the cases of
`terminal.herb` in `checks/libraries.cases`.

| Function | Gives |
| --- | --- |
| `stage.new(wide, high)` | a `Stage`, twice: `s.on` is true in the program, which now has a terminal of its own, and false in the check |
| `stage.wait(s, words)` | nothing, once `words` stand on a line of a finished page; after 20 seconds the check ends and shows the page |
| `stage.press(s, keys)`, `stage.signal(s, signal)`, `stage.resize(s, wide, high)` | keys typed, a signal to the program, another size of the window |
| `stage.look(s)`, `stage.line(s, row)` | nothing, the page printed, each line between two bars; one line of it as text |
| `stage.finish(s)` | nothing: waits for the program's end and prints how it ended, whatever it did not put back, and the page |

`stage.lost`, `stage.control`, `stage.least`, `stage.blank`, `stage.read`, `stage.see` and `stage.obey` are its internal
steps.

### figures.herb

Make the records once, at startup, and read into them as often as you like. Temperatures are in millidegrees Celsius, as
Linux gives them.

| Function | Gives |
| --- | --- |
| `figures.new_scan()` | a `figures.Scan` for reading `/proc` files |
| `figures.read_stat(scan, path)` | (readable, total, busy) from a `/proc/stat` file: the first eight counters' sum, and it less idle and iowait; the eight counters stay in `scan.counts` |
| `figures.read_meminfo(scan, path)` | (usable, MemTotal, MemAvailable) in KiB from a `/proc/meminfo` file; a total of zero is unusable |
| `figures.read_name(scan, path)` | the length of the name file's first line, cut at 64 bytes, into `scan.name`; 0 when unreadable |
| `figures.percent(part, whole)` | `part / whole` as a whole percent, a half rounding up, exact however large they are (`whole` above 0, `part` from 0 to `whole`) |
| `figures.tenths(n, unit)` | `n / unit` to a tenth, a half rounding up, for `places(x, 1)`: with 1048576, `n` KiB in GiB. Rounded once, on the exact numbers (`n` from 0 up, less than 10^15 units) |
| `figures.new_disk(path)` | a `figures.Disk` for the disk holding `path`, a plain string (`""` for none: statfs refuses it) |
| `figures.statfs(disk)` | (asked, blocks, bfree, bavail, frsize) from statfs, f_bsize for an f_frsize of 0 |
| `figures.disk_figures(disk, ok, blocks, bfree, bavail, frsize)` | nothing: sets `disk.state` (1 shown, 2 not), `used` and `avail` (blocks), `percent`, `size` and `free` (KiB), as `df` works them out |
| `figures.disk_read(disk)` | nothing: the two above, again |
| `figures.disk_percent(used, avail)` | in use over in use and free (both nonnegative, their sum below 2^63), rounded up to a whole percent as `df` does. 0 with nothing in use and some free, 100 with neither |
| `figures.kib(n, f)` | (fits, KiB): `n` blocks of `f` bytes, rounded down, without forming `n * f` |
| `figures.read_small(path, b)` | (readable, count): the start of a file into `b`, opened without blocking |
| `figures.read_value(path, b)` | (plain, value): a file holding one whole number and at most one newline |
| `figures.hwmon_path(b, root, which, file)` | the offset of the NUL after `root/hwmonN/file`, written into `b` |
| `figures.hwmon_name(path, b)` | the length of a hwmon name file, less one newline; 0 when unreadable |
| `figures.new_heat()`, `figures.new_sensor()` | a `figures.Heat` (drive, processor, a 32-byte line and the drive timer) with nothing found, and one `figures.Sensor` |
| `figures.heat_find(heat, root)` | nothing: `root` a plain string; finds the first `nvme` and the first `k10temp` (else `coretemp`) in `root/hwmon0` to `hwmon63`, and the drive's `temp1_max` and `temp1_crit` (0 for none: missing, not plain, 0 or above 200000) |
| `figures.sensor_found(sensor, root, which, kind)`, `figures.limit(path, b)` | its steps: a sensor found at `hwmonN` (kind 1 nvme, 2 k10temp, 3 coretemp); a limit read |
| `figures.sensor_read(sensor, b)`, `figures.heat_read(heat)` | nothing: a sensor's `temp1_input` again (state 1 and `reading`, or 2 for n/a); both of them |
| `figures.drive_sample(heat)` | reads the drive on the first call and keeps its result, including n/a, for `heat.drive_refresh_ms` (60000 by default) on the monotonic clock. A clock error gives n/a without asking the drive |
| `figures.degrees(milli)` | whole degrees, a half rounding up |
| `figures.shade(state, reading, warning)` | a drive's colour: 0 green, 1 amber within 10 °C under `warning`, 2 red at or above it, 3 grey when `state` is not 1; `warning` 0 is none (green) |
| `figures.reply_longest()` | 150: the longest version-2 line, its newline included |
| `figures.reply_put(b, cpu, memory, disk, drive)` | the length of the version-2 line written into `b` from 0, for two readings as `figures.read_stat` and `figures.read_meminfo` give them, a `figures.Disk` and the drive's `figures.Sensor` |
| `figures.put_half(b, at, reading)`, `figures.put_drive(b, at, drive)` | its steps: a part, two numbers or `unavailable`; the drive's part |
| `figures.new_reply()` | a `figures.Reply` to read replies into |
| `figures.reply_read(r, b, n)` | true when the first `n` bytes of `b` are exactly a line of version 1 or 2, within its rules, and `r` then filled (`version`, `cpu`, `total`, `busy`, `memory`, `mem_total`, `mem_available`, `disk`, `used`, `free`, `drive` 0 none, 1 n/a, 2 `reading` and `limit`) |
| `figures.reply_half(b, at, stop)`, `figures.reply_space(b, at, stop)` | its steps: one part (well-formed, given, first, second, next); a space next |

The other functions (`figures.stat_byte`, `figures.mem_byte`, `figures.feed`, `figures.read`, ...) are the
scanner's internal steps.

### canvas.herb

Draw in memory, without opening a window. Coordinates are whole pixels from the top left.
`x` grows to the right, `y` down. A `canvas.Canvas` has `width` and `height` and a `pixels`
buffer. Each row follows the one above it. At `(y * c.width + x) * 4` are four bytes,
red, green, blue and alpha. Keep the channels as they are even when the pixel is clear.

Each side must be from 1 to 16,384 pixels, with at most 67,108,864 pixels in all.
Making, cutting out, resizing or importing a picture of any other size stops the program.
Drawing outside the picture does nothing. Drawing a color over another lets the one
underneath show through according to the new one's alpha. A color with alpha 255
covers it entirely. One with alpha 0 leaves it as it was.

```herbert
use canvas, png

func main():
    let paper = canvas.new(240, 80, canvas.rgb(248, 250, 252))
    let ink = canvas.rgb(24, 43, 67)
    do canvas.circle(paper, 40, 40, 24, canvas.rgb(24, 159, 154))
    do canvas.draw_text(paper, "Ready", 84, 26, 4, ink)
    do png.save("ready.png", paper)
end
```

| Function | Gives |
| --- | --- |
| `canvas.rgba(r, g, b, a)` | one whole number with red in the high byte and alpha in the low byte. A channel below 0 becomes 0 and one above 255 becomes 255 |
| `canvas.rgb(r, g, b)` | the same with alpha 255 |
| `canvas.red(color)`, `canvas.green(color)`, `canvas.blue(color)`, `canvas.alpha(color)` | the named channel, 0 to 255 |
| `canvas.blend(under, over)` | the color of `over` drawn over `under`, including the resulting alpha |
| `canvas.new(width, height, bg)` | a new picture filled with `bg`. Use 0 for clear black |
| `canvas.at(c, x, y)` | the color there, or 0 outside |
| `canvas.put(c, x, y, color)` | nothing. Replaces the pixel, alpha and all |
| `canvas.paint(c, x, y, color)` | nothing. Draws over the pixel |
| `canvas.clear(c, color)` | nothing. Replaces every pixel with `color` |
| `canvas.rect(c, x, y, w, h, color)` | nothing. Fills a rectangle `w` across and `h` down, starting at `(x, y)` |
| `canvas.frame(c, x, y, w, h, thickness, color)` | nothing. Draws the border inside the rectangle, the corners once. When the sides meet, fills the rectangle. A width, height or thickness of 0 or less draws nothing |
| `canvas.line(c, x0, y0, x1, y1, color)` | nothing. Draws a line one pixel wide, including both ends |
| `canvas.circle(c, cx, cy, radius, color)` | nothing. Fills the disc about `(cx, cy)`, one pixel at radius 0 and none below 0 |
| `canvas.blit(dst, dx, dy, src)` | nothing. Draws `src` over `dst` starting at `(dx, dy)`. A picture drawn over itself is copied first |
| `canvas.crop(c, x, y, w, h)` | a new picture of that rectangle, clear black where it runs off the edge |
| `canvas.scale(c, width, height)` | a new picture of this size, taking the nearest pixel with no mixing |
| `canvas.to_x11(c, out)` | nothing. Resizes the buffer `out` for a 32-bit little-endian X11 `ZPixmap` and fills it with blue, green, red and a zero for each pixel. Alpha is dropped. Use a separate buffer to keep the original |
| `canvas.from_x11(pixels, width, height)` | a new opaque picture from those bytes. Stops if the buffer is short |
| `canvas.draw_text(c, s, x, y, scale, color)` | nothing. Draws five by seven dots per printed ASCII byte, a box for other bytes. Each dot is a square of `scale` pixels to a side, each advance six dots. A newline starts nine dots down at the original `x`. A carriage return does nothing |
| `canvas.text_width(s, scale)` | the widest line in pixels, leaving off the final gap. Empty lines take 0. A scale of 0 or less gives 0 and draws nothing |

### png.herb

Read and write PNG files as [pictures](#canvasherb). A path here is a text. For a program
that must keep going on a bad file, take the two answers apart and check `why` first.

```herbert
let picture, why = png.read("map.png")
if why != "":
    do print(why)
    return
end
do print(picture.width, " by ", picture.height)
```

| Function | Gives |
| --- | --- |
| `png.encode(c)` | a new buffer holding a complete PNG. Opaque pictures use eight bits each of red, green and blue. Others keep eight bits of alpha too |
| `png.decode(bytes)` | a picture and `""` from a complete PNG buffer, or a clear 1 by 1 picture and a one-line reason |
| `png.read(path)` | the same pair from a regular file of at most 256 MiB. A reason for failure names the file |
| `png.must_read(path)` | the picture alone. Stops with the reason on failure |
| `png.save(path, c)` | nothing. Writes the PNG in one step as `files.save` does and stops on trouble |
| `png.try_save(path, c)` | `""` on success, or the reason the save failed, as with `files.try_save` |

The reader takes all the gray, palette, RGB and alpha layouts of RFC 2083, including
packed samples, 16-bit samples, transparency keys and Adam7 interlacing. It checks
chunk order and checksums, unpacks exactly the rows the header calls for, and
refuses bytes after the end. The [canvas limits](#canvasherb) apply, with at most
256 MiB of sample bytes before conversion, apart from the filter bytes. Each chunk
can hold at most 256 MiB too. The picture keeps the colors and transparency at eight
bits per channel. Other information such as comments and color profiles is skipped.

The writer tries five ways to filter each row, then packs the rows with a 32 KiB
window and fixed Huffman codes. Leave room in memory for the picture, the rows
and the packed file together. Saving also makes a text of the file's bytes.

### jpeg.herb

Read a JPEG as an opaque [canvas](#canvasherb), or write a canvas as a baseline
JFIF file. Paths and file bytes are strings. Each side can be 1 to 8,192 pixels,
with at most 16,777,216 pixels in all. A failed read gives a clear 1 by 1 canvas
and a reason. Check the first answer before using the picture.

```herbert
use jpeg

func main():
    let ok, pic, why = jpeg.read("photo.jpg")
    if not ok: do print(why) return end
    do print(pic.width, " by ", pic.height)
    do jpeg.save("copy.jpg", pic, 85)
end
```

| Function | Gives |
| --- | --- |
| `jpeg.decode(bytes)` | `(true, pic, "")` on success or `(false, pic, why)` on failure |
| `jpeg.read(path)` | the same three answers from a regular file of at most 256 MiB. A reason names the file |
| `jpeg.must_read(path)` | the picture alone. Stops with the reason on failure |
| `jpeg.encode(pic, quality)` | a string containing the complete JPEG. Stops on an invalid picture size |
| `jpeg.try_save(path, pic, quality)` | `""` on success or a reason on failure |
| `jpeg.save(path, pic, quality)` | nothing. Replaces the file in one step as `files.save` does, stopping on failure |

The reader takes baseline and extended sequential Huffman JPEG (SOF0 and SOF1).
It reads gray or YCbCr with full color resolution, half across, half down or
half both ways. It handles separate scans, 8- and 16-bit quantization tables,
restart markers and the default Huffman tables for Motion JPEG. It rounds
12-bit samples to eight bits. Progressive, arithmetic and CMYK pictures are
refused. Comments, color profiles and orientation metadata are skipped.

The writer keeps full color resolution (4:4:4) and drops alpha. Paint over
a background first if transparency matters. The whole-number quality is
limited to 1 through 100. Higher values usually keep more detail and take
more space. Even 100 can change colors slightly.

### sound.herb

Make audio in memory. A `sound.Clip` holds a sample rate (`rate`), one or two
`channels`, a count of `frames` and a `pcm` buffer. Each frame holds one sample
for mono, or the left sample followed by the right for stereo. A sample takes
two bytes, low byte first, and runs from -32768 to 32767. Frames and channels
start at zero. The rate is 1 to 384000 frames per second. A clip holds at most
67108864 samples across all channels (128 MiB). An invalid size or rate stops
the program before it allocates the clip.

```herbert
use sound, wav

func main():
    let tone = sound.sine(44100, 22050, sound.hz("A4"), 16000)
    do wav.save("signal.wav", sound.fade(tone, 5, 40))
end
```

Only `set_sample` changes the given clip. A function that gives a clip always
makes a fresh one. Results above or below the sample limits stay at the nearest
limit. Use whole numbers except where a frequency may have a point.

| Function | Gives |
| --- | --- |
| `sound.new(rate, channels, frames)`, `sound.silence(rate, channels, frames)` | a clip filled with zeros. The frame count can be zero |
| `sound.rate(clip)`, `sound.channels(clip)`, `sound.frames(clip)` | the sample rate in Hz, channel count or frame count |
| `sound.duration_ms(clip)` | the time in milliseconds, rounded to the nearest whole number |
| `sound.sample(clip, frame, ch)` | the signed sample there, or 0 outside the clip |
| `sound.set_sample(clip, frame, ch, value)` | nothing. Sets the sample within the limits and does nothing outside the clip |
| `sound.peak(clip)` | the largest magnitude in any channel, up to 32768 |
| `sound.rms(clip)` | the square root of the mean of all the sample squares, rounded down. Both meters give 0 for an empty clip |
| `sound.midi_hz(midi)` | the pitch in Hz as a decimal, for MIDI numbers 0 to 127. Note 69 is 440.0 Hz |
| `sound.hz(note)` | the same for a note such as `"A4"`, `"F#3"` or `"Bb4"`. Either case for the letter, optional sharp or flat and an octave from -1 to 9. Blanks at the ends are fine. The note must be in C-1 to G9 |
| `sound.sine(rate, frames, hz, amplitude)` | a sine wave starting at zero and rising |
| `sound.triangle(rate, frames, hz, amplitude)` | straight ramps from zero to the positive peak, through zero to the negative peak and back |
| `sound.square(rate, frames, hz, amplitude)` | the positive peak for half a cycle and the negative peak for the other half |
| `sound.saw(rate, frames, hz, amplitude)` | a rising ramp starting at the negative peak, repeated each cycle |
| `sound.noise(rate, frames, amplitude, seed)` | uniform noise between the two peaks. The same seed, even zero, gives the same samples |

These five calls make mono clips. Amplitude is limited to 0 through 32767.
A frequency in Hz can be an int or a decimal. Zero gives silence, a negative
frequency stops the program. The waves repeat with a 32-bit phase. Keep pitches
well below half the sample rate to limit aliasing, especially for sharp waves.

| Function | Gives |
| --- | --- |
| `sound.envelope(clip, attack_ms, decay_ms, sustain_pct, release_ms)` | a linear rise to full volume, a fall to the sustain level, a hold there and a fall to zero. Sustain stays within 0 to 100 percent |
| `sound.fade(clip, in_ms, out_ms)` | a linear fade in and out with full volume in between |
| `sound.gain(clip, pct)` | volume scaled by a percentage. 100 keeps it, 50 halves it, 200 doubles it. A negative value flips the sign |
| `sound.pan(clip, pos)` | stereo, from -100 (left) through 0 (center) to 100 (right). Reduces the opposite side, keeping the original balance at the center. Values past either end stop there |
| `sound.to_mono(clip)` | mono, averaging left and right and rounding a half away from zero |
| `sound.to_stereo(clip)` | stereo, repeating a mono sample on both sides. Either conversion copies a clip already in that form |
| `sound.resample(clip, new_rate)` | the nearest whole frame count at the new rate. Interpolates linearly in each channel and holds the last sample at the end |
| `sound.low_pass(clip, cutoff_hz)`, `sound.high_pass(clip, cutoff_hz)` | a one-pole RC filter on each channel, keeping the lower or higher frequencies. Give a positive cutoff in Hz, with or without a point |
| `sound.chain(a, b)` | `a` followed by `b` |
| `sound.mix_at(base, overlay_clip, offset_frames)` | their sum, starting the second clip that many frames into the first. A gap is silent. A negative offset skips the start of the second clip. The result extends to the later end |
| `sound.overlay(a, b)` | the same mix with both starting at frame zero |
| `sound.to_s16le(clip, out)` | nothing. Resizes the buffer `out` and copies in the raw sample bytes without a header |
| `sound.from_s16le(bytes, rate, channels)` | a clip copied from a buffer of raw samples. A partial frame stops the program |
| `sound.write_s16le(fd, clip)` | 0 after writing all the raw bytes to an open descriptor, or a negative Linux error. Some bytes may already have gone out |

Fade and envelope times are in milliseconds, rounded to frames. Times below
zero count as zero. Each ramp is limited to the clip, then the ramps are
shortened together if needed. For chaining and mixing, the rates must match.
Use `resample` first if they differ. A mono clip beside a stereo one supplies
both channels. The same size limit applies to every result.

### wav.herb

Read a RIFF WAVE file as a [clip](#soundherb), or write one as signed 16-bit
PCM with a 44-byte header. The reader accepts mono and stereo, unsigned 8-bit
PCM, signed 16-, 24- and 32-bit PCM, and 32- and 64-bit IEEE floating point,
including the extensible WAVE forms. Wide samples are rounded to 16 bits.
Floating point values at or past -1 and 1 reach the sample limits. A NaN
becomes silence. No call opens an audio device for playback.

| Function | Gives |
| --- | --- |
| `wav.decode(bytes)` | `(true, "", clip)` for a complete WAVE buffer. On failure, `(false, why, clip)` with a one-line reason and an empty mono clip at 44100 Hz |
| `wav.read(path)` | the same three values from a regular file of at most 256 MiB. A reason names the file |
| `wav.must_read(path)` | the clip alone. Stops with the reason if the read fails |
| `wav.encode(clip)` | a new buffer containing the whole WAVE file, low byte first |
| `wav.try_save(path, clip)` | `(true, "")` after saving, or `(false, why)` if the save failed |
| `wav.save(path, clip)` | nothing. Replaces the file in one step as `files.save` does, stopping on failure |

The reader requires one format chunk before one data chunk and a pad byte
after each odd-sized chunk that is followed by another chunk. It skips other chunks anywhere in the file and
refuses bytes past the declared end. The writer saves the samples and their
format only. Allow memory for the clip, the file and, when saving, a text
copy of the file. See [chime](../examples/chime.md) for a complete program.

### audio.herb

Play signed 16-bit little-endian PCM directly to a local Linux desktop sound
server (PulseAudio or PipeWire's `pipewire-pulse`) over a local `AF_UNIX`
stream socket speaking PulseAudio native protocol version 35. No libc, no
`libpulse`, and no helper binary are used.

The socket path is taken from `PULSE_SERVER` (stripping an optional `unix:`
prefix; non-UNIX TCP addresses are refused cleanly), or else
`$XDG_RUNTIME_DIR/pulse/native`, or else `/run/user/<uid>/pulse/native`. The
256-byte authentication cookie is read from `PULSE_COOKIE`, then
`$HOME/.config/pulse/cookie`, then `$HOME/.pulse-cookie`, falling back to 256
zero bytes. Sample rates from 8000 to 192000 Hz and 1 (mono) or 2 (stereo)
channels are accepted. Failure to connect or a server error never exits the
program: `audio.open` returns a `Stream` with `open = false` and a one-line
reason in `why`, and every socket write uses `MSG_NOSIGNAL` so a server
disconnect never raises `SIGPIPE`.

```herbert
use audio, sound

func main():
    let clip = sound.fade(sound.sine(44100, 22050, sound.hz("A4"), 14000), 5, 40)
    let ok, why = audio.play(clip, "chime")
    if not ok: do print("audio unavailable: ", why) end
end
```

For interactive apps and 60 fps UI loops, open a `Stream` once and call
`audio.pump(s, pcm_bytes, byte_offset)` each frame, where `pcm_bytes` is a
`string` of S16LE bytes (such as `freeze(clip.pcm)`). An `audio.Stream` exposes
`open`, `corked`, `muted`, `rate`, `channels`, `volume_pct` and `why`.

| Function | Gives |
| --- | --- |
| `audio.open(app_name, media_name, rate, channels)` | an `audio.Stream`. Validates `rate` in `8000..192000` and `channels` in `1..2`. On failure, `open` is `false`, `fd` is `-1`, and `why` explains why |
| `audio.pump(s, pcm_bytes, byte_offset)` | the updated `byte_offset` (`>= byte_offset`). Non-blocking: drains incoming `REQUEST` and latency replies via `poll(0)`, sends frame-aligned chunks up to `min(credit, 16384)` while uncorked, and issues periodic async `GET_PLAYBACK_LATENCY` queries every ~40 ms |
| `audio.set_paused(s, paused)` | `true` after corking or uncorking the stream (`CORK_PLAYBACK_STREAM`), updating `s.corked` and freezing or restarting clock interpolation |
| `audio.flush(s)` | `true` after discarding server-buffered samples (`FLUSH_PLAYBACK_STREAM`) and resetting `played_frames(s)` and `position_ms(s)` to `0` |
| `audio.set_volume(s, percent)` | `true` after clamping `percent` to `0..150`, storing `s.volume_pct`, and sending `SET_SINK_INPUT_VOLUME` (`0` while muted, else `floor(65536 * percent / 100)`) |
| `audio.set_muted(s, muted)` | `true` after updating `s.muted` and sending `SET_SINK_INPUT_VOLUME` |
| `audio.played_frames(s)` | hardware-synced played frames since open or last `flush`, interpolated smoothly with `linux.clock_ms` while uncorked |
| `audio.position_ms(s)` | current playback position in milliseconds, `floor(played_frames(s) * 1000 / max(1, s.rate))` |
| `audio.drain(s, timeout_ms)` | `true` once the server confirms all buffered samples have finished playing (`DRAIN_PLAYBACK_STREAM`), or `false` on timeout or error |
| `audio.close(s)` | nothing. Idempotent: sends `DELETE_PLAYBACK_STREAM` if open, closes the socket descriptor once, and marks `s.open = false` |
| `audio.play(clip, app_name)` | `(true, "")` after opening a stream, pumping `freeze(clip.pcm)` to completion, draining, and closing; or `(false, why)` on failure |

### flac.herb

Read a native FLAC file as a [clip](#soundherb), look up its tags without
decoding the audio, or save a clip without losing a sample. The file in
memory is a string of bytes. No call opens an audio device.

```herbert
use flac, sound

func main():
    let tone = sound.sine(44100, 22050, 440, 16000)
    do flac.save("signal.flac", tone, "Signal", "Herbert")
    let ok, clip, meta = flac.read("signal.flac")
    if not ok: do stop(meta.why) end
    do print(meta.title, " lasts ", sound.duration_ms(clip), " ms")
end
```

| Function | Gives |
| --- | --- |
| `flac.inspect(bytes)` | a `flac.Meta` from the metadata blocks alone. Missing or damaged audio after them goes unchecked |
| `flac.decode(bytes)` | `(true, clip, meta)` for a complete file. On failure, `(false, clip, meta)` with an empty mono clip at 44100 Hz and the reason in `meta.why` |
| `flac.read(path)` | the same three values from a regular file of at most 512 MiB. A reason names the file |
| `flac.must_read(path)` | the clip alone. Stops with the reason if the read fails |
| `flac.encode(clip, title, artist)` | the whole FLAC file as a string. Give `""` for either tag to leave it out |
| `flac.try_save(path, clip, title, artist)` | `""` after saving, or a one-line reason on failure |
| `flac.save(path, clip, title, artist)` | nothing. Replaces the file in one step as `files.save` does, stopping on failure |

A `flac.Meta` has `ok` and `why`, the sample rate in Hz (`rate`), `channels`,
the original bits per sample (`bits`) and the sample count per channel
(`frames`). If the file leaves this count open, `inspect` gives 0 and
`decode` counts the frames. Tag names ignore case. The last `title`, `artist`
and `album` are kept as written, with `""` for a missing tag.

The reader accepts mono and stereo within the clip limits. It restores
both channels before converting to 16 bits. Shorter samples gain low zero
bits, 16-bit samples stay exact and wider ones keep their high 16 bits.
It checks each frame's header and whole-frame CRCs. It does not check
the optional whole-stream MD5. The writer leaves that field all zero,
writes the exact frame count and chooses constant samples, fixed prediction
with Rice coding or verbatim samples for each channel of each block.
Give UTF-8 tags that fit together in one FLAC comment block.

### mp3.herb

Inspect and decode MPEG-1, MPEG-2 and MPEG-2.5 Layer III (`.mp3`) audio into a
signed 16-bit [clip](#soundherb). Handles CBR and VBR streams across all nine
ISO sample rates (8000 to 48000 Hz), mono, stereo, dual-channel and joint
stereo (Mid/Side and Intensity Stereo), long, start, stop, short and mixed
blocks, rolling bit reservoir, CRC frames, Xing/Info/LAME gapless delay and
padding trimming, and ID3v2.2/v2.3/v2.4 (ISO-8859-1, UTF-16 BOM, UTF-16BE and
UTF-8) plus ID3v1 fallback metadata.

`mp3.Meta` holds `ok: bool`, `why: string`, `rate: int`, `channels: int`,
`kbps: int`, `frames: int`, `title: string`, `artist: string` and
`album: string`.

| Function | Gives |
| --- | --- |
| `mp3.inspect(bytes)` | `mp3.Meta` parsed from ID3 tags and valid Layer III frame headers without IMDCT decoding. On failure, `ok` is `false` with a one-line `why` |
| `mp3.decode(bytes)` | `(true, clip, meta)` for a valid MP3 byte string. On failure, `(false, clip, meta)` with a one-line `meta.why` and an empty mono clip at 44100 Hz |
| `mp3.read(path)` | the same three values from a regular file of at most 256 MiB. A reason names the file |
| `mp3.must_read(path)` | the clip alone. Stops with the reason if the read fails |

Refuses empty, truncated, non-MP3, Layer I/II and free-format inputs cleanly
without crashing, and enforces `sound.most_samples` before allocating PCM
storage. No call opens an audio device for playback.

### avi.herb

Read a classic RIFF AVI movie or make one from [pictures](#canvasherb) and
a [sound clip](#soundherb). Paths and file bytes are strings. Frame numbers
start at zero. Opening a movie keeps the file bytes, indexes the pictures
and gathers the audio. Only a request for a frame decodes that picture.
Reuse one canvas when stepping through a movie.

```herbert
use avi, canvas, jpeg

func main():
    let movie = avi.open("trip.avi")
    if not movie.ok: do print(movie.why) return end
    let pic = canvas.new(movie.width, movie.height, 0)
    let i = avi.frame_at_ms(movie, 1500)
    let ok, why = avi.decode_frame(movie, i, pic)
    if not ok: do print(why) return end
    do jpeg.save("still.jpg", pic, 90)
end
```

| Function | Gives |
| --- | --- |
| `avi.from_bytes(bytes)` | an `avi.Video`. Check `v.ok` first. On failure `v.why` gives the reason |
| `avi.open(path)` | the same from a regular file of at most 1 GiB |
| `avi.frame_at_ms(v, ms)` | the frame covering this time, limited to the first or last frame outside the movie. Zero for an empty video |
| `avi.frame_ms(v, idx)` | the start time in whole milliseconds, rounded down. Negative indices give zero. A time too large for an integer gives its largest value |
| `avi.decode_frame(v, idx, dst)` | `(true, "")` after filling a canvas of the movie's size or `(false, why)` for a bad frame, number or destination |
| `avi.get_frame(v, idx)` | `(true, pic, "")` with a new canvas or `(false, pic, why)` on failure |
| `avi.new_writer(width, height, fps, quality, audio_clip)` | an `avi.Writer` for Motion JPEG at a whole number of frames per second. Use a clip with zero frames for a silent movie |
| `avi.add_frame(w, frame)` | nothing. Compresses the picture now and adds it and the corresponding PCM samples. The canvas can be reused immediately |
| `avi.finish(w)` | the complete AVI as a string, including the index. Finishes the writer. Calling again gives the same bytes |
| `avi.try_save(path, w)` | finishes the movie and gives `""` after saving or a reason on failure |
| `avi.save(path, w)` | nothing. Finishes and saves the movie in one step as `files.save` does, stopping on failure |

A video gives `width`, `height`, `frame_count`, `duration_ms` and its rate
`fps_num / fps_den`. The duration is the end of the last picture, rounded
down to whole milliseconds. The reader accepts Motion JPEG (`MJPG`, `mjpg`,
`JPEG`, `jpeg`) and uncompressed 24-bit BGR or 32-bit BGRA, top down or
bottom up. The corresponding `codec` is `"MJPG"` or `"DIB "`. For bitmaps
`frame_is_rgb` is true and `rgb_bpp` and `rgb_top_down` describe the layout.
An empty video chunk repeats the preceding picture. Leave `data`,
`frame_offsets` and `frame_sizes` unchanged. A damaged JPEG can be reported
when its frame is requested even after opening the movie succeeded.

With audio, `has_audio` is true. For PCM (`audio_format == 1`), `audio_clip`
holds the unsigned 8-bit or signed 16-bit samples converted to the clip's
signed 16-bit format. PCM can have one or two channels at 8,000 to 192,000 Hz
and up to `sound.most_samples` samples. For MP3 (`audio_format == 85`),
`audio_raw` holds the joined stream, up to 256 MiB, and the clip is empty.
The reader handles one movie list, up to 16,777,216 frames, one video
stream and at most one audio stream. It checks an old-style `idx1` index
when present and can also read a movie without it.

```herbert
use avi, canvas, sound

func main():
    let silent = sound.silence(44100, 1, 0)
    let w = avi.new_writer(160, 90, 25, 85, silent)
    let pic = canvas.new(160, 90, 0)
    for i in 0 until 25:
        do canvas.clear(pic, canvas.rgb(16, 28, 52))
        do canvas.circle(pic, 8 + 6 * i, 45, 6, canvas.rgb(245, 200, 40))
        do avi.add_frame(w, pic)
    end
    do avi.save("crossing.avi", w)
end
```

The [JPEG size and quality limits](#jpegherb) apply. Use 1 to 1,000,000
frames per second and at least one picture. Keep the clip unchanged until
the writer finishes. It keeps all the samples even if the sound ends earlier
or later than the pictures. The writer holds compressed chunks in memory,
up to 512 MiB including the headers and index. Leave room for a string copy
when finishing. Invalid settings, adding a picture of the wrong size,
adding one after finishing or exceeding the size limit stop the program.

### web.herb

Use `web.page` for a page or two. This program prints the size in bytes of the text it gets.

```herbert
use web

func main():
    let page = web.page("https://example.com/")
    do print(count(page), " bytes")
end
```

For repeated visits, keep one `web.Web` and its buffers. The program can report a failure and keep going.

```herbert
use json, web

func main():
    let w = web.new()
    w.seconds = 10
    let ok, feed = web.fetch_json(w, "https://www.jsonfeed.org/feed.json")
    if ok:
        do print(json.as_text(feed, "title"), ": ", count(json.items(feed, "items")), " stories")
    else:
        do print("not today (", w.status, "): ", w.why)
    end
end
```

| Function | Gives |
| --- | --- |
| `web.page(address)` | the whole page as text, or a stop with `NAME: cannot get ADDRESS: SENTENCE`. Makes a client for this call |
| `web.page_json(address)` | the page as JSON. Also stops for bad JSON. A later question that fails names the address |
| `web.new()` | a reusable client, about 0.7 MB with the list of authorities loaded from `/etc/ssl/certs/ca-certificates.crt`. If the list cannot be read, HTTPS fails with a reason and HTTP still works |
| `web.fetch(w, address)` | true when the whole response with status 200 is unpacked in `w.body`. On failure the buffer is empty and `w.why` gives one safe line |
| `web.fetch_json(w, address)` | `(true, value)` or `(false, empty)` with `w.why` set, including when parsing ran out of time or space for values. An unreadable JSON page can still be in `w.body` |
| `web.as_text(w)` | `w.body` as text. Converts ISO-8859-1 and Windows-1252 to UTF-8 when named in Content-Type, otherwise keeps the bytes |
| `web.from_latin(b)` | a string or buffer of Windows-1252 bytes as UTF-8 text |
| `web.header(w, name)` | the last response's header, ignoring case in `name`, or `""` when absent |
| `web.word(s)` | one word for a query, with spaces, `&`, `#`, `+`, `%` and other special bytes written as `%XX` |

**Limits.** Set `w.seconds` from 1 to 600 (default 30). One limit covers looking up the name, connecting,
checking certificates, downloading, unpacking and converting the page, and reading JSON or a feed. DNS gets
up to ten seconds. Up to eight IPv4 addresses get four seconds or a smaller fair share each, the last up to
ten seconds. The client follows at most eight redirects and refuses to go from HTTPS to HTTP.
`w.hops` counts them. `w.status` is the last HTTP status, or 0 before a complete response head arrives.
On an error `w.said` can hold up to 500 letters of the site's text or JSON.

Set `w.most` from 0 to 268,435,456 bytes (default 33,554,432). Each of the packed and unpacked bodies must
fit. JSON gets at most `floor(w.most / 16)` names and values together, with a minimum allowance of one.
Buffers grow to fit the largest page read so far. Herbert can reclaim old text and parsed values when you let
them go. Set a smaller ceiling such as `4194304` to limit peak memory. A program serving visitors too can set
`w.seconds = 5` to shorten their wait. `w.agent` is the User-Agent, initially `"web-client/1"`.
Invalid settings stop the program.

**Where a page ends.** Over HTTP, a connection closing without a length or chunk framing could mean a
cut connection. The default `w.open_ended = false` refuses such a page. Set it to true only for a device
whose replies you accept even if cut short. On an error the client can still show what arrived, with a
warning. Over HTTPS a page that relies on a closing connection must end with a verified `close_notify`.
That tells you the site ended the transfer, even if the site itself left something out.

**What HTTPS checks.** Before sending the request, the client checks the hostname, the dates against
this computer's clock and the signatures up to a trusted authority. The site must prove it holds the
certificate's private key in this handshake. TLS authenticates the bytes in transit. There is no setting to
turn off verification. Plain HTTP gives neither privacy nor proof of identity.

**Limits of this protection.** This is Herbert's own implementation. No outside security expert has
audited it. The curve arithmetic leaks timing through table lookups, conditional reductions and division.
The AES code uses bit operations and relies on processor timing that has not been measured here.
There are no revocation checks (OCSP, stapling or CRLs), Certificate Transparency checks or pinning.
A stolen, revoked certificate can still be accepted until expiry. Keys and plaintext may remain in memory
until overwritten. DNS and the TLS greeting (SNI) reveal the hostname. Traffic sizes and timing remain visible.

**Some honest sites will be refused.**

- TLS 1.0 and 1.1, or TLS 1.2 without Extended Master Secret, ephemeral elliptic-curve key agreement
  and an offered ChaCha20-Poly1305 or AES-GCM cipher.
- A P-384 site key in TLS 1.2 (supported in TLS 1.3), a request for a second hello (HelloRetryRequest)
  or a request for a client certificate.
- An intermediate with Name Constraints, even when they allow the name. A signer whose Extended Key Usage
  has only `anyExtendedKeyUsage` without `serverAuth`. Critical Certificate Policies with a qualifier,
  negative or over-20-byte serial numbers, or mismatched ASN.1 string types in issuer and subject names.
- IPv6-only sites, HTTPS with a numeric address, or an unframed HTTP page under the default settings.

### feeds.herb

Read RSS 2.0, 0.9 or 1.0, Atom (RFC 4287), or JSON Feed 1 or 1.1. A `feeds.Feed` has a `title` and
an array of `stories` in the order given. Each `feeds.Story` has `title`, `link`, `text` and `moment`.

```herbert
use clock, feeds

func main():
    let xml = concat("<rss><channel><title>Two Rivers</title><item>",
                     "<title>Bridge &amp; road &lt;b&gt;open&lt;/b&gt;</title>",
                     "<link>https://news.example/1</link>",
                     "<pubDate>Thu, 24 Dec 2026 09:40:34 -0500</pubDate>",
                     "</item></channel></rss>")
    let feed = feeds.of(xml)
    do print(feed.title)
    for story in feed.stories:
        let date, time = clock.at(story.moment)
        do print(clock.date_text(date), " ", story.title, " (", story.link, ")")
    end
end
```

In New York this prints

```text
Two Rivers
2026-12-24 Bridge & road open (https://news.example/1)
```

| Function | Gives |
| --- | --- |
| `feeds.page(address)` | the feed at the address. Makes a web client and stops on any fetch or parse error |
| `feeds.fetch(w, address)` | `(true, feed)` or `(false, empty_feed)` with `w.why` set. Download and parsing share `w.seconds` |
| `feeds.of(s)` | the feed in text `s`, or a stop with the reason |
| `feeds.try(s)` | `(true, feed, "")` or `(false, empty_feed, why)` with a one-line reason |
| `feeds.try_within(s, until)` | as `feeds.try`, with a deadline in `linux.clock_ms` units, or 0 for none |

Titles and story text have one line, with markup stripped and common entities read. They can still contain
anything a stranger wrote. Use `server.shown` for text and `server.link` for a link. Missing text is `""`.
A moment is in seconds since 1970, or 0 when missing, unreadable or outside years 1001–9998.

The reader finishes the feed before returning any story. It refuses cut-off elements, fetches nothing else
and never expands custom XML entities. Limits are 10,000 stories, 1,000 levels of nesting and 400,000 JSON
names and values. Allow room for the feed and its stories. In the original trials RSS and Atom took about
twice the feed size, short stories up to three times, and JSON Feeds five to six times.

### server.herb

A small HTTP/1.1 server for a trusted home network. It opens no files for a visitor. Your program chooses
what to send. This page shows the last name submitted.

```herbert
use server

func main():
    let s = server.open(8080)
    let who = ""
    do print("open http://", server.address(s), ":", s.port, " on your phone")
    while true:
        let visit = server.wait(s)
        if visit.path == "/" and visit.method == "GET":
            do server.page(s, concat("<form method=post action=/sign>",
                "<input name=name><button>Sign</button></form><p>", server.shown(who), "</p>"))
        elif visit.path == "/sign" and visit.method == "POST":
            who = server.word(visit, "name")
            do server.go(s, "/")
        else:
            do server.refuse(s, 404)
        end
    end
end
```

| Function | Gives |
| --- | --- |
| `server.open(port)` | a `server.Server` listening on port 1024–65535. Give 0 for Linux to choose a free port and read it from `s.port`. Stops if it cannot open the port |
| `server.address(s)` | this computer's local IPv4 address as text |
| `server.wait(s)` | the next complete `server.Visit` with `method` and `path`, while tending up to 16 connections |
| `server.wait_until(s, moment)` | the same, with `visit.method == ""` when `clock.milliseconds()` reaches `moment` first |
| `server.word(visit, name)` | the last value sent under `name` in the query or form, or `""` if absent |
| `server.words(visit, name)` | every value sent under that name, in order |
| `server.names(visit)` | each name sent, once |
| `server.page(s, html)` | sends 200 and a string or buffer of HTML. Adds a doctype, UTF-8 and mobile viewport to a fragment |
| `server.plain(s, body)` | sends 200 and UTF-8 plain text |
| `server.send(s, status, kind, body)` | sends status 200–599 with Content-Type `kind` |
| `server.go(s, path)` | sends a 303 redirect to a path on this server |
| `server.refuse(s, status)` | sends a short error page with status 400–599 |
| `server.shown(s)`, `server.add_shown(b, s)` | escape HTML text and quoted attribute values, returning a string or appending to `b` |
| `server.link(address, words)`, `server.add_link(b, address, words)` | make an escaped HTML link for HTTP or HTTPS and show just the escaped words otherwise, returning a string or appending to `b` |
| `server.close(s)` | closes the listener and its connections |

Give `server.open` an address and port together as text, such as `"127.0.0.1:8080"`, to listen only
there. A port alone or `0.0.0.0` listens on every address.

Between a wait and its answer, `let p = s.current` gives the connection. Its `p.peer` is the visitor’s
IPv4 number. The request starts at `p.first` in the buffer `p.inward`, with `p.size` bytes of body
beginning at `p.form`. Set `s.accept_json = true` before waiting to allow application/json posts too.
When `p.json` is true, check `text.of(p.inward, p.form, p.form + p.size)` with `json.try`. The 64 KiB
form limit and origin check apply to JSON too. Only the query contributes words on a JSON visit.

Ask for the words and answer the visit before waiting again. A phone can reach the server only if the
firewall permits it. The server checks for local or private IPv4 addresses, checks the Host and checks
browser origin headers on POST. **Nothing is encrypted.** Anyone on the same network, including on public
Wi-Fi, could read or send requests. Keep visitor text out of scripts, styles and raw addresses.

A visitor has five seconds to send a request and ten seconds plus one per 32 KB to receive the answer.
Limits are 8 KiB of headers, 2 KiB of request target with 32 query words, a 64 KiB form and 100 words
in all. An answer over 16 MiB gets a 500 response and a warning on standard error.

The server starts with about 1.3 MiB. It reuses space for bare GETs to the first 64 known paths. It
limits allocations for new paths, forms and words to a 64 MiB burst plus 4 KiB per second. Past this
pace those visits get 503 while known bare GETs keep working. This limit still applies when garbage
collection recovers the space. What your own program builds for a visit is separate.

### dns.herb

IPv4 names are looked up first in `/etc/hosts`, then with the servers in `/etc/resolv.conf`. Both files
are read afresh. A truncated UDP answer is retried over TCP. This example prints `127.0.0.1`.

```herbert
use dns, linux, net

func main():
    let n = dns.new()
    let timer = linux.bytes(16)
    let code = dns.lookup(n, "localhost", linux.clock_ms(timer) + 5000)
    if code != 0: do linux.fail(dns.why(n, code)) end
    let out = new_buffer()
    do net.add_address(out, dns.address(n, 0))
    do print(freeze(out))
end
```

| Function | Gives |
| --- | --- |
| `dns.new()` | a reusable `dns.Book` |
| `dns.lookup(n, name, until)` | 0 on success, 1 at the deadline, 100 for no such name, 101 for no IPv4 address, 103 for no answer, or another refusal code |
| `dns.found(n)`, `dns.address(n, i)` | how many addresses were found (1–8 on success) and address `i` as a packed 32-bit number, starting at 0 |
| `dns.why(n, code)` | the reason for a code |

In DNS, HTTP, wire and TLS, `until` is a deadline in the milliseconds counted by `linux.clock_ms`.

### http.herb

HTTP/1.1 on an open `wire.Line`. Use one connection per request. Check the status as well as the return
code. A complete 404 response is still a successful transfer. Close the wire after the request, even on error.

| Function | Gives |
| --- | --- |
| `http.new()`, `http.new_url()` | a reusable `http.Http` and `http.Url` |
| `http.url(u, address)` | 0 and `u.secure`, `u.host`, `u.port` and `u.target` filled, or an address error (150–159) |
| `http.fetch(h, w, u, agent, body, most, until)` | sends GET and reads a response, as `http.start` then `http.page` |
| `http.start(h, w, u, agent, until)` | sends the request and reads the status and headers into `h.status` and `h.head` |
| `http.page(h, w, body, most, until)` | reads at most `most` bytes, removing chunk framing but keeping any compression. `h.loose` says only the connection close marked the end |
| `http.words(h, w, out, most, until)` | reads as much as it can of an error response without disturbing the status or headers |
| `http.header(h, name)` | `(found, at, size)` in `h.head` for a lowercase header name |
| `http.moved(h, u, next)` | resolves Location relative to `u` into `next`. Refuses HTTPS to HTTP with code 172 |
| `http.forget(h)`, `http.why(h, code)` | clear the previous response, or explain a code |

### inflate.herb

Unpack Deflate data in gzip (RFC 1952) or zlib (RFC 1950). Set `z.until` for a deadline in
`linux.clock_ms` units, including time to check the result. Zero means no deadline.

| Function | Gives |
| --- | --- |
| `inflate.new()` | reusable `inflate.Inflate` workspace |
| `inflate.gzip(z, b, at, count, out, most)` | unpacks `count` bytes from `at`, checks length and CRC-32 and appends at most `most` bytes to `out`, with a 512 MiB ceiling. Returns 0 on success. On error restores `out` and returns 1 for time or a code in 200–212 |
| `inflate.zlib(z, b, at, count, out, most)` | the same for a zlib stream with Adler-32 |
| `inflate.why(z, code)` | the reason for a code |

### wire.herb

One TCP connection. For HTTPS load trusted roots with `certs.load(w.tls.certs, path)` and require
`wire.secure` to succeed before sending a request. The plain connection has no protection.

| Function | Gives |
| --- | --- |
| `wire.new()` | a reusable `wire.Line` with TLS and certificate storage |
| `wire.open(w, ip, port, until)` | opens non-blocking TCP to a packed IPv4 address, returning 0 or an error code |
| `wire.secure(w, name, until)` | negotiates TLS and verifies the site for `name`. Returns 0 on success and closes the socket on failure |
| `wire.send(w, b, at, count, until)` | 0 when all bytes were sent, otherwise a code |
| `wire.read(w, b, at, most, until)` | bytes read (at most `most`), 0 on a proper end, or the negative of an error code |
| `wire.close(w)`, `wire.why(w, code)` | finish and close the connection, or explain a code |

### tls.herb

The client used by `wire` speaks TLS 1.3 (RFC 8446) and strict TLS 1.2 (RFCs 5246, 7627, 5746 and
8422). It offers X25519 and P-256, ChaCha20-Poly1305 and AES-GCM. It seals alerts once handshake
keys exist, refuses renegotiation and key updates, and accepts at most 16,777,216 incoming records per key.
Use `wire.secure` to manage the connection. [Read the security limits](#webherb) before relying on it.

| Function | Gives |
| --- | --- |
| `tls.new()` | a reusable `tls.Tls`, held in `w.tls` |
| `tls.start(t, w, name, until)` | 0 when the handshake and certificate checks succeed. Discard the connection on any other code |
| `tls.read(t, w, b, at, most, until)` | verified bytes read, 0 after the site's closing alert, or a negative error code |
| `tls.send(t, w, b, at, count, until)` | sends sealed records of up to 16,384 bytes, returning 0 or an error code |
| `tls.close(t, w)` | sends the closing alert once on a working connection. The caller closes the socket |
| `tls.why(t, code)` | the reason for a code |

### certs.herb

Check X.509 certificates and TLS signatures. `c.until` is a deadline for verification in `linux.clock_ms`
units, or 0 for no deadline. The supported certificates and limits are described under [web](#webherb).

| Function | Gives |
| --- | --- |
| `certs.new(math)` | reusable `certs.Certs` with a workspace made by `curves.new()` |
| `certs.load(c, path)` | loads trusted roots from a PEM file, returning 0 or a code |
| `certs.loaded(c)` | the number of trusted roots |
| `certs.start(c)`, `certs.push(c, b, at, count)` | reset the chain for a connection, then add each DER certificate, the site's first |
| `certs.check(c, name, now)` | checks the chain, hostname, key use, extended key use and dates at Unix second `now`. Returns 0, 1 at the deadline or a certificate error |
| `certs.verify(c, version, scheme, b, at, count, sig, gat, glen)` | checks the handshake signature with the site's key for TLS version 12 or 13, returning 0 or an error code |
| `certs.why(c, code)` | the reason for a code |

### hash.herb

For these functions a span is a buffer, its starting offset and a byte count. Reserve the output room
before calling. A `hash.Hash` or `hash.Hmac` can be reused. A call can leave secrets in that storage.

| Function | Gives |
| --- | --- |
| `hash.new(kind)`, `hash.size(h)` | a SHA-256, SHA-384 or SHA-512 workspace for kind 256, 384 or 512, and its digest size in bytes |
| `hash.start(h)`, `hash.update(h, b, at, count)` | start a new digest, then take in one span at a time |
| `hash.peek(h, out, oat)` | writes the digest so far at `oat`, leaving `h` ready for more bytes |
| `hash.of(h, b, at, count, out, oat)` | starts over and writes the digest of one span |
| `hash.same(a, aat, b, bat, count)` | true for equal spans, comparing every byte |
| `hash.new_hmac(kind)` | an HMAC workspace with the chosen SHA digest |
| `hash.hmac_of(m, key, kat, klen, b, at, count, out, oat)` | writes the HMAC of one span under the given key |
| `hash.hkdf_extract(m, salt, sat, slen, ikm, iat, ilen, out, oat)` | writes the pseudorandom key from HKDF-Extract (RFC 5869) |
| `hash.hkdf_expand(m, prk, pat, info, iat, ilen, out, oat, olen)` | expands a digest-sized key to `olen` bytes, up to 255 digests. Keep the output apart from `info` |
| `hash.hkdf_expand_label(m, secret, sat, label, context, cat, clen, out, oat, olen)` | expands a digest-sized secret with a TLS 1.3 label and context |
| `hash.prf12(m, secret, sat, slen, label, seed, dat, dlen, out, oat, olen)` | writes `olen` bytes of TLS 1.2 PRF output. Keep it apart from the seed |
| `hash.secret_random(b, at, count)` | true only when Linux `getrandom` filled the span. On false discard it |

### aead.herb

Authenticated encryption for TLS. **Never reuse a 12-byte nonce with the same key.** Associated data
(`aad`) is authenticated and stays in the clear. The workspace retains key material.

| Function | Gives |
| --- | --- |
| `aead.new()` | a reusable `aead.Aead` |
| `aead.key(a, kind, key, kat)` | sets the key starting at `kat`. Kind 20 is ChaCha20-Poly1305 (32 bytes), 128 or 256 is AES-GCM (16 or 32 bytes) |
| `aead.seal(a, nonce, nat, aad, aat, alen, b, at, count)` | encrypts in place and writes a 16-byte tag immediately after the span. Leave room for it |
| `aead.open(a, nonce, nat, aad, aat, alen, b, at, count)` | here `count` includes the tag. Returns true and decrypts in place only after verification. On false the buffer is unchanged |

### curves.herb

The code is variable-time. Check every incoming key length before use. X25519 uses 32-byte little-endian
values. P-256 and P-384 points are uncompressed, 65 or 97 bytes, with big-endian coordinates.
Check the return value of a key agreement before using the result.

| Function | Gives |
| --- | --- |
| `curves.new()` | a reusable `curves.Curves` |
| `curves.x25519_public(c, out, oat, k, kat)` | writes the 32-byte public share for the secret at `kat` |
| `curves.x25519(c, out, oat, k, kat, u, uat)` | writes a 32-byte shared secret and returns false for an all-zero result |
| `curves.p256_public(c, out, oat, k, kat)` | writes a 65-byte public point, returning false for an invalid secret |
| `curves.p256_shared(c, out, oat, k, kat, q, qat)` | writes a 32-byte shared secret, returning false for an invalid point or secret |
| `curves.ecdsa_verify(c, curve, q, qat, digest, dat, dlen, sig, gat, glen)` | true when the DER signature verifies for the digest and public point on curve 256 or 384 |
