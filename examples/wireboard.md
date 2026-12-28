# Wireboard

A newsroom wire and winter-storm desk for one producer at a Linux desktop or terminal, written in Walker (`.walk`).
No browser, no font server, no C library, nothing to set up.

**Build and start it** on an X11 or XWayland desktop, or run its terminal modes anywhere:

```sh
./build/forge wireboard && ./build/wireboard
```

With the `walker` command directly:

```sh
./build/walker build examples/wireboard/wireboard.walk to build/wireboard
./build/wireboard --help
./build/wireboard --summary
./build/wireboard --summary --urgent
./build/wireboard --card storm-card.png
```

Without `--file` or `--url`, Wireboard opens its built-in ten-story winter-storm and metro wire desk so you can try every filter, pin, clipboard copy, and PNG snapshot offline. Point it at any saved RSS 2.0, Atom 1.0, or JSON Feed file—or a live feed URL—when you want real wire traffic:

```sh
./build/wireboard --summary --file examples/feed.json
./build/wireboard --card two-rivers.png --file examples/feed.json
./build/wireboard --file saved-wire.xml
./build/wireboard --url https://feeds.npr.org/1001/rss.xml
```

**Terminal modes.**
- `wireboard --help` (or `-h`) prints plain-English usage and keyboard shortcuts and exits `0`.
- `wireboard --summary [--file FILE] [--url URL] [--urgent]` reads the feed through [feeds.herb](../lib/README.md#feedsherb), classifies stories into `URGENT`, `WEATHER`, `DESK`, and `WIRE`, builds uppercase broadcast slugs, and prints an aligned wire table.
- `wireboard --card PATH [--file FILE] [--url URL] [--urgent]` renders an `880x540` 24-bit RGB PNG wire board summary card using [canvas.herb](../lib/README.md#canvasherb) and [png.herb](../lib/README.md#pngherb) with no X11 display needed.

**The desktop window.** Wireboard opens a dark newsroom window at `960x620` and resizes smoothly down to `640x400` (`x11.allow_resize`). At wide widths the wire list and full-copy reader sit side by side; below `760` pixels wide they stack cleanly so lines stay readable.
- **Top bar:** Story tallies, source badge, and clickable filter pills: `1` All, `2` Urgent, `3` Weather, `4` Pinned, and `/` for live text search (`Enter` locks the filter in; `Esc` clears the `/` filter without closing the window).
- **Wire list & reader:** `Up`/`Down` (or `J`/`K`, `Page Up`/`Page Down`, `Home`/`End`, mouse wheel, or left-click) chooses a story and wraps its full headline, rundown slug, summary, and wire copy in the reader pane.
- **Pin for the show:** `Space` or `S` (or clicking `[ ]` on a row) stars a story for the show rundown.
- **Broadcast rundown clipboard:** `C` or `Ctrl+C` copies `[URGENT] SLUG — summary` straight to the X11 desktop `CLIPBOARD` (`UTF8_STRING` and `text/plain;charset=utf-8` via [x11_clipboard.herb](../lib/README.md#x11_clipboardherb)).
- **PNG snapshot & live reload:** `P` or `Ctrl+P` saves an `880x540` PNG card (`wireboard-card.png` in the working folder, or `--card PATH` when combined with `--window`) and announces it in the status bar. `R` reloads `--file` or `--url` in place while keeping every pinned story ID. `Q` or `Esc` (outside `/` filter entry) closes cleanly.

**Inside `examples/wireboard/`.** Three Walker modules compile together through `tools/walker.herb` and `bootstrap/seed/gen1.seed` into one freestanding Linux x86-64 ELF binary:
- `wire_types.walk` — Algebraic sum types (`Category`, `Filter`, `Source`, `InputMode`, `LoadResult`), exhaustive `match` + `when` filter rules, `|>` slug/ASCII pipelines, and rundown/summary formatters.
- `wire_feed.walk` — The ten-story storm desk and RSS/Atom/JSON Feed loader (`check ... else` guards over `feeds.try`, `feeds.fetch`, `clock.at`, and `linux.read_file`).
- `wireboard.walk` — The 24-bit RGB PNG card renderer (`canvas` + `png`), responsive pure-X11 window (`x11` + `pixel_text` + `x11_clipboard`), and CLI entry point (`program.options`).
