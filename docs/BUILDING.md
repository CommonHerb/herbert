# Building a Herbert program

On Linux/x86-64, from a Git checkout (it uses Make, Bash, coreutils, `cmp`, awk and Git):

```sh
make program SOURCE=my.herb SUPPORT=everyday          # writes build/program, the everyday library in front
make program SOURCE=my.herb OUTPUT='build/my program' SUPPORT=everyday
make program SOURCE='my program.herb'                 # nothing in front: the language alone
make program SOURCE=my.herb SUPPORT='linux text'      # lib/linux.herb and lib/text.herb in front
```

`SUPPORT` names [library units](../lib/README.md), joined in front of the source in the order given. `everyday` stands
for all of [the everyday library](../lib/README.md#the-everyday-library), and others may be named behind it. Nothing works
out or reorders what a unit needs: list each unit's requirements before it. Notes, the longest list:

```sh
make program SOURCE=examples/notes.herb OUTPUT=build/my-notes \
  SUPPORT='linux x11 x11_clipboard pixel_text utf8 unicode_tables unicode_grapheme unicode_display file_io text_buffer session_recovery'
```

What the compiler refuses is shown with the original file and line. A fault in the running program
(`herbert: line N: ...`) counts the lines of the units too: after `Built`, the build says how many to take off for a
line of your own source.

Each build leaves a new folder `.herbert-build.*` beside the output and names it at the end. It holds the joined
source, the compiler's own words, the program, and `source-map.tsv`: for each file its first and last joined line, the
line of its own that the first one is, and its path, which finds a line inside a unit. Git ignores these folders and
nothing removes them.

The output is replaced in one step, and only by a program the compiler wrote without complaint: a failed build leaves
the earlier one as it was. The recipe will not write over a source, the seed, a tracked file, the repository's records,
a link or a folder; no check holds it to that. Quote names with spaces; tabs and line breaks in a path are refused.
