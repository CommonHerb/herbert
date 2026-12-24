# Building a Herbert program

On Linux/x86-64, from a Git checkout (it uses Make, Bash, coreutils, `cmp`, awk and Git):

```sh
make program SOURCE=my.herb SUPPORT=everyday          # writes build/program, with the everyday library
make program SOURCE=my.herb OUTPUT='build/my program' SUPPORT=everyday
make program SOURCE='my program.herb'                 # the language alone
make program SOURCE=my.herb SUPPORT='linux text'      # with lib/linux.herb and lib/text.herb
```

`SUPPORT` names [library units](../lib/README.md), which the compiler is given with the source, in any order. `everyday`
stands for all of [the everyday library](../lib/README.md#the-everyday-library), and others may be named beside it.
Nothing works out what a unit needs: list that too. A `use` line in your program, `use linux, text`, may name the units
listed. Notes, the longest list:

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
a link or a folder; no check holds it to that. Quote names with spaces; tabs and line breaks in a path are refused.
