# Herbert countdown

The time left, as large as the terminal's window allows, for the wall of a control room. Green, yellow for the last 30
seconds, red for the last 10, and then how far over you are.

```sh
./build/forge countdown
./build/countdown 2:30
```

The length is minutes and seconds, hours too (`1:00:00`), or seconds alone (`90`), under 100 hours.

| Key | |
| --- | --- |
| Space | holds the clock, and goes on |
| T | asks for another length; Escape leaves it as it was |
| Q, or Escape | leaves |

A larger window or a smaller font makes the figures larger at once. Where the window has no room for figures the time
stands there as text.

`countdown.herb` is 84 lines of code on [the everyday library](../lib/README.md#the-everyday-library); the shapes of the
figures are in its `digits`. `./build/forge player` holds it to its keys and to the terminal it leaves, but how it looks nobody has
checked.
