# Herbert overdue

Which public records requests nobody has answered yet, and how late each is, out of the spreadsheet they are kept in.

```sh
./build/forge overdue
./build/overdue examples/requests.csv
./build/overdue examples/requests.csv 2026-12-30
```

The first gives them as of today, the second as of that day, for a list made ahead. The second prints:

```text
12 days late    City of Bluefield             Overtime paid to police since July
7 days late     Mercer County, Schools        Contract with the bus company
due Tuesday     State Police                  Dash camera video of 11/28
6 days late     Princeton Water Board         Minutes of the closed meeting
4 open, 3 of them late, on Wednesday, December 30, 2026
```

On a terminal the late ones are red; in a file (`> late.txt`) there are no colours.

The spreadsheet needs the columns `agency`, `request`, `due` and `answered`, in any order and with others between them.
A request is open as long as `answered` is empty. A date is written `2026-12-18` or, as an American spreadsheet has it,
`12/18/2026`; any other ends the program and names the row: `overdue: requests.csv, row 4: this is no date: "Friday"`.

`overdue.herb` is 34 lines of code on [the everyday library](../lib/README.md#the-everyday-library): `csv` reads the
table, `clock` the dates, and `terminal.paint` does the red. `./build/forge player` holds it to the page above.
