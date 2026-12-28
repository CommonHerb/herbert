# Herbert Scope's helper

A small program with no window that runs on one of the owner's other computers and tells [Scope](scope.md) how busy
that computer's processor is, how much of its memory is in use, how full its disk is and how warm its drive is. Scope
then shows those figures in that computer's row, where it would otherwise say `answers`.

```sh
./build/forge scope-helper
./build/scope-helper 192.0.2.5 47400 192.0.2.10
```

The first address is the one it listens at: one of this computer's own addresses on the network (these addresses
are examples). The number is the port. The rest, one to four of them, are the addresses it answers: the owner's
computer that runs Scope. It runs until it is stopped (Ctrl+C, or `kill`). It is one file with nothing else needed,
so it can be built on the owner's computer and copied to the other one (`build/scope-helper`).

Scope always makes the connection; the helper only waits for one. So a firewall on the owner's computer that stops
every connection the other computer starts toward it does not get in the way. A firewall on the other computer must
let the owner's computer reach the helper's port.

## Listing it in Scope

In the owner's list of other computers (`~/.config/herbert/computers.txt`, see [Scope](scope.md)), list the computer
at the helper's address and port:

```text
noggin    192.0.2.5     47400
```

Scope knocks on it every 5 seconds as on any computer; when the helper answers, the row shows, for example,
`CPU 12%  MEM 41%  DISK 7%  DRIVE 31 C`, in green but for the drive, which takes the colour of this computer's own
drive in Scope: green, amber within 10 °C under the drive's warning limit, red at it or above, grey for `n/a`. The
processor needs two answers, so it shows a dash (`CPU -`) for the first 5 seconds. A computer with no NVMe drive shows
no `DRIVE` part.

## What it does with a connection

- If the connection comes from one of the addresses it was given, it reads `/proc/stat` and `/proc/meminfo` afresh,
  asks Linux how full the disk holding `/` is (`statfs`), writes one line and closes the connection.
  It reads the drive's temperature on the first allowed connection. The next reading waits for an allowed connection
  at least 60 seconds later on Linux's monotonic clock. In between it sends the previous result, even if that was
  `unavailable`. With no connections it never asks the drive for its temperature.
- From any other address, it closes the connection at once and writes nothing.
- It never reads from a connection. Nothing that comes over the network is ever looked at, so nothing anyone sends
  can change what it does.

