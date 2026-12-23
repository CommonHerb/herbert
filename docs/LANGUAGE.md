# Herbert language guide

This is the practical guide to ordinary hosted Herbert on Linux/x86-64: what the compiler accepts, what it refuses and
with which error, how a program reads and writes, and the known limits. Use the source and committed seed from this
same checkout; the seed integrity pin lives in `bootstrap/seed/gen1.seed.sha256`. This guide is not a guarantee that
every malformed program is diagnosed cleanly. What the tests check, and their limits, is in
[VERIFYING.md](../VERIFYING.md).

For a small tool that reads a file or its input and prints a page, look at Example 9 first: it is written on the
everyday library (section 4, Files and the command line).

Sections 1–7 cover hosted programs, and every example in them is a complete program for the hosted compiler (Examples 8
and 9 with library units in front). Section 8 covers a first line that starts `-- emit: `: the `ast-dump` inspection
route, and the refusal of any other route name.

## 1. What Herbert is

Herbert is a small, self-hosting statically-typed language whose gen-1 **seed is a compiler** (a freestanding x86-64 ELF): it reads Herbert **source on stdin** and writes a compiled native executable to `./a.out`. A program is a sequence of `func` definitions (and optional `record` declarations) with a zero-argument `func main()` entry point; what it gives back is printed, and a `main` that gives nothing prints nothing. Iteration is a `for` or `while` loop, or recursion. The seed implements the native subset described below; semantic coverage and runtime resource handling are not complete.

## 2. THE SEED-NATIVE SUBSET (accept vs reject — read this first)

Stay inside the **accept-list**. Unsupported or malformed programs are not guaranteed to fail cleanly in every case; the explicit boundaries below matter.

**ACCEPTED (proven to compile + run):**
- `func NAME(params): <body> end`, with `func main()` taking **zero** params.
- Statements: `let NAME = EXPR`, `let NAME, NAME = EXPR` (a tuple taken apart), `NAME = EXPR` (rebind existing), `return EXPR`, `return` alone, `do CALL(...)` (any call, for its effect; a result is discarded), `if/elif/else/end`, `while EXPR: ... end`, `for NAME in ITEMS: ... end`, `for PLACE, NAME in ITEMS: ... end`, `for NAME in START until STOP: ... end`, and inside a loop `break` and `continue`.
- Infix arithmetic `+ - *` and all six comparisons `< <= > >= == !=` on `int` values, below zero too; `==` and `!=` also take two bools or two strings (§3, Comparing). `/ %` exist; a zero divisor ends the program with `herbert: line N: division by zero` (§3, Whole numbers). A minus sign goes in front of an int: `-x` is `0 - x`.
- `for` and `while` loops (§3, Iteration), and self, non-tail and mutual (cross-function) recursion; see G2 for stack-use limits.
- Tuples `(a, b, c)` as values and as `main`'s return; positional access `t.0 t.1 …` (chainable `t.2.0`).
- Value records and reference records (`record NAME:`, `ref record NAME:`), described in §3.
- Hosted builtins: `new_array` `add` `set` `count` `get` `length` `index` `slice` `concat` `extend` `shorten` `new_buffer` `append` `freeze` `flogger` `fwriter` `clogger` `stdin_read` `stderr_write` `process_exit`, and the byte-storage and Linux builtins `buffer_length` `buffer_get` `buffer_set` `buffer_copy` `buffer_fill` `buffer_address` `linux_syscall6` (§3). `decimal(n)` is a number written as a piece inside `concat` or `extend`, not a call of its own (§3, Text). `equal(a, b)` is the older way to write `a == b` for two strings, a builtin like the rest. Type syntax uses `int bool string buffer array`.
- `--` line comments, with a blank on each side of the dashes where they follow a value (`ERR 113` otherwise; §3).

**Reserved builtin names.** Every builtin name is reserved as a function name: the hosted builtins above, and `decimal`. A `func` with one of those names is `ERR 429` (see below), and a `record` `ERR 447`. A local or parameter may still be named `stdin_read`.

**THE ERR-419 REJECT TRAP (the one newcomers hit first):** the native subset has **no list/cons/car/cdr primitives**. Any call to a name that is neither a user `func` you defined nor a recognized builtin is refused. This fires for `empty(x)`, `first(x)`, `rest(x)`, `plus(...)`, `map`, `head`, `nil`, etc. Exact message printed to **stderr**, with exit status **1**, empty stdout, and **no new `a.out`**:

```
line 4: there is no function 'first'; write it yourself: func first(...): ... end (ERR 419)
        let a = first(items)
                ^^^^^
```

Build sequences with `new_array(TYPE)` + `do add(a,x)` + `get(a,i)` + `count(a)` instead of list primitives. (User-defined functions ARE allowed and encouraged — ERR 419 means only "this name resolves to nothing.")

**Native rejection examples:** wrong user-call or builtin arity `420` (for `concat` and `extend`, no piece or more than 64); `length`, `index` or `slice` given a buffer, or a buffer piece in `concat` or `extend`, `438`; an int or bool piece in `concat` or `extend`, or `decimal` of anything but an int, `430` (G13); `decimal` anywhere but directly inside `concat` or `extend`, or with a width that is not an int literal from 1 to 20, `449`; an `if` or `elif` condition, or an operand of `not`, `and` or `or`, that is not a bool `430` at its line; a function whose returns give different types `430` at the line of the return that differs; `==` or `!=` of anything but two ints, two bools or two strings `430` in words of its own (§3, Comparing); a function that can only call itself again `424` at its `func` line (§3, Calls that never come back); a user function calling `main` `421` at the call's line; `freeze/append/extend/shorten` on non-buffer `437`; `get/count/add/set` on non-array `435`; array element-type mismatch `436`; type mismatch e.g. `flogger` of a non-string `430`; a call that gives nothing used as a value `440` (§3, Giving nothing); tuple `.N` out-of-range/on-non-tuple, or a `let` with more or fewer names than the tuple has parts, `431`; `main` returning an array or a tuple containing an array, or exceeding the render-word cap `432`; a `for` loop's own name assigned `450`, a `for` through anything but an array, a string or a buffer `451`, a `let` or a `for` that makes a name which already has a value `452` (§3, Names); more than one input operation (`clogger`/`stdin_read` combined) `411`; a value record wider than the compiler's limit of 1,048,576 words `657`, reported at the record's declaration; nesting deeper than the compiler's limit of 2,000 levels `405`, reported at the first node past the limit (see G11); a function that gives a value on one path and nothing on another `406` (§3, Giving nothing). Code `429` is for the functions as a whole: one that has a builtin's name or is made twice, at its `func` line; `main` with parameters, at `main`'s line; and no `main` at all, for empty input too (when no other function-table rule broke first), the **program-level** `program: there is no func main(), where a program starts (ERR 429)`. Unknown variable names and assignment to an undefined name currently use `ERR 404`. For supported ordinary calls, argument count is checked before inspecting the arguments; `new_array` type syntax has its separate structural rules. These examples do not promise every malformed builtin invocation has a clean diagnostic or override earlier whole-program checks.

**What a refusal looks like.** A program that is refused gets one refusal on **stderr**, an empty stdout, status **1** and no new `a.out` (an old one stays as it was; its being there is not success):

```
line 3: this 'if' has no 'end' (ERR 203)
        if n > 3:
        ^^
line 8: 'func' comes while it is still open
    func other():
    ^^^^
```

The first line says what is wrong, what to do about it and the number of the rule. Under it stand line N of the source, set in by 4, and a mark under the place. When another place explains the first, one or two more such blocks follow, without a number. A mistake that is no line's starts `program: `. One mistake is told a run: the first that the compiler meets, which need not be the first in the source.

- A name, a function, a field or a word that is not there is answered with the nearest that is, when at most three of its letters, and at most a third of them, differ; one that is read and that the function which makes the call has is said to be that function's own. Words and signs of other languages (`print`, `split`, `else if`, `+=`, `&&`, `[`) are answered with Herbert's or the library's, unless a function of the program is near the word.
- A value of a wrong type is named with its own type and the one that belongs there. When it came in as a parameter, the call that gave it is what is marked, up through the calls to where the value comes from, and the line that uses it comes last. When the function called there only hands the value on, the line that does so stands between the two.
- It is the other way round, the line that uses it first and the call second, when the function itself also uses that parameter as what it was given: a number that is compared with `> 10` and then joined to text, a text that a `for` goes through on a line above and that is then added to, a text that it hands to a function which compares it. Only what is certain counts: a `for` does not say whether an array or a text was meant, and what stands behind a `return` says nothing. It is so too when the function gives the parameter another value or has two of them the wrong way round in a call; and for what a value is asked for: `==`, a part it does not have (`t.0`, `p.x`), a `for` through it. A value that a call gave back mostly shows the `return` it came from second, also when it is a part of a tuple that a `let` gave a name (`result.1`) or took apart. Any other that was given another name first, or was taken out of an array or a loop, is marked where it is used.
- Two `return`s that disagree show each other, a call that gives nothing shows where its function comes back without a value, a name made twice shows the first, a name that cannot take a value shows where it was made, and a mistake in a function called with several types shows the call that gave these.
- A missing or extra `end` is found by how far the lines are indented. Nothing else reads that, and only once the program is refused: a program whose blocks match may be indented as you like. When it tells nothing, the innermost open block is named; and when the lines inside that block are not indented at all, the refusal says so.
- In what is shown, a tab stays a tab, and of a line longer than 120 bytes, 120 are shown. A control byte is `?`, and so is each byte that is part of no UTF-8 character, and each character that cannot be seen or that turns the line round. Each character before the mark that is drawn two columns wide, as Chinese letters and emoji are, puts it a column too far left. In the words, what stands beside the mark is cut at 40 bytes and any other text of the program at 140. A place further than 65,534 bytes into a line is marked there, and a sign there is called `...` in the words.

