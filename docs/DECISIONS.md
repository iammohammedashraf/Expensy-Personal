# Decisions

Append-only. Each entry states what was decided, by whom, when, and what it
supersedes. Nothing here is edited after it is written; a later entry that
changes a decision says so and names the one it replaces.

## D-001 - Arabic-Indic digits with the ordinary comma and dot

**Decided** by Mohamed, Dec 22, 2026, after seeing the 1.22.1.2.131 frames:
"Leave it. Your reasoning holds: the field and the keypad have to be one
numeral system, and a separator the keypad cannot produce is worse than a
separator that is typographically off."

**What it means.** Arabic writes Arabic-Indic digits (٠١٢٣٤٥٦٧٨٩) with an
ordinary comma between thousands and an ordinary dot before the decimals:
٤٢,٩٨٩.٥٠. Every other language writes Latin digits with the same two
separators. The numeral set is chosen once, from the app's language, in
lib/utils/numerals.dart (`arabicGroup`, `arabicDecimal`), and every figure in
the app goes through it. The amount field and the parser that reads it use the
same pair, so a field and the keypad under it are one numeral system.

**Supersedes** the Dec 20, 2026 plan recorded in the design notes ("one
number-format layer giving Arabic-Indic digits and ٫"), which the first version
of the layer implemented in commit f5a4c1d and commit 66bca91 changed hours
later. That note is out of date on this point; this entry is the current word.

**Not to be reopened** by the amount sweep. The sweep carries this formatter as
it is. If it is ever revisited, it moves before such a sweep, never after.