It listens at exactly the address given, never at every address of the computer (unless `0.0.0.0` is what was
given). It writes nothing to disk and logs nothing. A command line it cannot read (an address like `192.0.2.05`, a
port of 0, no allowed address or more than four) prints a line on stderr saying what to write and exits with status 2,
before it touches the network. If it cannot listen (another program has that port, or the address is not this
computer's, for example because the network is not up yet), it prints why, with Linux's error number, and exits with
status 1.

## The line it writes

One line, version 2, the same steps as Scope's own figures (both programs use `lib/figures.herb`):

```text
herbert-scope 2 CPU MEMORY DISK DRIVE
```

- `herbert-scope`, a space, `2` (the version of this line), a space, then four parts, one space between each, and a
  newline. No other spaces, and nothing after the newline.
- **CPU** is two numbers, `TOTAL BUSY`: TOTAL is the sum of the first eight counters on the `cpu` line of
  `/proc/stat` (user, nice, system, idle, iowait, irq, softirq, steal), and BUSY that total less idle and iowait.
  They are counts since the computer started, so Scope needs two of them to work out a percent.
- **MEMORY** is two numbers, `MEMTOTAL MEMAVAILABLE`, from `/proc/meminfo`, in KiB.
- **DISK** is two numbers, `USED FREE`: the blocks of the disk holding `/` that are in use (all its blocks less the
  free ones) and the blocks an ordinary user may still write, as `statfs` gives them. Scope's percent is USED over
  USED and FREE, as for its own disk; the block size cancels out of it, so it is not sent.
- **DRIVE** is two numbers, `READING LIMIT`: the NVMe drive's temperature and its warning limit, in thousandths of a
  degree Celsius, found as Scope finds its own (the first hwmon device named `nvme`, looked for once, when the helper
  starts), LIMIT `0` when the drive gives no usable one. It is the word `none` when the helper found no drive.
- A part that cannot be read or used (Scope's own rules for its own files and disk) is the word `unavailable`
  instead, and shows as `n/a` in Scope; so is a drive reading of 1000 °C (1000000) or more, which no drive means and
  the row has no room for.
- Numbers are plain decimal, from 0 up to 9223372036854775807, with no zero in front of another digit.

For example:

```text
herbert-scope 2 10000 1500 16384000 4096000 124754138 108326237 35850 83850
herbert-scope 2 unavailable 16384000 4096000 124754138 108326237 35850 0
herbert-scope 2 10000 1500 unavailable unavailable unavailable
herbert-scope 2 10000 1500 16384000 4096000 124754138 108326237 none
```

The longest line is 150 bytes with its newline: six numbers of 19 digits, then `999999 200000`. Scope reads up to 256
bytes; the helper's own buffer is made that size (150 bytes) when it starts.

Scope reads the line strictly. It uses a reply only when the helper closed the connection after it and the reply is
exactly such a line, with BUSY not above TOTAL, MEMTOTAL not zero, USED and FREE together below 2^63, READING below
1000000 and LIMIT not above 200000 (the helper never writes anything else). Anything else, whether nothing, a
different line, a line without its newline, bytes after it, more than 256 bytes, or bytes that come too slowly to
finish within the knock's 2 seconds, leaves the row showing `answers`, as for any computer that answers. A reply never
makes a row look worse than that.

Scope also still reads version 1, which helpers sent before this one: `herbert-scope 1 TOTAL BUSY MEMTOTAL
MEMAVAILABLE`, the first two parts alone (each a pair or `unavailable`), at most 96 bytes. Its row shows the
processor and memory alone, `CPU 12%  MEM 41%`, as before. A line of any other version (`herbert-scope 3 ...`)
shows `answers`.

## Running it when the computer starts

On a computer with systemd, a user service starts it at boot. Copy `build/scope-helper` to the computer, for example
to `~/scope-helper`, and write this file as `~/.config/systemd/user/scope-helper.service`, with that computer's
address, the port and the owner's computer's address in place of the examples:

```ini
[Unit]
Description=Scope's helper: answers Scope with this computer's processor, memory, disk and drive figures
# Try again for as long as it takes (the network may come up after the service starts).
StartLimitIntervalSec=0

[Service]
ExecStart=%h/scope-helper 192.0.2.5 47400 192.0.2.10
Restart=on-failure
RestartSec=5

[Install]
WantedBy=default.target
```

Then `systemctl --user daemon-reload`, `systemctl --user enable --now scope-helper`, and, so that it starts at boot
before anyone logs in, `loginctl enable-linger` once for that user. `systemctl --user status scope-helper` shows
whether it is running and the line it printed if it stopped. If the address is not up yet when it starts, it exits
with status 1 and systemd starts it again 5 seconds later. Nothing here is installed by the build or by the tests.

## Test mode

`scope-helper --test STAT MEMINFO LISTEN_ADDRESS PORT ALLOWED_ADDRESS [...]` does the same, but reads the files
STAT and MEMINFO instead of `/proc/stat` and `/proc/meminfo`, and reads no disk and looks for no drive (its line
says `unavailable` and `none` for them), so the tests know the exact figures each reply must carry.

`scope-helper --test-all STAT MEMINFO HWMON STATFS [--drive-refresh-ms N] LISTEN_ADDRESS PORT ALLOWED_ADDRESS [...]` also looks for the
drive under the directory HWMON instead of `/sys/class/hwmon`, and reads the disk holding the path STATFS instead of
`/`. Only in this form, `--drive-refresh-ms N` sets the wait between drive readings to 0 through 60000 milliseconds.
The default is 60000. With 0 the helper reads the drive on every allowed connection.

## Limits

- IPv4 only; one to four allowed addresses. The address check is the only one: the line is not secret (it is four
  pairs of counts), so it is not encrypted, and anyone on the network who can make a connection appear to come from
  an allowed address can read it.
- One connection at a time: each takes the time to read two small files and ask about the disk, well under a
  millisecond. When the temperature is due Linux asks the drive itself (about 2 ms on the owner's computer).
  A client that connects and never reads holds nothing up, since the line is written without waiting and
  the connection closed.
- The drive is looked for once, when the helper starts, among the first 64 hwmon devices: a drive added later is not
  seen until it is started again. Only the drive's temperature is sent; Scope has no room in a row for the
  processor's.
- If accepting a connection fails (for one, too many files open), it waits a tenth of a second before trying again,
  so it never spins.
- Everything it uses is made when it starts; it allocates nothing afterwards, so it does not grow while it runs.
- Besides `/proc/stat` and `/proc/meminfo` it reads the `name`, `temp1_input` and `temp1_max` files under
  `/sys/class/hwmon`, and asks `statfs` about `/`; a sandboxed service must leave those readable.

## How it is built

The build joins `lib/linux.herb`, `lib/text.herb`, `lib/net.herb`, `lib/figures.herb` and
`examples/scope_helper.herb` and compiles them with the committed Herbert compiler. It talks to Linux with system calls; no foreign runtime is linked in.

## Verification

```sh
./build/forge helper
```

`checks/helper.herb` starts the helper on this computer only, at 127.77.0.9, with every client bound to an address of
its own in 127.77.0.0/16 ([VERIFYING.md](../VERIFYING.md)), and holds it to what would cost its owner something: each
of the four allowed addresses gets one whole line Scope takes, then the end; other addresses (differing in the last,
third or second part, and its own) get the end without a byte; its port at other addresses is refused, and it holds one
socket between connections. Started as on its owner's other computer, with its open files limited so every accept
fails, it keeps running on next to no processor time, then answers once the limit is raised; the same with every accept
failed as when a client gives up first. A client that resets while the helper is stopped does not end it. 64 clients
that never read hold nothing up. 20,000 connections, one in five refused, leave its size, its memory (within 64 KiB)
and its open files as they were. Asked to stop, it ends within a second, and at a port another program holds it ends
with status 1. The check also changes all four sources between two connections. The processor, memory and disk
must change in the second reply. The drive must keep its first temperature for the default interval and give the
new temperature with a zero interval. The line's figures and the drive's readings are held by the cases of `./build/forge answers`
(`checks/libraries.cases`), and `./build/forge hands` has Scope read a version-2 helper's line.

Not checked: the flags of each accept and send and that a connection is never read (those need the system calls
watched), an accept failed by a signal, the command lines it refuses, and Scope's window showing the helper's figures.
