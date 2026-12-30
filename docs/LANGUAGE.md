# Herbert language guide

New to programming? [Learn Herbert](LEARN.md) takes you from your first line to a working TV timing sheet.

This is the practical guide to ordinary hosted Herbert on Linux/x86-64: what the compiler accepts, what it refuses and
with which error, how a program reads and writes, and the known limits. Use the source and committed seed from this
same checkout; the seed integrity pin lives in `bootstrap/seed/gen1.seed.sha256`. This guide is not a guarantee that
every malformed program is diagnosed cleanly. What the tests check, and their limits, is in
[VERIFYING.md](../VERIFYING.md).

Section 1 is where to start. For a small tool that reads a file or its input and prints a page, look at Example 9 next:
it is written on the everyday library (section 4, Files and the command line).

Sections 1–7 cover hosted programs, and every example in them is a complete program for the hosted compiler (Examples 8
and 9 with units of the library). Section 8 covers the comment-shaped pragmas that are more than a comment:
`-- part: `, for a source made of several files, `-- line: `, for source-line mapping, and `-- emit: `, for the
`ast-dump` inspection route.

## 1. Start here

```herbert
func main():
    do print("hello")
end
```
**stdout:** `hello\n`

A program starts at `func main():`. A line that ends in `:` opens a block and `end` closes it; `do` calls a function for what it does. Put this in `hello.herb` and type `herbert run hello.herb` (section 5 says how to get the command).

The next one counts votes, and uses most of what a small tool needs: `let` makes a name, `=` gives it a new value, and `for` goes through things.

```herbert
func main():
    let votes = ["Ada": 5, "Bo": 9, "Cy": 5]
    do set(votes, "Di", 2)
    let total = 0
    let order = new_array((int, string))
    for name, n in votes:
        total = total + n
        do add(order, (-n, name))
    end
    for i, line in rising(order):
        let n = -line.0
        do print(i + 1, ". ", line.1, " ", n, " votes, ", places(100 * n / total, 1), "%")
    end
end
```
**stdout:** `1. Bo 9 votes, 42.9%\n2. Ada 5 votes, 23.8%\n3. Cy 5 votes, 23.8%\n4. Di 2 votes, 9.5%\n`

**Writing.** `do print(...)` writes a line, and `do write(...)` the same without the end of the line. What stands between the brackets are **pieces**, up to 64 with commas between them; `print()` alone is an empty line. A text goes out as it is, a number as its digits, and a bool, tuple, array or map as a program would write it, as in `2.5`, `true`, `(1, "x")`, `[1, 2]` or `["a": 1]`. A record is shown with its field names, `Spot(x: 3, y: 4)`. Make it with the values alone, `Spot(3, 4)`. Nothing is put between the pieces, so a blank is part of one: `print("total ", n)`. Each piece is worked out and made into text before the next one, from left to right. If a later piece changes an array, an earlier one still shows the array as it was.

- The same pieces go into `concat(...)`, which gives one text of them all, into `do extend(b, ...)`, which adds them to a buffer, and into `do stop(...)`, below. `show(x)` is the text of one piece.
- For numbers, `min(a, b)` gives the lesser and `max(a, b)` the greater, a decimal when either is one. `abs(-5)` and `abs(5)` both give 5, and `abs(-2.5)` gives 2.5. The smallest whole number, `-9223372036854775808`, has no positive opposite that fits in an int, so `abs` gives it back as it stands.
- `zeros(7, 3)` is `007`, a number with zeros in front up to so many digits. It never cuts, and a minus sign comes on top: `zeros(-7, 3)` is `-007`.
- Inside another value a text stands in quotes, with `\n`, `\t`, `\r`, `\0`, `\"` and `\\` in it written so, and any other control byte by its two hex digits, as `\x1b`. A zero byte before a digit is written `\x00`. An array with nothing in it is `[]`, such a map `[:]`.
- A buffer, which collects text a bit at a time (section 3), is no piece, and neither is a function or a value that holds either (`ERR 470`): `freeze(b)` is a buffer's text.

**Numbers with a point.** `0.75` is a **decimal**: a number with a point, that keeps 16 digits. `0.1 + 0.2 == 0.3` is true, as on paper; a third, which has no end, is `0.3333333333333333`. An int beside a decimal counts as one: `2 * 1.5` is 3.0. **`/` always gives a decimal,** between two whole numbers as well: `7 / 2` is 3.5.

| Write | for |
|---|---|
| `floor(a / b)` | the whole part of a division, rounded down: `floor(7 / 2)` is 3. A place in an array, a row, a page is one |
| `round(x)`, `floor(x)` | an int of a decimal: the nearest, a half going away from 0 (`round(2.5)` is 3), or the next one down (`floor(-0.5)` is -1) |
| `places(x, 2)` | its text with so many places, 0 to 16, rounded as `round` does: `places(2.675, 2)` is `2.68` |
| `decimal(n)` | an int as a decimal, `decimal(3)` being 3.0; seldom needed |

A name keeps its type (`ERR 490`), so a sum of prices starts at `let total = 0.0`, and not at 0.

**Arrays.** `[3, 1, 2]` is an array: items in a row, each at its place, counted from 0. All are of the first one's type (`ERR 436`), and none holds a function (`ERR 430`). They may stand on lines of their own, with or without one comma after the last, in a map too. One with no items is made by their type, `new_array(int)` (`[]` is `ERR 224`).

**Maps.** A map keeps values under keys: `["Ada": 5, "Bo": 9]`, or `new_map(string, int)` with nothing in it. The keys are ints or texts (`ERR 471`; two sums that should give one decimal may differ in the last digit, so count cents or tenths there), all of one kind (`ERR 436`), and the values anything that has no function in it (`ERR 430`), all of one type (`ERR 436`). For a key of two things, show them as a tuple, `show((county, town))`: each text stands in quotes there, so no other two make the same key. Joined with a comma, two others may. A map keeps its keys in the order they came: a key that gets another value stays where it is, one taken out and put back goes to the end. The same key twice between the brackets stops the program once all the pairs are worked out: `herbert: tally.herb line N: map: key "Ada" is there twice`, with the program's file and the line in it. (From here on this guide leaves the file out, as the compiler by itself does when it is given one plain text.) An array or a map that is written out in a function is made anew at each call: make a table that is used over and over once, in `main`, and hand it on.

| The word | with an array | with a map | with a text |
|---|---|---|---|
| `count(x)` | how many items | how many keys | how many bytes |
| `get(x, i)` | the item at place `i` | the value of key `i` | the byte at place `i`, a number |
| `get(x, i, other)` | the same, and `other` when there is no such place | the same, and `other` when the key is not there | as with an array |
| `has(x, y)` | whether an item is `y` | whether there is a key `y` | whether the text `y` stands in it |
| `find(x, y)` | the first place of `y`, or -1 | | the same, `y` being a text |
| `slice(x, from, to)` | a new array of the items at `from` up to, not including, `to` | | that part of it |
| `do set(x, i, v)` | puts `v` in the place of item `i` | gives key `i`, new or not, the value `v` | |
| `remove(x, i)` | takes item `i` out and gives it back | takes key `i` out and gives back its value | |
| `do add(a, v)`, `do insert(a, i, v)` | puts `v` at the end; at place `i`, and the rest move up | | |
| `do reverse(a)`, `do shorten(a, n)` | turns it round; keeps the first `n` items | | |
| `keys(m)`, `values(m)` | | a new array of them, in the map's order | |
| `join(a, between)` | one text of an array of texts, with the text `between` between them | | |

- `for item in a:` goes through an array, `for i, item in a:` with its place, `for key, value in m:` through a map (Iteration, in section 3). So over an array of pairs two names are the place and the whole pair, not its parts: write `for pair in pairs: let name, n = pair`.
- What is not there stops the program, and says so: `herbert: line N: get: position 9 out of range (count 3)`, or `herbert: line N: get: no key "Eve" in this map`. Ask first with `has`, or give `get` its third value. That one is worked out every time, needed or not, so `get(m, key, stop("no such name"))` would always stop, and is refused (`ERR 477`): to stop in words of your own, ask before it, `if not has(m, key): do stop("no such name") end`, or of an array `if i < 0 or i >= count(a)`.
- An array and a map are shared (section 3): a function that adds to one it was given adds to the one its caller has. `slice(a, 0, count(a))` is a copy, a new array with the same items: a record, array, map or buffer among them is still the one it was. To copy a map into an empty one of the same type, write `for k, v in m: do set(copy, k, v) end`. This too shares the values.
- An array, a map or a buffer that is made on the spot for `get`'s third value is nobody's: `do add(get(m, key, new_array(int)), x)` would lose `x` when the key is new, and is refused (`ERR 476`). So is `[1, 2]`, `slice(...)`, `keys(...)` or any other word there that makes a new one, and so is a change to a new one that is only a part of the third value, as in `do add(get(desks, name, Desk(name, new_array(string))).stories, x)`, or the third value of another `get` that stands there. A part that has a name of its own may be changed. (Where it cannot be told from a new one that stands beside it, at a place that is worked out or behind a `slice`, the change is refused too.) What a function of your own makes or changes is not seen, and neither is a new one that got a name first (`let desk = get(desks, name, Desk(...))`): that one is yours to `set`. A change to `desk.stories` alone will leave the map empty if the key was missing. Write `if not has(m, key): do set(m, key, new_array(int)) end` in front, and then `do add(get(m, key), x)`.
- `count(m)`, `get(m, key)`, `set` and `remove` take about as long in a large map as in a small one, and a map that has lost most of its keys is as small, and gone through as fast, as one that never had them. (A map has no guard yet against keys that are chosen on purpose to fall on one place in it: those are found one after another.) `find` and `has` look through an array item by item, and `insert` and `remove` move all the items behind. In a text they take time in proportion to the text; only where the text and the part sought both repeat, as a long row of dashes in a longer one, can it come to the two lengths times each other.

**Order.** `rising(a)` is a new array with the items of `a` in order, the smallest first, and `falling(a)` one with the largest first; `a` stays as it was, and equal items keep the order they had. In order go numbers, texts (byte by byte, so `"Zebra"` comes before `"apple"`), `false` before `true`, and tuples of these, by the first part that differs. So to order by one thing and then by another, collect tuples with the thing first, as the votes above: `(-n, name)` puts the most votes first, and names in order where the votes are equal. `rising(a, by)` puts any items in the order of a second array, as long as `a`: `rising(people, ages)`. So `falling(keys(votes), values(votes))` is the names in a map of votes, the most votes first. An array of records needs that form (`ERR 470`).

**Letters.** A letter in a text is a number from 0 to 255, its byte: `get(s, 0)` is one, a `for` over a text or a buffer gives them, and `'a'` in single quotes is 97. `letter(c)` is its text. Because one that is written out would be a number that nobody wants to see, a byte is refused as a piece (`ERR 473`): write `letter(c)`, or `c + 0` for the number. This holds for a name that was given one, also in an earlier pass of its loop, and for what a function gives back. Behind `while true:` only the values at its `break`s count. A byte that was put into an array, a map, a tuple, a record or a function's parameter is a plain number there, and so is one that `buffer_get` reads: counting letters in a `map(int, int)` prints `104 1` for one h, so make `letter(c)` the key. An é is two bytes, and `count("é")` is 2.

**Stopping.** `do stop("no such file: ", path)` ends the program from anywhere, with status 1 and its pieces on standard error behind the program's name: `tally: no such file: may.txt`. The name is the last part of what the program was started as, or `stopped` when that is empty or cannot be read. A line break and a tab stay as they are. Other bytes below 32, the byte 127 and the bytes of U+0080 to U+009F are written out, as in `\x1b`. Nothing behind it runs, so a function may end with it where a `return` would stand. `do process_exit(0)` ends the program without a word, with status 0.

