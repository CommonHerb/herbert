# Learn Herbert

You can spend the first evening making a countdown to air. By the last evening
you'll have a tool that tells you what time each story will start and which
story you could pull to make a hard out.

| Evening | What you'll make |
| --- | --- |
| 1 | [A cue](#1-your-first-cue) · [seconds left](#2-where-the-seconds-went) · [a time check](#3-will-it-fit) · [a countdown](#4-count-down-to-air) |
| 2 | [A script timer](#5-time-a-script) · [a story list](#6-put-the-stories-in-order) · [a clock format](#7-teach-herbert-how-you-write-time) |
| 3 | [A program that listens](#8-ask-for-a-time) · [a guessing game](#9-let-the-computer-guess) |
| 4 | [An election table](#10-election-night) · [a shift note](#11-leave-a-note-for-the-next-shift) |
| 5 | [A window that redraws](#12-a-window-that-redraws) · [a budget for the last block](#13-time-the-last-block) |
| 6 | [A timing sheet that suggests a cut](#14-make-the-hard-out) |

Each chapter ends with two or three things to try. [Answers](#answers) are at the back.
Start each try from the printed version. Keep experiments in a separate copy
so you can come back to the original.

## 1. Your first cue

**`cue.herb`**

```herbert
func main():
    do print("Stand by, camera two.")
    do print("Take two.")
end
```

```sh
herbert run cue.herb
```

```text
Stand by, camera two.
Take two.
```

### Get those two lines on your screen

You'll need a 64-bit Intel or AMD computer that runs Linux. Open
https://github.com/CommonHerb/herbert in your browser, choose **Code**,
then **Download ZIP**, and unpack the file. In your file manager, open
the folder that holds `README.md` and the `bootstrap` folder. Right-click an empty
spot and choose **Open in Terminal**. A terminal is a window where you
type a command and press Enter to carry it out.

Copy this whole line into that window and press Enter. It checks the
compiler that came in the download and builds Forge.

`(cd bootstrap/seed && sha256sum -c gen1.seed.sha256) && cp bootstrap/seed/gen1.seed build-boot && chmod +x build-boot && ./build-boot < tools/forge_boot.herb > /dev/null && chmod +x a.out && mv a.out forge && ./forge all`

Then type `./build/forge install` and press Enter. Look at the last line. If it mentions
`PATH`, type this once, exactly as it stands:
`echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc`. It tells
every terminal you open from now on where `herbert` is. Close this one.

In your file manager, make a new folder called `practice` in your home
folder. Open a terminal **in practice** the same way, now and each time
you come back to the book.

Open a plain text editor such as Text Editor or Kate. Type the four lines
under **`cue.herb`**. Use straight double quotes and four spaces before
each `do`. Save the file in `practice` as `cue.herb`. Check the name in
the file manager. Some editors add `.txt`.

Now type `herbert run cue.herb` in the terminal. The two lines under that
command above are what Herbert prints. Leave them out of the file. Change
the camera number in both lines in the editor. Save. Press the up arrow in
the terminal to bring back the command, then Enter to run it again.
Change both lines back to camera two and save for the rest of the chapter.

Here's how to read the boxes from now on. A file name in bold goes with
the box below it. Save that box in the editor. Type commands that start
with `herbert run`, `herbert check` or `herbert build` in the terminal.
The box after a command shows what to expect.
Match capitals and small letters in names. If you change a file, save it
before you run the command again.

### Read your file

A **program** is a set of instructions. A group of instructions with a
name is a **function**. Read `func main():` as “here's where the program
starts.” The parentheses belong to the name when you write a function or
ask it to work. There's nothing to put between them for `main`.

The colon opens a group of lines, called a **block**. Line up its `end`
with `func`. Moving the lines inside four spaces to the right is called
**indenting**. It helps you see which lines belong together. Herbert uses
`end` to tell where the block finishes.

Each `do print` asks the function named `print` to write a line. The
quotes tell Herbert exactly where the text starts and ends. They stay in
the file. The period inside the quotes goes on the screen.
Each `print` moves you to a new line when it finishes.

### Read a refusal

Make a second file with the colon missing. Leave the first file alone.

**`slip.herb`**

```herbert
func main()
    do print("Take two.")
end
```

```sh
herbert check slip.herb
```

```error
slip.herb line 1: this line needs a ':' at its end (ERR 215)
    func main()
               ^
```

Before a program runs, another program called the **compiler** reads your
file and turns it into instructions the computer can carry out. Here it
stopped. The first line of the message names your file and tells you
which line to look at. Count from 1 and include blank lines. The next line
shows what you wrote. The `^` points to the space right after the closing
parenthesis, where the colon belongs.

Put the colon back, save and check again. This is an ordinary part of
writing a program. Change one thing, save, check, then run it to see
whether the change did what you meant.

### Keep a program

Back to the first file. Check it without running it.

```sh
herbert check cue.herb
```

```text
cue.herb: no mistakes found in what main calls
```

A **call** asks a function to work. Take that last line literally. Herbert
can miss mistakes in functions that nothing calls. And it can't know
which camera you meant.

```sh
herbert build cue.herb
```

```text
built cue
```

Your folder now has `cue.herb`, the text you edit, and `cue`, a program
you can start by typing `./cue`. The dot means this folder. If you change
the text, build again to update `cue`. During the rest of the book use
`herbert run` to hear from the version you saved most recently.

### Try it

1. Put “Ready for the wide shot.” between the two cues.
2. Leave an empty line on screen between the original cues. Try `do print()`.

[Answers for chapter 1](#chapter-1-your-first-cue)

## 2. Where the seconds went

**`breaktime.herb`**

```herbert
func main():
    let available = 90
    let spot = 30
    let left = available - spot
    do print("After one spot: ", left)
    left = left - spot
    do print("After two spots: ", left)
end
```

```sh
herbert run breaktime.herb
```

```text
After one spot: 60
After two spots: 30
```

With two spots booked, you still have room for a 30. Pencil in a third
one. Subtract the last 30 and you have zero seconds left.

`let` gives a new name to a value. Here the values are whole numbers of
seconds. A name whose value you can change is a **variable**.
Read `let spot = 30` as “call this number spot.” There are no quotes
around `30`. You want to do arithmetic with it.

Read `left = left - spot` from the right. Take the current value of `left`,
subtract `spot` and give the answer to `left`. Only then does the old
value go away. The other two names still hold 90 and 30.

| After this step | `available` | `spot` | `left` |
| --- | ---: | ---: | ---: |
| Give the break a length | 90 | | |
| Give the spot a length | 90 | 30 | |
| Take out the first spot | 90 | 30 | 60 |
| Take out the second | 90 | 30 | 30 |

That table is a way to work out what a program should do before you run
it. You can also put a `do print(left)` between two steps to see where the
answer first goes wrong.

`print` can take several pieces, separated by commas. It puts them right
up against each other. The blank after the colon belongs inside the quotes.
For arithmetic you also have `+` for addition and `*` for multiplication.

### When a name already has a value

**`twice.herb`**

```herbert
func main():
    let left = 90
    let left = left - 30
    do print(left)
end
```

```sh
herbert check twice.herb
```

```error
twice.herb line 3: 'left' already has a value here; give it another int with left = ..., or pick another name (ERR 452)
        let left = left - 30
            ^^^^
twice.herb line 2: it is made here
        let left = 90
            ^^^^
```

`int` is Herbert's word for a whole number. The second mark takes you
back to the first `let`. Keep that one. On line 3 take out `let` and the
space after it. You want to change the value you already have.

### Try it

1. Make the break two minutes long. Set `available` with a multiplication.
2. Book a 15 for the second spot only. Keep the 90-second break. How much is left?

[Answers for chapter 2](#chapter-2-where-the-seconds-went)

## 3. Will it fit?

**`fit.herb`**

```herbert
func main():
    let slot = 45
    let read = 32
    let sound = 17
    let total = read + sound
    if total > slot:
        do print("Cut ", total - slot, " seconds")
    elif total == slot:
        do print("On time")
    else:
        do print("Room for ", slot - total, " seconds")
    end
end
```

```sh
herbert run fit.herb
```

```text
Cut 4 seconds
```

You have 45 seconds. The anchor copy and the sound bite add up to 49.
Before you take time off either, you need to know which way the difference
goes. A choice like this starts with `if`.

`total > slot` asks whether the total is greater than the slot. The
answer to a test is either `true` or `false`. Here it's true, so Herbert
prints the first line and skips to the `end` of the whole choice.

If the first test fails, `elif` means “otherwise, if.” Two equal signs
ask whether two values are equal. When neither test succeeds, `else` gets
the turn. Only one of the three lines prints. Use `!=` for “not equal,”
`<` for less than, `<=` for at most and `>=` for at least.

Follow the indentation back up from the bottom. The last `end` goes with
`func`. The one above it goes with `if`. The words `elif` and `else`
belong to that same choice.

### When the question looks like an instruction

**`match.herb`**

```herbert
func main():
    let total = 45
    if total = 45:
        do print("On time")
    end
end
```

```sh
herbert check match.herb
```

```error
match.herb line 3: '=' gives a name its value; to compare, write '==' (ERR 215)
        if total = 45:
                 ^
```

Keep one `=` in the line that sets `total`. Put two side by side under
the mark in the question.

### Try it

1. Find a value for `sound` that gets you the middle line.
2. Put `sound` back at 17 and cut the read to 25. Predict the line before you run it.

[Answers for chapter 3](#chapter-3-will-it-fit)

## 4. Count down to air

**`air.herb`**

```herbert
use clock

func main():
    let left = 3
    while left > 0:
        do print(left)
        do clock.wait(1)
        left = left - 1
    end
    do print("On air")
end
```

```sh
herbert run air.herb
```

```text
3
2
1
On air
```

Count along with the numbers. There's a second after “1” too. If you
need to stop partway through a run, press Ctrl+C in the terminal.

A **loop** is a block you can go through more than once. `while` asks
its question before each trip through the block. When the answer is true,
Herbert prints the number, waits and takes one away. At the first `end`
it goes back to the question. With `left` down to zero the answer is
false. Now Herbert goes past that `end` and prints the cue.

| `left` when asked | Greater than zero? | What happens |
| ---: | --- | --- |
| 3 | yes | Print 3, wait, change to 2 |
| 2 | yes | Print 2, wait, change to 1 |
| 1 | yes | Print 1, wait, change to 0 |
| 0 | no | Go on to the cue |

If you leave out the subtraction, what will ever make the answer false?
Ask that of each `while` you write.

`clock.wait` is the function `wait` in the library's file `clock`. The
**library** is a collection of functions that ships with Herbert. The
line `use clock` at the very top makes `clock` available in this file,
and the dot picks `wait` from it. The number inside the parentheses tells
`clock.wait` how many seconds to wait.

Keep library names like `clock.herb` free in your practice folder. If
you give a file that name, `use clock` finds two files and Herbert asks
you to rename yours. Don't give a variable a used file's name like
`clock` or `text` inside a function that calls `clock.wait` or
`text.words` either, or Herbert won't know which `clock` you meant.

Each wait starts when the program gets to it. Printing and other work take
time too. Use this for rehearsal. A long count can drift away from the
studio clock.

### Try it

1. Give yourself five seconds and end with “Roll open.”
2. Start at zero. Will you wait a second before you see the cue?

[Answers for chapter 4](#chapter-4-count-down-to-air)

## 5. Time a script

**`readtime.herb`**

```herbert
use text

func main():
    let copy = "Both lanes of River Road are open again."
    let words = text.words(copy)
    do print(count(words), " words")
    do print(count(words) / 2.5, " seconds")
end
```

```sh
herbert run readtime.herb
```

```text
8 words
3.2 seconds
```

Read that line aloud against a clock. The estimate assumes two and a half
words a second, or 150 a minute. Many anchors read 150 to 180 words a
minute; exercise 2 shows how to change the pace. Change the copy to a
line you might read tonight. For a fair test, spell out numbers the way
you'll say them.

`/` divides and gives a **decimal**, a number with a decimal point, even
when two whole numbers divide evenly.

`text.words(copy)` gives you a list. Herbert calls a list like this an
**array**. Spaces and line breaks separate the words. The period stays
with `again.` The call to `count` gives you the number of items in the
array. With `count(copy)` you'd be measuring how much space the text
takes in the computer, in units called bytes. Even a space takes a byte.
Some letters take several.

One difference from `print` matters here. `text.words` gives back
something you want to keep. That's why the call stands on the right of
`let words =`. Use `do` when you're asking for an action, such as
printing or waiting.

### Keep the copy in its own file

Add one word. Nine words come to 3.6 seconds. For a timing sheet you
want a whole number, and `round` gives the nearest one.

Save these two lines beside your programs. Use the name above the box.
This time the file holds the words to read.

**`river.txt`**

```text
Both lanes of River Road
are now open again.
```

**`timer.herb`**

```herbert
use files, text

func main():
    let copy = files.read("river.txt")
    let words = text.words(copy)
    let n = count(words)
    let seconds = round(n / 2.5)
    do print(n, " words")
    do print("Allow ", seconds, " seconds")
end
```

```sh
herbert run timer.herb
```

```text
9 words
Allow 4 seconds
```

`files.read` brings in the entire file as one piece of text. The quotes
in the program surround the file name. You can put quotes in the script
itself and Herbert will read them right along with the copy. Revise
`river.txt`, save it and run the same command. You can keep the program
unchanged all evening.

### When a library name goes missing

**`words.herb`**

```herbert
func main():
    do print(text.words("Road open"))
end
```

```sh
herbert check words.herb
```

```error
words.herb line 2: there is no 'text' here; a file that is used is named first: use text (ERR 206)
        do print(text.words("Road open"))
                 ^^^^
```

Start above `func main` and add `use text`. Inside the parentheses the
inner call makes the list first. Then `print` can show you the list itself.
When you know what you want to do and need the name for it, start with
[the everyday library](../lib/README.md#the-everyday-library). For this
chapter, go straight to the tables for [text](../lib/README.md#textherb)
and [files](../lib/README.md#filesherb).

### Try it

1. Give `timer.herb` an empty `river.txt`. How many seconds does it allow?
2. A reader does three words a second. What do you change? Test eight,
   nine and ten words.

[Answers for chapter 5](#chapter-5-time-a-script)

## 6. Put the stories in order

**`order.herb`**

```herbert
func main():
    let stories = ["Bridge", "Schools", "Weather"]
    do insert(stories, 1, "Roads")
    do add(stories, "Sports")
    for place, story in stories:
        do print(place + 1, ". ", story)
    end
end
```

```sh
herbert run order.herb
```

```text
1. Bridge
2. Roads
3. Schools
4. Weather
5. Sports
```

The bridge leads. The road closure belongs right behind it. Where would
you put a live report that has to go first?

Square brackets let you write an array yourself. Put commas between
items. Keep them all the same kind. These are texts, so each has its own
quotes. The order you write is the order you get.

Herbert counts places from zero. Picture a place as the number of
stories you have to pass to get there.

| Place before the changes | 0 | 1 | 2 |
| --- | --- | --- | --- |
| Story | Bridge | Schools | Weather |

You pass one to reach Schools. `insert` puts Roads in that place and moves
Schools and everything behind it one place along. `add` puts Sports at
the end. Both calls change the array you give them.

`for` runs a block once for each item. On the first trip, `place` holds
0 and `story` holds `"Bridge"`. On the second, they're 1 and `"Roads"`.
The `+ 1` changes only the number the reader sees. If you need only the
titles, you can start that loop with `for story in stories:` and print
`story` alone.

### Pick one story

**`lead.herb`**

```herbert
func main():
    let stories = ["Bridge", "Schools", "Weather"]
    do print("Lead: ", get(stories, 0))
    do print("Last: ", get(stories, count(stories) - 1))
end
```

```sh
herbert run lead.herb
```

```text
Lead: Bridge
Last: Weather
```

`get` takes the array and the place you want. To pick the last of
three, pass two. For an array that might be empty, check that
`count(stories) > 0` first.

### When you go one past the end

**`last.herb`**

```herbert
func main():
    let stories = ["Bridge", "Schools", "Weather"]
    do print(get(stories, count(stories)))
end
```

```sh
herbert check last.herb
```

```text
last.herb: no mistakes found in what main calls
```

```sh
herbert run last.herb
```

```error
herbert: last.herb line 3: get: position 3 out of range (count 3)
```

This time the program started. It stopped when it tried to get the
story in place 3. A mistake that shows up during a run can depend on the
data. Give this one the same subtraction as `lead.herb`. To test your
repair, run it again.

### Try it

1. In `order.herb`, put “Live” first. Keep Roads right after Bridge.
2. Have `lead.herb` print the second story too, between the other two.

[Answers for chapter 6](#chapter-6-put-the-stories-in-order)

## 7. Teach Herbert how you write time

**`lengths.herb`**

```herbert
func stamp(seconds):
    let minutes = floor(seconds / 60)
    let rest = seconds % 60
    return concat(minutes, ":", zeros(rest, 2))
end

func main():
    do print("Interview  ", stamp(65))
    do print("Tag        ", stamp(8))
end
```

```sh
herbert run lengths.herb
```

```text
Interview  1:05
Tag        0:08
```

Work starts in `main`. You can write `stamp` above or below it.
When Herbert comes to `stamp(65)`, it sets aside the printing for a
moment and goes to `stamp`. Follow the 65.

1. In `stamp` the arriving value gets the name `seconds`. A name like
   that between the parentheses of a function is a **parameter**.
2. `floor(seconds / 60)` keeps the whole part of the division, one full
   minute. The sign `%` gives the remainder after division. Here five
   seconds are left.
3. `zeros(rest, 2)` adds zeros on the left until there are at least two
   digits. Here 5 becomes the text `05`. `concat` joins the pieces the
   same way `print` would.
4. `return` hands the finished text back and leaves the function. Now
   `print` has everything it needs to finish its line.

The names you make inside a function belong to that call. On the next
call, `seconds` starts at 8. You can use `stamp` anywhere you need its
answer, even in the middle of a line. You only have to decide how to
write a time in one place.

### Check the minute boundary

**`minute.herb`**

```herbert
use clock

func main():
    for seconds in [59, 60, 61, 3600]:
        do print(seconds, " seconds is ", clock.duration_text(seconds))
    end
end
```

```sh
herbert run minute.herb
```

```text
59 seconds is 0:59
60 seconds is 1:00
61 seconds is 1:01
3600 seconds is 1:00:00
```

The library has a function for this job too. It switches to hours at
3,600 seconds. Your `stamp` keeps counting minutes for as long as you
need. Choose the one that matches the sheet you're making.

When you test a rule, try the value where the answer changes and one
on either side. You'll use the same idea when a show runs one second long.

### Try it

1. In `lengths.herb`, time a 3,605-second interview. What does `stamp`
   give you? What would the library give you?
2. Give minutes at least two digits as well. Keep the original two lengths.

[Answers for chapter 7](#chapter-7-teach-herbert-how-you-write-time)

## 8. Ask for a time

**`ask.herb`**

```herbert
use clock, program, text

func main():
    do print("How many seconds did the interview run?")
    let more, line = program.ask("> ")
    if not more:
        return
    end
    let ok, seconds = text.read_whole(text.trim(line))
    if ok:
        do print("Log ", clock.duration_text(seconds))
    else:
        do print("Use digits, as in 74.")
    end
end
```

```sh
herbert run ask.herb
```

```console
How many seconds did the interview run?
> 74
Log 1:14
```

When you see the `>` prompt, type what follows it and press Enter. Here you type
`74`. From now on, boxes that show a conversation include your typing.
Run the same file again and try typing `1:14`.

```sh
herbert run ask.herb
```

```console
How many seconds did the interview run?
> 1:14
Use digits, as in 74.
```

Every answer comes in as text. Even when you type two digits, the program
first gets the text `"74"`. It takes two questions to turn your typing
into a length.

**Did a line arrive?** `program.ask` writes the little prompt and waits.
It gives back two values together. A group of values that travel together
is called a **tuple**. Put two names after `let` to take a pair apart.
The first, `more`, says whether there was a line. The second, `line`,
holds whatever you typed, with the Enter taken off.

Pressing Enter on its own sends an empty line. Pressing Ctrl+D at the
start of an empty line tells the terminal there's no more input. In that
case `more` is false. `not` flips a true or false answer. Here `not more`
is true and the `return` on its own leaves `main`, which ends the program.

**Can you use the line as a number?** `text.trim` takes spaces and tabs
off both ends. `text.read_whole` tries to read what's left as digits. It
gives a pair too. A line of `74` gives `true` and 74. A line of `1:14`
gives `false` and 0. A real zero gives `true` and 0. Test `ok` before you
use the number, or a typing mistake can turn into a zero on your sheet.

### Ask again in the same run

**`again.herb`**

```herbert
use clock, program, text

func main():
    do print("Length in minutes and seconds?")
    while true:
        let more, line = program.ask("> ")
        if not more:
            return
        end
        let entry = text.trim(line)
        if clock.is_duration(entry):
            do print(clock.duration(entry), " seconds")
            break
        end
        do print("Try 1:14 or :30.")
    end
    do print("Ready to log")
end
```

```sh
herbert run again.herb
```

```console
Length in minutes and seconds?
> 1:72
Try 1:14 or :30.
> 1:12
72 seconds
Ready to log
```

A colon changes the question. `clock.is_duration` asks whether the entry
is a length the clock can read. The seconds after the colon have to be
two digits from 00 to 59. Only after that test succeeds do you ask
`clock.duration` to read it. Now the number comes out in seconds.

`while true` keeps coming back. A good answer reaches `break`, which
leaves the loop and goes on to the line below its `end`. Ending the input
reaches `return` and leaves the whole function. Those exits lead to
different places. You can tell which one you took by whether you saw
the last line.

A name made at the top of the loop lasts through that trip. On the next trip
you can use `let` for a new `line`. A name made before the loop keeps
its value from one trip to the next.

### Try it

1. In `ask.herb`, compare pressing Enter on an empty line with typing `0`.
   Which one gets a time?
2. Count the entries in `again.herb`, including the one that succeeds.
   Print the count after the loop. Where does the first `let` go?

[Answers for chapter 8](#chapter-8-ask-for-a-time)

## 9. Let the computer guess

**`guess.herb`**

```herbert
use program, text

func main():
    let low = 1
    let high = 15
    do print("Think of a number from 1 to 15.")
    do print("Say higher, lower or yes.")
    while low <= high:
        let guess = floor((low + high) / 2)
        do print("Is it ", guess, "?")
        let more, line = program.ask("> ")
        if not more:
            return
        end
        let answer = text.lower(text.trim(line))
        if answer == "yes":
            do print("Your number is ", guess, ".")
            return
        elif answer == "higher":
            low = guess + 1
        elif answer == "lower":
            high = guess - 1
        else:
            do print("Use higher, lower or yes.")
        end
    end
    do print("Those answers leave no number. Start another round.")
end
```

```sh
herbert run guess.herb
```

```console
Think of a number from 1 to 15.
Say higher, lower or yes.
Is it 8?
> higher
Is it 12?
> lower
Is it 10?
> Higher
Is it 11?
> yes
Your number is 11.
```

You have 15 clips from an interview. Which one has the quote you want?
Pick a clip number from 1 through 15 and keep it to yourself. Each
answer tells the program which clips to cross off.

`(low + high) / 2` averages the two ends, and `floor` keeps the whole
number at or below it when the average falls halfway, as `(1 + 2) / 2`
comes to 1.5 and `floor` gives 1. `text.lower` turns the capital H into
a small h before the comparison. If your answer is unrecognized, neither
end moves, so you get another chance at the same guess.

With one possibility left, `low` and `high` are equal, and the equals
sign in `<=` lets the program ask that last question. Another “higher”
pushes `low` past `high`, ending the loop because the answers don't fit
together.

Why four guesses? Of the 15 clips, seven lie on each side of clip 8.
If the first guess misses, you have seven clips left. Another miss
leaves three. A third leaves one.

### Try it

1. Pick 1. Write down the guesses you expect, then play.
2. Say “higher” to every guess, even 15. Which line ends the round?
   Explain why you see it only after 15.

[Answers for chapter 9](#chapter-9-let-the-computer-guess)

## 10. Election night

**`look.herb`**

```herbert
use csv

func main():
    let table = csv.read("parks.csv")
    do print(table.names)
    do print("Reporting: ", count(table.rows))
end
```

Save this second file alongside it. Keep the quotes around `Hill, East`.

**`parks.csv`**

```csv
Precinct,Yes,No
Lake,316,284
"Hill, East",407,398
Mill,302,318
```

```sh
herbert run look.herb
```

```text
["Precinct", "Yes", "No"]
Reporting: 3
```

This is a made-up vote on a park bond. There's one row per reporting
precinct. **CSV** means comma-separated values. Each comma starts another
cell, except inside quotes. If you open the file in a spreadsheet,
`Hill, East` should sit in a single cell. To make your own file there,
put the column names in the first row and save a copy as **CSV UTF-8**.
UTF-8 is a way to store text that keeps letters like é intact.

`csv.read` gives you several things under one name. A value with named
parts is a **record**. Each part is a **field**. Where `csv.read` used
the dot to pick a function from a file, `table.names` uses it to pick a
field from a record: “the names in this table.” They're an array of
texts. The other field you're using, `table.rows`, holds an array of
rows. Each row is itself an array of cells. The heading stays out of the
count.

### Make a table you can check

**`tally.herb`**

```herbert
use csv, linux, program, text

func main():
    let given = program.arguments()
    if count(given) != 1:
        do program.usage("RESULTS.csv")
    end
    let table = csv.read(get(given, 0))
    let precinct = csv.column(table, "Precinct")
    let yes = csv.column(table, "Yes")
    let no = csv.column(table, "No")
    let seen = new_array(string)
    let rows = [["Precinct", "Yes", "No"]]
    let all_yes = 0
    let all_no = 0
    for i, row in table.rows:
        let name = text.trim(get(row, precinct))
        if name == "" or linux.one_line(name) != name:
            do stop(csv.where(table, i), ": give a one-line precinct name.")
        end
        if has(seen, name):
            do stop(csv.where(table, i), ": give each precinct a distinct name")
        end
        do add(seen, name)
        let y = csv.whole(table, i, yes)
        let n = csv.whole(table, i, no)
        if y < 0 or n < 0:
            do stop(csv.where(table, i), ": give vote counts of zero or more.")
        end
        all_yes = all_yes + y
        all_no = all_no + n
        if all_yes < 0 or all_no < 0:
            do stop(csv.where(table, i), ": total too large. Check the counts.")
        end
        do add(rows, [name, text.commas(y), text.commas(n)])
    end
    if count(seen) == 0:
        do stop("No returns yet. Check the export.")
    end
    do add(rows, ["Total", text.commas(all_yes), text.commas(all_no)])
    for line in text.table(rows, "lrr"):
        do print(line)
    end
end
```

```sh
herbert run tally.herb parks.csv
```

```text
Precinct      Yes     No
Lake          316    284
Hill, East    407    398
Mill          302    318
Total       1,025  1,000
```

Trace the Yes column on paper. You're at 316 after Lake, 723 after
Hill, East and 1,025 after Mill. That's a lead of 25 among these returns.
The file doesn't say how many precincts are still out.

**Choose the file.** The extra word `parks.csv` after the program name
is an **argument**, a value you give the program when you start it.
`program.arguments()` gives an array of those words. Read
`count(given) != 1` as “the count isn't one.” If so, `program.usage`
shows how to run the program and stops. Now you can try another file
without touching the program.

**Find the columns once.** `csv.column` looks up a heading and gives you
its place. Here `yes` is 1. If the county moves Yes to the right of No
tomorrow, the lookup will find its new place. For each row, `i` counts
from zero as usual. `csv.whole(table, i, yes)` reads that row's Yes
cell as a whole number.

**Check before printing.** `new_array(string)` starts an empty array
that will hold texts. Herbert calls a text a `string`. `seen` keeps the
precinct names you've checked, while `rows` starts with the heading row
and collects an array of three cell texts for each line of the table.

Each precinct needs a name that fits on one line. A spreadsheet cell
can hold a line break or a tab. `linux.one_line(name) != name` catches
any character that would break a line or move the cursor. With `or`,
Herbert tests from left to right and stops as soon as one part is true.
On an array, `has(seen, name)` looks for a whole item equal to the name.

`csv.where` gives the file name and the row number you'd see in the
spreadsheet. The heading counts as row 1. `stop` puts the program's name
in front, prints your reason and ends the run. If a huge typo pushes a
running total past Herbert's largest whole number, it wraps below zero
and stops there too, so no partial table goes up on screen.

**Line up the figures.** `text.commas` turns 1025 into `1,025`. Once
every row is checked and the `Total` row is added,
`text.table(rows, "lrr")` measures the widest cell in each column and
gives back the finished lines. In `"lrr"`, `l` lines the precinct names
up on the left and the two `r`s line the vote counts up on the right.

### A blank vote count

**`early.csv`**

```csv
Precinct,Yes,No
Lake,316,284
Mill,,318
```

```sh
herbert run tally.herb early.csv
```

```error
tally: early.csv, row 3: "Yes" is empty, and a whole number is wanted there
```

Find row 3, column Yes. A blank gives you no figure to report. Get the
number from the source before you rerun the table. The program can catch
a repeated name with the same spelling. It can't tell that “Lake” and
“LAKE” refer to the same place, or that a whole precinct is missing.
Check names and coverage against the precinct list.

### Try it

1. In a copy of `parks.csv` called `four.csv`, add `Prairie,90,115`
   on its own line. Is anyone ahead?
2. What happens if you give that fourth row the name Lake? Check the
   row number in the message.

[Answers for chapter 10](#chapter-10-election-night)

## 11. Leave a note for the next shift

**`handoff.herb`**

```herbert
use files, program, text

func main():
    let path = "shift_notes.txt"
    if files.there(path):
        let notes = files.lines(path)
        if count(notes) > 0:
            do print("Last note: ", get(notes, count(notes) - 1))
        end
    end
    do print("Leave a note, or press Enter to finish.")
    let more, line = program.ask("> ")
    if more and count(text.trim(line)) > 0:
        do files.add_to(path, concat(line, "\n"))
        do print("Saved")
    end
end
```

Start in your practice folder with no file called `shift_notes.txt`.
Use a fresh folder if you've used that name for something else.

```sh
herbert run handoff.herb
```

```console
Leave a note, or press Enter to finish.
> Call the county engineer at 8.
Saved
```

Close the terminal. Open another one in the same folder.
Run the program again and leave a reply.

```sh
herbert run handoff.herb
```

```console
Last note: Call the county engineer at 8.
Leave a note, or press Enter to finish.
> Engineer confirmed both lanes are open.
Saved
```

Open `shift_notes.txt` in the editor to see both lines. The name
`line` in the program lasted for one run. The text in the file can still be
there tomorrow.

On the first run `files.there` says there's no file, so Herbert skips
the whole reading block. On the next run `files.lines` gives an array
of lines with their line breaks taken off. If it has at least one line,
you can pick the last one the way you picked the last story in chapter 6.

`and` tests from left to right and needs both parts to be true. Here a
reply made of spaces counts as empty because `text.trim` takes them off.
If the input ends instead, `more` is false and there's nothing to save.

`files.add_to` adds text at the end. It creates the file if necessary.
The `\n` inside quotes means a line break. You supply it because
`program.ask` took Enter off. Without it tomorrow's note would start
on the same line as today's. `Saved` prints only after the call returns.

### Try it

1. Run `handoff.herb` a third time. Press Enter on a blank line. How many notes
   do you see on screen? How many are in the file afterward?
2. Have the program show every note, oldest first, when the file exists.
   Can the loop handle an empty file?

[Answers for chapter 11](#chapter-11-leave-a-note-for-the-next-shift)

## 12. A window that redraws

**`panel.herb`**

```herbert
use clock, terminal

func main():
    let screen = terminal.open()
    for cue in ["STAND BY", "TAKE TWO", "CLEAR"]:
        do terminal.draw(screen, concat("CAMERA 2\n", cue))
        do clock.wait(1)
    end
    do terminal.close(screen)
    do print("Rehearsal over")
end
```

A terminal window at least 24 letters wide and four lines tall will do.

```sh
herbert run panel.herb
```

```screen
CAMERA 2
STAND BY

CAMERA 2
TAKE TWO

CAMERA 2
CLEAR

Rehearsal over
```

You see the three pairs of lines **one at a time in the same place**.
When the last pair disappears, your old terminal comes back and you
see the last line.

Watch the space to the right of CLEAR. Nothing is left of TWO. Each
call to `terminal.draw` replaces the whole page. You tell it everything
that should be on the screen now. That's why CAMERA 2 goes into the
text every time, even though it stays put.

`terminal.open` gives the program its own page in the terminal window.
Keep the value it gives you and hand that same value to every draw and
to `terminal.close`. Use `print` once you're back on the ordinary page.
While the program holds the window, the library saves what you print
until the end.

### Give the camera its own window

**`lamp.herb`**

```herbert
use clock, linux, pixel_text, x11

func draw(window, cue):
    do x11.color(window, 0)
    do x11.rect(window, 0, 0, 240, 80)
    do x11.color(window, 16777215)
    do pixel_text.draw(window, cue, 24, 26, 4)
    do x11.present(window)
end

func main():
    let window = x11.open(240, 80, "Camera 2")
    while not x11.exposed(window) and not x11.closed(window):
        do linux.poll(window.state.fd, window.poll, 1, 50)
        do x11.events(window)
    end
    if x11.closed(window):
        return
    end
    for cue in ["STAND BY", "TAKE TWO", "CLEAR"]:
        do print(cue)
        let next = clock.milliseconds() + 1000
        while clock.milliseconds() < next:
            do draw(window, cue)
            do linux.poll(window.state.fd, window.poll, 1, 50)
            do x11.events(window)
            if x11.closed(window):
                return
            end
        end
    end
end
```

```sh
herbert run lamp.herb
```

```text
STAND BY
TAKE TWO
CLEAR
```

Those are the lines in the terminal for a full run. On a desktop with
a local X11 or XWayland display, look for a separate black window
called Camera 2. The same cues appear in white there, one at a time.
It closes on its own.

X11 is one way a program talks to a Linux desktop. XWayland lets
programs speak that same language on many newer desktops. `x11` and
`pixel_text` are desktop files in `lib/` beside the everyday library.

Read `draw` like instructions for one picture. A **pixel** is one dot
of the picture. The top left is zero across and zero down.

- `x11.color` chooses black, color number 0. `x11.rect` fills a rectangle
  from that corner, 240 pixels wide and 80 high.
- The second `x11.color` chooses white. `pixel_text.draw` starts the
  letters 24 pixels from the left and 26 from the top. The 4 makes each
  dot in a letter four pixels across and four high.
- `x11.present` puts the finished picture in the window all at once.

A color number combines red, green and blue from 0 to 255 as
`red * 65536 + green * 256 + blue`. At full brightness red is 16711680,
green is 65280 and blue is 255; add all three and you get 16777215 for
white.

In `main`, `x11.open` asks the desktop for a 240-by-80 window titled
Camera 2. The first loop waits until the desktop is ready for a picture.
Then each cue stays up for a second: `clock.milliseconds()` counts
thousandths of a second, so `next` is one second from now. Until then
the loop draws the picture again about twenty times a second. Move
another window off it and the cue is back at once. `linux.poll` is the
wait between two pictures, 50 thousandths at most, watching the desktop
connection `window.state.fd`. `x11.events` hears what the desktop has to
say, and `x11.closed` tells you the window was closed. If Herbert says
`DISPLAY is missing`, this terminal has no desktop to draw on. Stay with
`panel.herb`.

### Try it

1. In `panel.herb` put the cue on top and the camera name below it.
2. Add a one-second HOLD between STAND BY and TAKE TWO in the panel.
   Which line changes and how long does the whole sequence take?
3. In `lamp.herb`, make TAKE TWO red. Keep the other cues white.
   Where in `draw` would you change the color?

[Answers for chapter 12](#chapter-12-a-window-that-redraws)

## 13. Time the last block

**`room.herb`**

```herbert
use clock

func main():
    let start = clock.time("18:24:00")
    let out = clock.time("18:30:00")
    let room = out - start
    do print("Available ", clock.duration_text(room))
end
```

```sh
herbert run room.herb
```

```text
Available 6:00
```

You're coming out of break at 6:24 p.m. The next show takes the
station at 6:30 sharp. That's your **hard out**. You have six minutes
for everything from the first word to the end of the goodnight.

There are two kinds of time on the sheet. `clock.time` reads a time
of day and gives the number of seconds since midnight. The difference
between two such readings is a length in seconds. Watch the same four
digits change meaning. As a time of day `6:30` is six thirty in the
morning. As a length `6:30` is six minutes and thirty seconds. We'll
use the 24-hour clock for start and out.

Tonight you'll make a program that checks a spreadsheet and measures
the block. Tomorrow you'll use the same checked numbers to print start
times and suggest a cut. Keep the files together.

### Step 1. Put the editorial choices in the sheet

**`six.csv`**

```csv
Story,Run,Pull
Rail crossing,1:25,no
School vote,:50,yes
Flood map,1:40,no
Pet drive,:35,yes
Weather,1:30,no
Goodnight,:20,no
```

`Pull` says whether you're willing to lose the whole item. You make
that call before you know how much time you'll need. A blank could mean
someone hasn't decided. Make the program ask for a decision.

Use plain text cells for the Run column if you work in a spreadsheet.
Some spreadsheets change `1:25` into a time of day, then export
`1:25:00`. Open the saved CSV in your text editor to check.

### Step 2. Try the running total

**`pencil.herb`**

```herbert
use clock, csv

func main():
    let table = csv.read("six.csv")
    let title = csv.column(table, "Story")
    let run = csv.column(table, "Run")
    let total = 0
    for row in table.rows:
        total = total + clock.duration(get(row, run))
        do print(clock.duration_text(total), " after ", get(row, title))
    end
end
```

```sh
herbert run pencil.herb
```

```text
1:25 after Rail crossing
2:15 after School vote
3:55 after Flood map
4:30 after Pet drive
6:00 after Weather
6:20 after Goodnight
```

Cover the last line. After five items you've used all six minutes.
There's still a goodnight to come. That quick scan trusts every cell in
the file. Next, put the checks around it so a bad time or a blank `Pull`
stops before you go on air.

### Step 3. Make one file responsible for the numbers

Save the next two files. The first one will stay in use through chapter
14. The second lets you test it now.

**`lineup.herb`**

```herbert
use clock, csv, linux, program, text

constant day_seconds = 86400
constant hour_seconds = 3600

record Item:
    story: string
    seconds: int
    can_pull: bool
end

func interval(first, last):
    if not clock.is_time(first) or not clock.is_time(last):
        do stop("Give start and out as clock times, such as 18:24 18:30.")
    end
    let start = clock.time(first)
    let room = (clock.time(last) - start) % day_seconds
    if room == 0 or room > hour_seconds:
        do stop("Set the out after the start, at most an hour later.")
    end
    return (start, room)
end

func read_items(path):
    let table = csv.read(path)
    let title = csv.column(table, "Story")
    let run = csv.column(table, "Run")
    let pull = csv.column(table, "Pull")
    let items = new_array(Item)
    let total = 0
    for i, row in table.rows:
        let where = csv.where(table, i)
        let name = text.trim(get(row, title))
        let length = text.trim(get(row, run))
        let choice = text.lower(text.trim(get(row, pull)))
        if name == "" or linux.one_line(name) != name:
            do stop(where, ": give a one-line story name.")
        end
        if not clock.is_duration(length):
            do stop(where, ": write Run as a length, such as 1:25 or :30.")
        end
        let seconds = clock.duration(length)
        if seconds == 0 or seconds > hour_seconds:
            do stop(where, ": give Run a positive length of at most an hour.")
        end
        if choice != "yes" and choice != "no":
            do stop(where, ": put yes or no in Pull.")
        end
        total = total + seconds
        if total > 2 * hour_seconds:
            do stop(where, ": over two hours of copy. Check the lengths.")
        end
        do add(items, Item(name, seconds, choice == "yes"))
    end
    if count(items) == 0:
        do stop(path, ": add a story below the headings.")
    end
    return (items, total)
end

func plan():
    let given = program.arguments()
    if count(given) != 3:
        do program.usage("BLOCK.csv START OUT")
    end
    let start, room = interval(get(given, 1), get(given, 2))
    let items, total = read_items(get(given, 0))
    return (start, room, items, total)
end
```

**`budget.herb`**

```herbert
use clock, lineup

func main():
    let start, room, items, total = lineup.plan()
    do print(count(items), " items from ", clock.time_24(start))
    do print("Available ", clock.duration_text(room))
    do print("Planned   ", clock.duration_text(total))
end
```

```sh
herbert run budget.herb six.csv 18:24 18:30
```

```text
6 items from 18:24:00
Available 6:00
Planned   6:20
```

You have the same 6:20 you got in step 2. This is your first program
split across two files of your own.

**How do the two files fit together?** `use lineup` at the top of
`budget.herb` makes `lineup.herb` available without `.herb`, just as
`use clock` brings in `clock` from the library. Herbert looks beside
your file and in the library; give your own files short names made of
letters and underscores, and avoid library names like `clock.herb` or
`text.herb`. Because `lineup.herb` is a helper with no `main` of its
own, run or `herbert check` the file that has `main` (`budget.herb`),
which checks `lineup.herb` along with it.

In `lineup.plan()`, the dot picks the function `plan` from
`lineup.herb`, just like `clock.time`, while `table.rows` picks a field
from a record. Near the top of `lineup.herb`, `constant` gives a fixed
value such as `day_seconds` or `hour_seconds` a name outside the
functions; it stays the same for the whole run.

**Where do those four values come from?** Go to the bottom of
`lineup.herb`. The function `plan` takes the three words after
`budget.herb`. Word 0 names the file. Words 1 and 2 go to `interval`.
Two functions each give back a pair. `plan` returns all four values
together. Put the names in the same order on the receiving end.

`clock.is_time` checks that each clock reading makes sense before
`clock.time` turns it into seconds. In `budget.herb`, `clock.time_24`
turns the start back into text on a 24-hour clock, seconds included.

**What happens at midnight?** `interval` takes the difference as before,
then uses `% day_seconds` (86,400 seconds in a day). With a positive
divisor Herbert always gives a remainder from zero up to one less than
the divisor. From 23:58 to 00:04 the subtraction gives −86,040. That's
one day below 360, so the remainder is 360. The block still has six
minutes. The program accepts a gap of more than zero and at most
`hour_seconds` (an hour). Reversing the two times by accident would
usually give nearly a day and get caught.

**How does a row become a story?** Below the constants you defined your
own kind of record, `Item`. Its three fields have three different kinds
of values. The word for a kind of value is **type**. You've met `string`,
`int` and `decimal`. A `bool` holds either `true` or `false`. In the call
to `Item` near the end of the loop the three values go in the order of
the fields. For School vote you keep the name, 50 and `true`, together
as one item. If you move that item, its time and your decision
will go with it.

`read_items` trims the cells, checks them and builds the array.
As with precincts, `linux.one_line` keeps one story from spilling onto a
second line. The limits on lengths are choices for this tool. An item
over an hour or a block over two hours deserves a second look.

### Step 4. Try a sheet you wouldn't trust

**`undecided.csv`**

```csv
Story,Run,Pull
Rail crossing,1:25,no
School vote,:50,maybe
```

```sh
herbert run budget.herb undecided.csv 18:24 18:30
```

```error
budget: undecided.csv, row 3: put yes or no in Pull.
```

You wrote that message. The program puts its name in front. The file
and row come from `csv.where`. You can go right to the cell that needs
an editor's decision.

### Try it

1. Use `six.csv` with a start of 23:58 and an out of 00:04. How much
   time do you have? How much did you plan?
2. In a copy called `shorter.csv`, get the block down to six minutes by
   shortening Rail crossing alone. Check it with `budget.herb`.

[Answers for chapter 13](#chapter-13-time-the-last-block)

## 14. Make the hard out

**`cut.herb`**

```herbert
func main():
    let need = 20
    let best = 0
    for seconds in [50, 35, 15]:
        if seconds >= need:
            if best == 0 or seconds < best:
                best = seconds
            end
        end
    end
    if best == 0:
        do print("No single cut covers it.")
        return
    end
    do print("Pull ", best, " seconds")
    do print("Fill ", best - need, " seconds")
end
```

```sh
herbert run cut.herb
```

```text
Pull 35 seconds
Fill 15 seconds
```

You're 20 seconds long. You can lose a 50, a 35 or a 15. The 50 gets
you out on time with half a minute to fill. The 35 leaves only 15 to fill.
The 15 alone won't do it. That's the rule for today's program. Among
the stories you marked yes, suggest the shortest one that covers the overrun.

Here zero means you haven't found a cut yet. With only the 15 to
choose from, `best` would still be zero after the loop. The early
`return` keeps you from printing a negative time to fill.

### Step 5. Put names and times on the page

Keep `lineup.herb` and `six.csv` from chapter 13. Add this file beside
them. Once you've saved it you can run the full program.

**`desk.herb`**

```herbert
use clock, lineup, text

func sheet(items, start):
    let at = start
    do print("START     NO  PULL    RUN  STORY")
    for i, item in items:
        let mark = " no"
        if item.can_pull:
            mark = "yes"
        end
        let run = text.right(clock.duration_text(item.seconds), 5)
        do print(clock.time_24(at), "  ", zeros(i + 1, 2),
                 "   ", mark, "  ", run, "  ", item.story)
        at = at + item.seconds
    end
    do print(clock.time_24(at), "  END")
end

func pick(items, need):
    let best = -1
    for i, item in items:
        if item.can_pull and item.seconds >= need:
            if best < 0 or item.seconds < get(items, best).seconds:
                best = i
            end
        end
    end
    return best
end

func advise(items, over, finish):
    if over == 0:
        do print("ON TIME")
    elif over < 0:
        do print("FILL ", clock.duration_text(-over))
    else:
        do print("OVER ", clock.duration_text(over))
        let place = pick(items, over)
        if place < 0:
            do print("No single marked story covers it. Review the block.")
            return
        end
        let cut = get(items, place)
        do print("Option: pull ", zeros(place + 1, 2), "  ", cut.story)
        do print("New end ", clock.time_24(finish - cut.seconds))
        if cut.seconds == over:
            do print("ON TIME after the cut")
        else:
            do print("Then fill ", clock.duration_text(cut.seconds - over))
        end
    end
end

func main():
    let start, room, items, total = lineup.plan()
    do print("Hard out ", clock.time_24(start + room))
    do sheet(items, start)
    do print("Planned ", clock.duration_text(total),
             "  Available ", clock.duration_text(room))
    do advise(items, total - room, start + total)
end
```

```sh
herbert run desk.herb six.csv 18:24 18:30
```

```text
Hard out 18:30:00
START     NO  PULL    RUN  STORY
18:24:00  01    no   1:25  Rail crossing
18:25:25  02   yes   0:50  School vote
18:26:15  03    no   1:40  Flood map
18:27:55  04   yes   0:35  Pet drive
18:28:30  05    no   1:30  Weather
18:30:00  06    no   0:20  Goodnight
18:30:20  END
Planned 6:20  Available 6:00
OVER 0:20
Option: pull 04  Pet drive
New end 18:29:45
Then fill 0:15
```

Read the sheet down to Weather. Its start is 18:28:30. The minute and
a half for Weather takes you to the hard out with the goodnight still
to come. That agrees with the running total from chapter 13.

Read `main` as a list of jobs. Get the plan. Print the out. Lay out
the sheet. Compare what you want to run with what will fit. Offer a
choice. When you want to change how a column looks, go straight to
`sheet`, where `text.right(..., 5)` pads a short length like `1:25`
with a space on the left to five characters so the times line up. When
you want a different rule for cuts, go to `pick`.

### Step 6. Check the order of the work

In `sheet`, a long call to `print` can span two lines in the file and
still print one line on the sheet. In `pick`, place zero is a real
story, so `-1` means no choice yet; when `best < 0` is true, `or` stops
early and `get` never looks up `-1`.

The suggestion leaves the file and the printed schedule alone. If
you decide to pull Pet drive, make a new sheet without that row and
run it again to see the new start times.

### Step 7. Rehearse a late return

The break ran long. Leave the out at 18:30 and change the start to
18:24:40. Before you run it, decide whether either marked story will
cover you.

```sh
herbert run desk.herb six.csv 18:24:40 18:30
```

```text
Hard out 18:30:00
START     NO  PULL    RUN  STORY
18:24:40  01    no   1:25  Rail crossing
18:26:05  02   yes   0:50  School vote
18:26:55  03    no   1:40  Flood map
18:28:35  04   yes   0:35  Pet drive
18:29:10  05    no   1:30  Weather
18:30:40  06    no   0:20  Goodnight
18:31:00  END
Planned 6:20  Available 5:20
OVER 1:00
No single marked story covers it. Review the block.
```

Forty seconds late on top of twenty seconds long puts you a minute
over. Even the 50 won't cover it. The program doesn't try combinations
or touch anything marked no. That's where you might cut a read,
change the order or take two stories out yourself.

To use the tool again tomorrow, keep `desk.herb` and `lineup.herb`
together. Give the new export its own name. Put the items in air order
and include any teases, breaks or transitions that take time. Check the
three headings and read the length column back once. The clock counts
only what you put on the sheet. Use local clock readings on a day when
the clocks don't change during the block.

### Try it

1. Start at 18:24:15 with the original out. Predict the cut, the new
   end time and the line about filling. Try one second later too.
2. Make `after.csv` by leaving Pet drive out of `six.csv`. Run it
   from 18:24 to 18:30. When does Weather start? What does the last
   line ask you to do?

[Answers for chapter 14](#chapter-14-make-the-hard-out)

## Answers

### [Chapter 1. Your first cue](#1-your-first-cue)

1. Add `do print("Ready for the wide shot.")` above the line that takes two.
   You see the cues in the order you wrote them.
2. Put `do print()` between the two calls. A blank line in the file alone
   leaves both cues together on screen.

### [Chapter 2. Where the seconds went](#2-where-the-seconds-went)

1. Use `let available = 2 * 60`. You have 90 seconds after one spot and 60 after two.
2. Make the second subtraction `left = left - 15`. That leaves 45 seconds.

### [Chapter 3. Will it fit?](#3-will-it-fit)

1. Set `sound` to 13. The total is exactly 45, so you get `On time`.
2. You use 42 seconds. The last choice prints `Room for 3 seconds`.

### [Chapter 4. Count down to air](#4-count-down-to-air)

1. Start with `let left = 5` and finish with `do print("Roll open.")` after
   the loop. You see five numbers, then the cue.
2. No. The first test fails. The wait lives inside the loop, so you go
   straight to `On air`.

### [Chapter 5. Time a script](#5-time-a-script)

1. Zero. You have zero words, and zero divided by 2.5 is zero.
2. Use `let seconds = round(n / 3)`. Eight, nine and ten words each give
   3 seconds.

### [Chapter 6. Put the stories in order](#6-put-the-stories-in-order)

1. Put `do insert(stories, 0, "Live")` **after** the Roads insertion.
   You get Live, Bridge, Roads, Schools, Weather, Sports. Inserting Live
   first would change which story is in place 1.
2. Add `do print("Second: ", get(stories, 1))` between the calls. You get Schools.

### [Chapter 7. Teach Herbert how you write time](#7-teach-herbert-how-you-write-time)

1. `stamp(3605)` gives `60:05`. `clock.duration_text(3605)` gives `1:00:05`.
2. Use `return concat(zeros(minutes, 2), ":", zeros(rest, 2))`.
   The two lengths read `01:05` and `00:08`.

### [Chapter 8. Ask for a time](#8-ask-for-a-time)

1. An empty line gives the reminder about digits. A typed zero gives `Log 0:00`.
   Both are lines, so `more` is true both times.
2. Put `let entries = 0` before `while`. Add `entries = entries + 1` after
   the `end` of `if not more` and before `let entry`. After the loop add
   `do print("Entries: ", entries)`. The two entries in the book give `Entries: 2`.

### [Chapter 9. Let the computer guess](#9-let-the-computer-guess)

1. The guesses are 8, 4, 2 and 1. Answer lower three times, then yes.
2. After 8, 12 and 14 there's still a possible higher number. After 15 the
   low end becomes 16. The loop ends and you see
   `Those answers leave no number. Start another round.`

### [Chapter 10. Election night](#10-election-night)

1. Run `herbert run tally.herb four.csv`. Yes and No each have 1,115 votes.
2. The repeated Lake stops the run at row 5. The names are in row 1, so
   the fourth precinct is in row 5. You get no partial tally.

### [Chapter 11. Leave a note for the next shift](#11-leave-a-note-for-the-next-shift)

1. The file has two lines. The program shows only the newer one.
2. Replace the inner `if`, its `print` and its `end` with a loop.
   Start it with `for note in notes:`, indent `do print(note)` under it
   and close it with `end`. No items means no trips through the loop.

### [Chapter 12. A window that redraws](#12-a-window-that-redraws)

1. Give `terminal.draw` the page `concat(cue, "\nCAMERA 2")`.
2. Change the array on the `for` line to
   `["STAND BY", "HOLD", "TAKE TWO", "CLEAR"]`. You get four waits of
   one second each, plus the time it takes to draw and run the other lines.
3. After choosing white and before drawing the letters, add
   `if cue == "TAKE TWO":`. Indent `do x11.color(window, 16711680)`
   under it and close the block with `end`. The program picks white
   before each test, so CLEAR comes up white.

### [Chapter 13. Time the last block](#13-time-the-last-block)

1. Run `herbert run budget.herb six.csv 23:58 00:04`. You have 6:00
   available and 6:20 planned. Changing the clocks leaves the items alone.
2. Take 20 seconds off 1:25. The row becomes `Rail crossing,1:05,no`.
   Run `herbert run budget.herb shorter.csv 18:24 18:30`. Both lengths are 6:00.

### [Chapter 14. Make the hard out](#14-make-the-hard-out)

1. At 18:24:15 you're 35 seconds long. Pet drive takes out exactly
   that much. The new end is 18:30:00 and you see `ON TIME after the cut`.
   One second later the 35 is too short. Pulling School vote saves 50
   seconds, ends at 18:29:46 and leaves 14 seconds to fill.
2. Run `herbert run desk.herb after.csv 18:24 18:30`. Weather moves
   up 35 seconds to 18:27:55. Goodnight ends at 18:29:45.
   The last line reads `FILL 0:15`.
