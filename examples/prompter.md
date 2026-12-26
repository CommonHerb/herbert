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
terminal's font larger (Ctrl and `+` in most terminals). A letter of Chinese, Japanese or Korean, and most emoji, count as
the two columns that they take. **Not yet for a script in Thai, Hindi or any other writing with signs above and below its
letters, nor for Hebrew with its points:** each of these signs takes a column's room when the page is drawn, and the ends
of long lines are past the window's edge, words and figures too, not seen.

`prompter.herb` is 50 lines of code on [the everyday library](../lib/README.md#the-everyday-library): `text_wrapped` parts
the lines, and `terminal_key_until` keeps it rolling while keys are pressed. `make player` holds it to that.
