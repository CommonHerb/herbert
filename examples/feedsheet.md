# Herbert feedsheet

The stories of a news feed as a table that a spreadsheet opens: when each went up, by the clock where you are, its title,
how many words it has, and its address.

```sh
make feedsheet
./build/feedsheet examples/feed.json > stories.csv
```

In New York the example's three stories become:

```text
date,time,title,words,address
2026-12-22,6:05 PM,Council votes 4–3 for the new bridge,8,https://news.example/1041
2026-12-22,10:30 PM,,11,https://news.example/1042
,,"The zoo's new cub, now in its second week, is “doing fine”",,https://news.example/1043
```

It reads a file in the form of JSON Feed ([jsonfeed.org](https://www.jsonfeed.org/)), saved from the web beforehand:
Herbert does not fetch pages yet. The feed says `2026-12-23T03:30:00+00:00`, and the table 10:30 in the evening before.
In a title or an address, a line break or a control is written out, as `\n` or `\x1b`.
What a story leaves out, or gives as `null`, is an empty cell. A feed that is not JSON ends the program with the line and
the column, and one without `items` with what it has instead.

`feedsheet.herb` is 23 lines of code on [the everyday library](../lib/README.md#the-everyday-library). `make player` holds
it to the table above.
