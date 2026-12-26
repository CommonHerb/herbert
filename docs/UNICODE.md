# UTF-8 text support

Herbert's strings and buffers are bytes. These libraries add decoding, character boundaries and drawing; the compiler
knows nothing of them.

- **`utf8.herb`**: strict [RFC 3629](https://www.rfc-editor.org/rfc/rfc3629). `utf8.decode(bytes, offset, limit)` gives
  `(scalar, next_offset)`, or `(-EILSEQ, offset)`. `utf8.width(scalar)` is 1 to 4, or 0. `utf8.store` checks the scalar
  and the room before writing and gives the next offset, `-EILSEQ` or `-EFBIG`. `utf8.text_allowed` is the rule for
  prose: tab, newline and everything outside C0, DEL and C1. Nothing allocates or normalizes.
- **`unicode_grapheme.herb`**: default extended grapheme clusters of
  [Unicode 18, UAX #29](https://www.unicode.org/reports/tr29/tr29-49.html), GB9c included. `unicode_grapheme.next` and
  `.previous` scan from the start, so they are for short text (a search query); in a document use `text_buffer.next`,
  `text_buffer.previous` and `text_buffer.seek`, which keep the boundaries ([the text buffer](../lib/README.md)).
- **`unicode_display.herb`**: our own bitmap letters, one cell a cluster, 12 by 20 pixels at scale 2. Glyphs: printable
  ASCII; printable Latin-1 but U+00AD; quotes U+2018/U+2019/U+201A/U+201C/U+201D/U+201E, dashes U+2013/U+2014, bullet
  U+2022, ellipsis U+2026, euro U+20AC, arrows U+2190–2194, minus U+2212 and comparisons U+2260/U+2264/U+2265. The
  combining marks U+0300, U+0301, U+0302, U+0303, U+0308, U+030A and U+0327 go on a Latin letter (ASCII, one of
  Æ Ð Ø Þ ß æ ð ø þ, or an accented Latin-1 letter, which counts as its letter with that mark): at most one above and
  one cedilla below, and not a ring with a cedilla. `unicode_display.supported` is the exact answer. Anything else is
  one boxed marker, its bytes kept.
- **`text.herb`**: `text.width(s)`, how many columns of a terminal a text takes, by which `text.left`, `text.right` and
  `text.wrapped` set a page and `terminal.draw` shows it. Two for a letter that is Wide or Fullwidth in
  EastAsianWidth.txt. None from U+0300 on for what `unicode_tables.herb` has as Extend, ZWJ, Control or a vowel or a
  last part of a Korean syllable (V, T), also where the other file calls it wide, as U+3099. But a mark that stands
  beside its letter has a place of its own, as terminals draw it, and counts as any letter does: the 67 of them that
  UnicodeData.txt has as Mc, a spacing mark (U+09BE, the vowel sign AA of Bengali), the half-width katakana voice marks
  U+FF9E and U+FF9F, and the five vowels of Kirat Rai that the property V has beside Korean's. The skin tones U+1F3FB
  to U+1F3FF take two. One for any other, and two for such a one with U+FE0F behind it, which asks for the emoji ([UAX
  #11, 4.3](https://www.unicode.org/reports/tr11/), of the signs that emoji-variation-sequences.txt lists; here it is so
  behind any letter of one column but a space, so that what fills a column up stays as wide as it is). Nothing is joined:
  an emoji made of several counts as its parts. `text.upper` and `text.lower` have their rule in code. The 485 capitals
  past ASCII that it knows were held to UnicodeData.txt when it was written, and a case holds them by their count and two
  sums. That file has more: where capital and small letter differ in length, as İ and i do, and the letters of old Greek
  (U+1F00 to U+1FFF) and rare ones, which all stay as they are.

Not supported: shaping of complex scripts, right-to-left layout, emoji pictures, input methods and compose keys. Notes
also takes a scalar by its number (Ctrl+Shift+U).

## The tables

`unicode_tables.herb` was made from the three property files below; its header explains the format. The program that
made it is Python, at the tag `python-checks-2026-11-25`: a newer Unicode needs a generator written in Herbert first.
So was the check against the whole of `GraphemeBreakTest.txt`; the cases in `checks/libraries.cases` hold chosen text
only. Unicode's data is used under [its license](UNICODE-LICENSE.txt).

The two width tables in `text.herb` are smaller, so that a program which sets a column does not carry the large
one: one was made from EastAsianWidth.txt, the other from `unicode_tables.herb` itself, less the marks that have a place
of their own, for which it takes UnicodeData.txt. A case holds that one to `unicode_tables.herb`, letter by letter, and
the marks left out by how many they are and the sum of their numbers; another holds the first in that way. Make them
again whenever `unicode_tables.herb` changes.

For the small form of Greek Σ, `text.lower` follows Unicode’s Final_Sigma rule. Look past colour codes
and letters with the Case_Ignorable property on both sides, even those that also have the Cased property.
If the first thing left before Σ is Cased and the first after it is absent or uncased, write ς. Otherwise write σ.
A stray byte breaks the word. How many columns a letter takes says nothing about either property.

The two case properties in `text.herb` come from **Unicode 17.0.0**, the version available here through ICU 78.
To remake them, take the Cased and Case_Ignorable ranges of DerivedCoreProperties.txt separately
(ICU’s `u_hasBinaryProperty`), joining adjacent ranges. Write the first number in five hex digits and
the difference between last and first in three, as for the width tables. The grapheme table above
carries only InCB from that file. It cannot supply the two properties.

`text.key` uses the same version’s default simple case folding, the C and S rows of CaseFolding.txt
(ICU’s `u_foldCase` with default options). It changes 1,512 letters, each to one letter. There is no
normalization or choice of language. To remake `text.folds`, go in order of the original letters.
Group consecutive mappings that move by the same amount and have a step of one or two between
originals. Keep that step for the range. After the usual eight digits put five for the first result
and one for the step (one for a single letter). That gives 209 ranges.

| Input | SHA256 |
| --- | --- |
| [GraphemeBreakProperty.txt](https://www.unicode.org/Public/18.0.0/ucd/auxiliary/GraphemeBreakProperty.txt) | `0839dcb79e4ac639ecd538b1abf7c9d22e3f9dd265b7e182d33627aa4d75b45a` |
| [emoji-data.txt](https://www.unicode.org/Public/18.0.0/ucd/emoji/emoji-data.txt) | `80d00f8e616a0ef27fd6b8de3b758c06383b5d917e2977709578e68baf733bf1` |
| [DerivedCoreProperties.txt](https://www.unicode.org/Public/18.0.0/ucd/DerivedCoreProperties.txt) | `09c928886a178fcafd93c29e4bd59073a058e5a100b716d425cb563ab50f68c9` |
| [EastAsianWidth.txt](https://www.unicode.org/Public/18.0.0/ucd/EastAsianWidth.txt) | `a0cf29eacd00cfcaec4381c6b7c281685f18dbb4e7ff82b4076ccb342ca839aa` |
| [UnicodeData.txt](https://www.unicode.org/Public/18.0.0/ucd/UnicodeData.txt) | `0736451de439ae7baf1425136617da495e09ee5afbe6e394374db7009ea08950` |
| [GraphemeBreakTest.txt](https://www.unicode.org/Public/18.0.0/ucd/auxiliary/GraphemeBreakTest.txt) | `b0cf047ee94485bbdc846de2b902f5f8a815f6b674f9d04223cddadd91c9df31` |
| [LICENSE.txt](https://www.unicode.org/license.txt) | `e7a93b009565cfce55919a381437ac4db883e9da2126fa28b91d12732bc53d96` |
