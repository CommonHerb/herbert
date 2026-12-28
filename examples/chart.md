# Herbert chart

Turn a small spreadsheet into a 640 by 400 PNG picture. No window or font file is needed.

Save this as `visits.csv`.

```csv
Day,Visits
Monday,36
Tuesday,52
Wednesday,44
Thursday,63
Friday,57
```

```sh
./build/forge chart
./build/chart --title "Library visits" visits.csv visits.png
```

It prints one line, `wrote visits.png (640x400, 5 bars)`. Open `visits.png` in a picture viewer.

Use `chart [--title TITLE] INPUT.csv OUTPUT.png`. The first column gives the labels
and the second the numbers. Other columns are ignored. If the first nonempty row
has a number in its second cell, it is a bar too. Otherwise it names the columns.
Without `--title`, the second column's name goes above the picture, or VALUES
when there is no name.

Give 1 to 24 bars. A number can be zero, a whole number or a decimal like 3.5.
A negative number stops the program and names its row. The tallest bar sets the scale.
A long number may stand upright or use a power of ten (1.25E6 means 1,250,000).
Labels are printed in ASCII capitals. A question mark stands for a character
outside the alphabet and a final ~ marks a label cut short to fit.

Choose a separate output file. A new picture takes the place of an old one
in a single step, as with [files.save](../lib/README.md#filesherb).
