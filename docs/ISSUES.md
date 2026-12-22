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
