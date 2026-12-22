# Herbert election

Adds up precinct results and prints a table for each race: who is ahead, by how much, and how much of the vote is in.

```sh
make election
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

Plain text with commas, as a spreadsheet saves it (`CSV UTF-8`). The first line is
`race,county,precinct,candidate,votes`, in capitals or not. Every line after it is one candidate's votes from one
precinct. Leave the votes empty until the precinct reports: it then counts as a precinct, and not as one that is in. A
candidate with no votes in a precinct that is in gets a 0. Blank lines, rows with nothing but commas and empty columns
after the fifth are skipped. With no file named, the results can be piped in: `./build/election < results.csv`.

A precinct that lists no row at all for a candidate counts as nothing for them, and is in all the same, since write-ins
are commonly listed that way. So a row left out by mistake is not noticed.

Capitals and the number of blanks make no difference to a name: `DANA PRUITT` in one county is `Dana Pruitt` in the
next, and the table shows the first way it was written. Any other difference makes two names of it (`D. Pruitt`, or an
`É` against an `e`), so look down the table for a candidate who is there twice. Accented capitals past `Þ`, such as `Ř`,
are not matched with their small letters.

A line it cannot read ends the program with status 1, no table, and the line's number, also when it is another county's
than the one named:

```text
election: line 7: these are not a precinct's votes: 1.204
election: line 9: Dana Pruitt already has votes from Ashby 002
election: line 12: Bell 015 has votes for others and none for José Okafor; write 0 if there were none
```

So it is for a candidate counted twice in a precinct, for a precinct where some candidates have votes and another's
field is still empty, for a name missing, for more than 99,999,999 votes in one precinct, for a file parted by
semicolons, and for quote marks: a name with a comma in it cannot be read yet. And so it is for what nobody would see in
the table: letters that are not in UTF-8 (a spreadsheet's plain `CSV` has them: save the file as `CSV UTF-8`), a control
character, a tab among them, and the unseen mark that begins such a file when it stands further on, where two files were
joined.

## How it is written

`election.herb` is written in the language as it is today, on [the everyday
library](../lib/README.md#the-everyday-library). It will get shorter: finding a race or a candidate by name, and putting
the rows in order, are done by hand here, and maps, `for` and order are on their way to the language. For the same
reason twice the precincts take about four times as long. 1,700 precincts, a small state, take a fifth of a second for
two races of ten candidates (34,000 lines); 9,000 take two seconds for three races of five (135,000 lines) and twelve
for ten races of three (270,000). The cases of `make answers` (`checks/first.cases`) hold its table and its refusals,
and `make player` its files and its arguments.
