# Shotbox

Prepare a show's graphics from one JSON rundown. Check each title, preview the shot and deliver
a folder of numbered stills and cue tones. The [sample pack](shotbox/sample_pack.json) follows
a live harbor report through a bridge closure, school delays, a forecast and a standby slate.

## Make a first take

From the checkout root, [build Forge](../docs/BUILDING.md) once. Run these commands in order.
All three terminal modes work without a display.

```sh
./build/forge shotbox
./build/shotbox list examples/shotbox/sample_pack.json
./build/shotbox render examples/shotbox/sample_pack.json --cue harbor --png harbor.png --wav harbor.wav
./build/shotbox render examples/shotbox/sample_pack.json --cue 2 --size 1920x1080 --theme dawn --guides --png proof.png
./build/shotbox export-dir examples/shotbox/sample_pack.json evening-show
```

- **List** shows the ID and one-based number you can use with `--cue`. An `OVER` row means the
  copy would cross its safe-title limit. The command exits with an error and names the field to shorten.
  The whole pack must pass before rendering, previewing or creating the delivery folder.
- **Render** writes one opaque 16:9 PNG. Use a new filename for each take. The default is
  1280×720 in the dusk palette. `--size` accepts exact 16:9 sizes from 480×270 through 3840×2160.
  `--theme dawn` gives a warmer sky and gold station bug. `--guides` burns the green 10% safe-title
  frame into this PNG, so leave it off for delivery. `--wav` requests a separate cue signal.
- **Export-dir** creates the folder if needed and checks all output names for collisions before
  writing any cues. It uses the clean 1280×720 dusk master for every cue. The sample produces
  `01-harbor.png`, `01-harbor.wav`, `02-bridge.png`, `02-bridge.wav`, `03-schools.png`,
  `04-forecast.png`, `04-forecast.wav` and `05-standby.png`. The last file written, `manifest.json`,
  lists the station, clock, dimensions and ordered cues with copy, timing and relative media paths.
  If a write fails, earlier files can remain. Use a fresh folder for another run.

## Preview a show

On a local X11 or XWayland desktop, either of these opens the same desk.

```sh
./build/shotbox preview examples/shotbox/sample_pack.json
./build/shotbox examples/shotbox/sample_pack.json
```

The desk opens at 1120×680 and resizes down to 720×460. The picture stays 16:9 regardless
of window shape. The cue list scrolls with the selection. The monitor label shows the active
template and the list keeps the original rundown.

| Input | Result |
| --- | --- |
| Up / Down, 1–9 or click a row | Select a cue and restore its assigned template |
| G | Show or hide the safe-title guide on the monitor |
| T | Switch between dusk and dawn |
| V | Cycle lower third, breaking banner, ticker and slate for this cue |
| P | Save the current theme and template as a clean 1280×720 PNG without monitor guides |
| Q or Escape | Close the window |

The toolbar also accepts clicks. P saves to the working folder, first as `shotbox-harbor.png`
for the harbor cue, then `shotbox-harbor-2.png` and so on. Preview changes stay off disk
until you save a PNG. The source pack stays unchanged.

Use `--cue`, `--theme`, `--size` and `--guides` to set the starting view. In preview mode,
`--png` writes a proof of the **entire desk** without opening a window. This also works
on a machine with no display.

```sh
./build/shotbox preview examples/shotbox/sample_pack.json --cue bridge --size 720x460 --guides --png desk.png
```

## Write a pack

```json
{
  "station": "BAY 7",
  "clock": "18:30",
  "cues": [
    {
      "id": "harbor",
      "kind": "lower-third",
      "tag": "LIVE  /  EAST PIER",
      "title": "Maya Chen",
      "subtitle": "Harbor correspondent  /  Port Alder",
      "duration": 8,
      "tone": "pip"
    }
  ]
}
```

Keep 1 to 99 cues in play order. Use each field once. All fields except `tone` are required.
Shotbox accepts single-line printable ASCII for the built-in bitmap font and trims surrounding
spaces. A missing glyph or an oversized field stops the take. Headlines, tags and station
names appear in capitals. The subtitle keeps its case.

| Field | What fits |
| --- | --- |
| `station`, `clock` | Up to 8 characters and a fixed 24-hour `HH:MM`. Use the show's time so re-renders match. |
| `id` | Unique slug of 1–32 lowercase letters, digits or hyphens, beginning with a letter |
| `kind` | `lower-third`, `breaking-banner`, `ticker-crawl` or `full-slate` |
| `tag` | Up to 18 characters for the category pill |
| `title`, `subtitle` | Up to 40 and 54 characters respectively. The title scales down within the safe area. |
| `duration` | 1–3600 whole seconds to hold the graphic, recorded in the table and manifest |
| `tone` | `pip`, `double`, `alert` or `none`. Omit it or use `none` to skip audio in a batch. An explicit `render --wav` uses a pip when no preset is assigned. |

These are still graphics. The ticker delivers one line for the operator to hold or crawl
in playout. Each WAV is a short 48 kHz mono PCM16 signal independent of the hold duration.
The pip lasts 180 ms at 880 Hz. Double gives two 660 Hz pulses. Alert steps from 1000 Hz to
1400 Hz. Both pairs use two 120 ms pulses with an 80 ms gap.

## Build and check

[Walker](../docs/WALKER.md) compiles the four modules together. [shot_types.walk](shotbox/shot_types.walk)
validates the rundown and measures copy, [shot_render.walk](shotbox/shot_render.walk) draws the harbor,
templates and guides and synthesizes tones, [shot_desk.walk](shotbox/shot_desk.walk) handles layout and input,
and [shotbox.walk](shotbox/shotbox.walk) runs the commands and writes the manifest.

```sh
./build/forge shotbox-check
./build/shotbox-check --tmpdir build --no-display
```

Run the check from the checkout root. `--tmpdir` accepts a relative or absolute existing directory.
The [Herbert suite](../checks/shotbox.herb) reads back PNGs and WAVs, compares batch outputs,
exercises refusals and builds a [Walker control test](../checks/shotbox_controls.walk) beside private
copies of the desk modules. It also drives a window on a private Xvfb server, exiting status 2 on
standard error if Xvfb is missing or cannot start. `--no-display` skips that live part and exits
status 2 so an incomplete run is never reported as a pass.