**The words are not reserved.** `print`, `find`, `keys`, `round` and the others above are names that the language answers when your file has no function of that name. A `func find(...)` of your own is then the one that is called, everywhere in that file. (`new_map`, `floor`, `decimal` and the names listed in section 2 are the language's alone.)

**Constants.** A value that never changes gets its name outside every function, anywhere in the file:

```herbert
constant title = concat("a line of ", wide, " letters")
constant wide = 72

func main():
    do print(title, ", and half of one is ", floor(wide / 2))
end
```
**stdout:** `a line of 72 letters, and half of one is 36\n`

- It is a number, `true` or `false`, or text, made of those, of other constants in whatever order they stand, of the signs of section 3, and of `floor`, `round`, `places`, `decimal` and `concat`. It is worked out while the program is built, and comes to what the running program would come to: with `constant wide = 72`, `wide / 5` is 14.4 and `floor(wide / 5)` 14, and past the largest number comes the smallest. In the program it costs what the value written out would cost, and it may stand wherever that may. (One check looks only at numbers that are written out, `ERR 219`: with `constant n = 3`, `for i in n until 0:` is built, and never runs, as with any other name.)
- A call of anything but those, an array, a map and a tuple are no constants (`ERR 482`); nor are a division by 0, what is too large for a decimal, a `concat` that makes more than 1,000,000 bytes, or two that need each other. Both sides of `and` and of `or` are worked out here, so a division by 0 is refused there too.
- Everywhere in its file the name is the constant's: no `let`, `for` or parameter may take it (`ERR 452`), and nothing gives it another value (`ERR 481`).

**More than one file.** A program may be made of several. Put this in `deck.herb`:

```
constant size = 52

record Card:
    suit: string
    value: int
end

func name(card):
    return concat(card.value, " of ", card.suit)
end
```

and this in `show.herb`, beside it, which uses what is made there:

```
use deck

func main():
    let card = deck.Card("spades", 7)
    do print(deck.name(card), ", one of ", deck.size)
end
```
**stdout:** `7 of spades, one of 52\n`

`herbert run show.herb` finds `deck.herb` by itself: beside the file that names it, or in the library.

- `use deck, text` comes first in a file, above everything else (`ERR 222`), and names the files it uses. Subfolder paths and local aliases are supported: `use net/tls` binds qualifier `tls`, `use deck as d` binds qualifier `d`, and `use a/deck as ad, b/deck as bd` imports two same-basename files in distinct directories side by side. `deck.name(card)` is then what `deck.herb` calls `name`, `deck.name` without brackets that function as a value, `deck.size` its constant, `deck.Card(...)` makes its record, and `array(deck.Card)` is a type.
- `use name, Card from deck` (or `use start, close from net/tls` / `use start, close from net/tls as net_tls`) lets those names stand alone in this file, `name(card)`, and keeps the module qualifier (`deck.size`, `net_tls.size`) available.
- **Module visibility (`private`).** Any top-level `func`, `record`, or `constant` may be prefixed with `private` (`private func helper(x): ... end`, `private constant mask = 0xFF`, `private record State: ... end`). A `private` declaration is visible throughout its own file, is refused from any other file with `ERR 485` (via `part.secret` or `use secret from part`), and is omitted from cross-file spelling suggestions. `private use` is `ERR 222`, and `private func main()` is `ERR 429`. `private` is contextual at top level only, so `let private = ...` remains valid.
- A file sees the public functions, records and constants of the files that it names itself, and not of those that they name. Two may use each other. A `main` in a file that another uses is not the program's and is never called.
- **A plain name means, in this order:** what its own file makes; what a line `use ... from` gives it; the language's word. Never what some other file makes: a `find` in your program does not change what `find` is in `deck.herb`. And a function of your own that has a library function's name is the one that a call without the file means, inside itself too: in `func lines(path)`, `lines(path)` calls itself, for ever, where `files.lines(path)` was meant.
- Each segment of a `use` path is a valid name (letters, digits and `_`, not a reserved word; leading `/`, `..`, `.`, trailing `/`, `//`, and `.herb` suffixes are `ERR 222`). Same-basename files in distinct directories (such as `lib/audio.herb` and `checks/audio.herb`, or `a/deck.herb` and `b/deck.herb`) coexist cleanly: only duplicate canonical paths or ambiguous unqualified imports are refused (`ERR 483`), and two imports cannot bind the same local alias (`ERR 481`). The program's own file may have any name, `my-notes.herb` too.
- A local may have a file's name, as `text` often does, as long as its function reads and calls nothing with `text.` in front (`ERR 481`); a type, `array(text.Line)`, does no harm. What a file makes itself, but for `func main`, may not be called as a file that it uses (`ERR 481`).
- A refusal names the file, `deck.herb line 9: ...`, and so does a program that stops: `herbert: deck.herb line 9: division by zero`. A file of which a program needs nothing leaves nothing in it.

How the files are given to the compiler stands in section 8.

## 2. THE SEED-NATIVE SUBSET (accept vs reject — read this first)

Herbert is a small, statically typed language whose compiler is written in Herbert. The committed **seed** is that compiler as a finished x86-64 program: it reads Herbert source on standard input and writes a program to `./a.out` (section 5). A program is a row of `func` definitions, and of `record` and `constant` declarations where it needs them, with a `func main()` where it starts; what `main` gives back is printed, and a `main` that gives nothing prints nothing. Stay inside the **accept-list**. Unsupported or malformed programs are not guaranteed to fail cleanly in every case; the explicit boundaries below matter.

**ACCEPTED (proven to compile + run):**
- `func NAME(params): <body> end`, with `func main()` taking **zero** params; a user function's name without brackets, or `FILE.NAME` for one in a file that a `use` line names, is a function value (§3, Function values).
- Statements: `let NAME = EXPR`, `let NAME, NAME = EXPR` (a tuple taken apart), `NAME = EXPR` (rebind existing), `return EXPR`, `return` alone, `do CALL(...)` (a call for its effect: a result is discarded, but `do` in front of a word that only gives an answer is `ERR 472`), `if/elif/else/end`, `while EXPR: ... end`, `for NAME in ITEMS: ... end`, `for PLACE, NAME in ITEMS: ... end`, `for NAME in START until STOP: ... end`, and inside a loop `break` and `continue`.
- Infix arithmetic `+ - * /` and all six comparisons `< <= > >= == !=` on ints and decimals, below zero too, and `%` on ints (§3, Whole numbers, Decimals); `==` and `!=` also take two bools, two strings, two tuples or two records (§3, Comparing). A zero divisor ends the program with `herbert: line N: division by zero`. A minus sign goes in front of a number: `-x` is `0 - x`.
- `for` and `while` loops (§3, Iteration), and self, non-tail and mutual (cross-function) recursion; see G2 for stack-use limits.
- Tuples `(a, b, c)` as values and as `main`'s return; positional access `t.0 t.1 …` (chainable `t.2.0`).
- Arrays and maps written out, `[e, e, ...]` and `[key: value, ...]`, with at least one item.
- Records (`record NAME:`), shared by every name for one (§3), constants (`constant NAME = VALUE`), optional `private` visibility on top-level `func`/`record`/`constant`, `use` lines (with subfolder paths `folder/part` and `as ALIAS`) at the top of a file (§1), and `0x`/`0b`/`_` numeric literals (§3).
- The words of section 1, and these: `new_array` `new_map` `new_buffer` `append` `extend` `concat` `shorten` `freeze` `stdin_read` `stderr_write` `process_exit` `fwriter` `clogger`, the byte-storage and Linux builtins `buffer_length` `buffer_get` `buffer_set` `buffer_copy` `buffer_fill` `buffer_address` `linux_syscall6`, and the Stage-3 systems, checked/narrow integer, physical-heap and UEFI builtins (`mem_read8/16/32/64` `mem_write8/16/32/64` `checked_add/sub/mul` `checked_u8/16/32` `checked_i8/16/32` `int_u8/16/32` `int_i8/16/32` `int_sar` `u64_lt/div/mod` `port_in8/16/32` `port_out8/16/32` `cpu_*` `efi_call` `efi_image_handle` `efi_system_table` `image_base` `image_size` `heap_use_physical` `heap_stat` `heap_collect_now`; §3). Type syntax uses `int decimal bool string buffer array map`.
- `--` line comments, with a blank on each side of the dashes where they follow a value (`ERR 113` otherwise; §3).

**Reserved names.** These cannot be the name of a function (`ERR 429`, see below), a record (`ERR 447`) or a constant (`ERR 481`): `new_array` `new_map` `new_buffer` `add` `set` `count` `get` `slice` `append` `extend` `concat` `shorten` `freeze` `stdin_read` `stderr_write` `process_exit` `fwriter` `clogger` `decimal` `floor`, those that start with `buffer_`, `mem_read`, `mem_write`, `checked_`, `int_`, `u64_`, `port_`, `cpu_`, `efi_`, `heap_` or `image_` in the list above, and `linux_syscall6`. Any other word of section 1 may be. A local, a parameter or a field may have any of these names, except that no local or parameter holding a function may take the name of a word of the language or of a record in scope (`ERR 461`).

**A name that is no function (ERR 419).** There are **no list primitives** (`cons`, `first`, `rest`, `nil`, `map` over a list): an array and a `for` do their work. Any call of a name that is neither a function of the program nor a word of the language is refused, with the message on **stderr**, exit status **1**, empty stdout, and **no new `a.out`**:

```
line 4: there is no function 'first'; write it yourself: func first(...): ... end (ERR 419)
        let a = first(items)
                ^^^^^
```

**Native rejection examples:** a wrong number of values for a function or a word `420` (for a word that takes pieces, more than 64, or none but for `print`); a value of a wrong kind for a word: `470` a piece that has no text, or items that have no order or no `==`, `435` something else where an array, a map or a text belongs, `436` an item, `437` where `append`, `extend`, `freeze` or `shorten` wants a buffer, and `430` everywhere else; a map's key that is neither int nor string `471`; an `if` or `elif` condition, or an operand of `not`, `and` or `or`, that is not a bool `430` at its line; a function whose returns give different types `430` at the line of the return that differs; `==` or `!=` of two kinds, or of a function or what holds an array, a map, a buffer or a function, `430` in words of its own (§3, Comparing); two different functions meeting in one local, branch or `return`, or making an array or a map of functions, `430` (`436` when a later item or value differs from the first); calling a parameter or local that holds a value rather than a function `460`, and handing over `main`, a word of the language or a record's name, or giving a local or parameter that holds a function the name of a word of the language or a record `461` (§3, Function values); a function that can only call itself again `424` at its `func` line (§3, Calls that never come back); a user function calling `main` `421` at the call's line; a call that gives nothing used as a value `440` (§3, Giving nothing); tuple `.N` out-of-range/on-non-tuple, or a `let` with more or fewer names than the tuple has parts, `431`; `main` giving back an array, a map, a buffer, a record, a function or a tuple with one in it, or a tuple past the render-word cap, `432`, and any value when the program also prints `474` (§4(b)); a call that never comes back as a value of a word that only gives an answer `477` (§3, Calls that never come back); `do` in front of a word that only gives an answer, such as `do slice(a, 0, 1)`, `472`; a decimal where an int belongs, or the other way round, `490`, and `494` beside `%` and the operators for bits; `decimal(n)` as a piece (of `print`, `write`, `stop`, `concat`, `extend` or `show`) `492`: write `n`, or `n + 0` for a byte; more than 64 pieces, a decimal counting as 4, `495`; in a loop through an array, a call that would move its items `475` (§3, Iteration); a `for` loop's own name assigned `450`, a `for` through anything but an array, a map, a string or a buffer, or through a map with one name, `451`, a `let` or a `for` that makes a name which already has a value `452` (§3, Names); a constant that is given another value, or shares its name with something else, `481`, a constant's value that cannot be worked out `482`, a file that is not in the source, or cannot be called by its name, `483`, and what a file does not have `484` (§1); more than one input operation (`clogger`/`stdin_read` combined) `411`; nesting deeper than the compiler's limit of 2,000 levels `405`, reported at the first node past the limit (see G11); a function that gives a value on one path and nothing on another `406` (§3, Giving nothing). Code `429` is for the functions as a whole: one that has a builtin's name or is made twice, at its `func` line; `main` with parameters, at `main`'s line; and no `main` at all, for empty input too (when no other function-table rule broke first), the **program-level** `program: there is no func main(), where a program starts (ERR 429)`. Unknown variable names and assignment to an undefined name currently use `ERR 404`. For supported ordinary calls, argument count is checked before inspecting the arguments; the types in `new_array` and `new_map` have structural rules of their own (`208`, `211`, `227`). These examples do not promise every malformed builtin invocation has a clean diagnostic or override earlier whole-program checks.

**What a refusal looks like.** A program that is refused gets one refusal on **stderr**, an empty stdout, status **1** and no new `a.out` (an old one stays as it was; its being there is not success):

```
line 3: this 'if' has no 'end' (ERR 203)
        if n > 3:
        ^^
line 8: 'func' comes while it is still open
    func other():
    ^^^^
```

The first line says what is wrong, what to do about it and the number of the rule. In a program made of files, as every one is that the `herbert` command builds, it starts with the file: `deck.herb line 9: ...`. Under it stand line N of the source, set in by 4, and a mark under the place. When another place explains the first, more such blocks may follow, without a number. A mistake that is no line's starts `program: `. One mistake is told a run: the first that the compiler meets, which need not be the first in the source.

- A name, a function, a field or a word that is not there is answered with the nearest that is, when at most three of its letters, and at most a third of them, differ; a capital for a small letter counts as no difference, and a library file's own internal steps are never offered. A name that is read and that the function which makes the call has is said to be that function's own. Words and signs of other languages (`println`, `split`, `math.max`, `else if`, `+=`, `&&`, `a[i]`) are answered with Herbert's or the library's, unless a function of the program is near the word.
- A value of a wrong type is named with its own type and the one that belongs there. When it came in as a parameter, the call that gave it is what is marked, up through the calls to where the value comes from, and the line that uses it comes last. When the function called there only hands the value on, the line that does so stands between the two. A decimal that was given to a function and is found only in a sum of it, `width - taken`, to stand where an int belongs is marked in that sum, and the call it came by is shown last: up through the calls, the one that did not hand on what its own function was given; of two decimals in the sum the first is followed (where that is a call of a function which nothing before it called, it may be the other, or none). No call is shown when the sum also has a decimal made in that function, as `0.5` or a division, and none for an int where a decimal belongs, which is mended where it stands, with `decimal(n)`.
- It is the other way round, the line that uses it first and the call second, when the function itself also uses that parameter as what it was given: a number that is compared with `> 10` and then joined to text, a text that a `for` goes through on a line above and that is then added to, a text that it hands to a function which compares it. Only what is certain counts, through the functions that it hands the value to as well: a `for` does not say whether an array or a text was meant, and what stands behind a `return` says nothing. Nor does a place, key or item given to `has`, `find`, `get`, `set` or `remove`, or a `for`, or an `==` with what is not written out, before its line has been typed. It is so too when the function gives the parameter another value or has two of them the wrong way round in a call; and for what a value is asked for: `==`, a part it does not have (`t.0`, `p.x`), a `for` through it, to be a key of a map (`ERR 471`) or an item like those before it. A value that a call gave back mostly shows the `return` it came from second, also when it is a part of a tuple that a `let` gave a name (`result.1`) or took apart; a decimal where an int belongs also out of a sum, or by the name that a `let` gave it, unless that name is given another value, one that is no sum of itself, on a line above or further down in a loop that began after its `let`; and of a tuple in the sum only the part that is read counts. A `let` that only gives a parameter another name can still show the caller. Any other that was given another name first, or was taken out of an array or a loop, is marked where it is used. Where that is in another file, and a parameter has a part in it, the call into that file from the file of `main` comes last: there is the value to change.
- Two `return`s that disagree show each other, a call that gives nothing shows where its function comes back without a value (one of the library's does not), a name made twice shows the first, a name that cannot take a value shows where it was made, and a mistake in a function called in several places can show which call gave it these types, when they have a part in the mistake.
- A missing or extra `end` is found by how far the lines are indented, a tab counted to the next step of four blanks. Nothing else reads that, and only once the program is refused: a program whose blocks match may be indented as you like. When it tells nothing, the innermost open block is named; and when the lines inside that block are not indented at all, the refusal says so.
- In what is shown, a tab stays a tab, and of a line longer than 120 bytes, 120 are shown. A control byte is `?`, and so is each byte that is part of no UTF-8 character, and each character that cannot be seen or that turns the line round. Each character before the mark that is drawn two columns wide, as Chinese letters and emoji are, puts it a column too far left. In the words, what stands beside the mark is cut at 40 bytes and any other text of the program at 140. A place further than 65,534 bytes into a line is marked there, and a sign there is called `...` in the words.

The numbers: `101`–`118` for characters, literals and comments (`112` a decimal of more than 16 digits, or a number with a comma in it, `118` a malformed `0x`/`0b`/`_` numeric literal, an unknown escape is `104`, and a `\x` without two hex digits after it `line N: \x needs two hex digits (ERR 111)`, G10); `201`–`219`, `221`, `222`, `224`–`227`, `229` and `311` for how a program is built (`203` a missing `end`, `215` a missing `:`, `221` a constant written wrong, `222` a `use` line, `224` to `226` brackets that make no array and no map, `229` an `a[i]`); from `404` on for names, types and limits. The whole source is checked for the first kind, and for more than 3,000 open brackets and blocks (`405`, G11), then for the second, then for `442` and `405`, then for what its names mean (`481` to `485`, where `485` refuses cross-file access to a `private` declaration, and a constant's name taken, `452`), then for `429` and `447`, and last the functions that `main` reaches for the rest. Functions nothing calls and statements after a return are checked for how they are built, but do not receive uniform semantic checking. The refusal of an unknown `-- emit:` route is described in §8.

For array and map calls, `435` means the collection is of the wrong kind. For example, `join` needs an array of texts. A key of the wrong kind for a map is `430`, as is a value of the wrong kind for that key. An item of the wrong type for an array is `436`. If the word cannot work with what the array holds at all, as in `find([[1]], 1)`, that comes first (`470`). A call of `stdin_read` in a helper is `404` even with the wrong number of arguments.

Checked input failure prints `compiler: stdin read failed (errno N)\n`; output-publication failure prints `compiler: output publication failed\n`. Both use stderr, empty stdout and status 1, and preserve the previous output before publication. A refusal whose words could not all be written, to a file on a full disk, say, ends with status 2 in place of 1.

Distinguish the two processes when reading faults. If **the compiler** (`seedbin`) emits `herbert: line N: get: position ... out of range` on stderr while compiling, that is an internal compiler fault; `N` can refer to the compiler's own source. So is a refusal that says `the compiler broke a rule of its own`. If **your compiled program** (`a.out`) emits the same-shaped message while running, it is an ordinary runtime bounds fault, with the line of the offending call: the file and its line there in a program made of files, as `./build/forge program` builds every one, and the line alone when the compiler was given one text. Report the former as a compiler defect; investigate your own indexing or appended byte value for the latter. `herbert: line N: out of memory (no room in the 3.5 GiB heap)` can come from either process too: from the compiler it means the source is too large for it, whatever `N` says (the `herbert` command says just that), from your program that your program used up its own heap.

This guide describes the production hosted compiler, not the separate older Klondike semantic driver's error vocabulary.

## 3. Grammar & primitives

**The only function keyword is `func`; the loop keywords are `for` and `while`.** 22 reserved words: `func let return do if elif else end while for break continue and or not true false int bool string buffer array`. A record cannot itself be named `record` (`ERR 213`). Elsewhere `record` is not reserved. It is recognized only as the first word of a top-level `record NAME:` declaration and is an ordinary name everywhere else. So are `private`, `constant`, `use`, `from` and `as` outside top-level declarations and `use` lines, `in` and `until`, which mean something only in the header of a `for`, and `map` and `decimal`, only in a type.

```
program  := use* (top_decl)*
mod_path := NAME ('/' NAME)*
use      := 'use' mod_path ('as' NAME)? (',' mod_path ('as' NAME)?)*     -- whole files, optional alias
          | 'use' NAME (',' NAME)* 'from' mod_path ('as' NAME)?          -- names of one file, to stand alone here
top_decl := 'private'? (func | record | constant)
constant := 'constant' NAME '=' expr                         -- of literals, constants, signs, floor, round, places, decimal and concat (else ERR 482)
record   := 'record' NAME ':' (NAME ':' TYPE)+ 'end'        -- at least two fields (else ERR 213)
func     := 'func' NAME '(' params? ')' ':' body 'end'      -- body = 1+ statements (empty body = ERR 209)
params  := NAME (',' NAME)*                                  -- 0 allowed; main() must take 0
stmt    := 'let' NAME '=' expr        -- a new name (one that has a value already = ERR 452)
         | 'let' NAME (',' NAME)+ '=' expr   -- new names for the parts of a tuple, as many as it has
         | NAME '=' expr              -- rebind an EXISTING binding (undefined = ERR 404; changing width = ERR 433)
         | NAME ('.' PART)* '.' FIELD '=' expr   -- change one field of a record (programs that declare records); PART is a field or a place in a tuple
         | 'return' expr             -- leave the function and give a value
         | 'return'                  -- leave it and give nothing: the last thing in its block
         | 'do' call                 -- one call for its effect, a result is discarded (of a word that only gives an answer = ERR 472)
         | 'if' expr ':' body ('elif' expr ':' body)* ('else' ':' body)? 'end'
         | 'while' expr ':' body 'end'  -- repeat body while expr (a bool) is true; a let inside body ends with it
         | 'for' NAME (',' NAME)? 'in' expr ':' body 'end'   -- body for each item; of two names the first is its place, from 0, or a map's key
         | 'for' NAME 'in' expr 'until' expr ':' body 'end'  -- body for each int from the first up to, not including, the second
         | 'break' | 'continue'      -- inside a loop only: leave the innermost one, or go on with its next pass
```

**Names.** A name is made once, by a `let`, as a parameter or by a `for`. Making it again where it has a value is refused, inside a block as well: `line N: 'total' already has a value here; give it another int with total = ..., or pick another name (ERR 452)`. So a line never means another `total` than the one above it. After the `end` of its block a name is free again. A local may share a function's name: `let say = 1` may stand beside a `func say`, and while `say` holds a plain value `say(...)` still calls `func say`; when a local or parameter holds a function, `say(...)` calls that function instead (Function values, below).

`let a, b = EXPR` takes a tuple apart: `EXPR` is worked out once, and there are as many names as it has parts (`ERR 431` otherwise; a record is no tuple). Its names are all new, so a second `let ok, value = f()` is refused in the same block and in a block inside it: give it names of its own, or write `let r = f()` and then `ok = r.0`. Each part gets a name of its own, one that nobody wants as well (`let _, b, _ = t` is refused); for one part alone write `f().1`. Without `let`, a line gives one name a value. A `for` takes nothing apart (Iteration, below).

**Giving nothing.** A function gives a value with `return EXPR`. One that has none to give leaves with `return` alone, or just comes to its `end`, and is called with `do`:

```herbert
func pair(n):
    return (n, n * n)
end

func tell(n):
    if n < 0: return end
    let root, square = pair(n)
    do print(root, " times itself is ", square)
end

func main():
    do tell(-3)
    do tell(4)
end
```
**stdout:** `4 times itself is 16\n`

- A `return` alone is the last thing in its block, known by the `end`, `elif` or `else` after it (`ERR 204` when another statement follows).
- Used as a value, a call that gives nothing is `line N: 'tell' gives nothing back, so it cannot be used as a value; call it on a line of its own, do tell(...), or let it give one with a return (ERR 440)`. The words under What gives nothing, below, follow the same rule.
- A `return` with something behind it wants a value too, in `main` as anywhere. `return f(x)` where `f` gives nothing is `line N: 'f' gives nothing back, so there is no value to return: let it give one, below, or write do f(...) here, and the return on a line of its own (ERR 440)`, with the line where `f` comes back shown under it: so a `return` that was forgotten there is found. `return print(x)` and `return add(a, x)` are refused as well; `return stop(...)` may stand, for it never comes back (below).
- A function gives a value on every path or on none: `line N: function 'f' gives a value on one path and nothing on another; give one on every path, or on none (ERR 406)`, at the `return` that does not go with the one before it, or at the function's `end` when a path comes to it. A value that is made of what the function itself gives is one here: `func sum(n): if n > 0: return n + sum(n - 1) end end` lacks a `return` at its end, and that is what is told, not `440`.
- A `main` that gives nothing prints nothing, and the program ends with status 0.

**What ends a path.** `return`, `break` and `continue`; `do stop(...)` and `do process_exit(n)`; a call that never comes back (below), wherever in a statement it is worked out; and `while true:` with no `break` of its own, which goes on for ever or until a `return` (a `break` in a loop inside it is that loop's). An `if` with an `else` ends one when every arm does. Any other loop ends none, whatever its body does, since it may make no pass. What follows a `return`, a `break`, a `continue` or such a `while true:` in its block never runs and is not typed: `return x` followed by `let y = "a" + 2` compiles. A function nothing calls is not checked.

**A local's class after an `if`.** Rebinding may move a local between `int` and `bool` (`let y = 5` then `y = c`), but when an `if` ends, the local must have one class on every path that reaches its `end`, including the path that skips an `if` with no `else`. An arm that ends in `return`, `break`, `continue` or a call that never comes back does not count, and an arm may change the class and change it back. Otherwise the program is refused with `line N: after this 'if' the name 'y' is a bool on one path and an int on another; keep one type (ERR 430)` at the `if` line, even when the local is never read again or is given an `int` again after the `end`; the conformance cases `c03-join-unused-after-join` and `c03-join-reset-before-use` pin those two refusals as intended. A `let` inside an arm makes a new local that ends with the arm and does not count. A loop has the same rule at its `end` (see Iteration).

**Comparing.** `==` and `!=` take two numbers, two bools or two strings, or two tuples or two records of one type, and give a bool. An int and a decimal are equal when they are one number, `2 == 2.0` (an int of more than 16 digits is rounded to 16 first; Decimals, below); in a tuple the types must be the same. Two strings are equal when they hold the same bytes, two tuples and two records when all their parts are, each part compared so. In a function called with different types, each call compares by its own:

```herbert
func same(a, b):
    return a == b
end

func main():
    let word = concat("ne", "ws")
    return (word == "news", (1 < 2) == true, same(3, 3), same("a", "b"), same((1, word), (1, "news")))
end
```
**stdout:** `(true, true, true, false, true)\n`

Anything else is refused at its line, naming what stands on the two sides: `line N: == and != compare two of one kind; here string and int (a letter in single quotes, 'a', is an int) (ERR 430)`; once more than 60 bytes of a type stand there, its parts still to come are left out, and `...)` stands for them. Arrays, maps, buffers and functions have no `==`, nor has a tuple or a record that holds one: compare what is in them. `<`, `<=`, `>` and `>=` take numbers only; `rising` puts other things in order (§1).

**Calls that never come back.** A function that ends the program, as `stop` does, or goes on for ever, never comes back to its caller, so a call of it may stand wherever a value may, whatever type is wanted there (bound with `let`, behind `return`, as an argument or a condition, after `or`), and it may end a function or an arm where a `return` would. One place is refused, a value of a word that only gives an answer (those that `do` refuses, `ERR 472`), as in `count(stop("x"))`: the word would never come to its answer, and `get` works out its third value though it needs none (`ERR 477`). This is told where a path comes to the word and the call itself is the value. `letter(1 + stop("x"))` and `count(f(stop("x")))` are let be.

```herbert
func word(n):
    if n == 1: return "one" end
    if n == 2: return "two" end
    do stop("no word for ", n)
end

func main():
    let n = 2
    let known = n < 9 or stop("that number is too big")
    do print(word(n), " ", known)
end
```
**stdout:** `two true\n`

- The compiler finds these functions by itself: a function never comes back when every way through it comes to a `stop` or a `process_exit`, to a `while true:` that nothing leaves, or to a call of another such function. `process_exit` itself is a statement of its own and no value (`ERR 440`). A `return` behind such a call is never reached and says nothing of what the function gives, and neither does one that needs its value, like `return 1 + stop("...")`. One that can only call itself again, like `func sum(n): return n + sum(n - 1) end`, is refused at its `func` line, even if the call is under an `if` that is never taken: `line N: function 'sum' can never return: every way through it makes a call that never ends; give it a return that makes no such call (ERR 424)`. To run for ever, write `while true:`. A raw system call that ends the program is not counted, and neither is a word that may stop it for a fault, as `get` does when nothing is there.
- Such a call ends its path, as a `return` does. After `or` and `and` it may not be reached, so there it ends none. What follows it on its path is left out of the program, though text written there may stay in it, and so is a function called only from there.
- What is left out is still checked: `do stop("x")` and then `return 1 + "a"` is refused (`ERR 430`). A loop there may leave a name of another type, since no pass of it comes to its end. Only what has no type cannot be: a name whose value comes from such a call, as in `c = stop("x")`, or from a sum of one and an int, as in `stop("x") + 1`, which might be a decimal, a function called only with a value that is never made, as in `f(stop("x"))`, a whole array, map or tuple written out with one in it, as in `[1, stop("x")]`, and, after an `if` that no path comes out of, one of them ended by such a call, the names from before it. A map's first key is still checked, and `insert`, `remove` and `set` check the values whose types are known, as `add` does. A sign gives its own type, so `-stop("x")` is an int and `not stop("x")` a bool. And three refusals wait for a path that comes there, in a function called only from there too: `ERR 477`, `ERR 473` for a letter that comes round a loop, and `ERR 474`, for a `print` beside what `main` gives back.
- A function that can only read past the end of an empty array never comes back either, whatever `TYPE` is: its every `return` is `get(X, i)`, with `let X = new_array(TYPE)` at the top level of its body before that return and the word `X` nowhere else in it, even as the name of a `let` or a `for` in another block, and no path comes to its `end`. A call of it stops the program with `get`'s message. `main` is not treated this way.

**Comments:** `--` to the next newline or the end of the file. A carriage return with more of the comment behind it is refused (`ERR 117`): save the file with LF or CRLF line endings. No block comments. After a value, any other name (the `in` and the `until` of a `for` are none), a `)` or a `return` on the same line the two dashes want a blank before them and one after (or the end of the line): `a--1` would be `a` and a comment, `i--` takes nothing away and `return --5` would give nothing, so all three are refused, the first with `line N: '--' starts a comment: put a blank on each side of it, or write 'a - -1' to take away a number below zero (ERR 113)`. With its blanks it is a comment, whatever was meant: `x -- 1` is `x`. A first line that starts `-- emit: ` is not a comment: it selects the compiler's `ast-dump` route or is refused (§8).

**Lines and signs.** A line end usually does what a blank does. Behind a value, a `-` that starts a line needs a blank after it to take away (`ERR 116`). Put a comma between two items as in `[-2, -3]`. Write `n = n - 1` to count down and `n = -1` to set the value. `n =- 1` is refused (`ERR 114`). A text ends on the line it starts on. A digit cannot follow `\0` in it (`ERR 115`). Write `\x00` before a digit for the zero byte, `\x1b` for escape.

**Expression precedence, loosest → tightest** (all binary tiers left-associative):
`bitwise (& | ^ << >>)` < `or` < `and` < `cmp (== != < > <= >=)` < `add (+ -)` < `mul (* / %)` < `prefix (not, ~, -)` < `dot (.N, .FIELD)` < atom.
- **Three signs stand in front of a value:** `not` (a bool), `~` (every bit of an int turned over) and `-` (`-x` is `0 - x`, of an int or a decimal). They bind tighter than `*` and looser than `.`, so `-t.1 * 2` is `(-(t.1)) * 2`; `x - -3` and `- -x` need their blank, since `--` starts a comment.
- **Bitwise/shift operands must be parenthesised/atomic and single-class.** Unparenthesised mixing like `a & b | c`, `a << 2 + 3`, `x & 1 == 0` is rejected `ERR 442`. Use brackets as in `(x & 1) == 0`. The two shifts belong to one class, so `a << 2 >> 1` stands.
- **Atoms:** integer literal, decimal literal (digits, a point, digits, with no blank between), char literal `'x'` (a byte value / int), string literal `"…"` (escapes: G10), `true`, `false`, a bare NAME, a call `NAME(args)` or `FILE.NAME(args)`, another file's constant or function `FILE.NAME`, a parenthesised group/tuple, or an array `[e, e]` or a map `[k: v, k: v]` written out (a new one each time it is worked out; each item where it stands, left to right).
- **`and` and `or` stop once the answer is known.** The right side of `a and b` is not evaluated when `a` is false, nor the right side of `a or b` when `a` is true, so `i < n and buffer_get(b, i) == 1` is safe at `i == n`. Observed on the committed seed (2026-11-08) with probes whose right side reads past the end of a one-byte buffer at `i == n`: none faulted with the guard as the condition of an `if`, an `elif` and a `while`, bound with `let` (`and` and `or`), returned, passed as an argument, and nested as `(i < n and (n > 0 and buffer_get(b, i) == 1)) or false`; the same read with a guard that lets it through (`i <= n and …`) stopped with `herbert: line 6: get: position 1 out of range (count 1)`; and a right side that writes to stderr wrote only when its value was needed (`true and …`, `false or …`), never after `false and` or `true or`. The cases `flow-short-circuit-and-or-stack-join` and `flow-short-circuit-or-and-stack-join` in `checks/language.cases` hold it.

**Whole numbers.** An `int` goes from -9223372036854775808 to 9223372036854775807: 64 bits, one of them the sign. There is no other whole number. Zeros in front make no difference (`007` is 7). Whole-number literals may be written in decimal (`1_000_000`), hexadecimal (`0xFF`, `0X1a_2B`, `0xFFFF_FFFF_FFFF_FFFF`), or binary (`0b1111_0000`, `0B1010_0101`), with optional single `_` digit separators between digits (`0x`, `0b`, `0x_1`, `0b_1`, `0x1G`, `0b102`, `5_`, `1__0` are refused with `ERR 118`; octal `0o...` is not supported). Decimal literals span signed 64-bit `-9223372036854775808..9223372036854775807`; hexadecimal and binary literals accept the full unsigned 64-bit bit-pattern range `0x0..0xFFFF_FFFF_FFFF_FFFF` (`0x8000_0000_0000_0000` is `-9223372036854775808`, `0xFFFF_FFFF_FFFF_FFFF` is `-1`), both at runtime and inside `constant` expressions. One written out past its range is refused (`ERR 103`). What `+`, `-` and `*` work out past an end goes round to the other end without a word: `9223372036854775807 + 1` is -9223372036854775808.

**Below zero.** Comparisons, `print`, `main`'s result and the messages of a stopped program all know the sign. Dividing keeps to one rule on both sides of 0:

- **`floor(a / b)` is how many whole times `b` goes into `a`,** rounded down, to the next whole number below, and not toward 0: `floor(7 / 2)` is 3 and `floor(-7 / 2)` is -4. It is exact for any two ints when it is written so, whole; `a / b` alone is a decimal, below.
- **`%` is what is left over then**, so `floor(a / b) * b + a % b` is always `a`. For a divisor above 0 it is from 0 up to the divisor and never below 0: `-7 % 2` is 1, for -7 is 1 above -4 times 2. (For a divisor below 0 it is from 0 down: `7 % -2` is -1.)

That way the steps are as wide below 0 as above it, and `n % 7` is a day of the week for every `n`, yesterday's too: `-1 % 7` is 6, the last place of an array of seven. Cut off toward 0, as some languages have it, `-1 % 7` would be -1, which is no place in the array, and `floor(-1 / 60)` would be 0, the same minute as `floor(1 / 60)`. Where a number is written in parts or digit by digit, take its sign off first, `if n < 0: n = -n end`: -52 tenths are -5.2, but `floor(-52 / 10)` is -6 and `-52 % 10` is 8. And dividing again and again never comes to 0 from below, for `floor(-1 / 10)` is -1: `while n != 0: n = floor(n / 10) end` runs for ever when `n` starts below zero. Take the sign off here too, and ask `while n > 0`: the smallest number has no opposite, `-n` is that number again, and `!= 0` would never end for it.

```herbert
func main():
    let swing = 47 - 52
    if swing < 0: do print("down ", -swing) end
    do print((swing, floor(-7 / 2), -7 % 2, -1 % 7))
end
```
**stdout:** `down 5\n(-5, -4, 1, 6)\n`

A divisor of 0 is a fault, for `/` and for `%`: the program stops with `herbert: line N: division by zero` on stderr, `N` being the line of the `/` or `%`, and exit status 1; what it wrote to stdout before stays. The message is best effort, as in §4(a): with stderr closed the 1 is silent, and with stderr a pipe whose reader has gone the program is killed by SIGPIPE (status 141 in a shell) unless SIGPIPE is ignored or blocked. `floor(n / -1)` of the smallest number is that number again, since its opposite is one past the largest, and `n % -1` is always 0.

**Decimals.** A number with a point, on `+ - * /` and the comparisons:

```herbert
func share(part, all): return 100 * part / all end

func main():
    let prices = ["tea": 2.35, "cake": 3.8]
    let total = 0.0
    for name, price in prices: total = total + price end
    do print("together ", places(total, 2), ", each ", total / count(prices))
    do print("tea is ", places(share(get(prices, "tea"), total), 1), "% of it, ", round(total * 100), " cents")
end
```
**stdout:** `together 6.15, each 3.075\ntea is 38.2% of it, 615 cents\n`

- **Written out:** digits, a point, digits, `0.5`, `100.0`, or with single `_` digit separators between digits such as `1_234.567_8`; `.5` (`ERR 204`), `5.` (`ERR 206`), `1_.5` / `1._5` / `1.5_` (`ERR 118`), and `1.5e3` (`ERR 212` and others) are refused, and so are more than 16 digits, not counting zeros in front and at the end, more than 128 places, or 144 digits in front of the point (`ERR 112`). A number has no commas in it: `1,050.25` would be the two values 1 and 50.25, so it is refused, and so is `1,000`: wherever the comma behind a number touches three digits, no more and no fewer, the first a 0 (`ERR 112`). Is the first another digit, it is refused where a blank stands behind another comma of the same brackets, as in `print("up by ", 1,250)` and `[1,250, 2,500]`: write 1250 for one number, or a blank behind each comma for two. No other comma is looked at: `[100,200,300]` is three values, `2026,01,05` too, and `f(1,234.5)` and `1.250,00` are two. After a dot the digits are a place in a tuple: `t.0.1` (plain decimal digits only).
- **A decimal on either side makes it a sum of decimals,** and an int on the other side is taken as one. Two ints stay ints, but for `/`. `%`, the shifts and the operators for bits take ints alone (`ERR 494`).
- **16 digits are kept,** of every result, and of an int beside a decimal or on a side of `/`, a half behind them going to the even digit: `1 / 3 * 3` is `0.9999999999999999`, and `12345678901234567 + 0.0` is `12345678901234570.0`. So sums of money are right to the cent up to a hundred trillion, while a sum of many numbers that have no end, as thirds have none, may be out in its last digits. For the whole part of a division of ints of 16 digits or more write `floor(a / b)` in one piece: after `let q = a / b`, `q` is rounded, and `floor(q)` may be one too high (of 2000000000000003 / 2 it is 1000000000000002), or, past 16 digits, further out. With a decimal on a side the quotient has its 16 digits first.
- **What is seen is rounded as in school:** `round` and `places` take a half away from 0, `places(-2.675, 2)` is `-2.68`. Shares that are each rounded need not add up: three of a third are `33.3` each, together 99.9. A share made with `/` and shown with `places` is rounded twice, to 16 digits and then to a tenth, which can put it a tenth out once the whole is more than ten trillion. To round once, count the tenths as a whole number: `places(floor((1000 * part + floor(all / 2)) / all) / 10, 1)`, for a `part` from 0 up and numbers of up to nine quadrillion. Money is split in cents: `floor(cents / 3)` for each, and `cents % 3` left over. `places(x, n)` is a text; an `n` that is not from 0 to 16 stops the program: `herbert: line N: places: 17 is not from 0 to 16`.
- **As text** a decimal is written with all it has, always with a point and never with an `e`: `2.5`, `3.0`, `0.000001`. That is how a piece, `show`, a value inside another and `main`'s result are written.
- **Nothing strange is inside:** there is no minus zero, no infinity and nothing that is no number. `/ 0` stops the program as it does for ints. A result of 10 to the 143rd or more, and a `round` or `floor` of more than an int holds, stop it with `herbert: line N: number too large`. The smallest above 0 has 128 places; what is less than half of that is 0.
- **What types it keeps apart** (`ERR 490`): an int does not become a decimal by itself where a name, a field, an item, a parameter that is used as one or a `return` holds the other. Write `0.0` for 0, and `decimal(n)` for `n`; `round(x)` or `floor(x)` the other way.
- **What it costs:** one word, and no heap. A sum takes 3 to 8 billionths of a second here, 15 when one number is far smaller than the other, where one of ints takes 1; a division takes 20 to 30, where `floor(a / b)` takes 2.

**The bits of a number.** `& | ^ ~ << >>` see 64 bits and no sign. A shift's count is taken `& 63`, and `>>` brings in zeros: `(-1 >> 63)` is 1, so to halve a number that may be below zero write `floor(n / 2)`. There are no unsigned numbers, and none are needed for unsigned work:

- **A hash** runs on `^`, `*` and `+`, which keep the low 64 bits whatever the sign, and `h % n` is a place from 0 to `n - 1`. Any 64-bit unsigned bit pattern may be written directly in hex (`0xCBF2_9CE4_8422_2325`) or binary (`0b...`), or in signed decimal (`-3750763034362895579`).
- **A byte or a half** of one comes out with `>>` and then `&`: `((h >> 8) & 255)`, `((h >> 32) & 4294967295)`.
- **Order** as if there were no sign: turn over the top bit of both. With `let top = (1 << 63)`, `(a ^ top) < (b ^ top)`.
- **From Linux** an error comes as a number below zero, and a limit that is no limit, all bits set, as -1.

**Tuples.** `(a, b, c)` is a tuple; a single `(e)` is just grouping. Read fields positionally, `.0 .1 .2 …`, chainable (`outer.2.0`), or give each a name with `let a, b, c = t` (Names, above). Zeros in front of a position change nothing: `t.00` is `t.0`. A part takes no value of its own (`ERR 212`): make the tuple again whole. A non-integer token after `.` is a structural `ERR 206` (in a program without records); an out-of-range literal or projection on a non-tuple is a native `ERR 431`.

**Records.** A top-level declaration names a record's fields and their types. `NAME(...)` makes one, and it is shared, as an array is: every name for it, wherever it was handed, sees a change made through any of them.

```herbert
record Spot:
    x: int
    y: int
end

record Ship:
    at: Spot
    name: string
end

func move(ship, by):
    ship.at.x = ship.at.x + by
end

func main():
    let home = Spot(3, 4)
    let ship = Ship(home, "Ada")
    do move(ship, 10)
    let ships = [ship]
    for one in ships: one.name = "Bea" end
    do print(home.x, " ", ship)
end
```
**stdout:** `13 Ship(at: Spot(x: 13, y: 4), name: "Bea")\n`

- Field types use the TYPE syntax below plus record names, also of records declared later. A record has at least two fields, with distinct names (`ERR 213`, `ERR 447`); one value that is to be shared goes in an array of one item.
- `Spot(e1, e2)` makes one, positionally, with exactly one argument per field (`ERR 420` otherwise) of the field's type (`ERR 430` otherwise). Two made alike are two. To have one like another, make it from the fields with `Spot(p.x, p.y)`. A field holding an array, map, buffer or record still holds the very same one in both. See G15 for a copy that keeps the old figures.
- `e.FIELD` reads a field and chains (`ship.at.x`, `get(ships, 0).name`). A record's fields are read by name: `p.0` is `ERR 445`. An unknown field is `ERR 444`; a field name on a value that is not a record is `ERR 446`.
- `p.FIELD = e` changes the field, and so does `a.b.FIELD = e`, however deep, also through a place in a tuple (`t.0.x = 1`): a name first, then fields and places, last a field. The record is found first, then `e` is worked out. An item of an array gets a name first: `let p = get(a, i)`, then `p.x = e` (`get(a, i).x = e` is `ERR 212`).
- Records are nominal: a `Spot` is not a `(int, int)` and not another record with the same fields (`ERR 430`, or `ERR 433` where the width differs). `==` asks whether all the fields are equal, not whether it is one record or two; one record held against itself is equal at once, and two that were made alike are gone through field by field, a record that both reach by two ways twice. A polymorphic function called with two different records compiles one copy for each.
- `main` cannot give one back (`ERR 432`): write it out, `do print(p)`.
- A record may hold an array or a map of its own kind, `inside: array(Folder)`, also by way of other records (Trees, below). One that held a whole one of its own kind could never be made, and is refused: `line N: each Folder would hold another Folder, so the first could never be made; write array(Folder) here, which can be empty (ERR 447)`.
- **What one costs:** each one made takes a little memory (Memory, below). A small value made over and over in a calculation, a point or a pair, is better a tuple, which takes none. Handing a record on, reading a field and changing one take none.
- A record and a function, two records, or a record and a builtin may not share a name (`ERR 447`, which names the problem); different records may reuse a field name. A malformed declaration usually gets `ERR 213`, as does the old spelling `ref record NAME:`. Without the colon, `record P` is no declaration (`ERR 201`). A missing `end` is `ERR 203`. Making a record is not a statement: `do Spot(1, 2)` is `ERR 448`.
- Field syntax and record type names are available only in a program that declares a record, and field syntax in a file that uses another; elsewhere they stay `ERR 206`, `ERR 211` and `ERR 212`.
- `print` and `show` write a record that another file makes by its own name too: `Card(suit: "spades", value: 7)`.

**Trees.** A folder with folders in it, a menu of menus, is a record that holds an array or a map of its own kind:

```herbert
record Folder:
    name: string
    inside: array(Folder)
end

func size(folder):
    let n = 1
    for f in folder.inside: n = n + size(f) end
    return n
end

func main():
    let home = Folder("home", [Folder("ben", new_array(Folder))])
    do add(home.inside, Folder("gulpin", new_array(Folder)))
    do print(size(home), " ", home)
end
```
**stdout:** `3 Folder(name: "home", inside: [Folder(name: "ben", inside: []), Folder(name: "gulpin", inside: [])])\n`

The last ones have an empty array. A function that calls itself goes through a tree as deep as the stack allows (G2); `print` and `show` write out one of any depth. A record that also holds the one above it, `above: array(Folder)`, makes a ring, which has no end to write: `print` of it stops the program with `herbert: line N: show: a record in it leads back to itself, so writing it would never end; write out its fields instead`. `==` compares no trees, since they hold arrays, so to find a record again give each a number or a name of its own.

**Arrays, maps, buffers and strings.** Section 1 has the words. What it leaves out:

- An array, a map and a buffer grow as they need. `do set(a, i, v)`, like `do add(a, v)`, gives nothing; `v` must be of the array's type (`ERR 436`), `i` an int.
- `new_buffer()` is a growable row of bytes, empty at first, with room (its capacity) for 2 before it first grows. `do append(b, byte)` adds one byte and `do extend(b, …)` text (Text, below); `freeze(b)` gives its bytes as a string.
- A string never changes. `slice(s, from, to)` of one is a view: it shares its bytes with `s`, copies nothing and takes no heap. `slice(s, i, i)` is `""` for any `i` up to `count(s)`. A slice of an array is a new array. Both need `from <= to <= count(x)`, look at `to` first, and never shorten a cut to fit.
- `do shorten(a, n)` works on an array and on a buffer, not on a string or a map; an `n` past the end stops the program in `get`'s words.
- Arrays, maps, buffers and records are **shared**: a change made through one name is seen through every other. Numbers, bools, strings and tuples are copied; a tuple's parts that are shared stay so.
- **A fault** ends the program with a line on stderr that names the word and the line of the call, and exit status 1: `herbert: line N: get: position P out of range (count C)`. So do `set`, `insert`, `remove` and `slice` of an array, `slice` of a text with `index: position P out of range (length L)`, and the buffer builtins, `shorten` among them, in `get`'s words. A `slice` whose end is before its start says `slice: from P to Q goes backwards`. A key that is not there is `get: no key K in this map`, or `remove:`; `append` checks that its byte is in `0..255` (`append: byte value V out of range 0..255`), as `buffer_set` does before it looks at the place, and `letter` too (`letter: V is no byte: they go from 0 to 255`); `rising(a, by)` checks that both are of one length, as in `rising: the two arrays differ in length, 2 and 1`. A position or a byte below zero is out of range like any other, and is shown so, as in `position -1`.
- **TYPE expressions** appear inside `new_array(...)` and `new_map(...)` and in record fields: `int | decimal | bool | string | buffer | array(T) | map(K, T) | (T, T, …)` or a declared record's name, another file's as `FILE.NAME` (`K` is `int` or `string`; a tuple type needs ≥2 elems; `(int)` alone = ERR 211).

**Byte storage and the Linux interface.** These value builtins work in `main` or helpers. Each is a reserved name. `buffer_length`, `buffer_get` and `buffer_address` only give an answer, so `do` in front of one is `ERR 472`.

- `buffer_length(b)` returns the logical byte count without a copy.
- `buffer_get(b, i)` reads an existing byte with bounds checking.
- `buffer_set(b, i, v)` replaces an existing byte, checks the index and 0..255 value, and returns the written byte. It does not grow or allocate. Aliases see mutation; strings previously obtained with `freeze` remain independent copies.
- `buffer_copy(dst, at, src, from, n)` moves `n` bytes from `src[from..from+n)` to `dst[at..at+n)` and returns `n`. Both spans must lie inside each buffer's initialized length; both are checked before any byte moves, the destination first, and a span outside its buffer is a located fault in the `get` wording, naming the first position of the span outside the buffer and that buffer's count. `n = 0` is allowed and moves nothing (`at` or `from` may then equal the length, never exceed it). An `n` below zero stops the program as well, and the position named is then the buffer's length. Overlapping spans within one buffer, or through aliases, are moved correctly in either direction. It does not grow or allocate. It is the one call that moves bytes from a buffer into a buffer; a string's bytes go in with `extend` (Text, below), by way of a second buffer when they belong in the middle.
- `buffer_fill(b, n, v)` appends `n` copies of the byte `v` to `b` and returns `n`: what `n` calls of `append(b, v)` would leave, byte for byte, in one step, and so the way to a buffer of a fixed length. `v` must be 0..255 and is checked first, whether or not `n` is zero; a bad value is the located fault in the `append` wording. `n = 0` changes nothing. When the length plus `n` exceeds the capacity, one new storage of `max(2 * capacity, length + n)` bytes is taken and the old bytes moved over, so a fresh buffer filled once with 4 bytes or more takes its size once. A count below zero stops the program in `get`'s words, `position -1 out of range (count C)`, `C` being the length. Storage past the heap ends the process as `append` would, with the out-of-memory message and exit status 1. Aliases see the new length and bytes; `buffer_address` may change, as after `append`.
- `buffer_address(b)` gives the address of `b`'s bytes as an integer. This is **unsafe**: `b` has its bytes elsewhere once it has grown, so take the address again then. Written straight into a call of `linux_syscall6`, alone or with something added to it, the address is good for that call, also of a buffer that no name holds: `linux_syscall6(2, buffer_address(linux.cstring(path)), 0, 0, 0, 0, 0)`. Put anywhere else, into a name, a buffer (a list of arguments, an io vector) or another function's hands, it keeps the bytes it leads to for the whole run, whatever becomes of `b`. So where Linux goes on using an address after the call has come back, give it a name first; the calls that always do (mmap, a new process on a stack of its own, set_tid_address and their like) keep it by themselves, but only when their number is written there as a number, `218`, or as a constant that is one: a sum, a letter or a name of `let` in its place is taken for any other call, so there too give the address a name first. An empty buffer's address leads to nothing.
- `linux_syscall6(number, a1, a2, a3, a4, a5, a6)` performs the raw Linux/x86-64 system call, returning its 64-bit result. All seven arguments are integers. **Unsafe**: Linux can access or change memory at supplied addresses; the primitive does not validate pointer spans or update buffer lengths. An error is a number from -4095 to -1, Linux's errno with a minus sign: ask `r < 0`, or lib's `linux.is_error(r)`. A program that splits in two (57, fork) goes on in both, each with memory of its own. Where the two share it (58, vfork) the new one may only start a program or end: what it made would be given out twice.

A buffer that Linux, `buffer_set` or `buffer_copy` writes into needs its full length first: `buffer_fill(b, n, 0)`, or lib `linux.bytes(n)`. To use it again, write its bytes in place, or `shorten` it and `extend` it (Text, below); that is faster than a new one each time, but a new one does no harm (Memory, below). `freeze` copies, so it is no view of a buffer that goes on changing. The support library built on these builtins is described in [lib/README.md](../lib/README.md).

**Text.** Strings are read and cut; buffers are written. The pieces are those of section 1, 1 to 64 of them (`ERR 420`).

- `concat(p1, …, pk)` returns a new string: the pieces one after another. It takes the result's length from the heap, once, and more only for a piece that is no text, number or bool. `concat(s)` is the way to copy a string.
- `extend(b, p1, …, pk)` adds the pieces to the end of buffer `b` and returns its new length. Text, numbers and bools take heap only when the new length passes `b`'s capacity, and then once: `max(2 * capacity, new length)` bytes, the old bytes moved over, as `buffer_fill` does, so `buffer_address(b)` changes. An array, a map, a tuple or a record among the pieces is written as a text of its own first, which takes heap each time. It never stops for want of room; storage past the heap ends the program with the out-of-memory message, as `append` does.
- `shorten(b, n)` makes `b`'s length `n` and returns `n`; the next `extend` writes from there. The capacity stays and nothing is allocated. An `n` equal to the length changes nothing.
- `b` and every piece are worked out once, left to right, before anything is written: a piece that itself extends `b` has done so by the time the pieces are added.
- `zeros(n, width)` with a width written as a number from 1 to 20, and `places(x, n)` with an `n` written as one from 0 to 16, cost no more than a number as a piece; with any other they make a string first. A decimal counts as 4 pieces, and so does `places(x, 2)`, so 16 of them fit in one call (`ERR 495`); a `concat(...)` among the pieces counts as one.

**Memory.** What a program makes stays for as long as the program can still reach it: by a name, or through a field, an item, a key or a value of something it can reach. The rest is used again, and there is nothing to write for it: a loop may make texts, arrays, maps and records for as long as it runs, and only what is kept adds up. An array that grows for ever ends the program, status 1, with `herbert: line 7: out of memory (no room in the 3.5 GiB heap)`: the line that asked for more, or that called the word which did. Two things hold more than they look:

- **A little of a large text.** Nothing is ever moved, so a line that is kept stays where it was read, and what is free around it can be too small for what is asked next: some 5,000 lines cut out of as many files of 1 MB fill the heap. Copies take next to nothing: `concat(slice(s, 0, 9))`.
- **A buffer's address** that goes anywhere but straight into a call of `linux_syscall6` (the Linux interface, above) keeps its bytes for good. Take it once, of a buffer that stays, and not in a loop of a new buffer each time.

The rest is for whoever counts bytes or milliseconds:

- **What takes memory.** Working out a number (every sum, `round`, `floor`, `decimal`, `min`, `max`, `abs`), looking (`count`, `get`, `has`, `find`, `==`), cutting a text (`slice`, `letter`), `show(s)` of one text, handing on, changing in place and a tuple take none (`concat(s)` makes a copy), and neither does adding to an array, a map or a buffer that has the room. Every other word that gives a text, an array, a map or a buffer makes a new one each time, `places` by itself among them, and so do `[…]`, a record, a `for` over a map, and `print` and `write`, but for `print("one text written out")` and `write(s)` of a text.
- **How much.** A text takes its bytes, in steps of 8; a buffer some 32 more; an array 24 bytes and 8 for each word of its items (a string is 2 words, a tuple its parts together, anything else 1); a record 24 and 8 for each word of its fields; a map some 350, and for each key 24 to 40 and 8 for each word of the key and its value. What grew a little at a time can have room for as much again.
- **How long.** A record, a small array or a short text is made in 10 to 30 ns. When some 128 MiB have been made since the last time, or twice what is in use, or an eighth of the most the heap ever took, whichever is most, the program stands still while it looks for what it can still reach: some 2 ms with little in use, 5 to 25 with 100,000 texts or records, 40 to 300 with a million, 2 seconds with forty million, and 10 to 25 ms more for each GB of the most the heap ever took. One text or buffer counts as one thing, however large, and so does an array or a map of numbers. Most small tools never come to that. A program that keeps hundreds of thousands of things and must never pause keeps them as numbers, in arrays, or makes nothing new at each step: `shorten` a buffer, then `extend` it with text and numbers. (Times are from one development machine with nothing else to do.)
- **The heap** starts small on Linux (about 33.5 MiB of address space: 32 MiB initial heap plus 1.5 MiB of state and metadata) and grows in place on demand up to 3.5 GiB (or `HERBERT_HEAP_BYTES` when set in the environment), so ordinary programs no longer reserve 3.5 GiB upfront while keeping pointers unmoved across growth. Real memory is taken as it is used, and kept until the program ends: some 140 MB by a program that makes things for ever and keeps few, some three times what it keeps by one that keeps more. On bare-metal UEFI (`--target=uefi`), startup uses a 1 MiB `.bss` arena until `heap_use_physical(base_addr, byte_count)` hands over a physical RAM region discovered from the UEFI memory map, with zero Linux syscalls.

**Low-level hardware, checked arithmetic, and UEFI builtins (Stage 3).** Each is a reserved name. Pure math/narrowing builtins only give an answer (`ERR 472` behind `do`); volatile memory, port, CPU, EFI, and heap-control builtins may be called for effect.

- **Checked and narrow 64-bit integers:**
  - `checked_add(a, b)`, `checked_sub(a, b)`, `checked_mul(a, b)`: signed 64-bit arithmetic that stops with `herbert: line N: integer overflow` (status 1) on overflow.
  - `checked_u8(x)`, `checked_u16(x)`, `checked_u32(x)`, `checked_i8(x)`, `checked_i16(x)`, `checked_i32(x)`: range-checked narrowing that stops with `herbert: line N: value out of narrow range` when `x` lies outside that integer width.
  - `int_u8(x)`, `int_u16(x)`, `int_u32(x)` (zero-extended mask), `int_i8(x)`, `int_i16(x)`, `int_i32(x)` (sign-extended narrow cast), `int_sar(x, n)` (arithmetic right shift; `>>` is logical shift), `u64_lt(a, b)` (unsigned 64-bit `<`), `u64_div(a, b)` and `u64_mod(a, b)` (unsigned 64-bit division/remainder, faulting on zero divisor).
- **Volatile physical / MMIO memory (unsafe):** `mem_read8(addr)`, `mem_read16(addr)`, `mem_read32(addr)`, `mem_read64(addr)` (zero-extended for 8/16/32-bit loads), and `do mem_write8(addr, val)`, `do mem_write16(addr, val)`, `do mem_write32(addr, val)`, `do mem_write64(addr, val)`.
- **x86-64 port I/O (unsafe, privileged):** `port_in8(port)`, `port_in16(port)`, `port_in32(port)`, and `do port_out8(port, val)`, `do port_out16(port, val)`, `do port_out32(port, val)`.
- **CPU control, descriptors and interrupts (unsafe, mostly privileged):** `do cpu_cli()`, `do cpu_sti()`, `do cpu_hlt()`, `do cpu_sti_hlt()` (atomic `sti; hlt` shadow eliminating idle lost-wakeup races), `do cpu_pause()`, `do cpu_lgdt(desc_addr)`, `do cpu_reload_segments(code_sel, data_sel)`, `do cpu_lidt(desc_addr)`, `do cpu_invlpg(vaddr)`, `cpu_read_cr0()`, `cpu_read_cr2()`, `cpu_read_cr3()`, `cpu_read_cr4()`, `do cpu_write_cr0(val)`, `do cpu_write_cr3(val)`, `do cpu_write_cr4(val)`, `cpu_rdtsc()`, `cpu_rdmsr(msr)`, `do cpu_wrmsr(msr, val)`, `cpu_cpuid(leaf, subleaf, reg_idx)` (`0=eax, 1=ebx, 2=ecx, 3=edx`), `cpu_rsp()`, `cpu_rflags()`, `cpu_cs()`.
- **Pure-Herbert ISR trampolines & bare-metal panic hook:** `cpu_isr_stub_addr(vector)` returns the address of the compiler-emitted 16-byte ISR entry stub for vector `0..255` (pushing a synthetic `0` error code for vectors without a CPU error code, saving all GPRs and `xmm0..xmm3`, aligning the stack, and returning with `iretq`). `do cpu_set_isr_handler(fn)` registers a top-level void function `fn(vector, error_code, rip, rsp)`; `do cpu_set_panic_hook(fn)` registers a top-level void function `fn(kind, line, msg_ptr, msg_len)` invoked on freestanding UEFI runtime faults (`kind = 1`) and `stop()`/non-zero `process_exit` (`kind = 2`) before halting. For both hooks, the compiler statically rejects any function that can allocate on or touch the heap (`ERR 499`) so asynchronous IRQs and panic banners never re-enter the collector.
- **UEFI and physical heap:** `efi_call(fn_ptr, a0, a1, a2, a3, a4, a5)` invokes a Microsoft x64 ABI function pointer with 16-byte stack alignment, 32-byte shadow space, and Herbert register preservation. `efi_image_handle()`, `efi_system_table()`, `image_base()`, and `image_size()` expose the loaded image handles and bounds (`0`/`4194304` on hosted Linux). `heap_use_physical(base_addr, byte_count)` initializes a fixed non-growing collector arena inside caller-supplied memory (returning usable bytes, or `0` if under 64 KiB); `heap_stat(which)` reads heap metrics (`0=cap, 1=top, 2=live, 3=gc_count, 4=heap_base, 5=max`); `heap_collect_now()` forces an immediate collection and returns live bytes. Under `--target=uefi`, reachable calls to `linux_syscall6`, `stdin_read`, `clogger`, or `fwriter` are refused at compile time (`ERR 499`); see [docs/MACHINE.md](MACHINE.md).
- **What is large.** An array, a map or a buffer that is full moves into a room twice as large, and both are there while it does, so growing brings it to 1 GiB and not always further. A buffer gets more in one step, `buffer_fill(b, n, 0)` and then `shorten(b, 0)`; `stdin_read` takes the size of its input once, so 3 GB fit; and a file of any size is read in steps through one buffer, with lib `linux.read`.

**Text written over and over.** A text that grows in a loop goes into a buffer, with `extend`, and out with `freeze(b)` or lib `linux.write_out(b)`: `concat` would make all of it again at each step, so 15,000 lines joined that way take half a second to a second, and a buffer takes no time. A time of day goes into a buffer as `do extend(b, zeros(floor(s / 3600), 2), ":", zeros(floor(s / 60) % 60, 2), ":", zeros(s % 60, 2))`, and a length under an hour as `do extend(b, floor(s / 60), ":", zeros(s % 60, 2))`, with `if s < 0: do extend(b, "-") s = -s end` before it where `s` may be below zero (a show that runs over): -90 is `-1:30`, and would be `-2:30` without. A buffer's bytes go out by address and length, with no copy: lib `linux.write_out(b)` writes all of them to stdout, and ends the program with status 1 and no message when it cannot. Without the library, `linux_syscall6(1, 1, buffer_address(b), buffer_length(b), 0, 0, 0)` writes them (Example 7), as lib `linux.write_some` does after a range check. Neither of those two ends the program when a write fails or stops short: each gives back the count written or an error, and under `do` nobody sees it, so compare the result with `buffer_length(b)` as Example 7 does.

**One buffer, one style.** `buffer_set`, `buffer_copy` and the library's fixed-offset writers and readers (`text.put*`, `linux.read`) reach only the bytes below `buffer_length`: after `shorten(b, 0)` any of them that reaches a byte of `b` stops the program. So a buffer that is shortened is written at its end, with `extend`, `append` (one byte given as a number) or `buffer_fill` (a run of one byte, such as spaces up to a column), and in place only below its current length. To add another buffer's bytes, `buffer_fill(b, n, 0)` adds `n` bytes, then `buffer_copy(b, at, src, from, n)`, `at` being the length before the fill, fills them. A buffer written at fixed offsets (`text.put*`) or read into by system calls keeps its full length and is never shortened.

**What gives nothing:** `print` `write` `add` `insert` `reverse` `set` `append` `process_exit` (and `fwriter`): one of them as a value, or behind `return`, is `ERR 440` (Giving nothing, above). Brackets may go round the call, as in `do (print("hi"))`. A non-call expression after `do` is structural `ERR 205`.

**Statement calls.** `do` also takes any other call, and discards its result, if it has one: `do push(b, 72)` runs `push` for its effect, and `do remove(a, 0)` takes an item out that nobody wants. A word that changes nothing and only gives an answer is refused there: `line N: 'slice' changes nothing and gives the part; keep it, as in let part = slice(...) (ERR 472)`. It gets the diagnostics of a call that is a value: an unknown callee is `ERR 419`, a wrong argument count `ERR 420`, a type mismatch `ERR 430`. `do` must be followed by one call (`ERR 205` for `do f(1) + f(2)`), and a record construction is not a statement (`ERR 448`). `-- emit: ast-dump` shows the `do` as written. As the last thing that a function giving nothing does, `do f(x)` of another such function (or of itself) is a tail call, as `return f(x)` is where there is a value: a walk that ends in `do walk(n - 1)` takes no stack for each step (G2 has the conditions).

**Order of arguments.** A call's arguments are worked out left to right, before the call itself, so in `slice(freeze(b), 0, f(b))` `freeze` copies `b` before `f` writes to it.

**Function values.** A user function's name without brackets, or `FILE.NAME` for one in a file that a `use` line names, is that function as a value: hand it to another function, bind it with `let`, carry it in a tuple, or give it back with `return`.

```herbert
func shorter(a, b):
    return count(a) < count(b)
end

func sort_in_place(items, before):
    for i in 1 until count(items):
        let cur = get(items, i)
        let j = i
        while j > 0 and before(cur, get(items, j - 1)):
            do set(items, j, get(items, j - 1))
            j = j - 1
        end
        do set(items, j, cur)
    end
end

func main():
    let words = ["weather", "on", "desk"]
    do sort_in_place(words, shorter)
    do print(words)
end
```
**stdout:** `["on", "desk", "weather"]\n`

- A function value is called through a name: `f(x, y)`, or `do f(x)` when it gives nothing (`ERR 440` if a function that gives nothing is called as a value). Brackets stand only behind a name, so one kept in a tuple or given back by a call is named first: `let label, f = pair` or `let f = pair.1`, and then `f(x)` (`pair.1(x)` and `pick()(x)` are `ERR 205` / `ERR 207`).
- Each function has a type of its own, and the compiler makes a copy of `sort_in_place` for `shorter`, so `before(cur, ...)` is an ordinary direct call and takes no heap. A polymorphic function handed over by name, such as `func same(x): return x end`, is specialized separately for each call made through it.
- Inside a file, a bare name that no local shadows means that file's own function (or one brought in by `use NAME from FILE`), even when handed to or given back to another file that defines a function of the same name. A local or parameter holding a function hides a function of that name; a local holding a plain value does not (`let left = 4` then `left(left)` calls `func left`), and neither does a parameter that its function uses as a plain value (`if width(s) <= width:`). Calling any other parameter or local that holds a plain value is `ERR 460`.
- `main`, a word of the language (`count`, `print`, `show`, `new_map` and the rest) and a record's name cannot be handed over (`ERR 461`; hand over a function of your own that calls or makes it), and no local or parameter that holds a function may take the name of a word of the language or of a record (`ERR 461`).
- One name or result cannot stand for two different functions (`ERR 430` when reassigned, when two paths meet after an `if` or loop, or when two `return`s give back different functions). Functions have no written type (`ERR 211`), so they do not go into a record's field, an array, a map or a constant (`ERR 430`, `ERR 436`, `ERR 471`, `ERR 482`), and they cannot be compared, added (`ERR 430`), written out as text (`ERR 470`, which suggests `NAME(...)` when a call's result was meant) or given back from `main` (`ERR 432`).

**Iteration.** `for` goes through items or counts, and `while` repeats its body as long as a bool is true:

```herbert
func main():
    let stories = ["cold open", "weather"]
    for i, story in stories: do print(i + 1, " ", story) end
    let spaces = 0
    for story in stories:
        for c in story:
            if c == ' ': spaces = spaces + 1 end
        end
    end
    let sum = 0
    for n in 1 until 5: sum = sum + n end
    let left = 100
    while left > 5: left = floor(left / 2) end
    do print((spaces, sum, left))
end
```
**stdout:** `1 cold open\n2 weather\n(1, 10, 3)\n`

- `for NAME in ITEMS` goes through an array's items in order, or the bytes of a string or a buffer (all of its
  `buffer_length`), each an int; `for PLACE, NAME in ITEMS` also gives each one's place, from 0. As text, the byte at
  `i` is `letter(c)`, and `do append(b, c)` adds the byte `c` to a buffer. Of two names the first is always the
  place: an item that is a tuple is taken apart inside, `for t in results: let name, votes = t`.
- `for KEY, VALUE in MAP` goes through a map in its order, as it was when the loop began: a key that the body puts in or
  takes out, or another value that it `set`s for one, this loop does not see. A value that is shared, such as an array or
  a record, is the one in the map and no copy, so what the body changes in it is seen. A map takes two names (`ERR 451`);
  its keys alone are `for key in keys(m)`.
- `for NAME in START until STOP` counts up by one from START and leaves STOP out; when STOP is not above START it makes
  no pass. Both may be below zero: `for i in -3 until 3` counts from -3 to 2, and `for i in 0 until count(a) - 1`, over
  the gaps between items, makes no pass for an empty array. To count down write `for i in 0 until 3` and use `(3 - i)`;
  two plain numbers the wrong way round, as in `3 until 0` or `3 until -3`, are `ERR 219`. For another step use `while`.
- The header is worked out once, left to right, before the first pass: the items and how many there are, or START and
  then STOP. So items added inside the loop are not visited, and a name in the header may get another value there
  without changing the loop. The items themselves are read as they are by then: one replaced with `set` ahead of the
  loop, or the new bytes of a buffer shortened and filled again. A pass whose place has been shortened away stops the
  program at the `for`'s line, in `get`'s words.
- `remove`, `insert`, `reverse` or `shorten` on the very array that the loop goes through, or `shorten` on its buffer,
  would move the items under it and is refused (`ERR 475`), unless the loop is left behind it with `break` or `return`,
  whatever way the program takes from there. Collect what to keep in a new array, or go through a copy,
  `for x in slice(a, 0, count(a))`. Only the name or the field that the `for` itself names is looked at, and not what a
  function that is called does.
- The names belong to the loop: they are new, end with it, and only the loop changes them. Assigning one is `ERR 450`.
  A record is the item itself, so `NAME.FIELD = e` changes it; put another item in its place with
  `do set(ITEMS, PLACE, …)`. A name that already has a value is `ERR 452` (Names, above). To keep a place found, make
  a local before the loop and assign it before `break`.
- `break` leaves the innermost loop, `for` or `while`; `continue` goes on with its next pass, in a `while` with its
  condition. What follows either in the same body never runs, as after `return`, which leaves the function: the way out
  of two loops at once. A loop may make no pass, so a function that gives a value from inside one needs a `return` after
  it too, for when nothing was found (`ERR 406`), but not after `while true:` with no `break` of its own. Outside a
  loop `break` and `continue` are `ERR 218`.
- Refused too: a `for` header of any other form (`ERR 216`), one that lacks a value (`ERR 204`) or only the `:` at the
  end of its line (`ERR 215`), `to` where `until` belongs on that line (`ERR 217`), items that are not an array, a map,
  a string or a buffer (`ERR 451`), a START or STOP that is not an int (`ERR 430`, `490` for a decimal) or a `while` condition that is not a bool
  (`ERR 430`), and an empty body (`ERR 214`).
- In every loop a `let` inside the body is not visible after `end`, and rebinding keeps a local's width (`ERR 433`). A
  local's class may change within a pass, but must be the entry class again at the body's `end` and at each `break` and
  `continue` that is reached (`ERR 430` at the loop's line), so an `int` local cannot leave a loop a `bool`.

A loop can also be a helper that tail-recurses on an index with an accumulator:
```
func loop(i, n, acc):
    if i >= n:
        return acc
    end
    return loop(i + 1, n, acc + i)
end
```
Tail-call optimization is **conditional**, not a general language guarantee yet. The compiler needs a recognized tail position and matching flattened **argument and return** widths (two functions that never come back match in what they return). The loop idiom above meets those conditions; unequal-width mutual tail calls are compiled as ordinary calls, use the hardware stack and overflow (G2). Strings and tuples may occupy more than one machine word, so source parameter count alone is not the criterion. **Non-tail** recursion also uses the hardware stack — see G2. The compiler does not diagnose every unsupported tail-call shape.

## 4. THE I/O IDIOM — how a program prints its result

Normal result rendering, raw output, and explicit process termination:

**(a) When `main()` returns normally, its value is auto-rendered to stdout, followed by a single `\n`.** To print an integer, just `return <int-expr>` from `main`. A `main` that gives nothing prints nothing here and ends with status 0. Explicit process termination in (d) bypasses this renderer. If writing the result fails (stdout closed, a full device, an I/O error), the program prints `herbert: cannot write output (error N)` on stderr, `N` being the Linux errno (9 for a closed stdout, 28 for a full device), and exits with status 1. A reader that has gone away still ends the program by SIGPIPE, as it ends standard tools; only with SIGPIPE ignored or blocked does the write fail, with error 32. The message is best effort: with stderr closed too the 1 is silent, and with stderr a pipe whose reader has gone the program is killed by SIGPIPE (status 141 in a shell) unless SIGPIPE is ignored or blocked; the division, full-stack and heap messages behave the same way. A failed `print` or `write` call prints the same message and ends the program with status 1.
- `int` → its digits, e.g. `42\n` or `-42\n`; `decimal` → the same with a point, `2.5\n`
- `bool` → `true\n` / `false\n`
- `string` → **with surrounding double-quotes**, e.g. `"hello"\n`
- `tuple` → `(a, b, c)\n` with `", "` separators
- `main` may **not** return an array, a map, a buffer, a record or a function (ERR 432).
- **Render-word cap:** an aggregate (tuple) return must flatten to **2..15 words** — `int`=1 word, `decimal`=1, `bool`=1, `string`=2, nested tuple = sum of children. `>15` → ERR 432 (15 ints OK; 16 ints or 8 strings → ERR 432).

**(b) `do print(...)` and `do write(...)`** — the way to write anything (section 1). Each call is one write to stdout, made at once: nothing is kept back, so what a program wrote before it stopped is there, and one that writes millions of short lines goes faster when it collects them in a buffer. A program that uses them, in `main` or in anything `main` calls, may not also give a value back from `main`, for that would be printed after everything else (`ERR 474`): leave the `return` out, or end with `do process_exit(n)` where a status is wanted. Millions of short lines go out faster from a buffer (§3, Text written over and over; Example 7).

**(c) `stderr_write(bytes)`** — a value builtin taking one string; writes raw bytes to stderr, adding nothing. Returns integer zero after complete transfer, otherwise a positive Linux errno; the result is not a byte count. It retries interrupted writes (EINTR) and advances after partial writes. Empty input succeeds without a syscall; zero progress on nonempty input returns EIO (5). An error can occur after a partial transfer, so retrying the whole message may duplicate bytes. SIGPIPE handling is inherited and can terminate the process on a broken pipe instead of returning an error. Bind the result with `let` to see the status, or write `do stderr_write(...)` to discard it.

**(d) `do process_exit(status)`** — takes one integer and exits with its low eight bits as process status; there is no main-result rendering. Unlike `return 7` (stdout `7\n`, process status 0), `do process_exit(7)` produces status 7. It is a void builtin, never a value, and it ends its path: no `return` is needed after it, and what follows it is checked and left out (§3, Calls that never come back).

**(e) `do fwriter(bytes)`** — writes the string to the fixed file name `a.out` in the current directory, the same way the compiler publishes its own output. It creates an exclusive temporary `.herbert*.tmp` file through an opened descriptor of the current directory, with an unpredictable name from Linux `getrandom` (if that fails there is no weaker fallback); it handles partial writes and tries a call that Linux interrupts (EINTR) again, without limit; a `getrandom` or a write that gives nothing fails the publication; it checks `fsync` and `close` (Linux `close` is never retried, even after EINTR), then renames the finished file over `a.out`. Creation uses mode 0644 subject to the process umask; replacing an earlier output also resets its mode, executable bits included. Every failure before the rename leaves the previous `a.out` intact, attempts to remove its own temporary file, prints `compiler: output publication failed` on stderr and exits 1; it is not a general file API. The rename replaces a symlink named `a.out` itself, without following it; its target and other hard links to an old output are untouched. Concurrent writers each publish a complete file, and the last successful rename wins. The directory must be trusted: this assumes no other writer maliciously replaces the private temporary entry. Publication is atomic for readers, not durable against power loss; a killed process or failed cleanup can leave a `.herbert*.tmp` file. Closing the directory descriptor after a successful rename is cleanup only and cannot undo the output. If the error message itself cannot be written, the process still ends; an inherited SIGPIPE may end it by signal instead of status 1.

**Input:** prefer `stdin_read()`, which takes no arguments and returns `(errno, bytes)`, an `(int, string)` tuple. Zero errno means a complete read through EOF, including empty or binary input; a positive Linux errno means failure, and the returned string is then empty, never a partial prefix. Short reads continue and EINTR is retried; EAGAIN (a nonblocking descriptor with nothing to read) is an error, not a request to wait. The compiler itself reads its source this way before it looks at the first line. The result is one text of the whole input, not a streaming interface; it is read into what of the heap was never used. At heap capacity a one-byte probe distinguishes exact-fit EOF from excess input; excess consumes that byte and returns errno 12 (ENOMEM) with an empty string. A failure does not roll back the stream or give back bytes already consumed, and takes no heap. Nothing promises that a further allocation succeeds after an exact-fit read. A failure to reserve the heap happens before `main` and is outside this result. `do stdin_read()` reads to EOF and discards the bytes and the status; it is still the one input operation.

Use **at most one syntactic input operation in `main`**, then pass its string to helpers. The limit counts `clogger` and `stdin_read` together, including occurrences in mutually exclusive branches or after a return. Multiple input operations produce ERR 411; a reached helper containing one produces ERR 404 (a helper nothing calls is not checked). `clogger()` remains available with its older string-only result; new programs that want to handle an error themselves should use the checked interface. A failed read in `clogger()`, whether in its read loop or on its one-byte probe at the exact end of the heap, prints `herbert: cannot read standard input (error N)` on stderr (best effort, as in §4(a)) and ends the program with status 1; input larger than the heap left ends it with the out-of-memory message and exit status 1 (where `stdin_read` returns errno 12).

```herbert
func main():
    let input = stdin_read()
    if input.0 != 0:
        do stop("cannot read standard input")
    end
    do print(count(input.1), " bytes")
end
```

**Files and the command line.** The language itself reads only standard input. The rest comes from the library, the files in `lib/`. Most programs begin with **the everyday library**: with `use files, program, random, text` at the top of the file, `program.arguments()` is an array of what was typed after the program's name, `files.lines(path)` and `program.lines()` are arrays of the lines of a file and of standard input, `program.options` reads options such as `--top 20` by the lines of the help page, `files.save(path, text)` writes a file whole or not at all, and `text.split`, `text.replace`, `text.whole`, `text.number`, `text.left` and `random.below` do what they say; with `use clock, csv, json, terminal` as well, `csv.read(path)` is a spreadsheet's table and `json.read(path)` a feed, `clock.today()` is the date and `terminal.open()` takes the window over. A call that cannot do its work ends the program with a line that names the file or the text; `files.try_save` gives a program that must go on the same line back. [lib/README.md](../lib/README.md#the-everyday-library) has a whole program and every function, and Example 9 is another. Below it, `lib/linux.herb` has the environment and Linux's other services, which give their errors back instead, and `lib/text.herb` reads lines, fields, words and numbers out of a string without taking heap (Example 8), and out of a buffer.

## 5. THE COMPILE + RUN COMMAND

```sh
herbert run show.herb one two      # builds the program and starts it, with these words
herbert build show.herb            # makes a program that stays, show; or: herbert build show.herb to NAME
herbert check show.herb            # only looks for mistakes
```

`./build/forge install` in the checkout puts the command in `~/.local/bin`, and `./build/forge herbert` makes `./build/herbert`, which does the
same from there. `herbert` alone says its three uses. The [build guide](BUILDING.md) has the rest: where files are looked
for, what is written over, and `./build/forge program`, which builds without the command. The direct compiler interface follows.

The seed reads all of its source on **stdin** before parsing or choosing an emit route (a filename argument is IGNORED — passing a filename with empty stdin gives ERR 429), writes the ELF to **`./a.out` in the cwd** exactly as `fwriter` publishes (§4(e)), and on success prints just `0` and a newline to stdout and exits 0. It writes that marker after publication, with SIGPIPE blocked (G9 says what happens when the marker cannot be written). **`a.out` is created with mode 0644 subject to umask (for example 0600 under umask 077), without execute permission; use `chmod +x` before running it.** Never modify the committed seed; always work on a copy.

```sh
# From the product checkout; change this to your source file.
SOURCE_FILE=my-program.herb
(cd bootstrap/seed && sha256sum -c gen1.seed.sha256) &&
HERB_WORK=$(mktemp -d /tmp/herbert-example.XXXXXXXX) &&
cp bootstrap/seed/gen1.seed "$HERB_WORK/seedbin" &&
cp "$SOURCE_FILE" "$HERB_WORK/prog.herb" &&
chmod u+x "$HERB_WORK/seedbin" &&
printf '0\n' > "$HERB_WORK/expected.stdout" &&
(cd "$HERB_WORK" && ./seedbin < prog.herb > compile.stdout 2> compile.stderr) &&
cmp "$HERB_WORK/expected.stdout" "$HERB_WORK/compile.stdout" &&
test ! -s "$HERB_WORK/compile.stderr" &&
chmod u+x "$HERB_WORK/a.out" &&
(cd "$HERB_WORK" && ./a.out)
# Source, compiler and compiler streams remain in HERB_WORK for inspection.
```

**"Did it compile?"** Require **all** of: a fresh ELF `a.out` in the clean directory, compiler exit status 0, exactly `0\n` on compiler stdout, and empty compiler stderr. Neither exit status nor absence of the word `ERR` alone proves success. `./build/forge answers` checks that envelope for every case and runs the accepted programs. `./build/forge cli` additionally checks preservation of prior output, links and publication failures.

The compiler checks input errors before generating any output. The complete envelope is still useful when invoking a candidate compiler or diagnosing a damaged toolchain. A preserved old output must never be run after a failed invocation.

## 6. GOTCHAS (front-loaded — newcomers WILL hit these)

- **G1 — A range leaves its STOP out.** `for i in 1 until 11` counts from 1 to 10, and `for i in 0 until count(a)` visits every place of `a`. There is no `to`, and the loop's name cannot be read after its `end` (§3, Iteration).
- **G2 — Tail form is necessary, not sufficient for bounded stack.** Non-tail recursion (`n + rest`, `n * fact(n-1)`) uses the hardware stack. So can mutual tail calls whose flattened argument widths differ: they are compiled as ordinary calls. Stack-overflow depth depends on program layout and host limits; there is no portable safe-depth number. Two measured points at the default 8 MiB stack (`ulimit -s 8192`): Example 2's `sum` ran 200,000 calls deep and died by 212,500 (about 40 bytes of stack a call), and two functions of three and four parameters tail-calling each other ran 100,000 steps and died by 125,000. An overflow stops the program with `herbert: line N: the stack is full: too many calls inside calls` on stderr (with the file name too in a program made of files, naming the `func` line of the function whose calls filled the stack, or the earliest in the source when several leave frames in the recursion; best effort, as in §4(a)) and exit status 1: `main`'s result is not printed, and only what the program wrote before appears. Another bad address, or signal 11 sent from outside, still ends the program by SIGSEGV (status 139 in a shell). For deep work, write a loop, which uses no stack per step; where recursion is the natural shape, use a tested equal-width tail-recursive form (`return f(...)`, or `do f(...)` as the last thing in a function that gives nothing).
- **G3 — `rising`, `slice` and their like change nothing.** `a = rising(a)` puts `a` in order; `do rising(a)` would throw the new array away and is refused (`ERR 472`). `do reverse(a)`, `do insert(…)`, `do shorten(…)` and `remove(…)` change the array itself.
- **G4 — The render cap (ERR 432).** `main` returns int/decimal/bool/string OR a tuple of ≥2 renderables flattening to 2..15 words. Arrays, maps, buffers, records and functions as the result or as any tuple element → ERR 432: `do print(...)` writes values that have text, and `do print(freeze(b))` a buffer. Strings render **quoted** on normal return; `process_exit` terminates before rendering. The refusal names the type that `main` gives back; for a tuple it means one past 15 words, or one that holds an array, a map, a buffer, a record or a function.
- **G5 — `/` gives a decimal, `floor(a / b)` rounds down, and an int has an end.** `get(a, count(a) / 2)` is refused (`ERR 490`): write `get(a, floor(count(a) / 2))`. A comparison takes a decimal without a word, and there old habits go wrong: `n / 2 * 2 == n` is true for odd numbers too, and `n / 10 == 3` for 30 alone, so ask `n % 2 == 0`, and `floor(n / 10) == 3`. A loop that counts the digits of 4321 with `while n / p > 0`, `p` ten times as large each time, makes 19 rounds and not 4: ask `while floor(n / p) > 0`. `floor(-7 / 2)` is -4 and `-7 % 2` is 1 (§3, Whole numbers). So `floor(-1 / 10)` is -1, and a loop that divides until 0 is left never ends for a number below zero: take its sign off first, and ask `while n > 0`, which ends for the smallest number too, whose opposite is itself. Past 9223372036854775807 comes -9223372036854775808, without a word: where a sum may get that large, ask before you add.
- **G6 — Checked input belongs in `main`.** Bind `let input = stdin_read()`, handle `input.0`, then pass `input.1` to helpers. More than one input operation produces ERR 411; a reached helper containing one produces ERR 404.
- **G7 — `do` stands in front of a call on a line of its own.** `do print("x")`, `do add(a, x)`, `do set(a, i, x)`; without it the line is refused (`ERR 212`). `let x = add(a, 1)` → ERR 440, as for any function that gives nothing. `extend` and `shorten` give the new length back, `remove` what it took out: write `do extend(b, …)` when that is not wanted. To call any function only for its effect, write `do f(x)` rather than binding a name you never read.
- **G8 — Tuple `.N` must be an in-range integer literal**, checked at compile time (`t.99` on a 3-tuple → ERR 431).
- **G9 — Preserved old output.** A failed compilation leaves the previous `a.out` untouched. Check compiler status and its complete success envelope before executing the result; file existence alone cannot distinguish an old executable from a new one. A status 1 can also come after the new output is written, and then the new output stays: a hosted compile that cannot write its `0` marker (stdout closed, full or read-only, its reader gone, or any other write failure) says `compiler: output published, but the success marker could not be written` on stderr, best effort (with stderr closed or gone too, the 1 is silent), and leaves the new, complete `a.out`. A rejection, an input error or a publication failure always preserves the previous output.
- **G10 — Syntax shape.** `func name(args):` … `end`; `if cond:` / `elif cond:` / `else:` … `end`; `let x = …`; entry point `func main():`. Char literals `'K'`, `'\n'` are int byte values. Strings and chars take the escapes `\n` `\t` `\r` `\0` `\\`, plus `\"` in a string and `\'` in a char, and `\x` followed by exactly two hex digits (`0`–`9`, `a`–`f`, `A`–`F`, either case), which is that byte: `"\xc3\xa9"` is the two bytes of é, `'\xff'` is 255, and `"\x5cn"` is a backslash and an `n` (a byte written this way escapes nothing). When the two bytes after `\x` are not both hex digits, whatever they are (a quote, a newline, the end of the source), the literal is refused with `line N: \x needs two hex digits (ERR 111)`; a capital `\X` is an unknown escape (ERR 104). `main`'s rendered string shows a tab, carriage return or NUL as the raw byte, and a newline, double quote or backslash as `\n`, `\"` or `\\`. In a string, write `\x00` for a zero before a digit and `\x1b` for escape. Close the quotes on the same line. A comment runs from `--` to a newline or the end of the file; a carriage return with more of the comment behind it is refused. Blank space is the space, tab, carriage return and newline bytes only. A name starts with a letter or `_` and goes on with letters, digits and `_`. The two-byte operators are `==` `!=` `<=` `>=` `<<` `>>`; any other operator followed by `=` or by itself is two operators.
- **G11 — Known size limits of the compiler.** Nesting is counted in levels: a bare name or literal is level 1, and each operator, call, field or tuple access, tuple, array or record construction, `if`, `while` and `for` around it adds one (a type name, such as the `int` in `new_array(int)` or in `new_map(string, int)`, adds nothing; an item of a map written out stands three deeper than the map). Every node is counted, including code in a function nothing calls and statements after a `return`. Past 2,000 levels the program is refused with `ERR 405` at the first node past the limit: a flat sum of 2,000 terms compiles and 2,001 terms does not, and 1,999 nested `if t:` around `return 7` compile where 2,000 do not (a comparison in the condition, or a deeper innermost statement, is a level more). The check runs before the function-table, record and type checks, so such a program gets `ERR 405` even when it has another fault as well. The same limit applies to `ast-dump`. On the left of `=` the field that takes the value adds no level. The limit assumes the 8 MiB default stack: the compiler recurses once per level, and once for each function in a row of calls. The worst shape known needs about 5.8 MiB of it: 4,094 functions that each call the next, the first 1,000 from inside a `for` and the last from inside 1,996 of them, and then one with 1,996 nested `if`s. Nested `for`s alone need 3.2 MiB, 1,999 nested `if`s 2.3, as many nested calls 2.0, and a chain of 4,090 functions that each call the next 2.4; on a smaller stack the compiler can still run out of stack below the limit and stop with its full-stack message and status 1, leaving any previous `a.out` untouched. A constant counts as what stands behind its `=`, and as level 1 where it is used, or 2 with its file in front (`deck.size`), and a row of constants made of each other may be of any length. A program is made of at most 16,383 files (`ERR 483`), and in a program made of files a function that is compiled stands within the first 2,097,151 lines of its own (`ERR 405`); one plain text may be longer. The parser runs before the check and recurses too, for grouping and type brackets as well, which are no level: more than 3,000 brackets, round or square, and blocks open at one place inside a function (the function itself does not count) are refused with `ERR 405` there, in either mode (the deepest shape found, a call after an operator of every kind, takes 6.2 MiB of the parser's stack at 3,000). A flat sum does not nest that way: 1,000,000 terms are refused with `ERR 405`. Records may hold one another in a row of any length, each inside as many brackets as that: 4,000 in a row compile in under a second (duplicate-name checking is linear via hash map). Also not refused with an `ERR` code yet: about 69,000 `not`s or minus signs in a row fill the compiler's stack and stop it with its full-stack message and status 1. Some shapes are slow: 36,000 `let`s in one function take 7 s, and 10,000 of `let a, b = t` take 16 s; calls with many arguments, nested deep with the nested call as the last argument (eight arguments nested 1,999 deep take 4 s, and 32 nested 1,000 deep 21 s; nested as the first argument they take no time); and a row of names, each given a tuple that holds the one before (`let b = (a, 1)`, then `let c = (b, 1)`, and so on): 200 names take 4 s, and 400 more than a minute. So are letters of a text that come round loops by the hundred: 200 names of one loop that hand one on, each to the name on the line above, take 0.15 s, and 800 take 8 s; 300 loops in each other, each with a name of its own for one, take 1 to 3 s, and 600 take 6 to 21 s. A long row of calls is not, each of a new function and given what the one before gave (`x = f1(x)`, then `x = f2(x)`, and so on), outside a block or inside, nor is a chain of functions that each return a call of the next: 3,000 of either compile in under 0.2 s. With more than 100 blocks open around it, those that the calls leading to it stand in counted too, such a row is slow (3,000 steps take 5 s). A program may have at most 65,536 function instances, counting `main`, each copy of a polymorphic function and the functions behind the words of section 1. A map written out or a call of `rising` can bring in several of these. In all, 65,536 compile, and 65,537 or more are refused with `ERR 441` at the call that makes the last, in words that name the limit. A type that a function is given may be nested at most 256 deep: a number, bool, string, buffer or any record is 1 deep, and a tuple, an array or a map deeper than its deepest part, by one, a map by two. A word that writes a record out (`print`, `show`, `concat` and the like) is given each of its fields by itself, so a field nested more than 256 deep is refused there too. A call that gives a deeper one is refused with the same `ERR 441` at that call's line. So a function that calls itself with a larger type each time (wrapping its argument in one more tuple, say) is refused too, in words that name the limit, when it comes to either: in under 0.01 s for that one, in 1.2 s for one of 26 lines with 89 calls of itself, and later the longer the function is. A row of calls that comes to an end within both compiles. A value that no function is given may be nested deeper, but the words of section 1 are functions here: `print`, `show`, `==`, `rising`, `insert`, `remove`, `reverse`, `slice` of an array, `get` with a third value and a map written out refuse a type nested deeper than that; the second array of `rising(a, by)` and of `falling(a, by)` may be nested one level less, 255, for each of its items is put in a pair with its place. A tuple nested 254 deep is written by a program that takes 0.2 s to compile. (Times are from one development machine.)
- **G12 — `==` takes two of one kind.** `3 == 3.0` is true, for both are numbers; `"3" == 3` is refused (`ERR 430`), and so is `a == b` for arrays, maps, buffers and functions, and for a tuple or a record with one in it. A char is an int, so `get(s, 0) == 'n'` is right and `get(s, 0) == "n"` is refused.
- **G13 — A letter is a number.** `for c in s: do print(c) end` is refused (`ERR 473`), and so is `print('a')`: `letter(c)` is the letter, and text goes in double quotes (§1, Letters). `s + "x"` is refused too (`ERR 430`): `concat(s, "x")` joins texts. A value of the wrong kind given to a library function is marked in your call, and the lines of `lib/text.herb` that hand it on and use it come below; for some, such as `"|"` where the byte `'|'` belongs, it is the other way round ([lib/README.md](../lib/README.md#function-tables)).
- **G14 — `do shorten(b, 0)` before rewriting a reused buffer.** `extend` adds to the end, so without it each pass keeps the text of the passes before: the buffer grows every time, and every earlier line shows again on the first repeat.
- **G15 — A record in an array is the record itself, not how it was then.** After `do add(history, till)`, a line `till.cash = 0` changes the one in `history` too, for it is the same one. To keep yesterday's figures, make a new record. If `sales` is an array of numbers, give the new record its own array too, with `do add(history, Till(till.cash, slice(till.sales, 0, count(till.sales))))`. Otherwise a sale added today changes yesterday's figures.

## 7. WORKED EXAMPLES (full source + exact stdout — all proven through the seed)

### Example 1 — minimal int return
```herbert
func main():
    return 40 + 2
end
```
**stdout:** `42\n`

### Example 2 — non-tail recursion with a base case
```herbert
func sum(n):
    if n == 0:
        return 0
    else:
        let rest = sum(n - 1)
        return n + rest
    end
end
func main():
    return sum(10)
end
```
**stdout:** `55\n`

### Example 3 — a counting loop
```herbert
func main():
    let acc = 0
    for i in 0 until 2000: acc = acc + i end
    return acc
end
```
**stdout:** `1999000\n`  *(sum 0..1999)*

### Example 4 — if/elif/else dispatch + tuple render
```herbert
func classify(n):
    if n == 0:
        return 100
    elif n == 1:
        return 200
    elif n == 2:
        return 300
    elif n == 3:
        return 400
    else:
        return 999
    end
end
func main():
    let r0  = classify(0)
    let r1  = classify(1)
    let r2  = classify(2)
    let r3  = classify(3)
    let r99 = classify(99)
    return (r0, r1, r2, r3, r99)
end
```
**stdout:** `(100, 200, 300, 400, 999)\n`

### Example 5 — a map of arrays, the `do` that makes one first
```herbert
func main():
    let shifts = [("Ann", "mon"), ("Bo", "mon"), ("Ann", "tue")]
    let days = new_map(string, array(string))
    for shift in shifts:
        let name, day = shift
        if not has(days, name): do set(days, name, new_array(string)) end
        do add(get(days, name), day)
    end
    for name in rising(keys(days)): do print(name, ": ", join(get(days, name), ", ")) end
end
```
**stdout:** `Ann: mon, tue\nBo: mon\n`

### Example 6 — a rundown line cut into its stories with `slice`
```herbert
func main():
    let rundown = "cold open|weather|sports"
    let from = 0
    for i in 0 until count(rundown) + 1:
        if i == count(rundown) or get(rundown, i) == '|':
            do print("- ", slice(rundown, from, i))
            from = i + 1
        end
    end
end
```
**stdout:** `- cold open\n- weather\n- sports\n`  *(each story is a slice of the one string; the library's `text.split` gives an array of them)*

### Example 7 — lines written into one buffer
```herbert
func main():
    let rundown = "cold open|weather|sports"
    let line = new_buffer()
    do buffer_fill(line, 64, 0)
    do shorten(line, 0)
    let stories = 0
    let from = 0
    for i in 0 until count(rundown) + 1:
        if i == count(rundown) or get(rundown, i) == '|':
            stories = stories + 1
            do shorten(line, 0)
            do extend(line, zeros(stories, 2), " ", slice(rundown, from, i), "\n")
            if linux_syscall6(1, 1, buffer_address(line), buffer_length(line), 0, 0, 0) != buffer_length(line): do process_exit(1) end
            from = i + 1
        end
    end
    do print(stories, " stories in ", count(rundown), " bytes")
end
```
**stdout:** `01 cold open\n02 weather\n03 sports\n3 stories in 24 bytes\n`  *(each line is written into the one buffer made before the loop and goes out by its address and length, with no copy, and a write that fails or stops short ends the program with status 1, as `print` would)*

### Example 8 — a news tool: how long each story reads
A line of the input is `slug|copy`, read at three words a second, rounded up.
```herbert
use clock, linux, text

func read_time(copy):
    let words = 0
    let word = text.word_at(copy, 0)
    while count(word.0) > 0:
        words = words + 1
        word = text.word_at(copy, word.1)
    end
    return floor((words + 2) / 3)
end

func main():
    let s = linux.input(stdin_read(), "readtime: cannot read standard input\n")
    let out = new_buffer()
    let total = 0
    let at = 0
    while at < count(s):
        let line = text.line_at(s, at)
        at = line.1
        if text.how_many(line.0, '|') != 1: do stop("not slug|copy: ", line.0) end
        let seconds = read_time(text.nth(line.0, 1, '|'))
        total = total + seconds
        do text.add_left(out, text.upper(text.first(text.trim(text.nth(line.0, 0, '|')), 12)), 14)
        do text.add_right(out, clock.duration_text(seconds), 5)
        do extend(out, "\n")
    end
    do text.add_left(out, "TOTAL", 14)
    do text.add_right(out, clock.duration_text(total), 5)
    do extend(out, "\n")
    do linux.write_out(out)
end
```
Given `council vote|The council votes tonight on the new water rate. It would rise four percent.` and ` weather |Rain by six, then clearing.`, a line each, it prints:
```
COUNCIL VOTE   0:05
WEATHER        0:02
TOTAL          0:07
```
*(each line, field and word is a cut of the one input, and only the capitals, the times and the page take heap. Every library function is tabled in [lib/README.md](../lib/README.md).)*

### Example 9 — the same tool on the everyday library
This is the way to write it; Example 8 shows the pieces underneath.
```herbert
use clock, program, text

func main():
    let total = 0
    for line in program.lines():
        let slug = text.upper(text.first(text.trim(text.before(line, "|")), 12))
        let seconds = floor((count(text.words(text.after(line, "|"))) + 2) / 3)
        do print(text.left(slug, 14), text.right(clock.duration_text(seconds), 5))
        total = total + seconds
    end
    do print(text.left("TOTAL", 14), text.right(clock.duration_text(total), 5))
end
```
Given the same lines it prints the same page. In `readtime.herb`, `herbert run readtime.herb < stories.txt`, a line with no `|` stops it in words: `readtime: there is no "|" in "council vote"`. A line with two of them is refused by Example 8 alone, which counts them: here all that stands behind the first is the copy, as `text.after` gives it.

## 8. The first lines that are no comment

**`-- part: PATH`.** The compiler opens no file. The `herbert` command goes after the `use` lines, and gives it a program as one text, each file behind a
line that starts `-- part: ` and goes on with its path, the program's own file last. The order of the others makes no
difference. Whoever starts the compiler by itself writes the same:

```
-- part: deck.herb
constant size = 52
-- part: show.herb
use deck

func main():
    do print(deck.size)
end
```

- Such a source is known by its first line. In any other a line `-- part: ...` is a comment, and all of the text is one file,
  without a name.
- The path is what a refusal shows, and its last piece is what a program that stops shows. Its normalized path without `.herb` identifies the file for `use folder/part` and duplicate-path checking; its leaf without `.herb` is its default qualifier. Same-basename files in distinct directories are permitted. The lines of each file are counted from 1. A carriage return in front of the end of a part line is no part of the path, as it is none of any other line.
- A line of a file that itself starts `-- part: ` would start another one: put a blank in front of it.

**`-- line: [PATH] N`.** A column-1 pragma for code generators and sister front ends (such as Walker) that maps subsequent physical lines back to an original source file and line number:
- `-- line: N` sets the logical line of the **next** physical line to `N` (`N >= 1`), keeping the current logical file.
- `-- line: PATH N` sets the logical file display path to `PATH` (spaces inside `PATH` are supported; the last space separates `PATH` from `N`) and sets the logical line of the next physical line to `N`.
- Both compile-time diagnostics (`PATH line N: ...`, while keeping the physical line excerpt and caret aligned) and runtime faults (`get` bounds, division by zero, `checked_*`, OOM, stack overflow, and freestanding UEFI `stop()` panics) report the mapped logical file and line number. Hosted Linux `stop(...)` retains §1's `<program>: <message>` prefix without a file/line location.
- Any `-- line: ...` comment that does not end in a positive decimal integer `>= 1` (for example `-- line: see below`) is ignored as an ordinary comment.

**`-- emit: ROUTE`.** A source whose first line starts with the nine bytes `-- emit: ` is not an ordinary program with a comment on top: the
rest of that line names a compiler route, and the compiler has one route.

- **`-- emit: ast-dump`** is an inspection route: it writes the parsed tree to stdout, then the `0` success marker,
  and publishes no `a.out`. The line must be exactly that, ended by a newline or by the end of the input. The route
  checks for mixed bit signs and applies both nesting limits (G11). It does not ask for a `main`: `-- emit: ast-dump` as the whole input prints
  `(program)`. It first runs the checked lexer and parser, so lexically or structurally malformed source gets the same
  located diagnostic as a hosted compile; the tree it then builds still comes from the unchecked parser.
- **Any other route name is refused**, before the rest of the source is looked at, with status 1, empty stdout and no
  new `a.out`:

  ```
  program: there is no emit route 'NAME'; the only one is ast-dump (ERR 443)
  ```

  `NAME` is everything after `-- emit: ` up to the end of the line, so `ast-dump` followed by a space, or by the
  carriage return of a CRLF line ending, is refused too.
- A `-- emit:` line that is not the first line, or does not start with exactly `-- emit: `, is an ordinary comment.

The routes the compiler once had for the paused operating-system experiments, and the builtins that only those routes
used (`boot_read` `input_byte` `module_byte` `sys_read` `sys_write` `output_byte` `yield` `bufbase` `bufget` `bufset`),
are not in it. Those ten names are ordinary names now: a function may have one, and a call to one that no function
defines is `ERR 419`. All of that work is kept at git tag `os-experiments-2026-11-09`.
