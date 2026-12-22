# Herbert snake

The old game, in a terminal. Steer the snake to the red `()`; each one makes it longer, and every third one faster.
It ends at the wall, or at the snake itself.

```sh
make snake
./build/snake
```

| Key | |
| --- | --- |
| the arrows, or W A S D | steer, and start: the snake lies still until the first one |
| Space, or P | pauses, and goes on |
| Enter | plays again, after the end |
| Q | pauses while the snake moves, and leaves when it does not |
| Ctrl-C | leaves at once |

The score is how many it has eaten, and the best is the best since you started. The speed goes from 1 to 10, one step
of the snake taking from 160 down to 70 milliseconds. Holding a key down does not hurry it, and two quick turns both
count. The board is as large as the terminal allows when the game starts, up to 30 cells by 18; it needs 24 columns and
11 lines. A window made too small meanwhile pauses the game.

On leaving it gives your score, the best one and the number of the game that was made in. `./build/snake 48392` plays
game 48392 again: in a terminal of the same size, its food comes in the same places, for you or for whoever you dare.

The terminal is put back as it was when you leave, when the game is stopped from outside, or by a fault of its own. The
game runs in a process of its own, and the one you started only waits for it and puts things right. Three things that
nobody does by accident get past it: a `kill -9` of the one that waits, a signal such as ALRM or USR1 sent to both, and
`kill -STOP` followed by `fg`. If a terminal ever stays strange, type `reset` and press Enter.

`snake.herb` is written in the language as it is today, on [the everyday library](../lib/README.md#the-everyday-library),
and will get shorter: what it knows of terminals is to become a library of its own, and `for`, maps and constants are on
their way. `make player` plays it through a terminal of its own and holds it to its score, its way out and the
terminal it leaves.
