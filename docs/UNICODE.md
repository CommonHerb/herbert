# UTF-8 text support

Herbert's strings and buffers are bytes. These libraries add decoding, character boundaries and drawing; the compiler
knows nothing of them.

- **`utf8.herb`**: strict [RFC 3629](https://www.rfc-editor.org/rfc/rfc3629). `utf8_decode(bytes, offset, limit)` gives
  `(scalar, next_offset)`, or `(-EILSEQ, offset)`. `utf8_width(scalar)` is 1 to 4, or 0. `utf8_store` checks the scalar
  and the room before writing and gives the next offset, `-EILSEQ` or `-EFBIG`. `utf8_text_allowed` is the rule for
  prose: tab, newline and everything outside C0, DEL and C1. Nothing allocates or normalizes.
- **`unicode_grapheme.herb`**: default extended grapheme clusters of
  [Unicode 18, UAX #29](https://www.unicode.org/reports/tr29/tr29-49.html), GB9c included. `unicode_grapheme_next` and
  `_previous` scan from the start, so they are for short text (a search query); in a document use `text_next`,
  `text_previous` and `text_seek`, which keep the boundaries ([the text buffer](../lib/README.md)).
- **`unicode_display.herb`**: our own bitmap letters, one cell a cluster, 12 by 20 pixels at scale 2. Glyphs: printable
  ASCII; printable Latin-1 but U+00AD; quotes U+2018/U+2019/U+201A/U+201C/U+201D/U+201E, dashes U+2013/U+2014, bullet
  U+2022, ellipsis U+2026, euro U+20AC, arrows U+2190–2194, minus U+2212 and comparisons U+2260/U+2264/U+2265. The
  combining marks U+0300, U+0301, U+0302, U+0303, U+0308, U+030A and U+0327 go on a Latin letter (ASCII, one of
  Æ Ð Ø Þ ß æ ð ø þ, or an accented Latin-1 letter, which counts as its letter with that mark): at most one above and
  one cedilla below, and not a ring with a cedilla. `unicode_display_supported` is the exact answer. Anything else is
  one boxed marker, its bytes kept.

Not supported: shaping of complex scripts, right-to-left layout, emoji pictures, input methods and compose keys. Notes
also takes a scalar by its number (Ctrl+Shift+U).

## The tables

`unicode_tables.herb` was made from the three property files below; its header explains the format. The program that
made it is Python, at the tag `python-checks-2026-11-25`: a newer Unicode needs a generator written in Herbert first.
So was the check against the whole of `GraphemeBreakTest.txt`; the cases in `checks/libraries.cases` hold chosen text
only. Unicode's data is used under [its license](UNICODE-LICENSE.txt).

| Input | SHA256 |
| --- | --- |
| [GraphemeBreakProperty.txt](https://www.unicode.org/Public/18.0.0/ucd/auxiliary/GraphemeBreakProperty.txt) | `0839dcb79e4ac639ecd538b1abf7c9d22e3f9dd265b7e182d33627aa4d75b45a` |
| [emoji-data.txt](https://www.unicode.org/Public/18.0.0/ucd/emoji/emoji-data.txt) | `80d00f8e616a0ef27fd6b8de3b758c06383b5d917e2977709578e68baf733bf1` |
| [DerivedCoreProperties.txt](https://www.unicode.org/Public/18.0.0/ucd/DerivedCoreProperties.txt) | `09c928886a178fcafd93c29e4bd59073a058e5a100b716d425cb563ab50f68c9` |
| [GraphemeBreakTest.txt](https://www.unicode.org/Public/18.0.0/ucd/auxiliary/GraphemeBreakTest.txt) | `b0cf047ee94485bbdc846de2b902f5f8a815f6b674f9d04223cddadd91c9df31` |
| [LICENSE.txt](https://www.unicode.org/license.txt) | `e7a93b009565cfce55919a381437ac4db883e9da2126fa28b91d12732bc53d96` |
