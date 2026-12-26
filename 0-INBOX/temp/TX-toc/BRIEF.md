# Task: extract the sa bcad (topical outline) a Tibetan commentary states itself

File: `C:/Users/LENOVO/Obside/Compendium-of-Abhidharma-rails/0-INBOX/temp/TX-toc/c.md` — Gyaltsab's commentary on the Abhidharmasamuccaya (ཆོས་མངོན་རྒྱ་མཚོའི་སྙིང་པོ), a copy of the source with the same line numbers. You are given a line range.

## The rule that matters most
Record ONLY divisions the commentary itself states, in its own words. Never invent a heading, never summarise a passage into a title, never turn root text or your reading of the argument into nodes. If the author does not divide a stretch, it gets no nodes.

A stated division: an announcement such as «X ལ་གཉིས།», «X ལ་གསུམ་སྟེ། A། B། C།འོ། །», «གཉིས་ཏེ», «ལ་བཞི», and the later ordinal openers that take those parts up («དང་པོ་ནི», «གཉིས་པ་X་ནི», «དང་པོ་ལ་གཉིས»). Ordinary doctrinal enumerations (five aggregates, eighteen elements, the types of a dharma being explained, etc.) that do not structure the commentary itself are NOT sa bcad: record a list only when the commentary actually takes its parts up as sections of its own exposition with ordinals or «…ནི།» openers.

## Method
Read your whole range, start to finish, in order (`Read` with offset/limit; lines are long, so take about 40-60 lines per call and make sure nothing is truncated). Keep a stack of open divisions. Attach each part to the right parent by the wording and the order, not merely by the nearest preceding list. Sa bcad nest very deeply here and resume an earlier level without saying which.

Before your range: read lines 40-90 (the opening outline of the whole work) and, using Grep/Read on earlier lines, find the announcements that opened every division still open at your first line.

## Output
Write ONE UTF-8 file `C:/Users/LENOVO/Obside/Compendium-of-Abhidharma-rails/0-INBOX/temp/TX-toc/<name>.tsv`, one node per line in document tree order (pre-order), tab-separated, no header:

`depth<TAB>line<TAB>title<TAB>declared<TAB>flag<TAB>note`

- First, if your range does not start at the top level: the chain of ancestors still open at your first node (depth 1, 2, … in order), each with flag `ctx` and `line` = where that ancestor was announced or taken up.
- `depth`: 1 for a top-level node, +1 per level.
- `line`: line number where this part is taken up; if announced but never taken up, the line of the announcement.
- `title`: the text's own wording, copied from the announcement (or from the opener if the announcement gives no name). Drop a leading ordinal marker (དང་པོ་ / གཉིས་པ་ / དང་པོ་ནི།) and trailing connectives (དང་། / འོ།). End with a shad `།`, except after ག ཀ ཤ (no shad). After ང write `ང་།`.
- `declared`: how many children the text announces for this node, or `-`.
- `flag`: `ok`, `ctx`, or `check` (uncertain placement, missing part, count mismatch, garbled text).
- `note`: short, may be empty.

A part that is announced in your range but taken up after it: record it (with the announcement line) and say `later` in the note. Do not edit anything else, do not touch `1-SOURCES`, run no git. Python/Node are not available; use Perl if you need a script.

Reply in at most 10 lines: number of nodes, deepest level, number of `check` rows, and what the person merging should know.
