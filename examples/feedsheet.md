# Herbert feedsheet

The stories of a news feed as a table that a spreadsheet opens: when each went up, by the clock where you are, its title,
how many words it has, and its address.

```sh
./build/forge feedsheet
./build/feedsheet https://www.jsonfeed.org/feed.json > live.csv
./build/feedsheet examples/feed.json > stories.csv
```

In New York the example's three stories become:

```text
date,time,title,words,address
2026-12-22,6:05 PM,Council votes 4–3 for the new bridge,8,https://news.example/1041
2026-12-22,10:30 PM,,11,https://news.example/1042
,,"The zoo's new cub, now in its second week, is “doing fine”",,https://news.example/1043
```

Give it a [JSON Feed](https://www.jsonfeed.org/) address beginning with `https://` or `http://`, or the name
of a saved file. For RSS or Atom, see [headlines](headlines.md) and [feeds.page](../lib/README.md#feedsherb).
A download has 30 seconds, including time to read the JSON. A failure names the address and says why.
Only HTTPS checks the site's identity and encrypts the connection.

The feed says `2026-12-23T03:30:00+00:00`, and the table 10:30 in the evening before.
In a title or an address, a line break or a control is written out, as `\n` or `\x1b`.
What a story leaves out, or gives as `null`, is an empty cell. A feed that is not JSON ends the program with the line and
the column, and one without `items` with what it has instead.

The titles and addresses come from the feed. Import these columns as text in a spreadsheet so that a
title cannot be treated as a formula.

See [web.page_json](../lib/README.md#webherb) for how the program fetches the feed.
`./build/forge player` holds the saved example to the table above.
