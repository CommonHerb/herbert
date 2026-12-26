# Herbert application support

These are Herbert files with no `main`, for programs to use: `use text, files` at the top of a file, and the
[`herbert` command](../docs/BUILDING.md) finds them, and what they need themselves. What a program does not
call adds nothing to it. The functions of each start with its name, `text_split`, or with a short form of
it, and a program calls them as they stand. A
refusal, and a program that stops, name the file and the line in it, a unit's or your own.

For most programs (a report, a sorter, a clock, a small game) start with [the everyday
library](#the-everyday-library): its arguments, files, text, tables, dates and times, JSON, the terminal's window and
chance, in calls that stop by themselves and say why.

- `linux.herb`: fixed byte buffers and endian fields; bounded file/environment
  reading; startup command-line arguments and their count; printing all of a buffer, and ending the program with a
  last line or an error message; numbers in digits, below zero too; hostname; monotonic clock;
  polling one descriptor or several at once; complete socket transfers with
  partial-transfer, EINTR, EOF, broken-peer and deadline handling; and the system calls and flags the programs here
  use most, by name (`linux_open`, `linux_read`, `linux_statfs`, `linux_socket`, `linux_o_cloexec()`, ...). Files are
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
  whole numbers; the date and the time here, summer time and all; the moments in feeds; and waiting. Requires
  `linux.herb` and `text.herb`. Used by the rundown sheet, overdue, feedsheet, weather, countdown, prompter and snake.
- `terminal.herb`: a program that takes over the terminal's window, [tabled below](#terminalherb): keys one by one, a
  whole page drawn at a time, a line typed in it, a menu, and the window given back however the program ends; and, for
  any program, words in colour that stay out of files, and how wide the window is. Requires `linux.herb`, `text.herb`
  and `clock.herb`. Used by snake, countdown, prompter and overdue.
- `json.herb`: JSON, the format feeds and web services speak, [tabled below](#jsonherb): a file or a text read whole and
  asked by paths (`"items.0.title"`), put into, and written. What is not JSON stops the program with its line, its
  column and what was wanted there. Requires `linux.herb`, `text.herb` and `files.herb`. Used by feedsheet and weather.
- `sha256.herb`: SHA-256 (FIPS 180-4), the checksum that pins the compiler's seed, [tabled below](#sha256herb): the 32
  bytes worked out from any span of a buffer, and their 64 hex digits as the tool `sha256sum` prints them. A `Sha256`
  record (`sha256_new()`, once) holds the standard's tables and the room one checksum needs. Requires `linux.herb`. Used
  by the seed maker (`tools/reseed.herb`) and its checks, and by `files_checksum`.
- `folder.herb`: a folder a program makes for its own work, and the removing of it, [tabled below](#folderherb).
  `folder_own` makes a new folder, named for the process, that only its owner may look in, and keeps open the folder
  it made it in. `folder_remove` removes one name inside an open folder with everything under it and reaches nothing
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
  (`net_new()`, once) holds the state and every buffer a knock uses.
  Addresses only, no names. `net_knock` waits for the
  answer; `net_start`, `net_check`, `net_left` and `net_stop` knock without
  waiting, for a program that must keep going meanwhile. `net_start_reading`
  knocks without waiting too and, once the connection is taken, reads what the
  computer sends into the Net's fixed 256-byte reply buffer, never waiting,
  until it closes the connection, 256 bytes have come or the time limit
  passes. `net_sockaddr` fills a sockaddr_in; `net_put_address` writes an
  address in the dotted form `net_ipv4` reads at an offset, and
  `net_add_address` adds it to a buffer's end. Requires `text.herb`. Used by
  knock, Scope and Scope's helper.
- `figures.herb`: a computer's figures, [tabled below](#figuresherb): its
  processor and memory counts from `/proc/stat` and `/proc/meminfo`, and the
  first line of a name file, read a byte at a time through one fixed 4096-byte
  chunk, only the first 1 MiB of a file looked at, with a `FiguresScan` record
  (`figures_scan_new()`, once); how full the
  disk holding a path is (`statfs`, worked out as `df` does, in a `FiguresDisk`);
  the drive's and the processor's temperatures from Linux's hwmon files, found
  once at startup (`FiguresHeat`), with the drive's limits and colour bands; and
  the one line Scope's helper sends them in (`herbert-scope 2 CPU MEMORY DISK
  DRIVE`, a part `unavailable` when it cannot be read, the drive `none` with no
  drive sensor; Scope still reads version 1, the first two parts alone):
  `figures_reply_put` writes it, `figures_reply_read` reads either version
  strictly. Requires `text.herb`. Used by Scope and Scope's helper, so the two
  work out the figures with the same code.
- `x11.herb`: local display/authentication, a fixed-size window, server pixmap,
  keyboard mapping and key/focus/close events, rectangle/ellipse requests and
  presentation. X11 itself remains an external desktop service. Its supported
  profile and limitations are documented in the first-steps guide. A connection
  is an `X11` record: `c.state` is a record in it (descriptor, server ids,
  flags), and `c.poll` and `c.clock` are the scratch buffers callers pass to
  `linux_poll` and `linux_clock_ms`.
  `x11_enable_pointer` (opt-in, after `x11_enable_text`) adds left-button presses,
  drags and releases, and scroll-wheel notches with a tick count, to the same
  ordered queue as key presses.
- `x11_clipboard.herb`: the desktop clipboard for that window, opt-in. It takes
  CLIPBOARD and answers other applications' requests (UTF8_STRING and
  text/plain;charset=utf-8, with TARGETS and TIMESTAMP), and asks the current owner
  for UTF-8 text with a bounded wait. Incremental transfers are refused, which
  bounds a paste to 65,504 bytes. Taking the clipboard waits for nothing;
  `x11_clip_owned` then asks the server, which silently ignores a claim older than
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
  stops the program. Call `x11_enable_clipboard` at startup and `x11_serve` after
  each `x11_events`.
- `pixel_text.herb`: original 5×7 printable ASCII glyphs, strings, buffer spans
  and decimal numbers, rendered without temporary per-frame strings.
- `grid_map.herb`: bounded rectangular ASCII tile maps with enclosure, unique
  spawn and reachable collectible checks. Used by the maze.
- `utf8.herb`: strict scalar decoding/encoding in buffers, without normalization. Used by Notes. (A
  string is asked with `text_is_utf8`.)
- `unicode_tables.herb` and `unicode_grapheme.herb`: pinned Unicode 18 data and
  extended grapheme boundaries. Data provenance and regeneration are documented
  in [the Unicode guide](../docs/UNICODE.md).
- `unicode_display.herb`: original Latin prose and punctuation glyphs, with
  supported combining accents and an explicit marker for unavailable glyphs.
- `text_buffer.herb`: fixed-capacity UTF-8 text with byte offsets constrained to
  grapheme boundaries, whole-cluster deletion/navigation, four-column tabs and
  wrapped literal search. History retains up to 256 operations and at most
  `capacity` payload bytes, or the budget given to `text_buffer_history(capacity,
  history)`; whole oldest records are evicted to fit. `text_buffer_replace` swaps a
  span for new text as one undo step; a budget of twice the capacity holds any
  whole-text replace. All editing storage is allocated at construction and reused. Loading marks every
  boundary once; an edit re-marks only the lines it touched, and `text_row` and `text_row_offset` count rows
  from one remembered line instead of the start. With a width set (`text_wrap(t, width, every)`, either one below 1
  counting as 1), lines wider than it go on over further screen rows, breaking after the last blank that fits
  (`text_wrap_start`, `_end`, `_back`, `_ahead`, `_last`, `_position`, `_vertical`, `_file`). Rows of four lines are
  remembered, every `every`th row, in storage allocated with the rest; a long line keeps its rows while short lines come
  and go, and an edit keeps those before it. They reach the end of a line the size of the capacity when `every` times
  (width + 1) / 4, rounded up, is 576 or more (Notes: 32 × 18); past the last one remembered, lookups walk on from it
  each time. The
  state is the record `TextState` inside the
  record `Text`, which names its buffers (`t.bytes` is the logical text). Uniform LF/CRLF loads retain
  their style; internal logical bytes use LF. Save with `text_file_bytes(t)` and
  `text_file_length(t)` to preserve exact encoding and the on-disk capacity bound.
  A CRLF newline is one logical edit. Used by Notes.
- `session_recovery.herb`: descriptor-relative private Notes session directories
  and reusable atomic plain-text checkpoints. Copies persist until explicit user
  cleanup; reopening never adopts the original document. `recovery_reset(r)` ends
  a session so the next checkpoint starts a new one beside whichever document it
  names. See the Notes guide.
- `file_io.herb`: open a bounded regular file and save through an exclusive
  temporary file and atomic rename in its opened directory. Detected external
  changes are refused, with one exception a caller asks for: `file_recheck(f)`,
  run before a save, reads the document's status again through the opened
  directory, puts its current permission bits in `f.state.mode` (whenever that
  stat works, also before a refusal), and adopts a change of the permission bits
  alone, with the change time that goes with it, so the save keeps the new bits.
  A change time that moved with the bits as recorded (a permission changed and
  changed back) is still refused. It reads nothing for a document not yet on
  disk, or after a save whose check after the rename failed (the baseline
  unconfirmed): there `file_save`'s own recovery checks the file against what it
  published, and a permission changed since is refused. A caller goes on to
  `file_save` only after 0 or 116 (which `file_save` refuses itself); any other
  result, a refusal `file_save` would give or an error of the stat itself, ends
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
  `file_new(capacity)` makes a handle's storage once and `file_load(f, path,
  count)` loads a document into it, again and again;
  `file_open(path, capacity)` does both from a path string. `file_load`
  changes the handle only once the file is one it will read, or missing (a new
  document): it checks the path (22, then 36 for a leaf over 255 bytes, so a
  path of 4096 bytes or more is 22 whatever its leaf), opens the folder, and
  stats the leaf through that folder first. A load
  refused there (a bad path, a leaf over 255 bytes, a folder missing,
  unopenable, or readable but not searchable, a symlink, not a regular file, a
  second link, another owner) leaves the handle exactly as it was, still on its
  document, and only `file_status(f)` says the refusal; only its scratch (the
  temp-name and stat buffers) was written. After that the handle takes the new
  folder and path, its old document gone, and only a refusal while the file is
  read is left (it cannot be opened or read, too large, changed while read):
  that leaves the handle marked existing, the bytes read so far counted
  (capacity + 1 when too large). Use the handle only after a result of 0:
  nothing marks such a refusal, and a save through it is checked as any save
  is (refused with 116 after a file that could not be opened, whose baseline
  is still the old document's; after a file refused as too large it replaces
  that file). `file_scan(f, scan,
  prefix)` counts the folders in the handle's folder whose names begin with
  `prefix` and keeps the newest by modification time (`file_scan_name(scan)`),
  listing it with getdents64 into storage that `file_scan_new()` allocates
  once; a symlink or a plain file wearing the name is skipped, and nothing
  inside a folder is read. `file_load_inside(g, f, folder, name)` loads one
  file inside one such folder into another handle, through descriptors, never
  following a symlink at either name, and keeps that handle as it was on the
  same refusals as `file_load`. Notes uses the two at open to say that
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
ask `linux_error(r)`, or compare with the one you mean (`r == -2`: no such file).
Linux may modify memory at supplied addresses, and a read does not change the
buffer's logical length: allocate/initialize its full destination span first.
Raw calls and addresses can violate memory safety, terminate the process or
alter files; they are an explicit low-level escape hatch, not checked resource
handles. Higher-level helpers check the spans they expose to Linux.

`linux_buffer(n)` creates an initialized fixed-size byte buffer; the app and its
I/O routines reuse those buffers. `linux_copy` moves its span with
`buffer_copy`, so overlapping ranges are safe in either direction.

The hosted implementation owns the compiler, emitted runtime, these source
units and the application. Linux syscall services, procfs, X11/XWayland, the
desktop compositor and drivers are accepted dependencies. Existing development
and independent test tools are a different boundary. No third-party graphics
library, C/Python/Java runtime, or foreign compiler is linked into the program.

Protocol/layout references (specifications, not copied implementation code):
[Linux syscall ABI](https://man7.org/linux/man-pages/man2/syscall.2.html),
[X11 core protocol](https://www.x.org/releases/X11R7.6/doc/xproto/x11protocol.html).

The X11 text-input interface is opt-in: call `x11_enable_text(c)` once, then
call `x11_events(c)` and drain `x11_next_key(c, event)` into a caller-owned
16-byte buffer. Four little-endian u32 fields hold keysym, modifier state,
raw keycode and timestamp. The fixed 256-event queue yields to its consumer
when full; later events stay in the socket. Accepted text survives focus loss;
held movement keys clear on focus loss. `x11_ack_close(c)` lets an application
acknowledge a close request while asking about unsaved edits.

Keyboard translation uses the first two core keymap columns and ASCII
Shift/Caps Lock. `x11_text_scalar` maps Latin-1 and direct Unicode keysyms to
scalar values; applications enforce their own text policy. Legacy script-specific
keysyms, compose/IME, full XKB groups and NumLock translation are unsupported. A mapping refresh becomes active when its reply is
processed; keys received before that use the last completed keymap snapshot.
Already queued keys retain their symbols. This is not an atomic layout switch
while typing. Drawing requests flush bounded batches into the retained pixmap;
`x11_present` copies the finished frame into the window.

## The everyday library

For most programs: `files`, `program`, `text`, `random`, `csv`, `clock`, `terminal` and `json`. A
program names those that it calls, in a `use` line at its top: what they need themselves is found, and what is not called
adds nothing. This one, `raffle.herb`, reads a line for each person, `name: tickets`, prints the tickets in columns and
draws a winner. It is started with `herbert run raffle.herb < tickets.txt`:

```herbert
use linux, program, random, text

func main():
    let hat = new_array(string)
    for line in program_lines():
        let name = linux_one_line(text_trim(text_before(line, ":")))
        let tickets = text_to_whole(text_trim(text_after(line, ":")))
        do print(text_left(name, 12), text_right(text_commas(tickets), 6))
        for i in 0 until tickets: do add(hat, name) end
    end
    do print(text_repeat("-", 18))
    do print(random_pick(random_seeded(2026), hat), " wins")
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

`random_new()` in place of `random_seeded(2026)` draws afresh each time. To read a file named on the command line
instead, with `use files` as well:

```herbert
    let given = program_arguments()
    if count(given) != 1: do program_usage("TICKETS.txt") end
    for line in files_lines(get(given, 0)):
```

- **What comes in.** Standard input is `program_lines()`, or `program_input()` as one text, which `csv_table` and
  `json_of` take too: `csv_table(program_input())`. A file is `files_lines(path)`, `files_read(path)`, `csv_read(path)`
  or `json_read(path)`.
- **A stop.** A function here that cannot do its work ends the program with status 1 and one line on standard error,
  the program's own name in front: `raffle: cannot read tickets.txt: there is no such file or folder`, or
  `raffle: there is no ":" in "Ann 3"`. A program says its own the same way with the language's `do stop("no tickets
  sold")`, or with `do linux_fail(...)`, which writes a tab or an escape code in a line of a file so that one can see it
  and no terminal obeys it. Neither comes back, so nothing has to stand after it, also at the end of a function that
  gives a value. A program that must go on after a failed save can ask for the same line with
  [`files_try_save`](#filesherb).

  ```herbert
  func owner(line):
      if text_count(line, ':') == 1: return text_trim(text_before(line, ":")) end
      do linux_fail(concat("not name: tickets: ", line))
  end
  ```
- **When the compiler shows a line of a file in `lib/`,** a call of yours gave the function there the wrong kind of
  value, or took what it gives back for another kind. The call is marked too, [above those lines or below
  them](#function-tables). Most often a number went in where a text is wanted (`text_commas(n)` or `show(n)` makes one),
  or a mark is written the other way: a text, `","`, for `text_split`, `text_replace`, `text_before` and `text_after`;
  one byte, `','`, for `text_count`, `text_piece` and `text_nth`. Or a place, a count or a width was worked out with `/`,
  which gives a decimal: `floor(wide / 2)`.
- **When the compiler asks `did you mean`,** the name it gives may be an internal step of the library. The functions to
  call are the ones in the tables below.
- **When it stops at a line,** `herbert: raffle.herb line 6: division by zero`, the file is named: it is yours, or one of the
  library's that was given something it cannot work with.
- **What a program prints** goes out with `print`, a line at a time; a long page goes out faster when it is built in a
  buffer with `extend`, `text_add_left`, `text_add_right` and `text_add_number` and printed once with `linux_print`.
- **Text from outside,** out of a file, a feed or a file's name, may have codes in it that a terminal obeys:
  `linux_one_line(s)` is safe to print, and `linux_one_line(s) != s` asks whether it had any. Make it safe before
  measuring it or cutting it to a column, since the escapes take room. For a web page there is `text_html(s)`.
- **A text that grows** in a loop goes into a buffer. `concat` makes the whole text again each time round, which for
  many thousand lines takes seconds. So, to put the lines of a file back after a change, each
  with a plain `\n` at its end, whatever ended it before:

  ```herbert
  let page = new_buffer()
  for line in lines: do extend(page, line, "\n") end
  do files_save("todo.txt", freeze(page))
  ```
- **Money and shares.** `text_to_number("$1,249.50")` is 1249.5, a decimal, with or without the `$` and the comma, and
  `csv_number` and `json_number` read a cell and a value so. Sums of decimals are right to the cent up to a hundred trillion, and
  `places(total, 2)` writes one, `1249.50`; with its commas it is `text_dollars(round(total * 100))`, `$1,249.50`, which
  takes cents. The share that `part` has of `all`, once `all` is known not to be 0, is
  `concat(places(100 * part / all, 1), "%")`; shares that are each rounded may add up to 99.9% or 100.1%. That rounds
  twice, `/` to 16 digits and `places` to a tenth, and can be a tenth out once `all` is more than ten trillion. To round
  once, on the exact numbers, count the tenths as a whole number, with half of `all` put in before `floor` rounds down:
  `places(floor((1000 * part + floor(all / 2)) / all) / 10, 1)`, for a `part` from 0 up and numbers of up to nine quadrillion.
- **Cents as whole numbers** are what a map can have for a key: `text_rounded("$1,249.50", 2)` is 124950, as `csv_rounded`
  and `json_rounded` read a cell and a value, and `text_with_point(124950, 2)` is `1249.50`.
- **Below zero.** 500 - 620 is -120: `< 0` asks, and `text_commas`, `clock_duration_text`, `text_add_number` and the rest
  write it with its minus sign. `text_to_whole`, `text_to_number`, `text_rounded` and what reads as they do (`csv_whole`,
  `csv_number`, `csv_rounded`, `json_whole`, `json_number`, `json_rounded`, [`program_option_whole`](#programherb)) read
  one. The span readers (`text_number`, `text_whole`) read digits alone, from 0 up. A width or a count worked out below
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
- **A large file.** `files_read` takes a file of up to 1.87 GB, and `program_input` too, but from a pipe less than 1
  GiB. A program that needs 2 or 3 GB of standard input as one text writes
  `linux_input(stdin_read(), "cannot read the input\n")` in its `main`. One that only goes through its input, however
  large, reads it in steps, as [the program that reads for ever](#textherb) does. For a file that one opens it first,
  `let file = linux_open(linux_cstring(path), linux_o_cloexec(), 0)`, and reads from `file` instead of 0.

Programs written on it, to read or to start from: [election](../examples/election.md), [overdue](../examples/overdue.md)
(a spreadsheet and dates), [feedsheet](../examples/feedsheet.md) and [weather](../examples/weather.md) (JSON),
[countdown](../examples/countdown.md), [prompter](../examples/prompter.md) and [snake](../examples/snake.md) (the terminal's
window).

## Function tables

Results in parentheses are tuples, read with `.0`, `.1`, ... or given names, `let ok, value = text_number(s)`; a function
that gives *nothing* is called with `do`. "-errno" is Linux's raw error, which `linux_error` tells from a result. A
*span* is the buffer `b` from `at` up to `stop`, `stop` not included. A *path* is a NUL-terminated buffer
(`linux_cstring(s)` makes one).

**Memory.** What a function makes is used again once the program lets go of it, so the tables say nothing of it but
where it is large. Three hold some for the whole run, for they put an address where it is kept:
[`child_argument`](#childherb) the argument, [`fault_ready`](#faultherb) the filter, and `file_save` the bytes it is
given, but only when it could not confirm the save before.

**Below zero, in every unit:** a count or a width counts as 0, so `text_first(s, -1)` and `text_repeat(s, -1)` are
empty, and in a column of width -1 a text stands as it is. A place or a piece is one that is not there, as one past the
end is: `text_nth(s, -1, ',')` is empty, `text_line(s, -1)` is an empty last line, and a loop that reads on from there
ends. But so many bytes of a buffer from a place must lie inside it, and so must an entry of a list kept in one
(`linux_poll_entry`, `child_argument`): with a number below zero they are refused, as they are past the end (the program
stops, or the answer is the function's error), and a new buffer of a size below zero stops it too. A
time to wait is no count: to `linux_poll`, `linux_poll_many` and `child_run` one below zero is no limit, so where it is
worked out, as `until - now` is, ask first whether it is still above 0. (To `clock_wait` it is no wait at all, and a
knock refuses a limit below 1.) And the places after a point that `text_rounded`, `csv_rounded` and `json_rounded` are
asked for go from 0 to 18: any other number of them stops the program.

**When a call of yours gives a library function the wrong kind of value,** the compiler marks the value in your file and
shows below it where the library uses it. For some functions it is the other way round, as when `"|"` is given
to `text_count` for the byte `'|'`: a line of `lib/text.herb` first, and under it your call, `'text_count' was called
here with (string, string)`. ERR 430 is a value of another kind than the one wanted: a number for a string, a string for
a buffer. ERR 437 is something else where a buffer is wanted, and ERR 438, 470 or 435 a buffer where a string is wanted.
ERR 490 and 494 are a decimal where an int belongs, 490 also the other way round. What the function takes out of an
array that you gave it is marked in the library first, and your call comes last: a line of `text_table` there says that
a cell is no text, or a row no array.

### linux.herb

| Function | Gives |
| --- | --- |
| `linux_error(r)` | true when `r` is a raw -errno (-4095 to -1) |
| `linux_largest()` | 9223372036854775807, 2^63 - 1: the largest number there is |
| `linux_die(message)` | never comes back: writes `message` (a string; include the newline) to stderr and exits 1. So `do linux_die(m)` may end a function or an arm that gives anything |
| `linux_buffer(size)` | a buffer of `size` zero bytes |
| `linux_range(b, offset, size)` | true when `size` bytes from `offset` lie inside `b` |
| `linux_require_range(b, offset, size)` | nothing, or stops the program with `linux: byte-buffer range is outside its allocation` |
| `linux_u16(b, o)`, `linux_u32(b, o)`, `linux_u64(b, o)` | the little-endian field at `o` |
| `linux_put16(b, o, v)`, `linux_put32(b, o, v)`, `linux_put64(b, o, v)` | nothing: stores the low bits of `v` at `o`, little-endian |
| `linux_copy(dst, offset, src, from, n)` | nothing: moves `n` bytes, overlap-safe |
| `linux_text(dst, offset, s)` | nothing: the bytes of string `s` into `dst` at `offset` (`text_put` also gives the offset after) |
| `linux_cstring(s)` | a path: `s` and a NUL |
| `linux_decimal(b, offset, n)` | the offset after `n` written in digits, a minus sign first when it is below zero (the same as `text_put_whole`) |
| `linux_nul_end(b, from, limit)` | the first NUL at or after `from`, or `limit` |
| `linux_read_file(name, cap)` | (status, buffer, count): the whole file called `name`, a plain string and not a *path*, of at most `cap` bytes; status 0, -errno (-22 for a name with a NUL in it), or -27 when larger. The buffer holds the file's `count` bytes and no more: `linux_print(f.1)` prints it, `text_string(f.1, 0, f.2)` makes it a string for `text_line`. It takes `cap` bytes, however small the file |
| `linux_environment()` | the environment as a buffer, read once; it takes 1 MiB, and one that is larger stops the program |
| `linux_env(env, name)` | the value of `name` in `env`, `""` when absent or empty |
| `linux_hostname()` | the host name |
| `linux_arguments()` | (buffer, size): the command line, read once; it takes 64 KiB, and one that is longer, the program's name and a byte behind each argument counted, stops the program. [`program_arguments`](#programherb) takes any |
| `linux_argument(args, k)` | argument `k` (0 is the program) as a string, `""` when missing or empty |
| `linux_argument_count(args)` | how many arguments there are, the program included (1 when none was given) |
| `linux_clock_ms(clockbuf)`, `linux_clock_us(clockbuf)` | milliseconds, microseconds, on the monotonic clock (`clockbuf` at least 16 bytes), or -errno. It counts from no fixed moment: it is for lengths of time, never for the time of day |
| `linux_poll(fd, pollbuf, events, timeout)` | the events ready on `fd`, 0 after `timeout` ms (below zero: it waits without end; past 2^31 - 1, nearly 25 days, it is that), or -errno (`pollbuf` 8 bytes) |
| `linux_poll_entry(pollbuf, i, fd, events)`, `linux_poll_many(pollbuf, count, timeout)` | entry `i` written, `i + 1`; then how many of `count` entries are ready, 0 after `timeout` ms (as for `linux_poll`), or -errno. An entry takes 8 bytes of `pollbuf`; an `i` or a `count` it has no room for stops the program |
| `linux_send_all(fd, b, offset, count, pollbuf, clockbuf)`, `linux_read_exact(...)` | 0 once all `count` bytes moved on a connected socket within 5 s, or -errno |
| `linux_o_nonblock()`, `linux_o_cloexec()` | open's flags (reading is 0, so a file opened to read needs only these, or-ed with `\|`) |
| `linux_af_inet()`, `linux_sock_stream()`, `linux_sock_nonblock()`, `linux_sock_cloexec()`, `linux_ipproto_tcp()` | socket's numbers |
| `linux_sol_socket()`, `linux_so_reuseaddr()`, `linux_so_error()` | socket option level and names |
| `linux_msg_dontwait()`, `linux_msg_nosignal()` | send and receive flags |
| `linux_s_ifmt()`, `linux_s_ifreg()` | a stat's file-type bits and the regular file's value |
| `linux_open(path, flags, mode)` | open(2): a descriptor, or -errno |
| `linux_read(fd, b, at, count)` | read(2) into `b` at `at`: the count read, 0 at the end, or -errno |
| `linux_write(fd, b, at, count)` | write(2) from `b` at `at`: the count written, or -errno (`linux_write(1, b, 0, n)` prints `n` bytes) |
| `linux_write_all(fd, b, at, count)` | 0 once all `count` bytes are written, going on after a part or an interruption, or -errno, when some may have been; a `count` of 0 is 0 and `at` is not looked at |
| `linux_print(b)` | nothing: all that buffer `b` holds to standard output, with no copy; a write that fails ends the program with status 1 and no message, as `print`'s does |
| `linux_input(read, message)` | the text that was read: `linux_input(stdin_read(), message)` in `main`; a failed read ends the program as `linux_die(message)` does |
| `linux_done(text)` | writes the string `text` to standard output and ends the program with status 0, from any function; like `linux_die` it never comes back. A write that fails ends it with status 1 and no message, as `print`'s does |
| `linux_fail(message)` | `NAME: message` and a newline on standard error, NAME being the program's own, and the end of the program with status 1: the stop of an everyday program. Like `linux_die` it never comes back |
| `linux_program_name()` | the name the program was started by, without its folders |
| `linux_one_line(s)` | `s` made safe to show on one line, as `linux_fail` shows every message: a newline, a tab, a direction mark and whatever else a terminal obeys instead of showing it are written out as the language writes them, `\n` or byte by byte `\x1b`, `\xc2\x9b`, and so is a byte that is no part of a letter. What can be shown stays, so `linux_one_line(s) == s` asks whether all of it can |
| `linux_close(fd)` | close(2): 0 or -errno |
| `linux_fstat(fd, answer)` | fstat(2) into `answer` (144 bytes; st_mode is `linux_u32(answer, 24)`): 0 or -errno |
| `linux_statfs(path, answer)` | statfs(2) into `answer` (120 bytes): 0 or -errno |
| `linux_socket(domain, kind, protocol)`, `linux_connect(fd, address, size)`, `linux_bind(fd, address, size)`, `linux_listen(fd, backlog)` | socket(2), connect(2), bind(2), listen(2): a descriptor or 0, or -errno |
| `linux_accept(fd, address, size, flags)` | accept4(2): a descriptor, or -errno; `size` a 4-byte buffer set to the room in `address` first |
| `linux_send(fd, b, at, count, flags)`, `linux_receive(fd, b, at, count, flags)` | sendto(2), recvfrom(2) with no address: the count, or -errno |
| `linux_set_option(fd, level, name, b, value)`, `linux_get_option(fd, level, name, b)` | setsockopt(2), getsockopt(2) of a 32-bit option through `b` (4, 8 bytes): 0 or -errno; the value read is `linux_u32(b, 0)` |
| `linux_sleep(timespec)` | nanosleep(2) for the seconds and nanoseconds in `timespec` (16 bytes): 0 or -errno |

`linux_timeout`, `linux_transfer`, `linux_read_file_loop`, `linux_name_matches`, `linux_string_loop`, `linux_digits`,
`linux_letter_end`, `linux_letter_size`, `linux_letter_pair` and `linux_obeyed` are its internal steps.

Files are written by name with `files_save` and `files_add_to` ([files.herb](#filesherb)), which end the program when
they cannot, or with `files_try_save` and `files_try_add_to` in a program that must go on.

### text.herb

It reads two kinds of text. What `stdin_read`, `linux_argument`, `files_read` and `program_lines` give is a *string*,
or an array of them. What `linux_read` fills is a *buffer*, and a span is a part of a buffer, never of a string.

**Reading a string**

| Function | Gives |
| --- | --- |
| `text_line(s, at)` | (line, next): the line of string `s` from `at`, without its newline and a carriage return just before it; `next` is `count(s) + 1` when that line had no newline, so look at it before it goes into a `slice` |
| `text_piece(s, at, byte)` | (piece, next): `s` from `at` up to the next `byte` (`'\|'`) or the end; `next` is `count(s) + 1` after the last piece, so look at it before it goes into a `slice` |
| `text_nth(s, n, byte)` | piece `n` of `s`, from 0; `""` when there is none |
| `text_count(s, byte)` | how many times `byte` is in `s`, one less than its pieces |
| `text_word(s, at)` | (word, next): the next word; words are parted by any run of spaces, tabs, newlines and carriage returns; `""` when none is left |
| `text_trim(s)` | `s` without the spaces and tabs at either end |
| `text_first(s, most)` | the first `most` letters of `s`, none of them split; all of `s` when it has no more |
| `text_last(s, most)` | the last `most` letters of `s`, in the same way |
| `text_letters(s)` | how many letters `s` has |
| `text_width(s)` | how many columns of a screen `s` takes: two for a letter of Chinese, Japanese or Korean and for most emoji, also those that a second sign (U+FE0F) makes of a plain one, `⚠️` and `❤️`; none for a mark that is written above, below or on the letter in front of it (an accent typed on its own, most vowel signs of Thai), a joiner or the code of a colour that `terminal_paint` put in; one for any other. An emoji joined of several (a family, a skin tone) counts as its parts |
| `text_begins(s, p)`, `text_ends(s, p)` | true when the string `s` begins, ends with the string `p` |
| `text_number(s)` | (ok, value): all of `s` as a whole number, zeros in front allowed; (false, 0) for anything else, a blank and a minus sign included, so trim a typed field first |
| `text_is_utf8(s)` | true when all of `s` is UTF-8. What a spreadsheet's plain `CSV` has for `é` is not |
| `text_string_whole(s, at, stop)`, `text_string_whole_strict(s, at, stop)` | `text_whole` and `text_whole_strict` (below) for part of a string |

Times and lengths of time are read and written by [clock.herb](#clockherb).

**Making a string**

| Function | Gives |
| --- | --- |
| `text_string(b, from, stop)` | the bytes of buffer `b` from `from` to `stop` as a string |
| `text_upper(s)` | `s` in capitals: a to z, and the letters past them in Latin, Greek, Cyrillic and Armenian that the languages of Europe use, so `Dvořák` is `DVOŘÁK`. It has as many bytes as `s`, so a place found in the one is the same place in the other; the few letters whose other form has another size stay as they are (`ß`, `ı`, `İ`), and so do the letters of Greek with the accents it had before 1982 (`ἀ`, `ῆ`), rare letters and the code of a colour |

**Taking a string apart and making one to show** ([the everyday
library](#the-everyday-library)). A *mark* is a string of one letter or more (`", "`), where a *byte* above is one byte
(`','`); an empty mark stops the program.

| Function | Gives |
| --- | --- |
| `text_split(s, mark)` | an array of the pieces of `s` between the marks, empty ones kept, one more than there are marks: `"a,b,,"` at `","` is `a`, `b`, and two empty; `""` is one empty piece |
| `text_lines(s)` | an array of the lines of `s`, as `text_line` reads them |
| `text_words(s)` | an array of the words of `s`, as `text_word` reads them: `count(text_words(s))` is how many |
| `text_letter_list(s)` | an array of the letters of `s`, each a text: `é` is one, where a `for` over `s` gives its two bytes |
| `text_place(s, mark, at)` | where `mark` first comes in `s` from `at` on, or `count(s)` when it does not; the language's `find(s, mark)` looks from the start, and `has(s, mark)` asks whether it is in `s` at all |
| `text_last_place(s, mark)` | where `mark` last comes in `s`, or `count(s)` when it does not: with `let dot = text_last_place(name, ".")`, `slice(name, dot, count(name))` is `.txt`, and empty for a name without an ending. It is never below 0, so ask `has(s, mark)` first where the place behind the mark is wanted. A file's name without its folders, there or not, is the last piece: `let parts = text_split(path, "/")` and `get(parts, count(parts) - 1)`; take it before its ending, for a folder's name may have a point too. Stops when `mark` is empty |
| `text_replace(s, old, new)` | `s` with `new` in the place of each `old`, from the left; what it has put in is not looked at again. `s` itself stays as it was: `s = text_replace(s, old, new)`. Stops when `old` is empty |
| `text_before(s, mark)`, `text_after(s, mark)` | what stands before, after the first mark; stops when it is not in `s` |
| `text_trim_end(s)` | `s` without the spaces and tabs at its end |
| `text_is_whole(s)` | true when all of `s` is a whole number that fits in an int (-2^63 to 2^63 - 1), with commas at its thousands (`1,500`, `-1,500`), where `text_commas` puts them, or with none |
| `text_to_whole(s)` | that number; stops when it is not one, or too large. Where a program can name the line, it asks `text_is_whole` first; for a cell of a table there is `csv_whole` |
| `text_is_number(s)` | true when all of `s` is a number, with a point in it or none: `1,249.50`, `-30.25`, `.5`, `880`. A `$` in front (`$1,249.50`, `-$30.25`) is passed over; `48%` and `(30.25)` are none, nor is one of 10^143 or more |
| `text_to_number(s)` | that number, a decimal, rounded to 16 digits when it has more; stops when it is none. Every decimal reads back from its own text; for a cell of a table there is `csv_number` |
| `text_rounded(s, places)` | the same number to the nearest with `places` digits behind its point, as an int without the point: cents with 2, tenths with 1. A half goes away from 0. `places` must be from 0 to 18 or the program stops |
| `text_with_point(n, places)` | the other way: `1249.50` for 124950 and 2, `-0.05` for -5 and 2 |
| `text_dollars(cents)` | cents as money is written: `$1,249.50` for 124950, `-$0.05` for -5 |
| `text_lower(s)` | `s` in small letters, the letters `text_upper` knows; a Greek `Σ` at a word's end is `ς` by [Unicode’s rule](../docs/UNICODE.md), so `Α.Σ.` becomes `α.ς.` and `ΑΣ’Α` becomes `ασ’α` |
| `text_key(s)` | what `s` is when capitals do not count, for telling whether two names are the same, `text_key(a) == text_key(b)`, or for counting by name in a map, `do set(votes, key, get(votes, key, 0) + 1)` with `let key = text_key(name)`: `DVOŘÁK` and `Dvořák` have one key. Accents and blanks count, and `ß` is not `ss` ([how](../docs/UNICODE.md)). Show the name itself and not its key |
| `text_commas(n)` | `n` with its commas: `1,234,567`, `-1,234`; of a decimal too, in front of its point: `1,234,567.8` |
| `text_counted(n, one, many)` | a count with its word: `text_counted(n, "file", "files")` is `1 file`, `0 files`, `2,000 files` |
| `text_repeat(s, n)` | `s` `n` times over; stops when that could never be held |
| `text_left(s, width)`, `text_right(s, width)` | `s` with spaces after it (a name), before it (a figure), to `width` columns as `text_width` counts them; a longer `s` is whole |
| `text_middle(s, width)` | `s` in the middle of a column, the odd space behind it; a longer `s` is whole |
| `text_cut(s, width)` | `s` when it fits `width` columns, or else what leaves room for a `…` behind it, so that one sees that it was cut: `text_left(text_cut(name, 20), 20)` is a column that no name breaks |
| `text_table(rows, sides)` | an array of lines, one for each of `rows`, an array with an array of cells for each, every cell a text (`show(n)` or `text_commas(n)` makes one of a number): every column as wide as its widest cell, two spaces between two, none at a line's end. `sides` has a letter for each column, `l` where the cells stand at its left and `r` where they stand at its right, as figures do: `"lrr"`; a column it says nothing of is at the left, and any other letter stops the program. Cells may be painted. A tab or a line break is a space, including Next Line, Line Separator and Paragraph Separator. CR LF counts once |
| `text_wrapped(s, width)` | an array of lines up to `width` columns wide. A width below one counts as one. A two-column letter stands alone if only one column is available. Lines break between words where possible, cutting a word that cannot fit. Blanks at a break fall away, colour codes stay, and a tab becomes one blank. The original line ends stay |
| `text_shown(s)` | `s` as a stop shows a text: in quote marks, cut after 60 letters, and with what is in it written as the language writes it, a quote mark `\"`, a newline `\n`, an escape code `\x1b` |
| `text_html(s)` | `s` made safe to stand in a web page, in its text or in the quote marks of a tag: `&`, `<`, `>`, `"` and `'` written as HTML wants them. It makes no address and no script safe |

**Adding to a buffer's end**

| Function | Gives |
| --- | --- |
| `text_add_left(b, s, width)` | the new length of buffer `b`; the string `s` added at the left of a column of `width`, as `text_width` counts, the spaces after it; a longer `s` is whole |
| `text_add_right(b, s, width)` | the same with `s` at the column's right, the spaces before it |
| `text_add_number(b, n, width)` | the same with the number `n` in digits at the column's right, as figures stand |
| `text_add(out, s)`, `text_add_span(out, b, from, count)`, `text_add_whole(out, n)` | nothing: `s`, `count` bytes of buffer `b`, or `n` in digits added to the end of `out` |

**Reading a span of a buffer**

| Function | Gives |
| --- | --- |
| `text_until(b, at, stop, byte)` | the first `byte` from `at`, or `stop`: a line of a buffer ends at `text_until(b, at, stop, '\n')`, and a carriage return before that newline is still in it (`text_line` drops it, this does not) |
| `text_skip(b, at, stop)` | the first byte from `at` that is not a blank, or `stop` |
| `text_field(b, at, stop)` | (start, after): the next run of bytes that are not blanks; (stop, stop) when none is left. Only spaces and tabs part these, not a newline and not a separator: for `\|` it is `text_until` here, `text_piece` or `text_nth` for a string |
| `text_whole(b, at, stop)` | (ok, value, next): the digits from `at`, zeros in front allowed; `next == stop` when the span is all number. ok false with no digit or past 2^63 - 1, `next` then being the digit that did not fit: look at ok before reading on |
| `text_whole_strict(b, at, stop)` | the same, refusing a zero in front of another digit (`07`) |
| `text_starts(b, at, stop, s)` | true when the bytes of string `s` come at `at` |
| `text_is(b, at, stop, s)` | true when the span is exactly `s` |
| `text_digit(byte)`, `text_blank(byte)` | true for `0` to `9`; true for a space or a tab |
| `text_fits(value, digit)` | true when `value * 10 + digit` is below 2^63 |

**Writing at an offset**, into a buffer that already has the room (`linux_buffer(n)`; past its end, or in an empty
`new_buffer()`, the program stops with `linux: byte-buffer range is outside its allocation`)

| Function | Gives |
| --- | --- |
| `text_put(b, at, s)` | the offset after string `s`, written at `at` |
| `text_put_whole(b, at, n)` | the offset after `n` in digits |
| `text_put_padded(b, at, n, width)` | the offset after `n` with zeros in front to `width` digits (`07`) |

`text_gap`, `text_continues`, `text_past_letter`, `text_previous_letter`, `text_letter_end`, `text_letter_number`,
`text_letter_width`, `text_fitting`, `text_step`, `text_emoji_sign`, `text_code_step`, `text_fold`, `text_folds`,
`text_add_letter`, `text_range`, `text_among`, `text_from_hex`, `text_wide_letters`, `text_joining_marks`,
`text_digits`, `text_columns`, `text_spaces`, `text_case_letter`, `text_put_case`, `text_ends_word`,
`text_letter_back`, `text_beside_has_case`, `text_case_ignorable`, `text_with_case`, `text_small_behind`,
`text_letter_capital`, `text_zeros`, `text_wrap_break`, `text_wrap_part`, `text_only`, `text_table_cell`,
`text_plain_cell`, `text_table_break`, `text_search`, `text_marked`, `text_read`, `text_decimal`, `text_power`,
`text_grouped` and `text_kept` are its internal steps.

A letter is a UTF-8 code point: é is one, an accent typed on its own one more, an emoji one (a flag two).
Each byte outside a whole letter counts as one letter too, in a list, a count or a cut. A `width` is
never letters but the columns that they take on a screen, so that what stands behind them stays in line: Japanese names
too, and words that are painted. How wide a letter is drawn is each terminal's own affair, and some differ over a few
signs: `⚠️` takes two columns here, and one in GNOME's terminals. What works it out adds some 10,600 bytes to a program
that sets a column, 4,300 of them two tables made from [Unicode's](../docs/UNICODE.md).

Whether `p` stands at `at` in `s` is `text_begins(slice(s, at, count(s)), p)`.

A table, whatever its cells hold:

```herbert
use text

func main():
    let rows = [["COUNTY", "VOTES", "SHARE"], ["Ashby", "5,612", "71.3%"], ["Bell, North", "1,322", "16.8%"], ["Peña", "940", "11.9%"]]
    for line in text_table(rows, "lrr"): do print(line) end
end
```

```
COUNTY       VOTES  SHARE
Ashby        5,612  71.3%
Bell, North  1,322  16.8%
Peña           940  11.9%
```

All lines, fields or words at once come from `text_lines`, `text_split` and `text_words`. To step through them one at a
time, keeping none, lines are walked with `while at < count(s)`, for a newline at the end starts no line; fields with
`<=`, or an empty last one is lost. This one prints each field of a line, cut to a column, and how many letters it has:

```herbert
use linux, text

func main():
    let s = "A1|cold open| Dvořák at the museum |"
    let out = new_buffer()
    let at = 0
    while at <= count(s):
        let field = text_piece(s, at, '|')
        at = field.1
        do text_add_left(out, text_upper(text_cut(text_trim(field.0), 12)), 14)
        do text_add_number(out, text_letters(field.0), 4)
        do extend(out, "\n")
    end
    do linux_print(out)
end
```

```
A1               2
COLD OPEN        9
DVOŘÁK AT T…    22
                 0
```

**A program that reads for ever** (a pipe, a socket) keeps what it reads in one buffer. A line made a string with
`text_string` is the plain way to go on; the fast one is to go over the buffer by positions. This one reads lines
`name|number` from standard input for as long as they come, and makes nothing new but each name, once it is safe to show:

```herbert
use linux, text

-- One line of input, from at up to stop: name|number.
func row(out, input, at, stop):
    if stop > at and buffer_get(input, stop - 1) == '\r': stop = stop - 1 end
    let bar = text_until(input, at, stop, '|')
    let n = text_whole(input, bar + 1, stop)
    if not n.0 or n.2 != stop:
        do stderr_write("votes: a line that is not name|number\n")
        return
    end
    do shorten(out, 0)
    do text_add_number(out, n.1, 8)
    do extend(out, "  ", linux_one_line(text_string(input, at, bar)), "\n")
    do linux_print(out)
end

func main():
    let input = linux_buffer(256)
    let out = new_buffer()
    do buffer_fill(out, 300, 0)
    let have = 0
    while true:
        let got = linux_read(0, input, have, buffer_length(input) - have)
        if linux_error(got): do linux_die("votes: cannot read standard input\n") end
        if got == 0:
            if have > 0: do row(out, input, 0, have) end
            return
        end
        have = have + got
        let at = 0
        let stop = text_until(input, 0, have, '\n')
        while stop < have:
            do row(out, input, at, stop)
            at = stop + 1
            stop = text_until(input, at, have, '\n')
        end
        have = have - at
        do buffer_copy(input, 0, input, at, have)
        if have == buffer_length(input): do linux_die("votes: a line is longer than 255 bytes\n") end
    end
end
```

`Lee|87` comes out as `      87  Lee`. The last line may come without a newline, a line may come in two reads, and
the carriage return of a line that ends CR LF is taken off by hand. The column writers take a string or a number, not a
span: here the name goes last on its row, where it needs no column. To put a name in a column, give
`linux_one_line(text_string(input, at, bar))` to `text_add_left`.

**Tenths in a column**: `votes` of `total`, in percent, for a total of up to ten trillion (above that, [Money and
shares](#the-everyday-library) has the exact form). A program that runs once writes
`text_right(places(100 * votes / total, 1), 6)`. For one that goes on, `b` is made once, `let b = linux_buffer(24)` before
the loop, and a row then takes nothing from the heap:

```
    do shorten(b, 0)
    let stop = extend(b, places(100 * votes / total, 1))
    if stop < 6: do buffer_fill(out, 6 - stop, ' ') end
    do text_add_span(out, b, 0, stop)
    do extend(out, "%\n")
```

A line made of strings and numbers is shorter with the language's own `extend` and `concat` ([the language
guide](../docs/LANGUAGE.md), Text). The `text_put` writers are for a buffer written at fixed offsets and for a padding
width the program works out. A line is built by passing each writer's result on, then printed:

```herbert
use linux, text

func main():
    let line = linux_buffer(64)
    let at = text_put(line, 0, "up ")
    at = text_put_whole(line, at, 2)
    at = text_put(line, at, " days, 6:")
    at = text_put_padded(line, at, 5, 2)
    at = text_put(line, at, "\n")
    do linux_write(1, line, 0, at)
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
| `files_read(path)` | all of the file as text, byte for byte; a link is followed. Any size that the heap still has room for twice, so 1.87 GB at most; past that it stops and says so, or the program ends out of memory |
| `files_lines(path)` | an array of its lines, without their newlines (or a carriage return just before one), and without the byte order mark, three bytes nobody sees, that a spreadsheet may put in front of the first |
| `files_save(path, s)` | nothing: the file is now `s`, whole or not at all: `s` goes into a new file in the same folder, onto the disk, and then takes the name in one step. What it keeps and where it stops is below |
| `files_add_to(path, s)` | nothing: `s` at the end of the file, which is made when it is not there. `s` brings its own `\n`. Programs that add with this go one after another; where Linux gives no lock for that (some network disks), it stops and adds nothing. Stops at a link, a folder and a file this user may not write. When only a part of `s` fits, the stop says that a part is in the file: it stays there, since taking it out could take another program's text with it. A file it had to make stays too |
| `files_try_save(path, s)`, `files_try_add_to(path, s)` | the same two for a program that must go on: `""` when it is done, and else the line that would have ended the program, `cannot save notes.txt: the disk is full`. Keep it, `let why = files_try_save(...)`, and look: under `do` nobody sees that nothing was saved |
| `files_save_trouble(path)` | that line without a save, or `""` when one would go well as things are: to ask before a long piece of work, or before much is typed. Nothing is there afterwards that was not. A full disk shows only when `s` is written. It is about a save: an adding to a file that is there already goes well also in a folder where no file can be made. For an adding there is no such question, only `files_try_add_to` |
| `files_there(path)` | true when a file or folder is there, false when nothing is, as for an empty name; stops when Linux will not say |
| `files_names(path)` | an array of the names in the folder, in no order (`rising` puts them in one): files, and folders and links too, which `files_read` or `files_save` may stop at. To work through files, take `files_under` |
| `files_kind_of(path)` | what is there: `"file"`, `"folder"`, `"link"` wherever it leads, `"other"` (a pipe, a device) or `"nothing"`, as for an empty name; stops when Linux will not say |
| `files_under(path)` | an array of `FilesFound` (`path`, `size` in bytes), one for each plain file in the folder and the folders inside it, in no order; links, and what goes away or becomes a link meanwhile, are left out, and only `path` itself may lead through a link. A folder it may not read stops it, and so does one too deep: each folder on the way down stays open, and Linux as a rule lets a program have 1,024 files open. A path of more than 4,095 bytes is given too, but nothing here opens a file by it |
| `files_checksum(path)` | the file's SHA-256 checksum, 64 hex digits; read in steps, so a file of any size (about 15 MB a second) |
| `files_make_folder(path)` | nothing: the folder is there, with those above it that were not. One that is there already stays as it is. Stops when something else has the name, and at a line break in a new one, as a save does |
| `files_rename(path, to)` | nothing: the file or folder at `path` is at `to` now. `to` is a path as the first is: `files_rename("box/old.txt", "box/new.txt")` leaves it in `box`, and `"new.txt"` alone would move it out, to the folder the program was started in. It may go to any folder of the same disk. Nothing is ever written over: when something is at `to`, both stay as they were and it stops. It stops at a line break in a new name, as a save does |
| `files_home()` | the home folder of whoever started the program, as `/home/ann`, for a file that the program keeps: `concat(files_home(), "/.blocks-best")`. Stops when the variable `HOME` does not say |

**What a save keeps.** An old file's owner, group and permissions, those given to people by name (an ACL) too; a second
name (a hard link) keeps the old bytes. Not kept: other marks a program may have hung on the file (extended attributes).
Because it is a new file that takes the old one's place, a save stops, where `files_add_to` would go on, in a folder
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
[`linux_read_file`](#linuxherb), whose status is 0 or an error that `files_reason` puts into words. A name with the
byte 0 in it gives -22 before any file is opened.

A program that keeps a file of its own, and goes on when that cannot be:

```herbert
use files, program

func main():
    let best = concat(files_home(), "/.best-score")
    let why = files_save_trouble(best)
    if why != "": do print("Your points will not be kept: ", why) end
    let more, points = program_ask("How many points? ")
    if not more: return end
    why = files_try_save(best, points)
    if why == "": do print("Kept.") else: do print("Not kept: ", why) end
end
```

`files_take(fd, name)` is `files_read` for a descriptor already open, `files_unmarked(s)` is `s` without a byte order
mark, and `files_reason(error)` the words for a raw -errno. `files_new_reason`, `files_unmade`, `files_cannot`,
`files_refuse`, `files_fail`, `files_unfit`, `files_path`, `files_look`, `files_kind`, `files_size`, `files_open`,
`files_await`, `files_target`, `files_no_signal`, `files_folder`, `files_put`, `files_replace`, `files_meanwhile`,
`files_self`, `files_people`, `files_rights`, `files_same`, `files_permit`, `files_list`, `files_walk` and
`files_digest` are its internal steps.

### program.herb

| Function | Gives |
| --- | --- |
| `program_arguments()` | an array of what was typed after the program's name |
| `program_usage(wants)` | never comes back: `usage: NAME wants` on standard error, status 1 |
| `program_options(page)` | a `ProgramOptions`: what was typed after the name, read by the lines of the help page (below). Its field `rest` is an array of the words that are no option, in order |
| `program_given(asked, "--sort")` | whether that option was typed |
| `program_option(asked, "--kind", other)` | the text that stood behind it, or `other` when it was not typed |
| `program_option_whole(asked, "--top", other, least, most)` | the whole number behind it, with commas or without, or `other`; stops at anything but one from `least` to `most` |
| `program_help(asked)` | never comes back: the page on standard output, status 0, for somebody who asked for it. To say that something was left out there is `program_usage` |
| `program_lines()` | an array of all the lines of standard input, up to its end, as `files_lines` gives a file's; a second call finds none left |
| `program_input()` | all of it as one text, for `csv_table`, `json_of` or `text_words`; without the byte order mark in front |
| `program_ask(prompt)` | (more, line): prints `prompt` (to standard output, so into the file when that goes to one) and waits for one line; (false, "") at the end of the input. A byte order mark in front of the line is dropped. What comes after the line is still there to read |
| `program_piped()` | true when standard input is a file or another program, false at a keyboard |

**Options** are told once, as the lines of the help page, and the program reads them by it. `largest.herb`:

```herbert
use files, program, text

func main():
    let asked = program_options([
        "largest FOLDER: the largest files in it, and in the folders inside it",
        "",
        "  --top N         how many to show; 10 unless you say",
        "  --ending END    only files whose names end so: --ending .jpg",
        "  --names         their names alone",
        "  --help          this page"
    ])
    if count(asked.rest) != 1: do program_usage("FOLDER   (largest --help says more)") end
    let top = program_option_whole(asked, "--top", 10, 1, 1000)
    let found = new_array(FilesFound)
    let sizes = new_array(int)
    for file in files_under(get(asked.rest, 0)):
        if text_ends(file.path, program_option(asked, "--ending", "")):
            do add(found, file)
            do add(sizes, file.size)
        end
    end
    for i, file in falling(found, sizes):
        if i == top: break end
        if not program_given(asked, "--names"): do write(text_right(text_commas(file.size), 14), "  ") end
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
for the keyboard while the window is taken over: there it is [`terminal_ask`](#terminalherb). `program_seen`,
`program_bad_line`, `program_dashes`, `program_told`, `program_place`, `program_dashed`, `program_take`, `program_no_option`,
`program_apart` and `program_asked` are its internal steps.

### random.herb

| Function | Gives |
| --- | --- |
| `random_new()` | a `Random` with a seed from Linux, another each time, kept in its field `seed` |
| `random_seeded(seed)` | a `Random` whose every number the seed settles: the same seed, the same run |
| `random_below(r, n)` | a number from 0 up to `n`, `n` left out, each as likely as any other; stops when `n` is below 1 or past 2^62 |
| `random_pick(r, a)` | one of the things in the array `a`; stops when it is empty |
| `random_shuffle(r, a)` | nothing: `a` itself put in another order, each as likely as any other |

For games, samples and draws, never for a password: whoever knows the seed knows the run. `random_bits` is its
internal step.

**The rule,** so that a program in another language can have the same run, and which stays as it is: the numbers are
SplitMix64's, 64 bits each, the seed being its first state. `random_below(r, n)` takes the next one without its two
lowest bits, `x >> 2`, takes another as long as it is not below the last multiple of `n` up to 2^62, and gives
`x % n`. `random_pick` is the item at `random_below(r, count(a))`. `random_shuffle` goes from the last place down to the
second, and lets each item change places with the one at `random_below(r, place + 1)`.

### csv.herb

Tables as spreadsheets save them. The first row names the columns. This program reads `results.csv`, with a column
`County` and a column `Votes` and whatever else, prints the votes of each row and adds them up:

```herbert
use csv, linux, text

func main():
    let t = csv_read("results.csv")
    let county = csv_column(t, "county")
    let votes = csv_column(t, "votes")
    let total = 0
    for i, row in t.rows:
        do print(text_left(linux_one_line(get(row, county)), 14), text_right(text_commas(csv_whole(t, i, votes)), 8))
        total = total + csv_whole(t, i, votes)
    end
    do print(text_left("Total", 14), text_right(text_commas(total), 8))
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
| `csv_read(path)` | the table in the file, a `CsvTable`: `names`, an array of the texts in the first row that has anything in it, and `rows`, an array with an array of cells for every row after it |
| `csv_table(s)` | the same from the text `s`: `csv_table(program_input())` is what is piped in, and `csv_table("county,votes")` a new table without rows |
| `csv_there(t, name)` | whether there is a column of that name, for a program that asks before it adds one; stops when there are two |
| `csv_column(t, name)` | the place of the column of that name, for `get(row, place)`; blanks round the name and capitals (as `text_key` compares them) make no difference, so `Σ`, `σ` and `ς` are one name, as `A` and `a` are. Stops when there is none, and says which there are, or when there are two. Ask once, before the loop |
| `csv_whole(t, i, place)` | the whole number in row `i` of `t.rows`, as [`text_to_whole`](#textherb) reads it, blanks round it aside; its stop names the file, the row and the column, and it stops for a row or a column that is not there |
| `csv_number(t, i, place)` | any number there, a decimal, as `text_to_number` reads it |
| `csv_rounded(t, i, place, places)` | the same as `text_rounded` reads it: `csv_rounded(t, i, paid, 2)` is an amount in cents |
| `csv_where(t, i)` | where row `i` of `t.rows` was read, for a stop of your own: `results.csv, row 7`, the number a spreadsheet shows beside it, and `results.csv, new row 1` for one added since. The number alone is `get(t.numbers, i)`, for a row that was read. Both go by the place, so ask before rows are taken out or put in another order |
| `csv_save(path, t)` | nothing: the table as the whole of the file, new or in place of an old one, [as `files_save` does it](#filesherb). Stops, and leaves the old file as it is, at a row with more cells than there are names, at a name or a row that is not in UTF-8, at two columns of one name (as `csv_column` compares them), when no column has a name, and at a `t.mark` that is none of the three |
| `csv_written(t)` | the same as a text, to print or to send on |

Names and rows are arrays like any others, so a column is added by a name and a cell for every row, and a row by its
cells in order. A program that adds a column and saves the file finds it there the next time, so it asks first. To add to
a file that is there, read it, add to `t.rows` and save it:

```herbert
    if not csv_there(t, "in"):
        do add(t.names, "in")
        for row in t.rows: do add(row, "") end
    end
    let place = csv_column(t, "in")
    for row in t.rows: do set(row, place, "yes") end
    do csv_save("checked.csv", t)

    let best = csv_table("county,votes")
    do add(best.rows, ["Ashby", show(5612)])
    do csv_save("best.csv", best)
```

- **What it reads.** Cells in quote marks, with commas, line breaks and doubled quote marks in them; lines that end in LF,
  CR LF or CR; the byte order mark. Commas, semicolons or tabs, by the first row: a tab outside quote marks means tabs,
  more semicolons than commas mean semicolons. A cell is text, kept letter for letter: `001` stays `001`, and blanks stay
  too (`text_trim` takes them off).
- **Rows.** A row shorter than the names gets empty cells, so `get(row, place)` always finds one: a spreadsheet may leave out
  the commas behind a row's last word. So a comma forgotten between two cells shows only in what is then in the wrong
  one. Cells behind the last name are let go when there is nothing in them but blanks, for a spreadsheet may write commas
  too many as well. Rows with nothing in them but blanks are left out, and counted by `csv_where`.
- **A file cut off** on its way, or while another program was writing it, is found when the last row has too few cells
  and no line end behind it: that stops. One cut inside its last cell, or right behind a row, looks whole.
- **Numbers where semicolons part the cells.** People who save such files write 3,5 for three and a half, so `3,500` could
  be either, and `csv_whole`, `csv_number` and `csv_rounded` stop at a comma there.
- **Where it stops,** with the file and the row, rather than guess: a quote mark that is never closed, something behind a
  closing one, a blank in front of one (`Council, "Lee, Ann"`), something in a cell behind the last name, letters that are
  not UTF-8 (Excel's plain `CSV` has them: save it as `CSV UTF-8`), a file with nothing in it.
- **A title above the names** is taken for the names; `csv_column` then stops and shows it. **A file without names** loses
  its first row to `t.names`. Put them in front: `csv_table(concat("name,tickets\n", files_unmarked(files_read(path))))`,
  with the mark the file has between them.
- **Dates** in an American spreadsheet are written `12/18/2026`, and [`clock_us_date`](#clockherb) reads them.
- **What it saves** has the mark it was read with (`t.mark`: `","`, `";"` or `"\t"`; set it to change it), quote marks
  only where they are needed, and the byte order mark when there is a letter past ASCII, without which Excel shows `é` as
  `Ã©`. What a spreadsheet makes of a cell is its own doing: it shows `001` as 1, and works out what begins with `=`.
- **Read again,** what was saved is the same table, whatever its cells hold, but for three things a file cannot say. A
  row with nothing in it but blanks is left out, a row shorter than the names has empty cells, and one column alone
  shows no mark, so its `t.mark` is `","` again and `3,500` in it a whole number.

A row of five cells takes some 310 bytes besides the text, which is held twice: 135,000 rows, a file of 5 MB, take 52 MB.
`csv_parse`, `csv_line_ends`, `csv_next`, `csv_nothing_to`, `csv_cell`, `csv_single`, `csv_mark`, `csv_mark_name`,
`csv_refuse`, `csv_row`, `csv_called`, `csv_look`, `csv_figure`, `csv_need`, `csv_unfit`, `csv_made`, `csv_put` and
`csv_plain` are its internal steps.

### clock.herb

Dates, times of day and lengths of time, and the clock on the wall. This one times a show backwards. It reads a line for
each story, its length and its name, and says when each must start so that the show ends when it is told to:

```herbert
use clock, linux, program, text

func main():
    let given = program_arguments()
    if count(given) != 1: do program_usage("END < STORIES") end
    let lines = program_lines()
    let at = clock_time(get(given, 0))
    for line in lines: at = at - clock_duration(text_before(line, " ")) end
    for line in lines:
        do print(text_right(clock_time_text(at), 10), "  ", linux_one_line(text_after(line, " ")))
        at = at + clock_duration(text_before(line, " "))
    end
    do print(text_right(clock_time_text(at), 10), "  OFF THE AIR")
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
  `do print(clock_date("2027-05-11") - clock_today(), " days")` says how many are left.
- **A time of day** is seconds after midnight. **A length of time** is seconds. `end - runs` is when to start, and if
  that is before midnight, or after the next, it still comes out as the clock shows it then, up to 100 hours either way:
  from there on it is taken for a slip, and stops the program. How long it is from one time to another that may be past
  midnight is `(end - start) % 86400`.

| Function | Gives |
| --- | --- |
| `clock_today()`, `clock_now()` | the date, and the time of day, here |
| `clock_stamp()` | both as text, `2026-12-23 18:30:00`, for a line of a log |
| `clock_date(s)` | the date written `2026-12-23`; stops when `s` is not one |
| `clock_date_from(year, month, day)` | the same by its numbers; stops at one no calendar has, such as 2027, 2, 29 |
| `clock_year(date)`, `clock_month(date)`, `clock_day(date)` | its parts, as numbers |
| `clock_us_date(s)` | the date written `12/18/2026`, the month first, as in the United States; `2/3/27` too: a year of two digits is taken as Excel takes it, 00 to 29 for 2000 to 2029 and 30 to 99 for 1930 to 1999. Stops when `s` is not one |
| `clock_weekday(date)`, `clock_month_name(month)` | `Wednesday`, and `December` for 12; stops when `month` is not from 1 to 12 |
| `clock_days_in(year, month)` | how many days that month has, 29 for February 2028. Give a year from 1000 to 9999 and a month from 1 to 12. Anything else stops the program |
| `clock_date_text(date)`, `clock_long_date(date)` | `2026-12-23`, and `Wednesday, December 23, 2026` |
| `clock_short_date(date)` | `Wed Dec 23`, for a list |
| `clock_time(s)` | the time of day written `6:30 PM`, `6:30:15 p.m.`, `6 PM`, `18:30` or `18:30:00`; stops when `s` is not one, and `018:30` is none: an hour has two digits at most. Without AM or PM it is the 24-hour clock, so `6:30` is in the morning |
| `clock_time_text(time)`, `clock_time_24(time)` | `6:30 PM` (`6:30:15 PM` when there are seconds), and `18:30:00`, always eight letters, for a column |
| `clock_duration(s)` | the length written `1:30`, `:30` or `1:02:30`, in seconds; stops when `s` is not one. `1:30` is a minute and a half |
| `clock_duration_text(seconds)` | `1:30`, and from an hour on `1:02:30`; `-0:35` below zero |
| `clock_is_date(s)`, `clock_is_us_date(s)`, `clock_is_time(s)`, `clock_is_duration(s)` | true when `s` is one, for a program that names the line itself |
| `clock_moment(s)` | the moment that feeds and web services write as `2026-12-23T23:30:00Z` or `2026-12-23T18:30:00-05:00`, in seconds since 1970; the difference of two is how long lies between. Stops when `s` is not one, and when it does not say its zone |
| `clock_moment_now()` | the moment it is now, in the same count: `clock_moment_now() - clock_moment(s)` is how many seconds ago a story went up, and `clock_moment(s) > clock_moment_now()` whether an embargo still holds |
| `clock_at(moment)` | (date, time of day) here at that moment: the story of `23:30:00Z` went up at 6:30 PM in New York |
| `clock_wait(seconds)` | nothing, after that many seconds; at once for 0 and below |
| `clock_wait_until(time)` | nothing, when the clock here next shows `time`, as an alarm clock does: at once if it shows it now, tomorrow if it has just been. In a loop it wants a second's wait behind the work: *Every day at six*, below |
| `clock_milliseconds()` | a count of thousandths of a second: how long a thing took is one taken after it less one taken before. By itself it means nothing |

- **12/18/2026** is for `clock_us_date`. `clock_date` refuses it, since in most countries the day comes first: whoever
  writes the program knows where its dates are from, and the date itself does not say. To write one back so:
  `concat(clock_month(date), "/", clock_day(date), "/", clock_year(date))`.
- **More of the calendar,** with the numbers alone: `date % 7` is the day of the week, 0 for Sunday, so `date - date % 7`
  is the Sunday of its week; `date - clock_day(date) + 1` is the first of its month; and
  `text_after(clock_long_date(date), ", ")` is `December 23, 2026`.
- **Every day at six.** The clock shows a time for a whole second, so a loop that only waited for it
  would go round thousands of times in that second:

  ```herbert
      while true:
          do clock_wait_until(clock_time("6:00 PM"))
          do files_add_to("log.txt", concat(clock_stamp(), "  on the air\n"))
          do clock_wait(1)
      end
  ```
- **One for the other.** A time or a length given where a date is wanted ends the program, and so does a date given where
  a time of day is: `rundown: 739973 was used as a time of day, and is the date 2026-12-23`. So does a moment given for
  either; `clock_at` makes both of one. It goes by how large the number is, so there are slips it cannot see:
  - a length from 101:21:18 to 1014:27:39 given for a date, and a moment of the first weeks of 1970: up to January 5 for a
    time of day (from December 27 on), and then up to February 12 for a date.
  - a moment beside `clock_now()`, which is the time of day: `clock_moment(s) > clock_now()` holds for ever, and
    `clock_moment_now()` is what is meant.
  - `2:10` read by `clock_time`, which makes ten past two in the morning of it. A length is read by `clock_duration`.
  - `date + 3600`, which is a day ten years on, and `clock_duration_text` of a date or of `later - earlier`, for days are
    not seconds.
- **Shown as it is** a date is only a number, 739973, and a time of day too: `clock_date_text` and `clock_time_text` make
  text of them.
- **The years** are 1000 to 9999, by today's calendar all the way back.
- **Blanks** around a date or a time are refused, as `text_number` refuses them: `text_trim` first.
- **The nights the clocks change.** What the clock shows is right on the second. But a day is always counted as 86,400
  seconds, so times worked out across the change are an hour off. `clock_wait_until` is right on those nights too; a time
  that is skipped (2:30 in March) comes an hour later.
- **Where "here" is:** what the variable `TZ` says (`TZ=Europe/London herbert run rundown.herb`), or else the computer's own zone.
  A `TZ` that names no zone ends the program.

Its internal steps are the names not in the table.

### terminal.herb

A program that takes over the terminal window: keys one by one, a whole page drawn at a time, a line typed in it, a menu.
And, in any program, words in colour and the window's width. Whatever way the program ends, the window is given back as
it was. This one walks about. It draws a page, waits for a key, changes something and draws again, as every such program
does:

```herbert
use terminal, text

func main():
    let screen = terminal_open()
    let x = floor(screen.wide / 2)
    let y = floor(screen.high / 2)
    let key = ""
    while key != "q":
        do terminal_draw(screen, concat(text_repeat("\n", y), text_repeat(" ", x), terminal_paint("@", "bold yellow")))
        key = terminal_key(screen)
        if key == "up" and y > 0: y = y - 1 end
        if key == "down" and y < screen.high - 1: y = y + 1 end
        if key == "left" and x > 0: x = x - 1 end
        if key == "right" and x < screen.wide - 1: x = x + 1 end
    end
    do terminal_close(screen)
    do print("Good-bye")
end
```

**While the window is taken over only `terminal_draw`, `terminal_ask` and `terminal_menu` show anything:** what is printed
with `print` comes out when it has been given back. A page is ordinary text, with a newline after each line: put it
together with `concat`, or with `extend` in a buffer made once. There is no cursor to move and nothing to wipe; what the
new page does not have is gone.

A game or a clock also goes on when no key is pressed. It says until when it waits, and moves when that moment has come;
a key pressed before then does not put it off:

```herbert
use clock, terminal, text

func main():
    let screen = terminal_open()
    let x = 0
    let next = clock_milliseconds() + 200
    let key = ""
    while key != "q":
        do terminal_draw(screen, concat(text_repeat(" ", x), "o"))
        key = terminal_key_until(screen, next)
        if key == "":
            x = (x + 1) % screen.wide
            next = clock_milliseconds() + 200
        end
    end
end
```

Its next moment is counted from now, not from the last one: a loop that is always behind its moment never hears a key.

| Function | Gives |
| --- | --- |
| `terminal_open()` | takes the window over and gives a `Terminal`, whose fields `wide` and `high` say how many columns and lines it has now. Stops when there is no terminal, and when it is taken over already |
| `terminal_draw(screen, page)` | nothing: `page`, text or a buffer, on the whole window. Lines too long for it are cut, and so are those below its last: [`text_wrapped`](#textherb) parts a text into lines that fit. Drawn over the old page in one piece, so nothing flickers |
| `terminal_key(screen)` | the next key, as text, however long it takes: the letter itself (`"a"`, `"é"`, `" "`), or its name: `"up"`, `"down"`, `"left"`, `"right"`, `"enter"`, `"escape"`, `"tab"`, `"backspace"`, `"delete"`, `"home"`, `"end"`, `"page up"`, `"page down"`; or, for Ctrl with a letter, `"ctrl-s"`, `"ctrl-z"` and so on, [but for five](#ctrl). Also `"resize"` when the window has another size, or the program was halted and goes on |
| `terminal_key_until(screen, moment)` | the same, but `""` once it is that moment, as [`clock_milliseconds()`](#clockherb) counts: 1000 of them are a second. A key that is waiting by then is for the next call |
| `terminal_ask(screen, prompt)` | (more, line), as `program_ask` gives it: the line typed in the window, up to Enter, which may be empty; (false, "") when Escape is pressed. It stands on the line of the page that is `prompt` and nothing more, in colour or not, or at the bottom when there is none. Left, Right, Home and End go along it, Backspace and Delete take a letter out. A tab between two letters, as when cells of a spreadsheet are pasted, is a blank. The page drawn last stays in sight, also when the window gets another size meanwhile; of one longer than 500 lines that many are kept, or as many as `high` said when it was drawn, if that is more. The program stands still until then, a clock on its page too. A long text that is pasted shows when all of it has come |
| `terminal_menu(screen, title, choices)` | the place in the array `choices`, from 0, of the one taken with the arrows and Enter; -1 when Escape is pressed. It starts at the first one, every time it is called, so it is for taking one thing and not for marking many. Longer than the window, it moves along. Stops when there is nothing to choose from |
| `terminal_close(screen)` | nothing: the window as it was, and then what the program printed meanwhile. For a program that goes on after it: one that only ends need not call it |
| `terminal_paint(s, style)` | `s` in a style of plain words: `"red"`, `"bold green"`, `"white on red"`. The colours are black, red, green, yellow, blue, purple, cyan, white and grey. Any other style stops the program: `""`, `"red on"`, two colours for one thing. It needs no `terminal_open`, and then gives plain `s` when standard output is no terminal; `""` stays `""` |
| `terminal_shows()` | whether what the program prints is seen in a terminal's window, true, or goes to a file or another program, false. No `terminal_open` is needed |
| `terminal_width()` | how many columns that window has now, for a program that only prints; 80 when there is none. In a window taken over it is `screen.wide` |

A form: each question stands in the page, and the line is typed behind it.

```herbert
use terminal

func main():
    let screen = terminal_open()
    let page = "A new clip\n\n"
    let answers = new_array(string)
    for question in ["Name:   ", "Length: ", "Reel:   "]:
        do terminal_draw(screen, concat(page, question, "\n\nEnter: go on   Escape: leave"))
        let more, answer = terminal_ask(screen, question)
        if not more: do process_exit(0) end
        page = concat(page, question, answer, "\n")
        do add(answers, answer)
    end
    do terminal_close(screen)
    do print(join(answers, ", "))
end
```

A list to pick from. This one shows what is in the folder where it is started, and then the text of the file taken:

```herbert
use files, linux, terminal

func main():
    let names = rising(files_names("."))
    let shown = new_array(string)
    for name in names: do add(shown, linux_one_line(name)) end
    let screen = terminal_open()
    let at = terminal_menu(screen, "Which file?", shown)
    do terminal_close(screen)
    if at < 0: do stop("nothing was picked") end
    do write(files_read(get(names, at)))
end
```

The menu gives a place, and `get(names, at)` is the name itself, whatever was shown for it. Take names from `files_names`
or `files_under` and never from lines, such as `ls` prints: a name may have a line break in it (`linux_one_line` shows it
as `\n`), and one half of it may be the name of another file.

- **How it ends.** At its own end, at a stop, at a fault, at Ctrl-C and when it is asked from outside to stop, the window is
  put back, and whoever started the program sees the same exit status or signal as without all this. `terminal_open`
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
  results. Read what is piped in before `terminal_open`, or after it; but `program_ask` and `program_lines` stop when they
  would wait for the keyboard of a window that is taken over. `terminal_paint` gives plain `s` when standard output is not
  a terminal, so a report has colours on the screen and none in the file. While the window is taken over it always paints:
  paint what belongs on the page after `terminal_open`.
- **Another size.** `"resize"` needs no line of its own in a loop that draws, waits and draws again. After it, `wide` and
  `high` are the new ones. `terminal_ask` and `terminal_menu` see to it themselves.
- **What a page may hold.** Colours, and tabs, which become spaces. Every other byte that a terminal would obey shows as a
  `?`, and the letters behind it as themselves, so a file with a strange name cannot wipe the window. Each byte outside a
  whole UTF-8 letter shows as one `?` too. A letter takes as many columns as [`text_width`](#textherb) gives it.
- **Columns.** The codes of a colour take no room in a column: `text_left(terminal_paint(name, "red"), 14)` is as wide as
  `text_left(name, 14)`. But `text_first` and `text_letters` count them as the letters they are: cut first, then paint.
- **Keys not told** (F1, Alt, the mouse) are passed over whole. Ctrl with a sign or a digit is what the terminal makes of
  it: nothing, the sign itself, or another key, as Ctrl-[ is Escape and Ctrl-? often Backspace. Shift or Ctrl held with an
  arrow changes nothing.

`terminal_take`, `terminal_is`, `terminal_held`, `terminal_ours`, `terminal_seen`, `terminal_control`, `terminal_place`,
`terminal_split`, `terminal_give_back`, `terminal_least`, `terminal_measure`, `terminal_send`, `terminal_byte`,
`terminal_drop`, `terminal_whole`, `terminal_escape`, `terminal_named`, `terminal_show`, `terminal_fill`, `terminal_lay`,
`terminal_columns`, `terminal_one_line`, `terminal_no_style`, `terminal_colour`, `terminal_line_of`, `terminal_plain`,
`terminal_letter`, `terminal_move` and `terminal_typed` are its internal steps.

### json.herb

JSON, the format that feeds and web services speak. This prints the stories of a saved feed and how long each one runs:

```herbert
use clock, json

func main():
    let feed = json_read("feed.json")
    do print(json_as_text(feed, "title"))
    for story in json_items(feed, "items"):
        let by = "staff"
        if json_there(story, "authors.0.name"): by = json_as_text(story, "authors.0.name") end
        do print(clock_duration_text(json_whole(story, "seconds")), "  ", json_as_text(story, "title"), " (", by, ")")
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
at the value given with it, and `""` is that value itself. A story from `json_items` is a value like the whole feed is,
so the same functions ask it. When nothing is at the path, or another kind of thing than was asked for, the program
stops: `headlines: feed.json: there is no "titel" in items.0, which is an object with title, seconds, authors`.

| Function | Gives |
| --- | --- |
| `json_read(path)` | the JSON in the file at `path`: a `Json`, `v` below |
| `json_of(s)` | the JSON in the text `s`; `json_of(program_input())` is what is piped in, and `json_of("{}")` and `json_of("[]")` are a new object and a new list |
| `json_as_text(v, path)` | the text there, or a number the way it is written, `72.40` |
| `json_whole(v, path)` | the whole number there; `5.0` and `1e3` are whole, `72.4` stops the program |
| `json_number(v, path)` | the number there, a decimal: `72.4`, and 5.0 for `5`; 16 digits of it, and `1e400` is too large and stops the program |
| `json_rounded(v, path, places)` | the number there to the nearest with `places` digits after its point, without the point, [as `text_rounded` gives it](#textherb): of `72.46`, 72 with 0 places, 7246 with 2 (cents) |
| `json_is_true(v, path)` | true when `true` is there, false when `false` is |
| `json_items(v, path)` | an array of the values in the list there, or in the object there, to go through with `for` |
| `json_names(v, path)` | an array of the names in the object there, in the order of its `json_items` |
| `json_there(v, path)` | whether there is a value at `path`; `null`, JSON's word for no value, is none. Ask it first where one may be missing. A name asked of a list with something in it (`authors.name`) stops the program all the same: that is a slip in the path |
| `json_kind(v, path)` | `"text"`, `"number"`, `"list"`, `"object"`, `"bool"` or `"null"` |
| `json_at(v, path)` | the value there, to ask further: `let now = json_at(all, "properties.periods.0")` |
| `json_put_text(v, name, s)` | nothing: the text `s` goes in at the end of `v`, its quotes and line ends written as JSON has them |
| `json_put_whole(v, name, n)`, `json_put_number(v, name, x)` | nothing: the same with the whole number `n`, with `x`, a decimal or a whole number |
| `json_put(v, name, value)` | nothing: the same with any other value: one made here, one from a file that was read, or one written out, `json_of("true")`, `json_of("null")`. Not a bare `40`, `12.99` or `"Ann"`: those go in with the three above |
| `json_save(path, v)` | nothing: `v` as the whole of the file, on one line, [as `files_save` does it](#filesherb) |
| `json_written(v)` | the same as a text, to print or to send on; of what was read, the numbers and texts are as they stood in the file |

**Making.** Start with an empty object or list, or with one that was read, and put things in at its end; a list's things
have no name, so theirs is `""`. This keeps every score of a game, and begins the file when there is none:

```herbert
    let scores = json_of("[]")
    if files_there("scores.json"): scores = json_read("scores.json") end
    let new = json_of("{}")
    do json_put_text(new, "name", "Ann")
    do json_put_whole(new, "points", 40)
    do json_put(scores, "", new)
    do json_save("scores.json", scores)
    do print(count(json_items(scores, "")), " scores so far")
```

- **What is there stays.** An object has each name once, so a second `json_put` of one stops the program. To change a
  value, or to put it in where it may not be there yet, make the object anew without it, and put it in last:

  ```herbert
      let old = json_read("settings.json")
      let new = json_of("{}")
      let values = json_items(old, "")
      for i, name in json_names(old, ""):
          if name != "volume": do json_put(new, name, get(values, i)) end
      end
      do json_put_whole(new, "volume", 7)
      do json_save("settings.json", new)
  ```

  The values come from `json_items`, by their place, and not by their names from `json_at`: a name may be empty, and
  as a path that is the whole object.
- **What went in is a copy.** Fill a list or an object before it goes into another: to put more into it afterwards stops
  the program, because the other would not have it. Only a whole document can be put into, not a part of one.
- **A name with a dot in it** needs nothing special: in `{"main.py": {"size": 2}}` the path is `main.py.size`. The
  longest name that fits is taken, and no other tried: with `a.b` and `a` both in an object, `a.b.c` looks inside `a.b`
  alone (`json_at(json_at(v, "a"), "b.c")` is the other way). When an object that was read has one name twice, a path
  leads to the last, and `json_names` and `json_items` show both. A thing whose name is empty is reached from
  `json_items`.
- **Text** comes out as UTF-8, whatever escapes it was written with. A byte order mark in front of a file is passed over.
  Half of a `\u` pair, which a feed that cuts an emoji in two leaves behind, comes out as � (U+FFFD). A file that is not
  UTF-8 stops the program at the byte.
- **Memory.** 50 MB of stories take some 150 MB of the 3.5 GiB and half a second, a list of 25 million bare numbers 1
  GB, and `json_items` 56 to 72 bytes more for each value it gives. Asking for one number, for `true`, or whether a
  value is there takes none, `json_at` 40 bytes, and a text only when it is written with a backslash in it. (Where names
  of an object on the way are written so, up to four times the longest of them comes on top, once.) A document may be
  nested as deep as it likes. Looking a name up, or putting one in, goes through the names of its object: to visit all
  of a large object use `json_names` and `json_items`. When more has been put into a document, the next question reads
  all of it again: ask first and put afterwards, not in turns by the thousand.

Its internal steps are the names not in the table.

### sha256.herb

| Function | Gives |
| --- | --- |
| `sha256_new()` | a `Sha256`: the standard's tables and the room one checksum needs |
| `sha256_of(s, data, from, count)` | nothing: works out the checksum of the `count` bytes of `data` from `from` (which must lie inside `data`) and keeps it in `s` |
| `sha256_hex(s)` | the checksum last worked out, as a string of 64 hex digits (`0`-`9`, `a`-`f`) |
| `sha256_put_hex(s, out, at)` | the offset after those 64 digits, written into `out` at `at` |
| `sha256_byte(s, i)` | byte `i`, 0 to 31, of the checksum last worked out |

`sha256_four`, `sha256_turn` and `sha256_block` are its internal steps, and `sha256_start` and `sha256_finish` the two
ends of a checksum taken in steps, as `files_checksum` takes it. The checksum of a file read with
`linux_read_file`:

```herbert
use linux, sha256

func main():
    let file = linux_read_file("bootstrap/seed/gen1.seed", 16777216)
    if file.0 != 0: do linux_die("cannot read the file\n") end
    let s = sha256_new()
    do sha256_of(s, file.1, 0, file.2)
    do print(sha256_hex(s))
end
```

### folder.herb

| Function | Gives |
| --- | --- |
| `folder_own(under, stem)` | (status, path, name, dirfd): a new folder `under/stem-NUMBER` (strings) that only its owner may look in, NUMBER being the process's, then with `-2` to `-20` after it when the name is taken. `dirfd` is the folder at `under`, open (it may be reached through a link): `folder_remove(dirfd, linux_cstring(name))` takes the new folder away again. Status 0, or -errno with both strings empty and the same -errno for `dirfd` (-17 when twenty are in the way) |
| `folder_open(path)` | a descriptor for the folder at `path`, or -errno; a link, even to a folder, and anything that is not a folder are -20 |
| `folder_remove(dirfd, name)` | 0 once what is called `name` inside the open folder `dirfd` is gone, a folder with everything under it, or -errno, some of it perhaps removed by then. `name` is a path of one name: an empty name, `.`, `..` and a name with a slash are -22, a `dirfd` that is not a descriptor -9, a name that is not there -2, folders more than 100 deep -40, and a folder where something is mounted is left with all that is in it, -18 |
| `folder_dots(b, at)` | true when the NUL-terminated name at `at` in `b` is `.` or `..` |

`folder_remove_at` is its internal step.

### child.herb

| Function | Gives |
| --- | --- |
| `child_new()` | a `Child`: the room Linux answers in. `c.none` is the empty path, for a folder or a file not given; `c.peak` is the last program's peak memory in KiB as Linux reports it, which is for holding a program to a ceiling of tens of MiB or more: it is often 0 for a very small program |
| `child_arguments(count)` | room for `count` arguments, the program's own name the first |
| `child_argument(argv, i, value)` | nothing: makes the path `value` argument `i` of `argv` (what is appended to `value` afterwards is not seen); an `i` that `argv` has no room for stops the program. `value` stays for the whole run, its length and some 40 bytes: a program that starts others for years makes the arguments that stay the same once |
| `child_run(c, folder, path, argv, input, output, errors, seconds)` | (how, value) once the program at `path` has ended: (0, its exit status), (1, the signal that ended it; 14 is the time limit of `seconds`, 0 or below for none), (2, 0) when it could not be started, (3, 0) when its folder could not be entered or a file opened, (4, 0) when Linux made no new process. `folder`, `input`, `output` and `errors` are paths or `c.none`; `folder` is entered first, so the others are looked up from there. The caller's own standard input, output and error may be closed |

`child_point` and `child_high` are its internal steps.

### fault.herb

Makes chosen system calls fail on purpose, for checks, with a Linux seccomp filter: a short list of instructions
Linux runs at every system call, answering "give this error instead" or "go on". Its header says what it assumes and
what it cannot do (no "only the second time", no record of the calls made). Requires `linux.herb`. Used by the cases
in `checks/libraries.cases` that make a save, a rescue copy, a checkpoint, the compiler's `fwriter` and a knock meet a
failed call, and by `checks/helper.herb`, which fails the helper's accepts.

| Function | Gives |
| --- | --- |
| `fault_new()` | a `Fault` that fails nothing yet (it stops a program that calls Linux the 32-bit way) |
| `fault_fail(f, number, error)` | 0, or 0 - 22 when `error` is past 4095 or `f` is full: every call `number` gives `error` and is not done (error 0: gives 0, not done) |
| `fault_fail_equal(f, number, error, arg, value)` | the same, only when argument `arg` (0 to 5) is exactly `value`, all 64 bits |
| `fault_fail_above(f, number, error, arg, value)` | the same, only when argument `arg` is above `value`, unsigned (a descriptor above 2: any but the first three) |
| `fault_ready(f)` | the address of the finished filter; rules may be added after and it called again. The filter stays for the whole run, some 4 KB for each new `Fault` |
| `fault_start(program)` | 0 or -errno: the filter is on this program, for good, and for everything it starts |

`fault_put` and `fault_room` are its internal steps. A filter sees an argument's whole 64-bit register, while Linux
reads an `int` argument from its low half only: a call made with a 32-bit move (such as `AT_FDCWD`, -100, in
`fwriter`) shows the filter 4294967196, so an equal test on `0 - 100` does not match it.

### stage.herb

A terminal of its own for a check, and a program on it: the check presses the keys and sees the page as a person would,
an accent typed on its own with its letter. Requires `linux.herb` and `text.herb`. Used only by the cases of
`terminal.herb` in `checks/libraries.cases`.

| Function | Gives |
| --- | --- |
| `stage_new(wide, high)` | a `Stage`, twice: `s.on` is true in the program, which now has a terminal of its own, and false in the check |
| `stage_wait(s, words)` | nothing, once `words` stand on a line of a finished page; after 20 seconds the check ends and shows the page |
| `stage_press(s, keys)`, `stage_signal(s, signal)`, `stage_size(s, wide, high)` | keys typed, a signal to the program, another size of the window |
| `stage_look(s)`, `stage_line(s, row)` | nothing, the page printed, each line between two bars; one line of it as text |
| `stage_finish(s)` | nothing: waits for the program's end and prints how it ended, whatever it did not put back, and the page |

`stage_lost`, `stage_control`, `stage_least`, `stage_blank`, `stage_read`, `stage_see` and `stage_obey` are its internal
steps.

### figures.herb

Make the records once, at startup, and read into them as often as you like. Temperatures are in millidegrees Celsius, as
Linux gives them.

| Function | Gives |
| --- | --- |
| `figures_scan_new()` | a `FiguresScan` for reading `/proc` files |
| `figures_read_stat(scan, path)` | (readable, total, busy) from a `/proc/stat` file: the first eight counters' sum, and it less idle and iowait; the eight counters stay in `scan.counts` |
| `figures_read_meminfo(scan, path)` | (usable, MemTotal, MemAvailable) in KiB from a `/proc/meminfo` file; a total of zero is unusable |
| `figures_read_name(scan, path)` | the length of the name file's first line, cut at 64 bytes, into `scan.name`; 0 when unreadable |
| `figures_percent(part, whole)` | `part / whole` as a whole percent, a half rounding up, exact however large they are (`whole` above 0, `part` from 0 to `whole`) |
| `figures_tenths(n, unit)` | `n / unit` to a tenth, a half rounding up, for `places(x, 1)`: with 1048576, `n` KiB in GiB. Rounded once, on the exact numbers (`n` from 0 up, less than 10^15 units) |
| `figures_disk_new(path)` | a `FiguresDisk` for the disk holding `path` (`""` for none: statfs refuses it) |
| `figures_statfs(disk)` | (asked, blocks, bfree, bavail, frsize) from statfs, f_bsize for an f_frsize of 0 |
| `figures_disk_figures(disk, ok, blocks, bfree, bavail, frsize)` | nothing: sets `disk.state` (1 shown, 2 not), `used` and `avail` (blocks), `percent`, `size` and `free` (KiB), as `df` works them out |
| `figures_disk_read(disk)` | nothing: the two above, again |
| `figures_disk_percent(used, avail)` | in use over in use and free (their sum below 2^63), 100 with neither |
| `figures_kib(n, f)` | (fits, KiB): `n` blocks of `f` bytes, rounded down, without forming `n * f` |
| `figures_read_small(path, b)` | (readable, count): the start of a file into `b`, opened without blocking |
| `figures_read_value(path, b)` | (plain, value): a file holding one whole number and at most one newline |
| `figures_hwmon_path(b, root, which, file)` | the offset of the NUL after `root/hwmonN/file`, written into `b` |
| `figures_hwmon_name(path, b)` | the length of a hwmon name file, less one newline; 0 when unreadable |
| `figures_heat_new()`, `figures_sensor_new()` | a `FiguresHeat` (drive, processor, a 32-byte line) with nothing found, and one `FiguresSensor` |
| `figures_heat_find(heat, root)` | nothing: finds the first `nvme` and the first `k10temp` (else `coretemp`) in `root/hwmon0` to `hwmon63`, and the drive's `temp1_max` and `temp1_crit` (0 for none: missing, not plain, 0 or above 200000) |
| `figures_sensor_found(sensor, root, which, kind)`, `figures_limit(path, b)` | its steps: a sensor found at `hwmonN` (kind 1 nvme, 2 k10temp, 3 coretemp); a limit read |
| `figures_sensor_read(sensor, b)`, `figures_heat_read(heat)` | nothing: a sensor's `temp1_input` again (state 1 and `reading`, or 2 for n/a); both of them |
| `figures_degrees(milli)` | whole degrees, a half rounding up |
| `figures_shade(state, reading, warning)` | a drive's colour: 0 green, 1 amber within 10 °C under `warning`, 2 red at or above it, 3 grey when `state` is not 1; `warning` 0 is none (green) |
| `figures_reply_longest()` | 150: the longest version-2 line, its newline included |
| `figures_reply_put(b, cpu, memory, disk, drive)` | the length of the version-2 line written into `b` from 0, for two readings as `figures_read_stat` and `figures_read_meminfo` give them, a `FiguresDisk` and the drive's `FiguresSensor` |
| `figures_put_half(b, at, reading)`, `figures_put_drive(b, at, drive)` | its steps: a part, two numbers or `unavailable`; the drive's part |
| `figures_reply_new()` | a `FiguresReply` to read replies into |
| `figures_reply_read(r, b, n)` | true when the first `n` bytes of `b` are exactly a line of version 1 or 2, within its rules, and `r` then filled (`version`, `cpu`, `total`, `busy`, `memory`, `mem_total`, `mem_available`, `disk`, `used`, `free`, `drive` 0 none, 1 n/a, 2 `reading` and `limit`) |
| `figures_reply_half(b, at, stop)`, `figures_reply_space(b, at, stop)` | its steps: one part (well-formed, given, first, second, next); a space next |

The other `figures_` functions (`figures_stat_byte`, `figures_mem_byte`, `figures_feed`, `figures_read`, ...) are the
scanner's internal steps.
