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

## D-002 - The language picks the numeral set, and a display setting overrides it

**Decided** by Mohamed, Dec 22, 2026, 11:43pm, as an addition to D-001, after a
complaint from someone reading the app in Arabic who did not want Arabic-Indic
digits: a display setting that unifies digits to Western 123 regardless of the
interface language.

**What it means.** Two layers, not one. The interface language still chooses
the numeral set by default, exactly as D-001 says: Arabic writes Arabic-Indic
digits, every other language writes Latin digits, with the ordinary comma and
dot in both. Above that, a display setting lets the reader unify every figure
to Western 123 whatever the language is. lib/utils/numerals.dart stays the one
place that carries the choice, so every figure still comes through a single
layer: it gains a second input, not a second formatter.

**Not built yet.** This queues after the glass round as its own small item. No
part of the current round changes for it, and the amount field, the keypad and
the separator pair stay as D-001 left them until it is built.

**Does not supersede** D-001. That ruling, its reasoning and the separator pair
stand. This adds an override above the language; it does not reopen what D-001
settled.
