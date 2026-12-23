# Herbert prompter

Rolls a script up the terminal's window, for whoever reads it aloud.

```sh
make prompter
./build/prompter script.txt
```

| Key | |
| --- | --- |
| Space | rolls, and stops |
| up, down | faster, slower: a line takes a tenth of a second less, or more, 1.5 seconds to begin with |
| Home | back to the top |
| Q, or Escape | leaves |

The bottom line says how much is left at that speed. The script is plain text in UTF-8, and any other is refused. Its
lines are parted to fit the window, and again when the window or its font gets another size. For large letters make the
terminal's font larger (Ctrl and `+` in most terminals). **Not for a script in letters two columns wide,** Chinese,
Japanese, Korean or emoji: each counts as one here, and the ends of such lines are past the window's edge, not seen.

`prompter.herb` is 49 lines of code on [the everyday library](../lib/README.md#the-everyday-library): `text_wrapped` parts
the lines, and `terminal_key_until` keeps it rolling while keys are pressed. `make player` holds it to that.