The numbers: `101`–`111` and `113` for characters, literals and comments (an unknown escape is `104`, and a `\x` without two hex digits after it `line N: \x needs two hex digits (ERR 111)`, G10); `201`–`219` and `311` for how a program is built (`203` a missing `end`, `215` a missing `:`); from `404` on for names, types and limits. The whole source is checked for the first kind, and for more than 3,000 open brackets and blocks (`405`, G11), then for the second, then for `442`, `405`, `429`, `447` and `657`, and last the functions that `main` reaches for the rest. Functions nothing calls and statements after a return are checked for how they are built, but do not receive uniform semantic checking. The refusal of an unknown `-- emit:` route is described in §8.

Checked input failure prints `compiler: stdin read failed (errno N)\n`; output-publication failure prints `compiler: output publication failed\n`. Both use stderr, empty stdout and status 1, and preserve the previous output before publication.

Distinguish the two processes when reading faults. If **the compiler** (`seedbin`) emits `herbert: line N: get: position ... out of range` on stderr while compiling, that is an internal compiler fault; `N` can refer to the compiler's own source. So is a refusal that says `the compiler broke a rule of its own`. If **your compiled program** (`a.out`) emits the same-shaped message while running, it is an ordinary runtime bounds fault, with the line of the offending call in the source the compiler was given: your program's own line when it is built alone, and with library units in front of it that line after theirs (`make program` says how many to take off). Report the former as a compiler defect; investigate your own indexing or appended byte value for the latter. `herbert: out of memory (the 3.5 GiB heap is used up)` can come from either process too: from the compiler it means the source is too large for it (see G11), from your program that your program used up its own heap.

This guide describes the production hosted compiler, not the separate older Klondike semantic driver's error vocabulary.

## 3. Grammar & primitives

**The only function keyword is `func`. There is NO `fn`/`func` alternative; the loop keywords are `for` and `while` (no `loop`).** 22 reserved words: `func let return do if elif else end while for break continue and or not true false int bool string buffer array`. `record` is not reserved: it is recognized only as the first word of a top-level `record NAME:` declaration and is an ordinary name everywhere else. So are `in` and `until`, which mean something only in the header of a `for`.

```
program := (func | record)*
record  := 'ref'? 'record' NAME ':' (NAME ':' TYPE)+ 'end'     -- at least two fields (else ERR 213); 'ref': a heap record
func    := 'func' NAME '(' params? ')' ':' body 'end'      -- body = 1+ statements (empty body = ERR 209)
params  := NAME (',' NAME)*                                  -- 0 allowed; main() must take 0
stmt    := 'let' NAME '=' expr        -- a new name (one that has a value already = ERR 452)
         | 'let' NAME (',' NAME)+ '=' expr   -- new names for the parts of a tuple, as many as it has
         | NAME '=' expr              -- rebind an EXISTING binding (undefined = ERR 404; changing width = ERR 433)
         | NAME ('.' PART)* '.' FIELD '=' expr   -- change one field of a record (programs that declare records); PART is a field or a place in a tuple
         | 'return' expr             -- leave the function and give a value
         | 'return'                  -- leave it and give nothing: the last thing in its block
         | 'do' call                 -- one call for its effect; any result is discarded
         | 'if' expr ':' body ('elif' expr ':' body)* ('else' ':' body)? 'end'
         | 'while' expr ':' body 'end'  -- repeat body while expr (a bool) is true; a let inside body ends with it
         | 'for' NAME (',' NAME)? 'in' expr ':' body 'end'   -- body for each item; of two names the first is its place, from 0
         | 'for' NAME 'in' expr 'until' expr ':' body 'end'  -- body for each int from the first up to, not including, the second
         | 'break' | 'continue'      -- inside a loop only: leave the innermost one, or go on with its next pass
```

**Names.** A name is made once, by a `let`, as a parameter or by a `for`. Making it again where it has a value is refused, inside a block as well: `line N: 'total' already has a value here; give it another int with total = ..., or pick another name (ERR 452)`. So a line never means another `total` than the one above it. After the `end` of its block a name is free again. A function's name is no value: `let say = 1` may stand beside a `func say`.

`let a, b = EXPR` takes a tuple apart: `EXPR` is worked out once, and there are as many names as it has parts (`ERR 431` otherwise; a record is no tuple). Its names are all new, so a second `let ok, value = f()` is refused in the same block and in a block inside it: give it names of its own, or write `let r = f()` and then `ok = r.0`. Each part gets a name of its own, one that nobody wants as well (`let _, b, _ = t` is refused); for one part alone write `f().1`. Without `let`, a line gives one name a value. A `for` takes nothing apart (Iteration, below).

**Giving nothing.** A function gives a value with `return EXPR`. One that has none to give leaves with `return` alone, or just comes to its `end`, and is called with `do`:

```herbert
func pair(n):
    return (n, n * n)
end

func show(n):
    if n < 0: return end
    let root, square = pair(n)
    do flogger(concat(decimal(root), " times itself is ", decimal(square), "\n"))
end

func main():
    do show(-3)
    do show(4)
end
```
**stdout:** `4 times itself is 16\n`

- A `return` alone is the last thing in its block, known by the `end`, `elif` or `else` after it (`ERR 204` when another statement follows).
- Used as a value, a call that gives nothing is `line N: 'show' gives nothing back, so it cannot be used as a value; call it on a line of its own, do show(n), or let it give one with a return (ERR 440)`. The builtins under VOID below follow the same rule.
- A `return` with something behind it wants a value too, in `main` as anywhere. `return f(x)` where `f` gives nothing is `line N: 'f' gives nothing back, so there is no value to return: let it give one, below, or write do f(x) and a return to leave here (ERR 440)`, with the line where `f` comes back shown under it: so a `return` that was forgotten there is found. `return add(a, x)` is refused as well.
- A function gives a value on every path or on none: `line N: function 'f' gives a value on one path and nothing on another; give one on every path, or on none (ERR 406)`, at the `return` that does not go with the one before it, or at the function's `end` when a path comes to it.
- A `main` that gives nothing prints nothing, and the program ends with status 0.

