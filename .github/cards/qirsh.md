<!-- The card's reading copy, grouped rather than per build.
     covers: 95 - the last build this copy speaks for. The publish step folds in
     the notes of every build after it, keeps the wording here where both say
     the same thing, and stamps the version on the first line.
     CHANGELOG.md stays the full per-build record; this is the reading copy. -->
<details open>
<summary><strong>New</strong></summary>

- **The app is called Qirsh.** Qirsh on the launcher and inside the app, قرش in the Arabic interface. The package and the signing key did not change, so it installs over the previous build and keeps your data.
- **The keypad speaks the app's language.** The amount keys and the picker keys draw the numerals of the language the app is in, while what they type stays the character the field parses.
- **One sheet for both pickers.** Choosing an account or a category opens the same sheet: handle, title, list. Account rows carry the account's colour, its name and its balance; category rows carry their colour and icon; the chosen one is marked with the accent border and a check.
- **Search once the list is long.** From eight rows up a search field appears at the top of the sheet and filters as you type, inside subcategories too.
- **Subcategories behind their parent.** A category with children opens in place, the children indented underneath it in the parent's colour.
- **The entry flow is Ember.** Language, welcome and restore, name, currency, the first account, the debit card and the notification ask sit on the black ground with the warm haze, a near-black surface and a thin warm edge, with one ember action per screen.
- **One step bar.** The seven steps are a single thin bar: walked steps dim, the current one lit, the rest a line. Back is a quiet square beside Continue.

</details>

<details open>
<summary><strong>Changed</strong></summary>

- **The recurring screen counts what is really due.** The yearly figure walks each plan's own dates instead of multiplying a monthly average by twelve, so an instalment with one payment left costs one payment and nothing after its end date counts. The monthly figure covers the rest of the month and names it. Each tab carries the number of things inside it.
- **A transfer's fee is edited through its transfer.** The edit sheet carries the amount the transfer moved and the fee it carried, with the account the fee came out of.
- **The Outlook bar measures the payday window.** It shows how much of the cash in hand is already claimed before payday, with both figures and the payday date under it, and its colour follows the number.
- **The recurring form reads straight.** Add is the floating button at the bottom, and only that one. The amount is written once instead of twice, the subscription name carries no transfer icon, and each card shows the next due date instead of the first one that has already passed.

</details>

<details open>
<summary><strong>Fixed</strong></summary>

- **A circle with no turn month is left out of the forecast.** Counting its payout as zero while its instalments still counted as spending overstated the shortfall by the whole pot; the card names the circles it left out and says why.
- **A stranded fee is put back.** A fee an older build left behind as a row of its own returns to its transfer, on the transfer's day; the ones whose transfer no longer exists are counted and reported, never guessed at.
- **A bill dated with a time no longer slips a month.** A recurring payment stored with a time of day had its first due date read as coming after that day, so it disappeared from the month it belonged to and returned a period late.
- **The last Latin tokens inside Arabic are gone.** ج.م in place of EGP, Arabic-Indic digits inside Arabic sentences, بنك and نقدي for the account kinds, and a minus that stays in front of its figure.
- **The figures sit on the reading edge in Arabic**, on the same edge as the label above them.
- **The whole layout mirrors.** Fifty-three left and right values across thirty-nine files - padding, margins, borders, positioned offsets and the alignment of what sits inside a row - are start and end now, so the Arabic screen mirrors the layout and not only the words.
- **The accent colour names are Arabic.** The settings row printed Teal, Violet and Navy in Latin inside the Arabic screen; it reads أزرق مخضر، بنفسجي، كحلي.
- **No more blocks where words should be.** Skip for now and Maybe Later were drawn in a font the app does not ship, so they came out as solid grey blocks; both are plain text on the Ember ground now.
- **Language names that can be drawn.** Chinese and Japanese are named in Latin letters, because the bundled fonts carry no glyphs for those scripts and a row of empty boxes has no place on the first screen of a new install.
- **The welcome description printed twice**, once under the title and again under Start Fresh; the second copy is gone.
- **The currency subtitle printed backslash-n** in English where the Arabic broke its line correctly; both break the line now.
- **The fourth account type was cut off** at the edge of the row; the pills wrap, so all four fit.
- **The colour row was sliced by Continue** on the account and the card page; it sits above the fold now, fully visible.

</details>

<details open>
<summary><strong>Improved</strong></summary>

- **The whole history carries the five-part number:** generation, capability, behaviour, fix, build.
- **Arabic reads as Arabic.** The strings that carried the old name say قرش, the الـ that could not be spaced apart was rewritten, the clock icon points the way the line reads, and a render check draws the main screens in both languages.
- **Fields sit on the ground.** The label is above the field and the error underneath it, so nothing jumps when one appears and nothing is a white box on a black screen.
- **The debit card preview is an Ember card** - near-black with the warm edge and the chosen colour in its haze. Its corner carries the bank's name rather than the card's own name, which already sits under it, and the masked number reads as one number in both languages.
- **The restore block is one group** - backup file, GreenStash and TrackWallet as rows in one surface instead of three buttons of different weights.

</details>
