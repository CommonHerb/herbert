# Herbert chime

Write a mono WAVE file or inspect one. Chime never plays audio.

```sh
./build/forge chime
./build/chime cue.wav
./build/chime --info cue.wav
```

The first command builds the program. The second writes three notes, G4 C5 E5,
with a quiet octave above each and a smooth rise and fall. It prints
`wrote cue.wav (44100 Hz, mono, 660 ms)`.

`--info` reads a file without changing it. Its one line gives the sample rate,
mono or stereo, the frame count, the time in milliseconds, the peak and the
root mean square (rms) of the samples. Full scale is 32768.

```sh
./build/chime --preset countdown hour.wav
./build/chime --preset alert attention.wav
./build/chime --notes "C4 E4 G4 R C5" --note-ms 300 --rate 48000 rise.wav
```

The presets are `cue` (the default), `alert` (A4 E5) and `countdown`.
Countdown gives four short 440 Hz pips one second apart and a half-second
880 Hz mark on the next second. Its timing is fixed.

For your own tune, put the notes in quotes, with spaces between them.
Use `F#3` for F sharp, `Bb4` for B flat and `R` or `-` for a rest.
Each note or rest takes 220 ms unless you give `--note-ms`.
The usual rate is 44100 samples per second. Use `--rate` to change it.

Choose the output name with care. A new file takes the place of an old one
in a single step, as with [files.save](../lib/README.md#filesherb).
