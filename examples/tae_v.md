# TAE V

Sovereign desktop and CLI audio/video media player written in pure [Walker](../docs/WALKER.md)
on top of Herbert's native X11, audio, and codec libraries (`lib/audio.herb`, `lib/avi.herb`,
`lib/flac.herb`, `lib/mp3.herb`, `lib/jpeg.herb`, `lib/png.herb`, `lib/wav.herb`).

`TAE V` plays `.avi` video (MJPEG/RGB with PCM or MP3 audio), `.flac`, `.mp3`, and `.wav`
audio with a live stereo waveform, 24-band PCM spectrum analyzer, and dual L/R broadcast VU
meters, plus `.png` and `.jpg`/`.jpeg` stills — with zero external runtimes, C libraries, or
helper processes.

## Build and quick start

From the checkout root, [build Forge](../docs/BUILDING.md) once, then build `tae-v`:

```sh
./build/forge tae-v
./build/tae-v
```

Launching `./build/tae-v` with no arguments synthesizes a 3-item broadcast demo reel in memory
(leaving no temporary files on disk):

1. **`01-taev-broadcast-reel.avi`** — 480×270 @ 24 fps (6 s, 48 kHz stereo PCM) opening with
   an animated `TAE V` SMPTE countdown leader (`3 -> 2 -> 1` with rotating sweep arm and
   frame-locked 1 kHz sync pops), cutting to a night coastal suspension bridge with a live
   Doppler storm radar sweep, scrolling lower-third banner, and stereo chord/arpeggio bed.
2. **`02-newsroom-theme.flac`** — 48 kHz stereo 6 s multi-voice synth theme titled
   `"TAE V Broadcast Theme"` by `"Herbert Studio"` showcasing the scrolling stereo waveform,
   24-band spectrum analyzer, and dual L/R VU meters.
3. **`03-studio-slate.jpg`** — 640×360 broadcast color-bar and `TAE V` station calibration slate.

## CLI commands (headless, no X11 required)

```sh
./build/tae-v --help
./build/tae-v demo-reel ./reel
./build/tae-v info ./reel
./build/tae-v info track.flac movie.avi
./build/tae-v frame ./reel/01-taev-broadcast-reel.avi --at 4.2 --png harbor.png
./build/tae-v frame ./reel/02-newsroom-theme.flac --at 1.5 --png meters.png
./build/tae-v --paused --at 4.2 --png proof.png ./reel
./build/tae-v --paused --size 720x460 --png compact.png ./reel
```

- **`demo-reel DIR`** writes `01-taev-broadcast-reel.avi`, `02-newsroom-theme.flac`, and
  `03-studio-slate.jpg` into `DIR`.
- **`info FILE...`** inspects files or folders (sorted by filename) and prints format,
  dimensions/fps or sample rate/channels, duration, and metadata tags.
- **`frame FILE --at SEC --png OUT.png`** extracts the exact frame at `SEC` (seconds or
  `MM:SS.ms`) from `.avi`, renders an 880×495 visualizer card from `.flac`/`.mp3`/`.wav`, or
  converts `.jpg`/`.png` to PNG.
- **`--png PROOF.png`** in player mode renders the full desktop UI offscreen at `--size`
  (default `1040x660`) and exits `0` without needing `DISPLAY`.
- **`--no-audio`** drives playback from Linux's monotonic clock (`clock_gettime`) instead of
  opening an audio stream. **`--paused`** opens paused at `--at` (default `0`). **`--track N`**
  selects a one-based starting playlist item.

## Desktop controls

On a local X11 or XWayland display, `tae-v` opens a freely resizable window (`1040×660`
default, `720×460` minimum, up to `3440×1440`). Passing a folder loads all supported media
files inside it in sorted order. When playing an audio track, a companion `cover.jpg` or
`cover.png` in the same folder appears beside the live audio console.

| Input | Action |
| --- | --- |
| `Space` or click stage | Play / Pause (or replay from start / Loop In when ended) |
| `Left` / `Right` (`Shift` for ±1 s) | Seek ±5 seconds (or click/drag the timeline scrub bar) |
| `,` / `.` | Pause and step −1 / +1 exact video frame (±100 ms for audio) |
| `I` / `O` / `L` / `X` | Set Loop In, set Loop Out, toggle Loop, clear Loop markers |
| `Up` / `Down` or `+` / `-` | Volume ±5% (`0%..150%`; also click/drag or scroll volume bar) |
| `M` | Toggle Mute |
| `N` / `P`, `1`–`9`, click rail | Next / Previous / direct playlist item |
| `G` or `Tab` | Show / hide the Playlist rail |
| `S` | Save current frame (or 880×495 audio console card) to `taev-snap-NN.png` |
| `Q` or `Escape` | Close the window cleanly |

## Architecture and verification

`TAE V` is organized as four pure Walker modules under `examples/tae_v/`:

- [taev_types.walk](tae_v/taev_types.walk) — `MediaKind`, `PlayState`, and `Action` algebraic
  sum types, transport/loop transitions, frame-step math, timecode formatting, and extension +
  magic-byte sniffers.
- [taev_media.walk](tae_v/taev_media.walk) — multi-format media loader (including MP3-in-AVI
  support), folder scanner, metadata formatter, and built-in sovereign demo reel generator.
- [taev_ui.walk](tae_v/taev_ui.walk) — responsive broadcast desktop renderer, live audio
  waveform/spectrum/VU engine, keyboard/pointer controller, and audio-clock / wall-clock A/V
  sync loop.
- [tae_v.walk](tae_v/tae_v.walk) — CLI and desktop entry point.

Run the end-to-end verification suite (CLI, media codecs, offscreen proofs, Walker control
unit tests, and live headless `Xvfb` desktop checks):

```sh
./build/forge tae-v-check
./build/tae-v-check --tmpdir build --no-display
```

Missing or failing `Xvfb` (and `--no-display`) exit status 2 on standard error so an incomplete run
is never reported as a pass.