**What ends a path.** `return`, `break` and `continue`; `do process_exit(n)`; a call that never comes back (below), wherever in a statement it is worked out; and `while true:` with no `break` of its own, which goes on for ever or until a `return` (a `break` in a loop inside it is that loop's). An `if` with an `else` ends one when every arm does. Any other loop ends none, whatever its body does, since it may make no pass. What follows a `return`, a `break`, a `continue` or such a `while true:` in its block never runs and is not typed: `return x` followed by `let y = "a" + 2` compiles. A function nothing calls is not checked.

**A local's class after an `if`.** Rebinding may move a local between `int` and `bool` (`let y = 5` then `y = c`), but when an `if` ends, the local must have one class on every path that reaches its `end`, including the path that skips an `if` with no `else`. An arm that ends in `return`, `break`, `continue` or a call that never comes back does not count, and an arm may change the class and change it back. Otherwise the program is refused with `line N: after this 'if' the name 'y' is a bool on one path and an int on another; keep one type (ERR 430)` at the `if` line, even when the local is never read again or is given an `int` again after the `end`; the conformance cases `c03-join-unused-after-join` and `c03-join-reset-before-use` pin those two refusals as intended. A `let` inside an arm makes a new local that ends with the arm and does not count. A loop has the same rule at its `end` (see Iteration).

**Comparing.** `==` and `!=` take two ints, two bools or two strings and give a bool. Two strings are equal when they hold the same bytes. In a function called with different types, each call compares by its own:

```herbert
func same(a, b):
    return a == b
end

func main():
    let word = concat("ne", "ws")
    return (word == "news", word != "", (1 < 2) == true, same(3, 3), same("a", "b"))
end
```
**stdout:** `(true, true, true, true, false)`

Anything else is refused at its line, naming what stands on the two sides: `line N: == and != compare two of one kind; here string and int (a letter in single quotes, 'a', is an int) (ERR 430)`; once more than 60 bytes of a type stand there, its parts still to come are left out, and `...)` stands for them. Tuples, records, arrays and buffers have no `==`: compare their parts. `<`, `<=`, `>` and `>=` take ints only.

**Calls that never come back.** A function that ends the program, or goes on for ever, never comes back to its caller, so a call of it may stand wherever a value may, whatever type is wanted there (bound with `let`, behind `return`, as an argument or a condition, after `or`), and it may end a function or an arm where a `return` would.

```herbert
func stop(why):
    do stderr_write(concat(why, "\n"))
    do process_exit(1)
end

func word(n):
    if n == 1: return "one" end
    if n == 2: return "two" end
    do stop("no word for that number")
end

func main():
    let n = 2
    let known = n < 9 or stop("that number is too big")
    return (word(n), known)
end
```
**stdout:** `("two", true)`

- The compiler finds these functions by itself: a function never comes back when every way through it comes to a `process_exit`, to a `while true:` that nothing leaves, or to a call of another such function. `process_exit` itself is a statement of its own and no value (`ERR 440`). A `return` behind such a call is never reached and says nothing of what the function gives, and neither does one that needs its value, like `return 1 + stop("...")`. One that can only call itself again, like `func sum(n): return n + sum(n - 1) end`, is refused at its `func` line, even if the call is under an `if` that is never taken: `line N: function 'sum' can never return: every way through it makes a call that never ends; give it a return that makes no such call (ERR 424)`. To run for ever, write `while true:`. A raw system call that ends the program is not counted.
- Such a call ends its path, as a `return` does. After `or` and `and` it may not be reached, so there it ends none. What follows it on its path is left out of the program, though text written there may stay in it, and so is a function called only from there.
- What is left out is still checked: `do stop("x")` and then `return 1 + "a"` is refused (`ERR 430`). A loop there may leave a name of another type, since no pass of it comes to its end. Only what has no type cannot be: a name whose value comes from such a call, as in `c = stop("x")`, a function called only with a value that is never made, as in `f(stop("x"))`, and, after an `if` that no path comes out of, one of them ended by such a call, the names from before it.
- A function that can only read past the end of an empty array never comes back either, whatever `TYPE` is: its every `return` is `get(X, i)`, with `let X = new_array(TYPE)` at the top level of its body before that return and `X` named nowhere else in it, and no path comes to its `end`. A call of it stops the program with `get`'s message. `main` is not treated this way.

**Comments:** `--` to end of line only. No block comments. After a value, any other name (the `in` and the `until` of a `for` are none), a `)` or a `return` on the same line the two dashes want a blank before them and one after (or the end of the line): `a--1` would be `a` and a comment, `i--` takes nothing away and `return --5` would give nothing, so all three are refused, the first with `line N: '--' starts a comment: put a blank on each side of it, or write 'a - -1' to take away a number below zero (ERR 113)`. With its blanks it is a comment, whatever was meant: `x -- 1` is `x`. A first line that starts `-- emit: ` is not a comment: it selects the compiler's `ast-dump` route or is refused (§8).

**Expression precedence, loosest → tightest** (all binary tiers left-associative):
`bitwise (& | ^ << >>)` < `or` < `and` < `cmp (== != < > <= >=)` < `add (+ -)` < `mul (* / %)` < `prefix (not, ~, -)` < `dot (.N, .FIELD)` < atom.
- **Three signs stand in front of a value:** `not` (a bool), `~` (every bit of an int turned over) and `-` (`-x` is `0 - x`). They bind tighter than `*` and looser than `.`, so `-t.1 * 2` is `(-(t.1)) * 2`; `x - -3` and `- -x` need their blank, since `--` starts a comment.
- **Bitwise/shift operands must be parenthesised/atomic and single-class.** Unparenthesised mixing like `a & b | c`, `a << 2 + 3`, `x & 1 == 0` is rejected `ERR 442`. Fully-parenthesised forms parse: `(a & b)`, `(x << 2)`.
- **Atoms:** integer literal, char literal `'x'` (a byte value / int), string literal `"…"` (escapes: G10), `true`, `false`, a bare NAME, a call `NAME(args)`, or a parenthesised group/tuple.
- **`and` and `or` stop once the answer is known.** The right side of `a and b` is not evaluated when `a` is false, nor the right side of `a or b` when `a` is true, so `i < n and buffer_get(b, i) == 1` is safe at `i == n`. Observed on the committed seed (2026-11-08) with probes whose right side reads past the end of a one-byte buffer at `i == n`: none faulted with the guard as the condition of an `if`, an `elif` and a `while`, bound with `let` (`and` and `or`), returned, passed as an argument, and nested as `(i < n and (n > 0 and buffer_get(b, i) == 1)) or false`; the same read with a guard that lets it through (`i <= n and …`) stopped with `herbert: line 6: get: position 1 out of range (count 1)`; and a right side that writes to stderr wrote only when its value was needed (`true and …`, `false or …`), never after `false and` or `true or`. The cases `flow-short-circuit-and-or-stack-join` and `flow-short-circuit-or-and-stack-join` in `checks/language.cases` hold it.

**Whole numbers.** An `int` goes from -9223372036854775808 to 9223372036854775807: 64 bits, one of them the sign. There is no other kind of whole number. One written out past either end is refused: `line N: this number does not fit: an int goes from -9223372036854775808 to 9223372036854775807 (ERR 103)`. What `+`, `-` and `*` work out past an end goes round to the other end without a word: `9223372036854775807 + 1` is -9223372036854775808.

**Below zero.** Comparisons, `decimal(n)`, `main`'s result and the messages of a stopped program all know the sign. Dividing keeps to one rule on both sides of 0:

- **`/` rounds down**, to the next whole number below, and not toward 0: `7 / 2` is 3 and `-7 / 2` is -4.
- **`%` is what is left over then**, so `a / b * b + a % b` is always `a`. For a divisor above 0 it is from 0 up to the divisor and never below 0: `-7 % 2` is 1, for -7 is 1 above -4 times 2. (For a divisor below 0 it is from 0 down: `7 % -2` is -1.)

That way the steps are as wide below 0 as above it, and `n % 7` is a day of the week for every `n`, yesterday's too: `-1 % 7` is 6, the last place of an array of seven. With `/` cut off toward 0, as some languages have it, `-1 % 7` is -1, which is no place in the array, and `-1 / 60` is 0, the same minute as `1 / 60`. Where a number is written in parts or digit by digit, take its sign off first, `if n < 0: n = -n end`: -52 tenths are -5.2, but `-52 / 10` is -6 and `-52 % 10` is 8. And dividing again and again never comes to 0 from below, for `-1 / 10` is -1: `while n != 0: n = n / 10 end` runs for ever when `n` starts below zero. Take the sign off here too, and ask `while n > 0`: the smallest number has no opposite, `-n` is that number again, and `!= 0` would never end for it.

```herbert
func main():
    let swing = 47 - 52
    if swing < 0: do flogger(concat("down ", decimal(-swing), "\n")) end
    return (swing, -7 / 2, -7 % 2, -1 % 7)
end
```
**stdout:** `down 5\n(-5, -4, 1, 6)\n`

A divisor of 0 is a fault, for `/` and for `%`: the program stops with `herbert: line N: division by zero` on stderr, `N` being the line of the `/` or `%`, and exit status 1; what it wrote to stdout before stays. The message is best effort, as in §4(a): with stderr closed the 1 is silent, and with stderr a pipe whose reader has gone the program is killed by SIGPIPE (status 141 in a shell) unless SIGPIPE is ignored or blocked. The smallest number `/ -1` is itself, since its opposite is one past the largest, and `% -1` is always 0.

**The bits of a number.** `& | ^ ~ << >>` see 64 bits and no sign. A shift's count is taken `& 63`, and `>>` brings in zeros: `(-1 >> 63)` is 1, so to halve a number that may be below zero write `/ 2`. There are no floats and no unsigned numbers, and none are needed for unsigned work:

- **A hash** runs on `^`, `*` and `+`, which keep the low 64 bits whatever the sign, and `h % n` is a place from 0 to `n - 1`. A constant past the largest number is written less 2^64: 14695981039346656037 is `-3750763034362895579`, the same bits.
- **A byte or a half** of one comes out with `>>` and then `&`: `((h >> 8) & 255)`, `((h >> 32) & 4294967295)`.
- **Order** as if there were no sign: turn over the top bit of both. With `let top = (1 << 63)`, `(a ^ top) < (b ^ top)`.
- **From Linux** an error comes as a number below zero, and a limit that is no limit, all bits set, as -1.

**Tuples.** `(a, b, c)` is a tuple; a single `(e)` is just grouping. Read fields positionally, `.0 .1 .2 …`, chainable (`outer.2.0`), or give each a name with `let a, b, c = t` (Names, above). A part takes no value of its own (`ERR 212`): make the tuple again whole. A non-integer token after `.` is a structural `ERR 206` (in a program without records); an out-of-range literal or projection on a non-tuple is a native `ERR 431`.

**Records (value records).** A top-level declaration names a record's fields and their types; the record is a value, laid out exactly as the tuple of its fields:

```herbert
record Point:
    x: int
    y: int
end

func main():
    let p = Point(3, 4)
    p.x = 7
    return p.x * 10 + p.y
end
```
**stdout:** `74`

- Field types use the TYPE syntax below plus record names. A record has at least two fields, distinct names, and may not contain itself, directly or through other records; records may refer to records declared later.
- `Point(e1, e2)` constructs, positionally, with exactly one argument per field (`ERR 420` otherwise) of the field's type (`ERR 430` otherwise).
- `e.FIELD` reads a field and chains (`seg.stop.x`, `get(a, 0).y`). A record's fields are read by name: `p.0` is `ERR 445`. An unknown field is `ERR 444`; a field name on a value that is not a record is `ERR 446`.
- `x.FIELD = e` on a local (or parameter) `x` rebinds `x` to a copy with that field replaced; callers and other copies do not change. `s.a.x = e` changes a field of a reference record (below) that `s` holds, however deep; when `s.a` is a value record it is a copy, and that is `ERR 450`.
- Records are nominal: a `Point` is not a `(int, int)` and not another record with the same fields (`ERR 430` on rebinding or mixing them). There is no `==` on records. A polymorphic function called with two different records compiles one copy for each.
- `main` may return a record of renderable fields; it renders as the tuple it is, `(3, 4)`.
- A record and a function, two records, or a record and a builtin may not share a name, and a record's field names are distinct (`ERR 447`, which names the problem); different records may reuse a field name. A malformed declaration is structural `ERR 213`. A record construction is not a statement: `do Point(1, 2)` is `ERR 448`.
- A record type shared by several fields is built once, so records that each hold two of the next (a diamond) do not cost the compiler time that doubles per level (a ref-record diamond 400 deep with ten uses compiles in 0.02 s). A value record wider than 1,048,576 words (its fields flattened, as the render cap counts words) is refused at its declaration with `ERR 657`, which names the record and the limit; a reference record is one word wherever it goes, so the limit never applies to it.
- Field syntax and record type names are available only in a program that declares a record; elsewhere they stay `ERR 206`, `ERR 211` and `ERR 212`.

**Reference records.** `ref record NAME:` declares a record that lives on the heap and is shared, like an array or a buffer: `NAME(...)` allocates it and returns a reference, and `x.FIELD = e` stores into it in place, so every reference to it sees the change.

```herbert
ref record Counter:
    total: int
    steps: int
end

func bump(c, n):
    c.total = c.total + n
    c.steps = c.steps + 1
end

func main():
    let c = Counter(0, 0)
    do bump(c, 5)
    do bump(c, 7)
    return c.total * 10 + c.steps
end
```
**stdout:** `122`

- Declarations, construction, reads and the field rules are those of value records; `ref` is recognized only before `record` at the top level.
- A reference record is one word wherever it goes (arguments, results, fields, array elements); copying it copies the reference. A value record may hold one, and one may hold another or a value record, but none may contain itself, directly or through other records (`ERR 447`).
- It is not renderable (`main` returning one is `ERR 432`) and has no `==`.
- Each construction allocates once on the heap, which does not reclaim memory during a run: build long-lived state once and update its fields, rather than constructing a new one per step. A field read loads only that field, and a field write stores only that field.

**Arrays / buffers / strings (the growable collections):**
- `new_array(TYPE)` — the type arg is mandatory (`new_array()` = ERR 208). Grow with `do add(a, v)`; read `get(a, i)`; size `count(a)`; replace an entry with `do set(a, i, v)`.
- `do set(a, i, v)` replaces entry `i` of `a` with `v` in place: no growth and no allocation, and aliases see the change, as they see an `add`. `i` is an int (`ERR 430` otherwise) and `v` must be of the array's element type (`ERR 436`); like `add` it is void (`ERR 440` as a value) and takes exactly its three arguments (`ERR 420`). A position at or past `count(a)` ends the program as `get` does, with `herbert: line N: set: position P out of range (count C)`. Added 2026-10-31.
- `new_buffer()` — a growable byte buffer, empty, with room (its capacity) for 2 bytes before it first grows. `do append(buf, byteVal)` appends one byte and `do extend(buf, …)` text (Text, below); `freeze(buf)` yields an **immutable string**.
- Strings: `length(s)`, `index(s, i)` (returns the byte), `s1 == s2` (Comparing, above) and `slice(s, from, to)`, the bytes of `s` from `from` up to, but not including, `to`, as a string. A slice is a view: it shares its bytes with `s`, copies nothing, takes no heap, and stays good for the whole run, because strings never change. `slice(s, i, i)` is `""` for any `i` up to `length(s)`. It needs `from <= to <= length(s)`, checks `to` first, then `from`, and never shortens a cut to fit: `to` past the end stops the program with `herbert: line N: index: position TO out of range (length LEN)`, and `from` past `to` with `herbert: line N: index: position FROM out of range (length TO)`, where the length named is the cut's end. `s` must be a string (`ERR 438` for a buffer, `ERR 430` otherwise) and both positions ints (`ERR 430`).
- Arrays and buffers are **reference values** — mutation through an alias/parameter is visible everywhere. The current hosted allocator does not reclaim discarded allocations during a run; bounded tail-call stack use does not imply bounded heap use. Avoid allocation-heavy unbounded loops. A program reserves the heap, one 3.5 GiB reservation made when it starts, only if its reachable code builds an array, a buffer or a reference record, calls `concat`, or reads input (`clogger`, `stdin_read`); the reservation is made whether or not that code runs. When the heap is used up, `clogger()` input larger than the heap left included, the program stops with `herbert: out of memory (the 3.5 GiB heap is used up)` on stderr and exit status 1; if the reservation itself fails (an address-space limit below 3.5 GiB), it stops with `herbert: cannot reserve the 3.5 GiB heap` and exit status 1, before `main` runs. Both messages are best effort, as in §4(a): with stderr closed the 1 is silent, and with stderr a pipe whose reader has gone the program is killed by SIGPIPE unless SIGPIPE is ignored or blocked.
- Runtime `get`, `set`, `index`, `slice` and `shorten` check bounds; `append` checks the byte is in `0..255`. A violation terminates the generated program with a located diagnostic on stderr and exit status 1: `herbert: line N: get: position P out of range (count C)` (`set:` for an array's `set`; the buffer builtins, `shorten` among them, use the `get` wording), `herbert: line N: index: position P out of range (length L)` for a string (`slice` uses it too), and `herbert: line N: append: byte value V out of range 0..255`. A position or a byte below zero is out of range like any other, and is shown so: `position -1`. These runtime faults are separate from compile-time type/arity rejection.
- **TYPE expressions** appear inside `new_array(...)` and in record fields: `int | bool | string | buffer | array(T) | (T, T, …)` or a declared record's name (tuple type needs ≥2 elems; `(int)` alone = ERR 211).

**Byte storage and the Linux interface.** These value builtins work in `main` or helpers. Each is a reserved name and, like any value call, can be used under `do` to discard its result.

- `buffer_length(b)` returns the logical byte count without a copy.
- `buffer_get(b, i)` reads an existing byte with bounds checking.
- `buffer_set(b, i, v)` replaces an existing byte, checks the index and 0..255 value, and returns the written byte. It does not grow or allocate. Aliases see mutation; strings previously obtained with `freeze` remain independent copies.
- `buffer_copy(dst, at, src, from, n)` moves `n` bytes from `src[from..from+n)` to `dst[at..at+n)` and returns `n`. Both spans must lie inside each buffer's initialized length; both are checked before any byte moves, the destination first, and a span outside its buffer is a located fault in the `get` wording, naming the first position of the span outside the buffer and that buffer's count. `n = 0` is allowed and moves nothing (`at` or `from` may then equal the length, never exceed it). An `n` below zero stops the program as well, and the position named is then the buffer's length. Overlapping spans within one buffer, or through aliases, are moved correctly in either direction. It does not grow or allocate. It is the one call that moves bytes from a buffer into a buffer; a string's bytes go in with `extend` (Text, below), by way of a second buffer when they belong in the middle.
- `buffer_fill(b, n, v)` appends `n` copies of the byte `v` to `b` and returns `n`: what `n` calls of `append(b, v)` would leave, byte for byte, in one step; it is meant for filling fixed buffers at startup. `v` must be 0..255 and is checked first, whether or not `n` is zero; a bad value is the located fault in the `append` wording. `n = 0` changes nothing. When the length plus `n` exceeds the capacity, one new storage of `max(2 * capacity, length + n)` bytes is taken and the old bytes moved over, so a fresh buffer filled once with 4 bytes or more takes exactly its size; the old storage is left behind as `append` leaves it. A count below zero, or storage past the heap, ends the process as `append` would, with the out-of-memory message and exit status 1. Aliases see the new length and bytes; `buffer_address` may change, as after `append`.
- `buffer_address(b)` borrows the backing-storage address as an integer. This is **unsafe**: appending may relocate storage; reacquire after growth. An empty buffer supplies no permission to dereference.
- `linux_syscall6(number, a1, a2, a3, a4, a5, a6)` performs the raw Linux/x86-64 system call, returning its 64-bit result. All seven arguments are integers. **Unsafe**: Linux can access or change memory at supplied addresses; the primitive does not validate pointer spans or update buffer lengths. An error is a number from -4095 to -1, Linux's errno with a minus sign: ask `r < 0`, or lib's `linux_error(r)`.

Create a buffer and fill its full initialized capacity once (`buffer_fill`, or appends), then reuse those bytes: rewrite them in place with `buffer_set` and `buffer_copy`, or `shorten` the buffer and `extend` it again (Text, below). This gives repeated updates bounded storage; it does not introduce general garbage collection. `freeze` still copies and should not be used as a per-update view. The support library built on these builtins is described in [lib/README.md](../lib/README.md).

**Text.** Strings are read and cut; buffers are written. Three builtins build text, and one piece writes a number.

- `concat(p1, …, pk)`, with 1 to 64 pieces, returns a new string: the pieces one after another. It takes exactly the result's length from the heap, once; an empty result takes 1 byte, as `freeze` does. `concat(s)` is the way to copy a string.
- `extend(b, p1, …, pk)`, with 1 to 64 pieces, adds the pieces to the end of buffer `b` and returns its new length. It takes heap only when the new length passes `b`'s capacity, and then once: `max(2 * capacity, new length)` bytes, the old bytes moved over and the old storage left behind, as `buffer_fill` does, so `buffer_address(b)` changes. It never stops for want of room; storage past the heap ends the program with the out-of-memory message, as `append` does.
- `shorten(b, n)` makes `b`'s length `n` and returns `n`; the next `extend` writes from there. The capacity stays and nothing is allocated. An `n` past `buffer_length(b)` stops the program with `herbert: line N: get: position n out of range (count L)`, `L` being the length; an `n` equal to it changes nothing.
- A piece is a string (a literal, a name, a field, a `slice`, a call's result), or `decimal(n)` or `decimal(n, width)` written directly as the argument (parentheses around it are only grouping). `decimal(n)` writes `n`, which must be an int, in decimal with no zeros in front: `decimal(0)` is `0` and `decimal(-1)` is `-1`. `decimal(n, width)` puts zeros in front up to `width` digits and never cuts: `decimal(7, 3)` is `007` and `decimal(12345, 2)` is `12345`. A minus sign is no digit and comes on top of them: `decimal(-7, 3)` is `-007`. `width` is an int literal from 1 to 20.
- `b` and every piece are worked out once, left to right, before anything is written: a piece that itself extends `b` has done so by the time the pieces are added.
- Refused: an int or bool piece, or `decimal` of anything but an int, `ERR 430` (G13); a buffer piece, `ERR 438` (`freeze` it, or add its bytes with `buffer_fill` then `buffer_copy`, as "One buffer, one style" below shows); `extend` or `shorten` given anything but a buffer, `ERR 437`; no piece, or more than 64, `ERR 420`; `decimal` anywhere else (bound with `let`, passed to any other call) or with any other width, `line N: decimal stands only directly inside concat or extend, as in concat(decimal(n)); a width is a number from 1 to 20 (ERR 449)`. In a call written over several lines, a wrong piece or buffer is reported at its own line, and a `decimal` with a wrong place, width or number of arguments at the line of the word `decimal`.

**What takes heap.** Nothing is given back during a run.

| kind | operations | heap |
|---|---|---|
| Look | `length`, `index`, `==`, `buffer_length`, `buffer_get`, lib `text_count`, `text_letters`, `text_begins`, `text_ends`, `text_number`, `text_place`, `text_is_whole`, `text_to_whole`, `text_rounded` and its readers of a buffer | never |
| Cut | `slice`, lib `text_line`, `text_piece`, `text_nth`, `text_word`, `text_trim`, `text_trim_end`, `text_before`, `text_after`, `text_first` | never; a cut lives as long as its string, the whole run (strings only: part of a buffer stays the buffer and two positions) |
| Write | `shorten` then `extend` into a buffer made once with room; `buffer_set`, `buffer_copy`, lib `text_put*`, `text_add*`, `linux_print` | never while the text fits; a buffer made too small grows to its peak, then never again |
| Make | `concat`, `freeze`, `new_buffer`, `new_array`, a `ref record`, lib `text_string`, `text_upper`, the arrays and new texts of `text.herb`, and nearly all in the rest of the everyday library | every call: `concat` exactly the result, `freeze` all of the buffer (at least 1 byte), `text_string` and `text_upper` 26 bytes and twice the text (from 4 bytes up) |
| Read | `clogger`, `stdin_read` (one per program) | once, to hold the input |
| Grow | `append`, `add`, `buffer_fill`, `extend` and lib `text_add*` past the capacity | on growth; the old storage is left behind |
| Kept text that changes | a buffer made once; its `buffer_length` is the text's own count, with no separate field | once, then as Write |

A builtin not named here takes none, and neither does a tuple or a value record.

**The loop rule: read strings, write buffers.** Code that runs as long as the program does (a frame, a timer, a connection) makes its buffers before its loop: `let b = new_buffer()`, `do buffer_fill(b, N, 0)` with `N` the longest text `b` will hold, `do shorten(b, 0)`. In the loop it writes with `do shorten(b, 0)` then `do extend(b, …)`, whose pieces are literals, slices and `decimal`, or lib `text_add_left` and `text_add_right`, which set a string in a column, `text_add_number`, which sets a number in one, and `text_add_span`, which adds part of another buffer. It never calls `concat`, `freeze`, `new_buffer` or anything else under Make there: a time of day is `do extend(b, decimal(s / 3600, 2), ":", decimal(s / 60 % 60, 2), ":", decimal(s % 60, 2))`, and a length under an hour `do extend(b, decimal(s / 60), ":", decimal(s % 60, 2))`, with `if s < 0: do extend(b, "-") s = -s end` before it where `s` may be below zero (a show that runs over): -90 is `-1:30`, and would be `-2:30` without. [lib/README.md](../lib/README.md#textherb) has a whole program that reads a pipe for ever this way. The bytes go out by address and length, with no copy: lib `linux_print(b)` writes all of them to stdout, and ends the program with status 1 when it cannot, as `flogger` does. Without the library, `linux_syscall6(1, 1, buffer_address(b), buffer_length(b), 0, 0, 0)` writes them (Example 7), as lib `linux_write` does after a range check. Neither of those two ends the program when a write fails or stops short: each gives back the count written or an error, and under `do` nobody sees it, so compare the result with `buffer_length(b)` as Example 7 does. A program that runs once (a report, a tool, a message before it exits) uses `concat` freely for a line or a message, but not for a text that grows in a loop: each `concat` makes all of it again and nothing is given back, so 15,000 lines joined that way use up the heap. Such a text goes into a buffer, with `extend`, and out with `freeze(b)` or `linux_print(b)`.

**One buffer, one style.** `buffer_set`, `buffer_copy` and the library's fixed-offset writers and readers (`text_put*`, `linux_read`) reach only the bytes below `buffer_length`: after `shorten(b, 0)` any of them that reaches a byte of `b` stops the program. So a buffer that is shortened is written at its end, with `extend`, `append` (one byte given as a number) or `buffer_fill` (a run of one byte, such as spaces up to a column), and in place only below its current length. To add another buffer's bytes, `buffer_fill(b, n, 0)` adds `n` bytes, then `buffer_copy(b, at, src, from, n)`, `at` being the length before the fill, fills them. A buffer written at fixed offsets (`text_put*`) or read into by system calls keeps its full length and is never shortened.

**Builtins:**
- **VALUE** (usable in expressions): `new_array(T)` `new_buffer()` `freeze(x)` `length(x)` `count(x)` `get(coll,i)` `index(str,i)` `slice(str,from,to)` `concat(p1,…,pk)` `extend(b,p1,…,pk)` `shorten(b,n)` `clogger()` `stdin_read()` `stderr_write(str)` `buffer_length(b)` `buffer_get(b,i)` `buffer_set(b,i,v)` `buffer_copy(dst,at,src,from,n)` `buffer_fill(b,n,v)` `buffer_address(b)` `linux_syscall6(n,a1,a2,a3,a4,a5,a6)`.
- **VOID** (no value: `do CALL(...)` and nothing else): `add(arr,v)` `set(arr,i,v)` `append(buf,byte)` `flogger(str)` `fwriter(str)` `process_exit(status)`. Using one as a value = `ERR 440` (Giving nothing, above). A non-call expression after `do` is structural `ERR 205`.

**Statement calls.** `do` also takes any other call, of a user function or a value builtin, and discards its result, if it has one: `do push(b, 72)` runs `push` for its effect. It gets the diagnostics of a call that is a value: an unknown callee is `ERR 419`, a wrong argument count `ERR 420`, a type mismatch `ERR 430`. `do` must be followed by one call (`ERR 205` for `do f(1) + f(2)`), and a record construction is not a statement (`ERR 448`). `-- emit: ast-dump` shows the `do` as written. As the last thing that a function giving nothing does, `do f(x)` of another such function (or of itself) is a tail call, as `return f(x)` is where there is a value: a walk that ends in `do walk(n - 1)` takes no stack for each step (G2 has the conditions).

**Order of arguments.** A call's arguments are worked out left to right, before the call itself, so in `slice(freeze(b), 0, f(b))` `freeze` copies `b` before `f` writes to it.

**Iteration.** `for` goes through items or counts, and `while` repeats its body as long as a bool is true:

```herbert
func main():
    let stories = new_array(string)
    do add(stories, "cold open")
    do add(stories, "weather")
    for i, story in stories: do flogger(concat(decimal(i + 1), " ", story, "\n")) end
    let spaces = 0
    for story in stories:
        for c in story:
            if c == ' ': spaces = spaces + 1 end
        end
    end
    let sum = 0
    for n in 1 until 5: sum = sum + n end
    let left = 100
    while left > 5: left = left / 2 end
    return (spaces, sum, left)
end
```
**stdout:** `1 cold open\n2 weather\n(1, 10, 3)\n`

- `for NAME in ITEMS` goes through an array's items in order, or the bytes of a string or a buffer (all of its
  `buffer_length`), each an int; `for PLACE, NAME in ITEMS` also gives each one's place, from 0. As text, the byte at
  `i` is `slice(s, i, i + 1)`, and `do append(b, c)` adds the byte `c` to a buffer. Of two names the first is always the
  place: an item that is a tuple is taken apart inside, `for t in results: let name, votes = t`.
- `for NAME in START until STOP` counts up by one from START and leaves STOP out; when STOP is not above START it makes
  no pass. Both may be below zero: `for i in -3 until 3` counts from -3 to 2, and `for i in 0 until count(a) - 1`, over
  the gaps between items, makes no pass for an empty array. To count down write `for i in 0 until 3` and use `(3 - i)`;
  two plain numbers the wrong way round, as in `3 until 0` or `3 until -3`, are `ERR 219`. For another step use `while`.
- The header is worked out once, left to right, before the first pass: the items and how many there are, or START and
  then STOP. So items added inside the loop are not visited, and a name in the header may get another value there
  without changing the loop. The items themselves are read as they are by then: one replaced with `set` ahead of the
  loop, or the new bytes of a buffer shortened and filled again. A pass whose place has been shortened away stops the
  program at the `for`'s line, in `get`'s words.
- The names belong to the loop: they are new, end with it, and only the loop changes them. Assigning one is `ERR 450`,
  and so is `NAME.FIELD = e` when NAME holds a value record, a copy of the item: change the item itself with
  `do set(ITEMS, PLACE, …)`. A reference record is the item, so there `NAME.FIELD = e` changes it. A name that already
  has a value is `ERR 452` (Names, above). To keep a place found, make a local before the loop and assign it before
  `break`.
- `break` leaves the innermost loop, `for` or `while`; `continue` goes on with its next pass, in a `while` with its
  condition. What follows either in the same body never runs, as after `return`, which leaves the function: the way out
  of two loops at once. A loop may make no pass, so a function that gives a value from inside one needs a `return` after
  it too, for when nothing was found (`ERR 406`), but not after `while true:` with no `break` of its own. Outside a
  loop `break` and `continue` are `ERR 218`.
- Refused too: a `for` header of any other form (`ERR 216`), one that lacks a value (`ERR 204`) or only the `:` at the
  end of its line (`ERR 215`), `to` where `until` belongs on that line (`ERR 217`), items that are not an array, a
  string or a buffer (`ERR 451`), a START or STOP that is not an int or a `while` condition that is not a bool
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

**(a) When `main()` returns normally, its value is auto-rendered to stdout, followed by a single `\n`.** To print an integer, just `return <int-expr>` from `main`. A `main` that gives nothing prints nothing here and ends with status 0. Explicit process termination in (d) bypasses this renderer. If writing the result fails (stdout closed, a full device, an I/O error), the program prints `herbert: cannot write output (error N)` on stderr, `N` being the Linux errno (9 for a closed stdout, 28 for a full device), and exits with status 1. A reader that has gone away still ends the program by SIGPIPE, as it ends standard tools; only with SIGPIPE ignored or blocked does the write fail, with error 32. The message is best effort: with stderr closed too the 1 is silent, and with stderr a pipe whose reader has gone the program is killed by SIGPIPE (status 141 in a shell) unless SIGPIPE is ignored or blocked; the division and heap messages behave the same way. A failed `flogger` write is not covered: it still ends the program with status 1 and no message.
- `int` → decimal, e.g. `42\n` or `-42\n`
- `bool` → `true\n` / `false\n`
- `string` → **with surrounding double-quotes**, e.g. `"hello"\n`
- `tuple` → `(a, b, c)\n` with `", "` separators
- `main` may **not** return an array/buffer (ERR 432).
- **Render-word cap:** an aggregate (tuple) return must flatten to **2..15 words** — `int`=1 word, `bool`=1, `string`=2, nested tuple = sum of children. `>15` → ERR 432 (15 ints OK; 16 ints or 8 strings → ERR 432).

**(b) `do flogger("...")`** — a void statement taking exactly **one string** arg; writes the raw bytes to stdout with **no added newline**. What `main` gives back is still rendered afterward: `do flogger("hi")` then `return 7` prints `hi7\n`. Build a line from pieces with `concat`: `do flogger(concat("total ", decimal(n), "\n"))`. In a loop that runs as long as the program, `shorten` and `extend` a buffer made once instead (§3, Text; Example 7). Print part of a string as a `slice` of it, which copies nothing: `do flogger(slice(line, 0, 5))`.

**(c) `stderr_write(bytes)`** — a value builtin taking one string; writes raw bytes to stderr, adding nothing. Returns integer zero after complete transfer, otherwise a positive Linux errno; the result is not a byte count. It retries interrupted writes (EINTR) and advances after partial writes. Empty input succeeds without a syscall; zero progress on nonempty input returns EIO (5). An error can occur after a partial transfer, so retrying the whole message may duplicate bytes. SIGPIPE handling is inherited and can terminate the process on a broken pipe instead of returning an error. Bind the result with `let` to see the status, or write `do stderr_write(...)` to discard it.

**(d) `do process_exit(status)`** — takes one integer and exits with its low eight bits as process status; there is no main-result rendering. Unlike `return 7` (stdout `7\n`, process status 0), `do process_exit(7)` produces status 7. It is a void builtin, never a value, and it ends its path: no `return` is needed after it, and what follows it is checked and left out (§3, Calls that never come back).

**(e) `do fwriter(bytes)`** — writes the string to the fixed file name `a.out` in the current directory, the same way the compiler publishes its own output. It creates an exclusive temporary `.herbert*.tmp` file through an opened descriptor of the current directory, with an unpredictable name from Linux `getrandom` (if that fails there is no weaker fallback); it handles partial writes and tries a call that Linux interrupts (EINTR) again, without limit; a `getrandom` or a write that gives nothing fails the publication; it checks `fsync` and `close` (Linux `close` is never retried, even after EINTR), then renames the finished file over `a.out`. Creation uses mode 0644 subject to the process umask; replacing an earlier output also resets its mode, executable bits included. Every failure before the rename leaves the previous `a.out` intact, attempts to remove its own temporary file, prints `compiler: output publication failed` on stderr and exits 1; it is not a general file API. The rename replaces a symlink named `a.out` itself, without following it; its target and other hard links to an old output are untouched. Concurrent writers each publish a complete file, and the last successful rename wins. The directory must be trusted: this assumes no other writer maliciously replaces the private temporary entry. Publication is atomic for readers, not durable against power loss; a killed process or failed cleanup can leave a `.herbert*.tmp` file. Closing the directory descriptor after a successful rename is cleanup only and cannot undo the output. If the error message itself cannot be written, the process still ends; an inherited SIGPIPE may end it by signal instead of status 1.

**Input:** prefer `stdin_read()`, which takes no arguments and returns `(errno, bytes)`, an `(int, string)` tuple. Zero errno means a complete read through EOF, including empty or binary input; a positive Linux errno means failure, and the returned string is then empty, never a partial prefix. Short reads continue and EINTR is retried; EAGAIN (a nonblocking descriptor with nothing to read) is an error, not a request to wait. The compiler itself reads its source this way before it looks at the first line. The result is a whole-input allocation from the heap, not a streaming interface. At heap capacity a one-byte probe distinguishes exact-fit EOF from excess input; excess consumes that byte and returns errno 12 (ENOMEM) with an empty string. A failure does not roll back the stream or give back bytes already consumed, but leaves the heap's allocation point unchanged; success commits the whole input, and earlier allocations stay valid. Nothing promises that a further allocation succeeds after an exact-fit read. A failure to reserve the heap happens before `main` and is outside this result. `do stdin_read()` reads to EOF and discards the bytes and the status; it is still the one input operation.

Use **at most one syntactic input operation in `main`**, then pass its string to helpers. The limit counts `clogger` and `stdin_read` together, including occurrences in mutually exclusive branches or after a return. Multiple input operations produce ERR 411; a reached helper containing one produces ERR 404 (a helper nothing calls is not checked). `clogger()` remains available with its older string-only behavior, which can mistake read errors for EOF; new programs should use the checked interface. Input larger than the heap left ends a `clogger()` program with the out-of-memory message and exit status 1 (where `stdin_read` returns errno 12); a read error on its one-byte probe at the exact end of the heap ends it with status 1 and no message.

```herbert
func main():
    let input = stdin_read()
    if input.0 != 0:
        do stderr_write("cannot read standard input\n")
        do process_exit(1)
    end
    return length(input.1)
end
```

**Files and the command line.** The language itself reads only standard input. The rest comes from the units in `lib/`, joined in front of a program ([BUILDING.md](BUILDING.md)). For a program that runs once and ends, take **the everyday library**, whole: `make program SOURCE=tally.herb OUTPUT=build/tally SUPPORT=everyday` makes `./build/tally`. Then `program_arguments()` is an array of what was typed after the program's name, `files_lines(path)` and `program_lines()` are arrays of the lines of a file and of standard input, `files_save(path, text)` writes a file whole or not at all, `csv_read(path)` is a spreadsheet's table and `json_read(path)` a feed, `clock_today()` is the date and `terminal_open()` takes the window over, and `text_split`, `text_to_whole`, `text_left` and `random_below` do what they say; a call that cannot do its work ends the program with a line that names the file or the text. [lib/README.md](../lib/README.md#the-everyday-library) has a whole program and every function, and Example 9 is another. Below it, `lib/linux.herb` has the environment and Linux's other services, which give their errors back instead, and `lib/text.herb` reads lines, fields, words and numbers out of a string without taking heap (Example 8), and out of a buffer for a program that must go on for weeks ([lib/README.md](../lib/README.md#textherb) has one).

**Print a line and no more.** A `main` that gives nothing:

```herbert
func main():
    do flogger("up 2 days\n")
end
```
**stdout:** `up 2 days\n`, and status 0. To end the program from inside another function, `do process_exit(0)`, or with `lib/linux.herb` in front `do linux_done("up 2 days\n")`, which prints and ends.

## 5. THE COMPILE + RUN COMMAND

For everyday development from the product checkout:

```sh
make program SOURCE=my-program.herb
./build/program
```

It needs a git checkout: in a copy without its `.git` it stops with git's `not a git repository`.
The [build guide](BUILDING.md) covers library composition, output paths and
source-file diagnostics. This target invokes the committed native seed and
preserves prior output on failure. The direct compiler interface follows.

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

**"Did it compile?"** Require **all** of: a fresh ELF `a.out` in the clean directory, compiler exit status 0, exactly `0\n` on compiler stdout, and empty compiler stderr. Neither exit status nor absence of the word `ERR` alone proves success. `make answers` checks that envelope for every case and runs the accepted programs. `make cli` additionally checks preservation of prior output, links and publication failures.

The compiler checks input errors before generating any output. The complete envelope is still useful when invoking a candidate compiler or diagnosing a damaged toolchain. A preserved old output must never be run after a failed invocation.

## 6. GOTCHAS (front-loaded — newcomers WILL hit these)

- **G1 — A range leaves its STOP out.** `for i in 1 until 11` counts from 1 to 10, and `for i in 0 until count(a)` visits every place of `a`. There is no `to`, and the loop's name cannot be read after its `end` (§3, Iteration).
- **G2 — Tail form is necessary, not sufficient for bounded stack.** Non-tail recursion (`n + rest`, `n * fact(n-1)`) uses the hardware stack. So can mutual tail calls whose flattened argument widths differ: they are compiled as ordinary calls. Stack-overflow depth depends on program layout and host limits; there is no portable safe-depth number. Two measured points at the default 8 MiB stack (`ulimit -s 8192`): Example 2's `sum` ran 200,000 calls deep and died by 212,500 (about 40 bytes of stack a call), and two functions of three and four parameters tail-calling each other ran 100,000 steps and died by 125,000. An overflow kills the program with SIGSEGV (status 139 in a shell) and no message of its own: `main`'s result is not printed, and only what the program wrote before (with `flogger`, say) appears. For deep work, write a loop, which uses no stack per step; where recursion is the natural shape, use a tested equal-width tail-recursive form (`return f(...)`, or `do f(...)` as the last thing in a function that gives nothing), and avoid allocating on every iteration when the loop is unbounded.
- **G3 — The empty/first/rest ERR-419 trap.** No list primitives exist. `empty/first/rest/plus/head/nil/map/cons` → `ERR 419`. Use arrays/buffers (see §2).
- **G4 — The render cap (ERR 432).** `main` returns int/bool/string OR a tuple of ≥2 renderables flattening to 2..15 words. Arrays/buffers as the result or as any tuple element → ERR 432. Strings render **quoted** on normal return; `process_exit` terminates before rendering. The refusal names the type that `main` gives back; for a tuple it means one past 15 words, or one that holds an array, a buffer or a reference record.
- **G5 — `/` rounds down, and an int has an end.** `-7 / 2` is -4 and `-7 % 2` is 1 (§3, Whole numbers). So `-1 / 10` is -1, and a loop that divides until 0 is left never ends for a number below zero: take its sign off first, and ask `while n > 0`, which ends for the smallest number too, whose opposite is itself. Past 9223372036854775807 comes -9223372036854775808, without a word: where a sum may get that large, ask before you add.
- **G6 — Checked input belongs in `main`.** Bind `let input = stdin_read()`, handle `input.0`, then pass `input.1` to helpers. More than one input operation produces ERR 411; a reached helper containing one produces ERR 404.
- **G7 — `do` is mandatory for void/mutating builtins.** `do append(buf, 65)`, `do add(arr, x)`, `do set(arr, i, x)`. `let x = add(a,1)` → ERR 440, as for any function that gives nothing. Value builtins (`freeze/count/get/length/index/slice/concat/extend/shorten/new_array/new_buffer`) are used normally in expressions; `extend` and `shorten` return a length, so write `do extend(b, …)` when it is not wanted. To call any function only for its effect, write `do f(x)` rather than binding a name you never read.
- **G8 — Tuple `.N` must be an in-range integer literal**, checked at compile time (`t.99` on a 3-tuple → ERR 431).
- **G9 — Preserved old output.** A failed compilation leaves the previous `a.out` untouched. Check compiler status and its complete success envelope before executing the result; file existence alone cannot distinguish an old executable from a new one. A status 1 can also come after the new output is written, and then the new output stays: a hosted compile that cannot write its `0` marker (stdout closed, full or read-only, its reader gone, or any other write failure) says `compiler: output published, but the success marker could not be written` on stderr, best effort (with stderr closed or gone too, the 1 is silent), and leaves the new, complete `a.out`. A rejection, an input error or a publication failure always preserves the previous output.
- **G10 — Syntax shape.** `func name(args):` … `end`; `if cond:` / `elif cond:` / `else:` … `end`; `let x = …`; entry point `func main():`. Char literals `'K'`, `'\n'` are int byte values. Strings and chars take the escapes `\n` `\t` `\r` `\0` `\\`, plus `\"` in a string and `\'` in a char, and `\x` followed by exactly two hex digits (`0`–`9`, `a`–`f`, `A`–`F`, either case), which is that byte: `"\xc3\xa9"` is the two bytes of é, `'\xff'` is 255, and `"\x5cn"` is a backslash and an `n` (a byte written this way escapes nothing). When the two bytes after `\x` are not both hex digits, whatever they are (a quote, a newline, the end of the source), the literal is refused with `line N: \x needs two hex digits (ERR 111)`; a capital `\X` is an unknown escape (ERR 104). `main`'s rendered string shows a tab, carriage return or NUL as the raw byte, and a newline, double quote or backslash as `\n`, `\"` or `\\`. Comments are `-- …`. Blank space is the space, tab, carriage return and newline bytes only. A name starts with a letter or `_` and goes on with letters, digits and `_`. The two-byte operators are `==` `!=` `<=` `>=` `<<` `>>`; any other operator followed by `=` or by itself is two operators.
- **G11 — Known size limits of the compiler.** Nesting is counted in levels: a bare name or literal is level 1, and each operator, call, field or tuple access, tuple or record construction, `if`, `while` and `for` around it adds one (a type name, such as the `int` in `new_array(int)`, adds nothing). Every node is counted, including code in a function nothing calls and statements after a `return`. Past 2,000 levels the program is refused with `ERR 405` at the first node past the limit: a flat sum of 2,000 terms compiles and 2,001 terms does not, and 1,999 nested `if t:` around `return 7` compile where 2,000 do not (a comparison in the condition, or a deeper innermost statement, is a level more). The check runs before the function-table, record and type checks, so such a program gets `ERR 405` even when it has another fault as well. The `ast-dump` emit mode, which only prints the tree, does not apply this limit. The limit assumes the 8 MiB default stack: the compiler recurses once per level, and once for each function in a row of calls. The worst shape known needs about 7.3 MiB of it: 4,094 functions that each call the next, the first 1,000 from inside a `for` and the last from inside 1,996 of them, and then one with 1,996 nested `if`s after 3,500 statements. With 5,000 statements there it dies with a bare SIGSEGV, and with none it needs 5.5 MiB. Nested `for`s alone need 3.2 MiB, 1,999 nested `if`s 2.3, as many nested calls 2.1, and a chain of 4,090 functions that each call the next 2.4; on a smaller stack the compiler can still die with a bare SIGSEGV below the limit. The parser runs before the check and recurses too, for grouping and type brackets as well, which are no level: more than 3,000 brackets and blocks open at one place are refused with `ERR 405` there, in either mode (the deepest shape found, a call after an operator of every kind, takes 6.2 MiB of the parser's stack at 3,000). A flat sum does not nest that way: 1,000,000 terms are refused with `ERR 405`. Also not caught by a message yet: about 36,000 statements in one function body (assignments or `let`s; 36,000 `let`s compile, in 13 s and 1.1 GB of memory, and 36,500 do not; 10,000 of `let a, b = t` take 19 s), an `elif` chain of about 39,000 arms, or about 69,000 `not`s or minus signs in a row, kill the compiler with a bare SIGSEGV. For calls with many arguments nested deep with the nested call as the last argument (measured: eight arguments nested 1,999 deep, or 32 nested 1,000 deep; eight nested 1,500 deep compile, and so do the same calls nested as the first argument), the compiler uses up its own 3.5 GiB heap and stops with `herbert: out of memory (the 3.5 GiB heap is used up)` and exit status 1, leaving any previous `a.out` in place. One shape is slow: a row of names, each given a tuple or a value record that holds the one before (`let b = (a, 1)`, then `let c = (b, 1)`, and so on): 200 names take 4 s, and 400 more than a minute. A long row of calls is not, each of a new function and given what the one before gave (`x = f1(x)`, then `x = f2(x)`, and so on), outside a block or inside, nor is a chain of functions that each return a call of the next: 3,000 of either compile in under 0.2 s. With more than 100 blocks open around it, those that the calls leading to it stand in counted too, such a row is slow (3,000 steps take 4 s and 1.3 GB). A program may have at most 4,096 function instances, `main` and each copy of a polymorphic function counted: 4,096 compile, and 4,097 or more are refused with `ERR 441` at the call that makes the last, in words that name the limit. A type that a function is given may be nested at most 256 deep: a number, bool, string, buffer or any record is 1 deep, and a tuple or an array one deeper than its deepest part. A call that gives a deeper one is refused with the same `ERR 441` at that call's line. So a function that calls itself with a larger type each time (wrapping its argument in one more tuple, say) is refused too, in words that name the limit, when it comes to either: in under 0.01 s for that one, in 0.9 s for one of 26 lines with 89 calls of itself, and later the longer the function is. A row of calls that comes to an end within both compiles. A value that no function is given may be nested deeper. (Times are from one development machine.)
- **G12 — `==` takes two of one kind.** `"3" == 3` is refused (`ERR 430`), and so are `t == u` for tuples, records, arrays and buffers: compare the parts, `t.0 == u.0 and t.1 == u.1`. A char is an int, so `index(s, 0) == 'n'` is right and `index(s, 0) == "n"` is refused.
- **G13 — A number in text is `decimal(n)`.** A piece must be a string, so `concat("n=", n)` is refused with `line N: this is an int, and 'concat' takes a string here; a number goes into text as decimal(n) (ERR 430)`; write `concat("n=", decimal(n))`. `decimal` exists only directly inside `concat` or `extend`: `let s = decimal(n)` is `ERR 449`, and `concat(decimal(n))` is the number as a string. A value of the wrong kind given to a library function is marked in your call, and the lines of `lib/text.herb` that hand it on and use it come below; for some, such as `"|"` where the byte `'|'` belongs, it is the other way round ([lib/README.md](../lib/README.md#function-tables)).
- **G14 — `do shorten(b, 0)` before rewriting a reused buffer.** `extend` adds to the end, so without it each pass keeps the text of the passes before: the buffer grows every time, and every earlier line shows again on the first repeat.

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

### Example 3b — the same as tail recursion + accumulator (TCO-flat, scales)
```herbert
func loop(i, n, acc):
    if i >= n:
        return acc
    end
    return loop(i + 1, n, acc + i)
end
func main():
    return loop(0, 2000, 0)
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

### Example 5 — buffers, arrays, freeze, count, length, tuple field, `do`
```herbert
func payload(seed):
    let buf = new_buffer()
    do append(buf, 65)
    do append(buf, 66)
    do append(buf, 67)
    do append(buf, 68)
    let s = freeze(buf)
    let arr = new_array(string)
    do add(arr, s)
    do add(arr, "fixed-literal-payload")
    let t = (s, count(arr), seed)
    return length(s) + t.1
end
func loop(i, n, acc):
    if i >= n:
        return acc
    end
    let r = payload(i)
    return loop(i + 1, n, acc + r)
end
func main():
    return loop(0, 10000, 0)
end
```
**stdout:** `60000\n`  *(each payload = length("ABCD")=4 + count(arr)=2 = 6; ×10000)*

### Example 6 — a rundown line cut into its stories with `slice`
```herbert
func main():
    let rundown = "cold open|weather|sports"
    let from = 0
    let i = 0
    while i <= length(rundown):
        if i == length(rundown) or index(rundown, i) == '|':
            do flogger("- ")
            do flogger(slice(rundown, from, i))
            do flogger("\n")
            from = i + 1
        end
        i = i + 1
    end
end
```
**stdout:** `- cold open\n- weather\n- sports\n`  *(each story is a slice of the one string; nothing is copied)*

### Example 7 — lines written into one buffer, and one `concat`
```herbert
func main():
    let rundown = "cold open|weather|sports"
    let line = new_buffer()
    do buffer_fill(line, 64, 0)
    do shorten(line, 0)
    let stories = 0
    let from = 0
    let i = 0
    while i <= length(rundown):
        if i == length(rundown) or index(rundown, i) == '|':
            stories = stories + 1
            do shorten(line, 0)
            do extend(line, decimal(stories, 2), " ", slice(rundown, from, i), "\n")
            if linux_syscall6(1, 1, buffer_address(line), buffer_length(line), 0, 0, 0) != buffer_length(line): do process_exit(1) end
            from = i + 1
        end
        i = i + 1
    end
    do flogger(concat(decimal(stories), " stories in ", decimal(length(rundown)), " bytes\n"))
end
```
**stdout:** `01 cold open\n02 weather\n03 sports\n3 stories in 24 bytes\n`  *(the loop follows the loop rule: each line is written into the one buffer made before the loop and goes out by its address and length, with no copy, and a write that fails or stops short ends the program with status 1, as `flogger` would; the summary line is one `concat`, made once)*

### Example 8 — a news tool: how long each story reads
Built with `make program SOURCE=readtime.herb SUPPORT="linux text clock"`. A line of the input is `slug|copy`, read at three words a second, rounded up.
```herbert
func read_time(copy):
    let words = 0
    let word = text_word(copy, 0)
    while length(word.0) > 0:
        words = words + 1
        word = text_word(copy, word.1)
    end
    return (words + 2) / 3
end

func main():
    let s = linux_input(stdin_read(), "readtime: cannot read standard input\n")
    let out = new_buffer()
    let total = 0
    let at = 0
    while at < length(s):
        let line = text_line(s, at)
        at = line.1
        if text_count(line.0, '|') != 1: do linux_die(concat("readtime: not slug|copy: ", line.0, "\n")) end
        let seconds = read_time(text_nth(line.0, 1, '|'))
        total = total + seconds
        do text_add_left(out, text_upper(text_first(text_trim(text_nth(line.0, 0, '|')), 12)), 14)
        do text_add_right(out, clock_duration_text(seconds), 5)
        do extend(out, "\n")
    end
    do text_add_left(out, "TOTAL", 14)
    do text_add_right(out, clock_duration_text(total), 5)
    do extend(out, "\n")
    do linux_print(out)
end
```
Given `council vote|The council votes tonight on the new water rate. It would rise four percent.` and ` weather |Rain by six, then clearing.`, a line each, it prints:
```
COUNCIL VOTE   0:05
WEATHER        0:02
TOTAL          0:07
```
*(a program that runs once: each line, field and word is a cut of the one input, and only the capitals, the times and the page take heap. Every library function is tabled in [lib/README.md](../lib/README.md).)*

### Example 9 — the same tool on the everyday library
Built with `make program SOURCE=readtime.herb OUTPUT=build/readtime SUPPORT=everyday`. For a program that runs once this is the way to write it; Example 8 shows the pieces underneath.
```herbert
func main():
    let total = 0
    for line in program_lines():
        let slug = text_upper(text_first(text_trim(text_before(line, "|")), 12))
        let seconds = (count(text_words(text_after(line, "|"))) + 2) / 3
        do flogger(concat(text_left(slug, 14), text_right(clock_duration_text(seconds), 5), "\n"))
        total = total + seconds
    end
    do flogger(concat(text_left("TOTAL", 14), text_right(clock_duration_text(total), 5), "\n"))
end
```
It prints what Example 8 prints. A line with no `|` stops it in words: `readtime: there is no "|" in "council vote"`.

### Bonus — raw stdout via flogger (I/O idiom)
```herbert
func main():
    do flogger("hi")
    return 7
end
```
**stdout:** `hi7\n`  *(flogger writes "hi" with no newline; then main's `7\n` is rendered)*

## 8. The `-- emit:` first line

A source whose first line starts with the nine bytes `-- emit: ` is not an ordinary program with a comment on top: the
rest of that line names a compiler route, and the compiler has one route.

- **`-- emit: ast-dump`** is an inspection route: it writes the parsed tree to stdout, then the `0` success marker,
  and publishes no `a.out`. The line must be exactly that, ended by a newline or by the end of the input. The route
  applies only the limit on open brackets and blocks (G11) and does not ask for a `main`: `-- emit: ast-dump` as the whole input prints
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
