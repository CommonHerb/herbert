# Building a Herbert program

## The herbert command

```sh
herbert run show.herb one two     # builds the program in show.herb and starts it with the words one and two
herbert build show.herb           # makes a program that stays, show, in the folder you are in
herbert build show.herb to bin/s  # the same, bin/s
herbert check show.herb           # only looks for mistakes
```

`make herbert` in this checkout makes it: `./build/herbert`. `make install` puts it under your home, with what it needs:
the command in `~/.local/lib/herbert`, beside the compiler and a copy of `lib/`, and a link to it in `~/.local/bin`.
`make install PREFIX=/somewhere` puts it there instead, and `make uninstall`, with the same `PREFIX`, takes away again
what it put there. In `lib/herbert`, the files `herbert`, `compiler` and `installed` are its own: `make install` puts
new ones in their place, and `make uninstall` deletes them, whatever is in them by then. `installed` lists the files of
the library, and any other file there that is not in the list, or that you have changed since, is yours: it stays, and
both name it. When one of yours has the name of a file of the library, `make install` changes nothing, and names it for
you to move; and when what is there cannot be listed, both change nothing and say so. The folders `bin` and `lib` stay
too, empty or not. Neither touches a `herbert` that is somebody else's.

- **The files of a program.** The command reads `show.herb` and every file that `use` lines lead to
  ([the language guide](LANGUAGE.md), section 1, More than one file). `use deck` is `deck.herb` in the folder of the file that says so,
  or else in the library. One that is in both is refused, so that a file of yours never hides one of the library's
  without a word, and one that is in neither, with the two places that were looked in. What is there in either place and
  cannot be read stops the command too: it never takes the other in its stead.
- **The library** is the folder `lib` beside the command, or, when there is none, the folder that `HERBERT_LIB` names. When
  that is not there, the command says so and stops.
- **run** starts the program in its own place, and as you started the command: what it reads and writes, its folder, its
  environment, its limits, its status, the signals sent to it and what becomes of them are the program's, which is called
  `show`. It works in `$TMPDIR`, or `/tmp`, and leaves nothing behind.
- **build** puts the program in place in one step, and only over nothing or over a program that it made earlier. Any
  other file (a text, an object file, a library, another compiler's program, one that nobody may start), a folder or a
  link is refused, and a source with a mistake leaves the older program as it was. It knows a program of its own by the
  first 112 bytes, which are the same in all of them but for the size of the file: one that you have put something
  behind is yours. (Whoever writes a program byte by byte can begin it so too, and that one it would take for its own.)
  The program may be started by whoever your new files are for (your `umask`).
- **What appears there while it builds** is refused in the same way, and stays: the two change places, and what came out is
  looked at and put back. Some disks cannot do that (a network share, for one). There the command looks just before
  its last step, and a file that appears in the instant between the two is lost.
- **check** says what the other two would refuse, and makes nothing. A function that `main` does not come to is only looked
  at for how it is built; so a mistake in what it works out is not found before something calls it. A file with no `main`,
  which others use, is checked with the program that uses it.
- **Stopped half way,** in the moment that building takes, the command leaves a folder `.herbert-` and a number where it
  works: for build, beside the program. You may delete it, but look at the `a.out` in it first: for the instant in which a
  file of yours that appeared meanwhile is looked at, it lies there.
- **Status.** What the compiler refuses is shown in its words, with status 1. Status 2 is the command's own: a file that is
  not there, words it does not understand, a program that is too large for the compiler, a disk that is full or gives an
  error, too much open or running, or standard output that cannot be written to; then the program that build made is
  there all the same, and it says so. Its own folder is gone after each of these; when that cannot be deleted, it says
  where it is.

## Without the command

`make program` builds one file and units of the library from a Git checkout, with the committed seed and nothing that was
built before (it uses Make, Bash, coreutils, `cmp`, awk and Git):

```sh
make program SOURCE=my.herb SUPPORT=everyday          # writes build/program, with the everyday library
make program SOURCE=my.herb OUTPUT='build/my program' SUPPORT=everyday
make program SOURCE='my program.herb'                 # the language alone
make program SOURCE=my.herb SUPPORT='linux text'      # with lib/linux.herb and lib/text.herb
```

`SUPPORT` names [library units](../lib/README.md), which the compiler is given with the source, in any order. `everyday`
stands for all of [the everyday library](../lib/README.md#the-everyday-library), and others may be named beside it.
Nothing works out what a unit needs: list that too, or the compiler says which file is missing (`ERR 483`).
Notes, the longest list:

```sh
make program SOURCE=examples/notes.herb OUTPUT=build/my-notes \
  SUPPORT='linux x11 x11_clipboard pixel_text utf8 unicode_tables unicode_grapheme unicode_display file_io text_buffer session_recovery'
```

What the compiler refuses names the file, by its path, and the line in it. So does a program that stops, by the file's
name alone: `herbert: my.herb line 5: division by zero`.

Each build leaves a new folder `.herbert-build.*` beside the output and names it at the end. It holds the source as the
compiler got it, each file behind a line `-- part: PATH` ([the language guide](LANGUAGE.md), section 8), the compiler's
own words, and the program. Git ignores these folders and nothing removes them.

The output is replaced in one step, and only by a program the compiler wrote without complaint: a failed build leaves
the earlier one as it was. The recipe will not write over a source, the seed, a tracked file, the repository's records,
a link or a folder. Quote names with spaces. Tabs and line breaks in a path are refused.
`make command` checks the builds and refusals in a checkout of its own, including a linked worktree.
