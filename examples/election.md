# Herbert election

Adds up precinct results and prints a table for each race: who is ahead, by how much, and how much of the vote is in.

```sh
./build/forge election
./build/election examples/election.csv
./build/election examples/election.csv Bell
```

The first gives every race, the second one county's part of them, with the county in each heading: `Sheriff, Bell: 1 of
2 precincts in (50.0%)`. The first prints:

```text
Sheriff: 3 of 4 precincts in (75.0%)
  Dana Pruitt                  2,377   48.2%
  Harlan Voss                  2,249   45.6%
  José Okafor                    308    6.2%
  Total                        4,934
  Dana Pruitt leads by 128 (2.6%)

School levy: 1 of 2 precincts in (50.0%)
  Against                        655   50.0%
  For the levy                   655   50.0%
  Total                        1,310
  Tied at the top
```

A share is of the votes counted so far, to a tenth, a half rounding up. The share of the precincts is never 100.0%
while one is still out, and never 0.0% once one is in. Candidates with as many votes stand in the order of their names,
and a race with two of them at the top says `Tied at the top`.

## The results file

A table as a spreadsheet saves it (`CSV UTF-8`), with commas, semicolons or tabs. Its first row names the columns; `race`,
`county`, `precinct`, `candidate` and `votes` must be among them, in capitals or not, in any order and with others
between them. Every row after it is one candidate's votes from one precinct. Leave the votes empty until the precinct
reports: it then counts as a precinct, and not as one that is in. A candidate with no votes in a precinct that is in gets
a 0. Votes may have a comma at the thousands, `1,204`, in quote marks where commas part the cells. Empty rows are
skipped. With no file named, the results can be piped in: `./build/election < results.csv`.

A precinct that lists no row at all for a candidate counts as nothing for them, and is in all the same, since write-ins
are commonly listed that way. So a row left out by mistake is not noticed. A row that ends before its votes has none yet,
for a spreadsheet may leave out the commas behind its last word.

A file cut off on its way, or read while it was still being written, ends the program when its last row breaks off before
the votes: `election: results.csv, row 6: the text ends inside this row, at cell 4 of 5, as when it was cut off`. **Not
noticed is a cut inside the last number, which then counts for less, one right in front of it, and one right behind a
row**: so look whether the precincts are as many as they should be.

Capitals and the number of blanks make no difference to a name: `DANA PRUITT` in one county is `Dana Pruitt` in
the next, `JAN DVOŘÁK` is `Jan Dvořák`, and the table shows the first way it was written. The two small sigmas `ς`
and `σ` count as the same letter. So do `ẞ` and `ß`, but `ss` stays two letters. The dotted `İ` and dotless `ı`
stay as they are. Any other difference makes two names of it (`D. Pruitt`, or an `É` against an `e`), so look down
the table for a candidate who is there twice.

A row it cannot read ends the program with status 1, no table, and the row's number in the spreadsheet, also when it is
another county's than the one named:

```text
election: results.csv, row 7: these are not a precinct's votes: 1.204
election: results.csv, row 9: Dana Pruitt already has votes from Ashby 002
election: results.csv, row 12: Bell 015 has votes for others and none for José Okafor; write 0 if there were none
```

So it is for a candidate counted twice in a precinct, for a precinct where some candidates have votes and another's cell
is still empty, for a name missing, for a candidate who is a number, as when a comma was forgotten, for more than
99,999,999 votes in one precinct, all the candidates of a race together, for a quote mark without its other half (`José
"Joe" Okafor` has both), and for a row with something in a cell behind the last column
([csv.herb](../lib/README.md#csvherb) has the rules for both). And so it is for what nobody would see in the table:
letters that are not in UTF-8 (a spreadsheet's plain `CSV` has them: save the file as `CSV UTF-8`), a control character,
a line break or a tab among them, and the unseen mark that begins such a file when it stands further on, where two files
were joined.

## How it is written

`election.herb` stands on [the everyday library](../lib/README.md#the-everyday-library), with a map of the races, and in
each a map of its candidates and one of its precincts, whose key is `show((county, precinct))`: a comma or anything else
in the names never makes one precinct of two. `rising` puts the rows in order. 1,700 precincts, a small state, take a
quarter of a second for two races of ten candidates (34,000 lines); 9,000 take a second for three races of five (135,000
lines) and two and a half seconds for ten races of three (270,000). The cases of `./build/forge answers`
(`checks/first.cases`) hold its table and its refusals, and `./build/forge player` its files and its arguments.
