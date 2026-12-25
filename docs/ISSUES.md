# Open issues

Defects found while reading frames that the round that found them did not fix.
Each one says where it was seen, what it does, and what a fix would touch.

## I-001 - Arabic floating labels sit inside the field's own fill

Seen in the Arabic loan payment sheet frame, glass round, Dec 22, 2026:
المبلغ is drawn as the floating label of an outlined field, and its descenders,
the tail of the ج and the dot of the ب, drop below the notch the border cuts for
it, so they sit on top of the field's fill. In the same sheet, in English,
"Amount" sits clean in the notch.

Not fixed in that round because there is no single place to fix it: the sheet
draws a raw TextFormField with a plain OutlineInputBorder, and so do the other
forms. EmberField exists but two screens use it. The notch height follows the
label's own text box, so the fix is a shared decision about label size and
outline gap across every field in both languages, not a one-line change in one
sheet. It is a display defect on Arabic only: nothing is misread, no figure is
wrong.

To see it: any Arabic sheet with a labelled outlined field, for example Log
Payment on a loan.

## I-002 - Money in / out carries transfers only, and the rows he means are not in the list at all

Seen in his recording of 1.22.11.4.158, Dec 25, 2026: on the Savings page the
Money in / out chip lists one row, the -2,000 transfer, while the page's linked
rows carry Mom's -5,000 lent and the period summary says Money in / out
-2,000.00. On the VF Cash page the same chip reads -495.00.

**What it does.** `accountRowMatchesFilter`
(lib/screens/account_detail_screen.dart:1379), case `dw`, keeps
`!t.isCorrection && (t.isTransfer || categoryId == sys_deposit || categoryId ==
sys_withdraw)`. That is the right partition of the transactions table and the
wrong partition of what he means, because the rows he is missing are not
transactions at all: `addLended` (lib/providers/app_provider.dart:4728) writes a
LendedMoney row and applies a raw balance delta, and the bill-share path does
the same (:2667). A gam3ya turn and an instalment live in their own tables too.
No widening of that predicate can find them.

**His decision**, Dec 25, 2026, 19:42: the account page's list merges the debt,
gam3ya and instalment events with the transactions, each drawn as its own row
kind; the four chips filter the merged list; and the Money in / out figure in
the period summary is computed from that same merged set, so the chip and the
figure cannot disagree. The alternative - making a lend post a transaction row
alongside its balance delta - was put to him and not chosen, because it changes
the money model and every total that walks transactions.

**What a fix touches, and the question it answers first.** A merged list sorted
by date needs one date per row and has to say which. A lent row carries a date
of its own; a gam3ya turn and an instalment carry schedules, so the choice is
the due date, the paid date or the posted date, made once in one place, or the
ordering and the day headers will disagree with the figures. That decision is
his or main's, not the typing agent's.

Then: the period summary's Money in / out figure, the day headers' signed
totals, a frame of each row kind in both languages, and the tests that hold
`accountRowMatchesFilter`. The transactions table keeps its meaning; the merged
list is a view over several tables, not a new kind of row in one of them.
