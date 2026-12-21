## Qirsh 1.21.1.0.120 "Every Line Holds"

Personal Android build (arm64 release APK). Installs over a Qirsh build and keeps its data. If the old app is still on the phone - the one that installs as Expensy Personal, `com.ma.expensy` - it stays beside this one until it is uninstalled. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

**A bill can be deleted again**

- A bill that had someone else's part on it refused to delete. Every one of them. The share lines now go with the bill, and the undo bar and the Trash screen bring them back with it, receivable and all.

**A category that still has entries is moved, not deleted**

- Deleting a subcategory now asks where its entries should go, exactly as a parent category does. Before, it deleted the subcategory and left its entries naming something that was gone: the colour left the row, the spending fell out of the budget above it, and the Analysis screen quietly moved it to Other.

**Deleting a person leaves the bill standing**

- A bill that named someone keeps its line and the name, and drops the link to a person who is no longer there, instead of pointing at nothing.

**Deletes go in the right order**

- A circle, a recurring plan and a lend record now remove what belongs to them before they go, and deleting an account takes the share lines of its bills with it. Nothing is left pointing at something that is gone.

**The Data integrity tile counts every link**

- Four links it used to skip are counted now, so the number it shows is the whole number.
- The count is read once when the app starts, so the tile carries it without being opened. It stays quiet while it is zero.

## Qirsh 1.21.0.0.119 "One Line"

Personal Android build (arm64 release APK). Installs over a Qirsh build and keeps its data. If the old app is still on the phone - the one that installs as Expensy Personal, `com.ma.expensy` - it stays beside this one until it is uninstalled. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

**The picker, one line at a time**

- The entry screen's account picker lists the accounts themselves, one line each: the name and an icon for what the account is, drawn in that account's own colour instead of the dot.
- Instalments no longer open underneath the selected row, so the list stays the length of the accounts. The transfer screen keeps the cards it had.

**The fee moves onto the amount card**

- The fee chip sits inside the amount card, under the number: the fee when one is set, a quiet add when it is not.
- Tapping it opens its own sheet with the amount, which account pays it, and whether that is the same account or another one.
- The Extra fee tile leaves the tile row, which now carries Bill split alone.

**Sheets follow the keyboard**

- Every half-sheet rises through `showGlassSheet`, so a sheet with a field clears the keyboard instead of hiding under it. The date sheet's own inset is gone with it.
- A keyboard show/hide control sits at the bottom left, in the same row as Save and outside it, and stays put while the keypad moves.

**A card is not a second copy of its bank**

- A card under an account is named after the account it draws on, its kind and its last four digits: `CIB Debit Card ***2812`, with three literal asterisks. Any other child account keeps its own label under its parent's name.
- This is what the two rows both reading NBE were: a card carrying its bank's name. The accounts tree and the picker both use the rule now.

## Expensy Personal 1.20.0.0.118 "What's Left"

Personal Android build (arm64 release APK). Installs over a Qirsh build and keeps its data; the old Expensy Personal app (`com.ma.expensy`) stays beside it until it is uninstalled. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

**What is left, after what is already due**

- Safe to spend is what is left after the bills already due, not after all of them, so the figure reads as money he can spend.
- Reserved cash stays out of the forecast: money set aside is not offered back.
- A category budget is charged only its own bills, so one category's commitments no longer eat another category's limit.
- A goal with no plan says it has no plan instead of drawing an empty figure, and a gam3ya circle shows beside net worth instead of being folded into the total.

**The links hold**

- Deleting an entry clears the links it held. Deleting a category moves its rows instead of leaving them pointing at nothing, and deleting an account clears what pointed at it.
- A system category refuses to be deleted and says why in one line, instead of disappearing and coming back.
- The Backup screen carries a Data integrity tile that runs the orphan census and shows the counts: links pointing at something gone, and rows attached to nothing.

**The sheet, and the figures**

- The date and time sheet is two steps: the date with Next at the foot, then the time typed above the analog dial with Done at the foot, no spinners, and the two bound so either moves the other.
- The card shows what is owed as the posted balance with the commitment beside it, and it stops saying all caught up while instalment plans are running. The commitment lines run full width, the card count pluralises, and the card kinds are named in Arabic: خصم مباشر and دفع آجل.
- The budget card, the ledger row, an account's balance, the loan figures, goals and lended all draw through the same amount widget. The small dimmed fraction belongs on the headline figure of a screen or a card, not inside transaction rows and small items, so that is where it stays.
- A pill that does not fit shrinks instead of ending in an ellipsis, an account's entry list sits in the ledger's card, and every screen with the Ember header clears the status bar.

**The update check**

- It used to compare the release tag as a version, and the tag never carried one. It reads the version out of the file name `Qirsh-v<version>.apk` now, and stays quiet when there is no file named that way instead of showing an error.

## Expensy Personal 1.19.16.0.117 "Own Name"

Personal Android build (arm64 release APK). Installs beside the previous build, not over it: the package name changed. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

**Qirsh is its own app now**

- The app installs under its own package name, `com.egyqirsh`, so it arrives as a separate app beside the one you have rather than as an update of it.
- Export a file from the old app, import it into the new one, then uninstall the old one. The data moves with the file and nothing is left behind.

**The update check refuses a build for another app**

- Before handing a downloaded build to Android, the app reads its package name and stops when it belongs to a different app, saying so plainly instead of installing a second copy beside this one.
- The build already on the phone cannot know about this, so it is published as a pre-release and its update check keeps pointing at the last build under the old name.

## Expensy Personal 1.19.15.0.116 "Small Print"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

**The small fraction, in more places**

- In Arabic the fraction keeps the figure's size and only dims, so two zeros read as two zeros instead of looking like an ellipsis. English is unchanged.
- The ledger rows, an account balance and its movement rows, the loan card's figures and the budget card's three figures now draw through the same widget, so the fraction is treated the same way on all of them.
- A tinted pill shrinks its label to fit instead of cutting it, so the Arabic due date reads in full.

**What this build does not do**

- It is not the whole amounts sweep. The accounts list and the home overview still draw plain figures, and lended, calendar, goals, wishlist, debt detail and analysis totals are untouched.

## Expensy Personal 1.19.14.1.115 "One Sheet"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

**The category picker opens inside its own sheet**

- Tapping a category no longer opens a second sheet over the first. The sheet stays where it is and swaps what it shows.
- The name of the category you tapped sits in the title, its subcategories take the place of the categories, and a back line returns you to the full list.
- Each row shows what that category already takes up in the entry. Single and Multiple, both languages.

**Carried over from 114**

- The date and time sheet drags up into an analog dial, with the date staying on one line above it.
- The repeat mark opens its rule, the account picker is a tree with the card kinds in plain words, and the rows sit on a darker ground.

## Expensy Personal 1.19.14.0.114 "Hearth"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

**The date and time picker moves**

- The sheet that picks a date and a time is one card, and it drags. At rest the time is digital: the arrows are still there, and you can also tap the hour or the minute and type it.
- Drag the header up and the time grows into an analog dial with two hands you can drag, while the value above them keeps up. Drag down once and it is back to the digital row; drag down again and the sheet closes.
- The dial carries its quarters as numbers, written the way the rest of the app writes numbers: 12 3 6 9 in English, ١٢ ٣ ٦ ٩ in Arabic.
- In Arabic the calendar starts its week on Saturday and in English on Sunday, and every day sits under its own weekday in the header above it.

**The repeat mark opens its rule**

- On an edited entry, the repeat mark opens the rule behind it: how often, when, and when it ends, all readable there.
- Change any of it and save, and that rule is updated. Stop it and the rule is deleted with the entry's link to it.

**The rows sit on a darker ground**

- The panel under the transaction rows is darker, so the category chips read against it instead of blending into the same wash. The category colours themselves are unchanged.

---

## Expensy Personal 1.19.14.0.113 "Hearth"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

**Qirsh updates itself from inside the app**

- The app asks its own repo for the newest release on open, at most once every six hours.
- A small mark in the home header when something newer exists; tapping it opens a card with the version, what changed, and one Update button.
- The download runs inside the app with visible progress, and the file is checked against the release before it is handed over.
- Android then shows its own install confirmation, and the first time it asks for permission to install from Qirsh. The card says which switch to turn on.
- A failed or cancelled download leaves the card usable, with nothing half-installed.
- The self-updater is behind a build flag, so a build for a store that forbids one compiles it out.

---

## Expensy Personal 1.19.13.0.112 "Hearth"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

**The cards page answers two questions**

- The single figure over the Cards tab is two: what is owed across the cards that count, and what is still available on them.
- Under them the page counts the cards it added up and names the ones it left out, instead of only saying that some were left out.
- A credit card's face carries its limit, what is used, what is available, and the day the money is due with the amount. A debit or prepaid card carries its balance alone.
- The front card grew so its last line sits inside it instead of being cut off at the fold.
- A pay later card's face writes its name the right way round in an Arabic frame; the Latin name used to come out reversed.
- A deck holding no credit cards reads its balance, not two zeros.

---

## Expensy Personal 1.19.12.0.111 "Hearth"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

**The changelog is a card per release**

- The history groups by release, not by build. Hearth is one card holding everything every Hearth build did, printed under the newest version in that release. Ember is one card, Index is one card.
- A build that shipped in the middle of a release gets no card of its own: its work already sits inside the next one.
- A line a later release wrote again stays under the release where it first landed, so nothing prints twice.
- The release names, the version numbers and the dates are unchanged.

---

## Expensy Personal 1.19.11.0.110 "Hearth"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

**What is coming has a line of its own**

- A future-dated entry leaves the ledger. Two quiet lines sit under the filters: what is due within two days, and what is coming after that, each carrying its count.
- The popup behind each line groups the entries by date. Every date shows its total, the name of the first entry that day and how many more it holds, and opens that day on its own.
- Nothing in the list carries Pay or Deposit. A pending amount is drawn muted against a settled one's normal colour, and the action lives in the entry card, beside Edit, Duplicate and the trash at its top right.
- The form drops two rows, Repeat and Withdraw, and keeps Description, which comes back in this build. Repeat is an icon in the amount card opening its own settings sheet, Extra fee and Bill split are two stateful squares, and the gold Summary box reads the entry back before saving.
- A split of any kind, bill or category, is one chip carrying a gradient of its parts' colours, with no amounts and no names in the row.
- Every popup in this batch is a floating card inset from the edges at its content's height at rest. Dragging its header up lifts it to the tall rest, dragging down brings it back, and a second drag past the bottom closes it.
- The bill sheet and the category sheet take the same card and the same drag.
- Arabic frames keep their numbers in one direction: sign, separators and currency are isolated left to right inside the RTL line.

---

## Expensy Personal 1.19.10.0.109 "Hearth"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

**No chips: rows above, one box below**

- The chips under the form are gone. Bill split, Repeat and Withdraw are rows in the details card now, and each one shows "On" when it is on and nothing when it is off. Upcoming has no switch any more: a future date is what makes an entry upcoming.
- The bill has its own sheet: who was with you, their names and parts, whether a part was paid into an account or is still owed, and your share. It opens with the people the entry already has and finishes inside itself.
- The category sheet has two ways through it at the top: Multiple, where each choice takes an amount, and Pick 1, which picks a single category. The parents are a two-column grid, a parent opens its subcategories on their own screen, and a subcategory asks for its amount in a small popup. The account sheet carries the same two ways, with the accounts grouped by kind under quiet headers.
- A split is reached from the Category row and the Account row. Picking one category out of a split clears it, and the sheet says so before it happens.
- Any field he types in shows it: the caret and the selection are the accent, and the field takes an accent underline while he is in it.
- The bottom of the form is one box that only reads: account, category or split, amount, date, bill and flags, so everything can be checked before saving.

## Expensy Personal 1.19.9.0.108 "Hearth"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

**The split finishes in the sheet**

- Asking for a split no longer closes the picker and sends you back to the form. The same sheet turns into the split: the title changes, every category or account takes an amount, and the bottom of the sheet carries what is left to allocate, a way back to a plain pick, and the button that finishes.
- Marking a second line splits the amount evenly, and every amount is editable where it sits. A line set back to zero stops counting, and a zero line is dropped rather than saved onto the entry.
- The same for accounts.
- On the form a split is now one small line: what it is, what each line took and the total, with "+3" when there are more lines than fit. Nothing on the form is editable; tapping the Category or the Account row opens the sheet with the split as you left it.

**The day and the time in one sheet**

- The date row used to open the calendar and then a second dialog for the time. It is one sheet now: the month, the day, the hour, the minute and the AM/PM marker, finished with one button.
- The balanced strip on a split says "Balanced" once, beside the total, instead of printing the same figure twice.

## Expensy Personal 1.19.8.0.107 "Hearth"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

**A saved bill can take its split**

- Edit Transaction now shows the same row of controls a new entry does: Split, Split accounts and Bill split. A bill that is already saved, like the internet bill, can take a split without being re-entered.
- Upcoming and Repeat stay on new entries only, because both describe something that has not happened yet.

**The split is inside the picker**

- The category sheet carries "Split across categories" under its title, and the account sheet carries "Split across accounts". Ask for the split where you choose the category or the account, instead of hunting for a chip under the form.
- Picking it puts the entry into split mode and closes the sheet.

**Every pop-up is frosted**

- The pickers, the account sheet, the description and note sheets and the category grid now blur the form behind them, the same treatment as the rest of the app.

## Expensy Personal 1.19.7.0.106 "Hearth"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

**A tap opens the entry, it does not edit it**

- Tapping a row opens a card over the ledger: the entry's name and amount, then the account, the category, the date, and the note or the fee when there is one.
- Edit sits at the top of the card and is the only thing that opens the form, so looking at an entry can no longer change it by accident.
- A bill reads its people on the card too: who was in it, what became of their part, and your share.
- Splits, transfers and certificates keep their own sheets; this is the plain entry that used to land straight in the editor.

## Expensy Personal 1.19.6.0.105 "Hearth"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

**A bill can carry the people who were in it**

- The entry form takes a line per person: their part already paid lands in the account it came into, and a part still owed becomes a debt against them, with a due date that is optional and open by default.
- The bill stays one expense for its full amount, so the account that paid it is right: 800 from CIB stays 800 from CIB, and the 200 that came back is a movement into Cash, not a discount on the bill.
- Your share of the bill - the bill less everyone else's part - sits at the bottom of the lines.
- Opening the bill again lists its lines and saving replaces them: what the old lines wrote is taken back out first, so a correction leaves nothing doubled.

**One bill, one row**

- The money that came in from someone and the debt against someone are folded into the bill's row instead of standing beside it, the same way a transfer carries its fee. The day counts the way he spent it: two entries where he made two.
- Both records still exist underneath - the inflow is a real movement in Cash, and the receivable is what feeds People owe you and the person's page - they are simply not rows of their own.

## Expensy Personal 1.19.5.0.104 "Hearth"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

**Every screen and every panel in your colour**

- Settings > Theming holds a colour for the page, for the cards and panels, for the pop-up sheets, and one for each screen: Home, Transactions, More, Settings, Accounts, Add transaction, Certificates and Gam3ya.
- A screen you leave alone follows the page colour, so the app is never half painted.
- Settings and More follow the app's light or dark surface rather than the Ember ground, so a colour there tints the page behind the cards; the cards themselves follow the panel colour.

**Blend and fade**

- Two sliders under the list. Blend decides how far the colour mixes into the surface; fade keeps the surface showing through it, so the figures and the labels stay readable.
- Reset returns the app to its own palette in one tap.

**The same card**

- These lines join the night's card rather than opening a new one. The card stays 1.19.5.0.104, named Hearth, and still carries what the section below describes: one card for the night's work, and the page taking the colour of the filter.

## Expensy Personal 1.19.4.0.103 "Hearth"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

**One card for the night's work**

- The app's history shows one card for everything that shipped on the 20th and 21st, under 1.19.4.0.103, named Hearth: the ledger rebuild, the glass pop-ups, the rebuilt filters, the Syrian pound and the filter colour. The builds that made it up are not separate cards any more.

**The page takes the colour of the filter**

- All keeps the warm Ember ground.
- Income lifts the page mint, Expenses lifts it the expense red, Transfers lifts it the transfer indigo, and the change blends over a moment rather than snapping.
- The ground stays dark in every state, and the figures keep their own colours: spending red, income mint, movement indigo, whatever the filter is.

## Expensy Personal 1.19.3.0.102 "Glass"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

**The ledger's ground**

- Transactions stands on the same warm ground as the rest of the app. The restored file painted its own flat black over the page, which flattened the Ember ground and left the day cards floating; the page is now EmberPage's own ground with its lift, and the cards read as raised on it. Nothing else on the screen changed.

## Expensy Personal 1.19.3.0.101 "Glass"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

**Pop-ups**

- Every pop-up now sits on frosted glass: the sheet that opens over the ledger, the transfer and certificate dialogs and the filters blur the page behind them, and they all share one corner radius. The blur is a real backdrop filter on the pop-up's own route, so the page underneath is blurred rather than covered with a grey veil.

**Filters**

- The advanced filters are rebuilt rather than adjusted. What kind of entry comes first, then where the money moved, the amount range and debts, each in its own group.
- Whatever is on shows as a chip above the groups; tapping the chip takes that filter off. Reset clears everything, and Apply carries how many filters are running.
- The ledger behind the filters keeps its rows: the pills, the day headers with their net, and the row anatomy are the same as the previous build.

**Arabic**

- The fee tag on a transfer row reads عربي on an Arabic screen instead of "Fee".
- A certificate row no longer starts with the English words "Certificate Principal:".
- The amount range in the filters names the currency the way the language does: ج.م in Arabic, EGP in English.

**Currencies**

- The Syrian pound is in the list: SYP, symbol ل.س, named الليرة السورية in Arabic and Syrian Pound in English.

## Expensy Personal 1.19.2.0.100 "Ember"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

**The ledger**

- Transactions is one card per day. The date sits on a badge, the day says whether it is today, yesterday or a weekday, how many entries it holds, and what the day came to. Every row underneath names the category and the account, the time it was recorded and the figure, with a tag for what needs saying: split, repeats, a fee, a due date, settled.
- The transfer row is still one row for both legs, with its fee inside it, and a payment drawn from two accounts names both.
- Search, the all/income/expenses/transfers pills, multi-select with bulk edit and delete, and the empty state are rebuilt in the same language.

**What the row opens**

- The split breakdown, the transfer dialog, the certificate dialog and the advanced filters are Ember too, so nothing opens a white sheet with the old styling. The filter sheet's section titles were English on an Arabic screen; they are named the way the rest of the app names them now.

**Arabic and dates**

- Day counts use the Arabic plural forms: سجل واحد, سجلين, ٣ سجلات, ١١ سجلاً.
- One long English date form everywhere: Saturday, 19 December 2026.
- The ledger's empty state and its filter labels read Egyptian Arabic.

## Expensy Personal 1.19.1.0.99 "Ember"

**Home and accounts**
- Home, the accounts list, account details, the cards tab and card details now use Ember. Income, spending and transfers each keep their own colour.
- Save stays visible while the account, card, certificate and gam3ya forms scroll, even with the keyboard open.
- Net Worth shows how assets, money in savings goals and debts add up. The card bill button and history filters stay clear of other controls.
- Arabic percentages keep the sign after the number. Dates with a named month no longer pad single-digit days.

**Certificates and gam3ya**
- Certificate and circle lists and details use the same near-black background. You can edit or delete a circle from its detail screen.
- Owed filters for circles with unpaid instalments whose dates have arrived. Each matching card shows how many and the oldest date. A circle with no confirmed payout turn says so instead of counting an assumed date in the forecast.
- The circle form shows a read-only total based on the contribution and number of cycles. First and last dates follow the app's language.

## Expensy Personal 1.19.0.4.98 "Ember"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

The categories read Arabic, and the icon is the qaf.

**Fixed**
- **Every seeded category read English on an Arabic screen.** Bills & Utilities, Food & Drinks, Shopping, Healthcare, Deposit, Withdraw, Gam3ya contribution, Loan instalment and the rest. The app stored the Cashew ids (`cw_bills`) while the Arabic lookup matched the older ids (`bills`), so it fell through to English every time. The lookup is keyed on the id now and the Arabic lives with the seed, so nothing is written to a category row and a name you renamed keeps your name.

**New**
- **The launcher icon is the qaf.** The app's own Tajawal Bold, coral on the near-black ground, and the same mark serves the square icon, the round one and the themed silhouette.

## Expensy Personal 1.19.0.3.97 "Ember"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

A new icon, a chip for what repeats, and the card field reading straight.

**New**
- **A launcher icon of the app's own.** A stack of coins in the app coral on the near-black ground. Qirsh is the piaster, so the mark is money itself rather than a letter, and it holds at 48px.

**Fixed**
- **" (recurring)" is out of the stored payment name.** The app wrote the word into the description of every payment it made for a plan. The plan now lives on the record and the row draws a coral chip with a repeat mark, so the name is the plan's name. Existing payments are cleaned on the first launch after this build.
- **The Last 4 field reads as one run**, the same shape the card preview above it draws, instead of spacing the digits apart.

**Improved**
- **The recurring filter in Transactions** matches the plan on the record rather than a string built from the plan name, so renaming a plan no longer hides its past payments.

## Expensy Personal 1.19.0.2.96 "Ember"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

The first account page fits above the button, and every language row is named.

**Fixed**
- **Two language rows were empty boxes.** Hindi and Bengali sat between Spanish and Portuguese as blank squares; both are named in Latin now, so all twelve rows read.
- **The first account page ran under Continue.** English lost half of Exclude from Total Balance and Arabic was pushed below the button. The page is tighter and every field, the colour row and Skip for now are above the fold in both languages.
- **The account types lost their icons.** In the narrow pill the Bank, Cash, Savings and Wallet pills printed a plus sign; each keeps its own icon.

**Improved**
- **The colour row sits at the end of the form** on the account page and the card page, after the last field rather than in the middle of the fields, and the debit card promise stays directly under the account type pills.

## Expensy Personal 1.19.0.1.95 "Ember"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

The entry flow is readable end to end.

**Fixed**
- **Grey blocks where words should be.** Skip for now and Maybe Later were drawn in a font the app does not ship, so they came out as solid blocks. They are plain text on the Ember ground now.
- **Chinese and Japanese are named in Latin.** The bundled fonts have no glyphs for those scripts, so those two rows printed empty boxes. A row of boxes has no place on the first screen of a new install.
- **The welcome description printed twice.** Once under the title and again under Start Fresh; the second one is gone.
- **The currency subtitle printed backslash-n.** A literal escape in the English string; it breaks the line now, the way the Arabic always did.
- **The fourth account type was cut off.** The pills wrap, so all four fit.
- **The colour row was sliced by Continue.** It sits above the fold on both the account and the card page, fully visible.

**Improved**
- **The debit card preview** names the bank in its corner instead of repeating the card's own name, and the masked number reads as one number in both languages.

## Expensy Personal 1.19.0.0.94 "Ember"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

The way into the app is in the Ember language now.

**New**
- **The entry flow is Ember.** Language, welcome and restore, name, currency, the first account, the debit card and the notification ask all sit on the black ground with the warm haze, near-black surfaces and a thin warm edge, with one ember action per screen.
- **One step bar.** Seven steps as a single thin bar: walked steps dim, the current one lit, the rest a line. Back is a quiet square beside Continue rather than a second button of equal weight.

**Improved**
- **Fields sit on the ground.** The label is above the field and the error underneath it, so the layout does not jump when one appears, and nothing is a white box on a black screen.
- **The debit card preview is an Ember card.** Near-black with the warm edge and the chosen colour in its haze, the same language as every card in the app, instead of a coloured rectangle from the previous design.
- **The restore block is one group.** Restore a backup, GreenStash and TrackWallet are rows in one surface instead of three separate buttons, so the road back into an existing file reads as one thing.

## Expensy Personal 1.18.0.2.93 "Index"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

The Arabic screen mirrors the whole layout now, not only its text.

**Fixed**
- **Insets are directional.** Fifty-three left/right values across thirty-nine files - padding, margins, borders, positioned offsets and the alignment of what sits inside a row - were physical. They are start and end now, so every screen mirrors. The diagonal light sweep on cards stays physical on purpose: it is light, not reading direction, and the code says so where it appears.
- **The accent colour names are Arabic.** The settings row printed Teal, Violet, Navy in Latin inside the Arabic screen; the palette now has Arabic names.
- **One gradient bug caught by the renders.** While adding the note above the light sweeps, three lines were swallowed into a comment in thirteen places, which silently changed the sweep's direction. Caught by comparing renders before and after, and repaired.

**Also in this build**
- The settings screen is drawn in both languages by the render test now, top and scrolled, so a layout change there is visible before it ships.

## Expensy Personal 1.18.0.1.92 "Index"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

One Add on the recurring screen.

**Improved**
- **The top-bar Add is gone.** The floating Add at the bottom was the original way to add a recurring payment and it stays exactly where it was; the second one in the top bar, added with the picker batch, is removed. Nothing else on the screen moved.

## Expensy Personal 1.18.0.0.91 "Index"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

Both pickers are one sheet now, and the recurring form reads straight.

**New**
- **One sheet for both pickers.** Choosing an account or a category opens the same sheet: handle, title, and the list. Each account row carries the account's colour, its name and its balance under it; each category row carries its colour and icon. The chosen one is marked with the accent border and a check.
- **Search once the list is long.** From eight rows up a search field appears at the top of the sheet and filters as you type. It looks inside subcategories too.
- **Subcategories behind their parent.** A category with children opens in place, the children indented underneath it in the parent's colour, instead of a separate screen or a name that repeats the parent.

**Improved**
- **The recurring form.** Add moved from the bottom to the top bar, the amount is written once instead of twice, the subscription name no longer carries a transfer icon, and each card shows the next due date instead of the first one, which has usually passed.

## Expensy Personal 1.17.3.3.90 "Mother Tongue"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

A recurring payment whose stored date carries a time of day no longer slips a month.

**Fixed**
- **The schedule compares days, not timestamps.** A payment stored as 22 Dec 12:19 had its first due date read as coming after 22 Dec, so it disappeared from the month it belonged to and reappeared a month late. A bill that starts next month now appears from its first due date and not before, and is not treated as already paid.

## Expensy Personal 1.17.3.2.89 "Mother Tongue"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

The bar on the Outlook card now measures the money in hand against the bills before payday.

**Fixed**
- **The bar means today, not the year.** It filled with the whole forecast's commitments, so a bar that looked alarming said nothing about whether the next two weeks were covered. It now shows how much of the cash in hand is already claimed before payday, and the line under it says so with both figures and the payday date.
- **The colour follows the number.** Under sixty per cent it is calm, from sixty it warns, and from eighty-five it is the danger colour, so a nearly empty bar can no longer be red and a nearly full one can no longer look fine.

## Expensy Personal 1.17.3.1.88 "Mother Tongue"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

The last Latin tokens inside Arabic are gone.

**Fixed**
- **The accounts card in Arabic.** The card printed a bare EGP above the total and the account kind under each name read BANK or CASH in Latin; both are the app's own words and are Arabic now.
- **The Outlook subtitle.** It read الـ١٢ with the digits jammed into the article; it reads آخر ١٢ شهر الجايين.

**Also in this build**
- The render check now draws the accounts card in both languages, since that screen slipped twice.

## Expensy Personal 1.17.3.0.87 "Mother Tongue"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

Arabic now reads as Arabic instead of English with Arabic labels.

**Improved**
- **The currency is written in the language.** ج.م in Arabic wherever the app printed EGP, including the four places on the accounts card that printed the code directly. Currencies with no Arabic name of their own keep their code, because inventing one is worse than the letters.
- **The digits inside an Arabic sentence are Arabic.** The Latin numbers left inside Arabic strings are Arabic-Indic now, and a minus stays in front of the figure it belongs to instead of drifting to the far end of the line.
- **The app calls itself قرش.** The strings that still said Expensy say قرش, including the settings path that pointed at an app name that no longer exists.
- **The figures sit on the reading edge.** A figure and the line under it end at the right margin in Arabic, matching the label above them, and the clock icon points the way the line reads.
- **The الـ spacing is fixed** where a number ran straight into the article.

**Also in this build**
- A render test draws twelve screens in both languages, so this gate has a repeatable check rather than a one-off reading.

## Expensy Personal 1.17.2.0.86 "Mother Tongue"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

The app is called Qirsh now, and the Outlook card stops counting a circle with no turn month as a payout of zero.

**New**
- **The app is called Qirsh.** Qirsh in English, قرش in Arabic, on the launcher and inside the app. The package stays com.ma.expensy, the signing key is the same, and this installs over the last build and keeps your data.

**Fixed**
- **A circle with no turn month is left out of the forecast.** The Outlook card used to count such a circle's payout as zero while still counting its instalments as spending, which overstated the shortfall by the whole pot. The circle now contributes nothing to the forecast, and one line on the card names the circles that were left out and says why. When every circle is left out, the line says that no circle is counted instead. The shortfall figure itself is unchanged in meaning: it is still true for everything else in the forecast.

## Expensy Personal 1.17.1.1.85 "Mother Tongue"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

The recurring screen now counts what is actually due: an instalment that has one payment left costs one payment, not twelve.

**Changed**
- **The year is what is really due.** The yearly figure walks each plan's own dates instead of multiplying a monthly average by twelve. An instalment counts only the payments it has left, and nothing after its end date.
- **The month says what it counts.** The monthly figure covers the rest of the month and names it, so a month where a quarterly plan takes nothing reads as a quiet month rather than a wrong number.
- **Each tab counts its own list.** Every tab carries the number of things inside it and the header is their sum, so a tab can no longer disagree with what it shows.
- **The card opens in four parts.** New, Changed, Fixed and Improved, each closing with a tap and all of them open every time the card appears.

**Also in this build**
- The whole history carries the five-part number: generation, capability, behaviour, fix, build.

## Expensy Personal 1.13.0 "Mother Tongue"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

The keypad now reads in the numerals of the language the app is in, a transfer's fee stays with its transfer, and a transfer can be edited for the amount it moved and the fee it carried.

**New**
- **The keypad in Arabic numerals.** The amount keys and the picker keys draw ٠١٢٣ in Arabic and 0123 everywhere else, while what they type stays the character the field parses. A key is a key: the value in the field is still a number.
- **A stranded fee is repaired.** A fee that an older build left behind as a row of its own is put back on its transfer, on the transfer's day. The ones whose transfer no longer exists are counted and reported, never guessed at.
- **A transfer keeps its fee.** The edit sheet carries the amount the transfer moved and the fee it carried, with the account the fee came out of, so both can be corrected without touching the transfer's accounts.

**Changed**
- **A fee is edited through its transfer**, not as a row of its own, so a change can no longer leave a fee behind on a different day.

## Expensy Personal 1.12.0 "Numerals"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

Every figure the app shows now goes through one layer that writes it the way the app's language does. In Arabic that means ١٢٣٤ and ١٢٣٤٫٥٦ everywhere a number appears; every other language keeps Latin digits and a dot.

**New**
- **Arabic-Indic numerals throughout.** Amounts, counts, percentages, dates and the big figure on the entry card all read in the app's numeral set, with the Arabic decimal and thousands marks.
- **Dates as one Arabic phrase.** The month is spelled in Arabic, the day is marked ص or م, and the year is written in full, so a mirrored layout cannot reorder the pieces.

**Changed**
- **A record saved without a time** shows the day alone in the ledger instead of 12:00.
- **A minus stays in front of its number** in Arabic instead of drifting to the end of the line.
- **Numbers inside translated sentences** are formatted before they reach the sentence, so an Arabic line never carries Latin digits.

**Unchanged by design**
- An account or card number, and anything you type into a field, stays in Latin digits in every language, because those are read back and re-typed rather than counted.

## Expensy Personal 1.11.0 "Ember"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

One build for everything done on 19 and 20 December. The same work shipped as 1.10.23 through 1.10.28 while it was being made; this is all of it in one place, and from here the middle number moves when a large batch ships and the last number only for fixes.

**New**
- **The entry flow in Ember.** Three pills for Expense, Income and Transfer, one card holding the category, the amount at full size with the currency beside it and the day underneath, and the rest of the form as rows that open their own picker or sheet. Splits are pills and split cards, the keypad sits on a frosted tray, and Save is one deep solid button in the direction's colour.
- **A debt payment that reads like a receipt.** Amount, who it is for, a line that says whether it settles the record, then Into, Date, Time and Note, and one mint Save.
- **The Accounts section on Home as one owned total**, split into spendable now and set aside, with every account a full-width row, an eye that leaves an account out of every figure, a LEFT OUT group that states what it removed, and one column of figures.
- **A category can carry an Arabic name** beside its English one, shown by interface language with a fallback so nothing shows blank.
- **Editing several things at once** from one sheet, with a time to go with a new date.

**Changed**
- **The Arabic entry screen writes the date and time as one phrase**, so a mirrored layout cannot reorder them.
- **The palette carries the meaning:** ember for money out, mint for money in, indigo for a transfer, and every Save a deep solid rather than a gradient.

## Expensy Personal 1.10.28 "Solid ember"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

**Changed**
- **One deep solid Save.** The entry flow's button is a flat deep colour of the direction rather than a gradient: ember for money out, mint for money in, indigo for a transfer. The debt payment sheet's Save is the same mint.
- **A transfer reads indigo throughout.** The type pill, the dot, the label, the currency beside the figure, the glow behind the page and the button are all indigo, so the colour says which kind of entry it is instead of everything reading ember.
- **The date and time are one phrase.** In Arabic the entry screen now writes the day, the month and the time as a single sentence, "الأحد، 20 ديسمبر 2026 · 1:54 ص", and the date row carries "20/12 · 1:54 ص", so a mirrored layout can no longer flip the pieces into the wrong order.
- **No row cuts its label.** A row with nothing in its value column gives the whole width to its label, so "Transfer fee (optional)", "Description (optional)" and "Extra fee (optional)" read in full.

## Expensy Personal 1.10.27 "Ember entry"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

**New**
- **The entry flow wears Ember.** Enter Transaction is drawn in the new look: a warm ground with a soft ember haze, three pills for Expense / Income / Transfer, and one card that holds the amount at full size with the currency beside it and the day underneath.
- **A debt payment reads like a receipt.** Receive and Repay open a sheet with the amount at full size, who it is for and what it was, a line that says whether the amount settles the record or what is left, then Into, Date, Time and Note as rows, and one mint Save.

**Changed**
- **The form became rows.** Account, Category, Date, extra fee, Description and Note are rows inside one card. A row opens its picker or a small sheet, so the screen is one glance instead of a scroll past fields. Splits are pills under the card and each split is a card of its own with its category, its amount and its note.
- **The keypad and the save button are Ember's.** Dark keys with an ember equals key on a frosted tray, and a single full-width gradient button that takes the direction's colour: ember for money out, mint for money in, the transfer label when it is a transfer.
- **The date row reads in full** at phone width, and the date and time keep their own order in Arabic.

## Expensy Personal 1.10.26 "One column"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

**Changed**
- **One column of figures.** Every amount in the accounts section ends on the same right edge, the currency sits in the same slot after it, and the eye keeps its own fixed slot outside that column.
- **No repeated header.** The row of text and total above the accounts is gone: the summary block directly above already names both groups and gives both figures. The set-aside card keeps a quiet label so the two groups read as two rather than one labelled and one bare.
- **The Arabic field's helper line fits.** It was cutting off mid-sentence in the category editor.

## Expensy Personal 1.10.25 "Two names"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

**New**
- **A category can carry an Arabic name beside its English one.** English stays the primary name; the Arabic field is optional and may be empty. The app shows the name for the language it is running in and falls back to the other one when that field is empty, so a category never shows blank. The field is in the category editor and every place a category name is drawn goes through the same rule.

**Changed**
- **The accounts section clears the + button.** The Home list now leaves room at the bottom, so the floating button no longer sits on the last account row.
- **The tier total lines up with the rows.** The header total and every row figure share one right edge, with the eye outside it.
- **A LEFT OUT group says what it took out.** A tier whose only account is left out reads 0.00 above it; the group now states the amount it removed, so the zero is explained where it happens.

## Expensy Personal 1.10.24 "Owned"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

**New**
- **What you own, in one figure.** The Accounts section on Home now opens with one owned total, split into what you can spend now and what you set aside, then every account as a full-width row with its figure at full size.
- **Set aside.** A per-account switch, on for a savings account by default: the money stays in the owned total and leaves the figure you can spend. It is a flag, not a new account type.

**Changed**
- **The eye leaves an account out.** The eye on a row takes that account out of every figure above it and moves it into a LEFT OUT group inside its own tier, one tap from coming back. The header names the account and how much it took out, so no total moves without saying why.

**Fixed**
- **A savings account reads as savings on the first launch after the update.** The new flag is filled in from the account type as the database upgrades, so 10,000 kept aside does not appear as spendable for one launch.

## Expensy Personal 1.10.23 "Edit together"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

**New**
- **Change several things in one edit.** The edit sheet now takes date, category, amount, account, title and note at the same time. Turn on the ones you want, set each, and Apply writes them together in one pass instead of one field per trip.
- **A time to go with the date.** Picking a new date leaves every transaction on its own clock time, and the time slot beside it sets one time for all of them, so a payment moved to another day keeps the hour it happened.
- **A transfer is editable.** A transfer row is one payment in two entries, and it now takes a new date, a title and a note on both of them instead of refusing every change.

**Changed**
- **The sheet shows the selection.** Every field says what the selected transactions hold now, or that they differ; it says how many of the selected the change reaches when that is fewer than all, and it says why a field is closed: a split payment keeps its category, a transfer keeps its amount and account.

**Fixed**
- **A fee moves with its payment.** Moving a payment's date now moves the fee booked against it too, so the two never land on different days.
- **The transfer refusal is gone.** A transfer used to close every field with "None of the selected transactions can change this"; it is editable for what its row actually shows.

## Expensy Personal 1.10.22 "One day, one version"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

**New**
- **A balance you changed by hand is written down.** Editing an account or card balance records the old balance, the new one, the difference, the date and how it happened, in the same write that moves the balance. The account page lists them newest first, a card's reconcile line says how much of the gap is recorded, and none of it is a transaction, so spending, budgets and Analysis do not move by a pound. The record travels in every backup.
- **Your turn and the pot live on the circle.** Every circle carries its turn month and whether the pot was received, on its card and in its editor, so the forecast reads them from the circle instead of asking. Where the circle's own record already says when the pot came, the turn is shown as derived from that date and the field stays empty for you to correct it. A circle with neither keeps the assumption on the Outlook card.
- **Analysis is one screen.** Statistics, Insights, Yearly Analysis and Wrapped are four tabs of one Analysis screen, and every figure opens the transactions behind it.
- **Budgets, goals, circles and plans have their own pages.** Budgets owns spending limits and goals have their own screen, both in More under Financial tools with their counts; a Gam3ya circle has a header with a due filter and can be paid from the card; an instalment plan header carries the month total.
- **Recurring and the calendar are things you can act on.** Pause and resume a series, move its next date, and pay or skip several at once; a calendar day opens the bill, the instalment or the person behind it; Outlook opens with its horizon.
- **Arabic throughout.** Tajawal ships inside the app, the About rows follow the app language, and the Home dashboard labels are translated.

**Changed**
- **The net worth card explains itself.** It states net worth, then what has already been taken off, then what moved in the window; both lines name that window (today, since a date, all time), so they cannot be read as the month of spending beside them.
- **Excluding an account now means everywhere.** Debt, spending, Analysis, Yearly, Insights and budgets all leave an excluded account out, and the Home budgets tile divides by the same rollover-adjusted allowance as the Budgets screen.
- **Safe to spend reads the whole forecast.** It is the lowest point the plan reaches over the next 12 months, minus your minimum reserve, so a bill due after payday can no longer leave a comfortable green number on the card. When the plan goes under, the card says how short you are and names the day, the bills and the total that do it. When a circle has no pot in the plan, the card names the circle and says the projection assumes no payout, with a tap to set the turn month.
- **Every figure says what it measures.** The Accounts total respects your exclusions, cards report what you owe, debts say whose money it is, upcoming measures cash, zero amounts print without a sign, and a plan with no end date says so.
- **Checked at 360 and 400.** Every screen above is drawn at both widths in the build.

**Fixed**
- **A circle's pot is in the plan.** The projection counted a circle's instalments but never the money the circle pays back on your turn, so a circle read as a permanent loss. The pot now lands as income on the turn month.
- **Typing in a split and writing a note.** The number pad comes back when you pick an account row in Split across accounts and the copy popup no longer lands on it; Enter makes a new line in a note and the field grows to six lines.
- **Figures that moved while you read them.** Every count-up starts from the value it was showing, never from zero.
- **Sentences that said the wrong thing.** A period with no change says so in the same window as the movement line, and the spent tile only calls the month quiet when it is.

**Everything from today**

- Analysis: Statistics, Insights, Yearly Analysis and Wrapped are four tabs of one screen.
- Accounts: the total respects your exclusions, accounts and cards are counted apart, and it opens Net Worth.
- Cards: the tab totals what the cards owe, the face says Owed, and zero amounts print without a sign.
- Financial Calendar: bills, instalments and repayments due on a day open the thing itself.
- Settings: the About rows follow the app language.
- Recurring: a year instead of an estimated week, pause and resume, the next date from the due chip, bulk pay and skip.
- Budgets and Goals: goals have their own screen; both are listed in More under Financial tools.
- Gam3ya, Instalment plans, Outlook: one header each, figures that lead somewhere, empty states with their action.
- Home: checked at 360, 390 and 400, with the two-fact line wrapping and the month tile naming its month.

**From 1.10.20**

- **Home fits a smaller phone.** The Debts and Loans tile prints two figures on its second line; at 360pt the second one was cut off with an ellipsis. The line wraps now, checked at 360, 390 and 400.
- **The month tile names the right month.** The Spent this month tile said "No spending last month yet" when this month was empty.

**From 1.10.19**

- **Budgets and goals, apart.** Budgets used to answer two questions behind one title and a tab. Goals have their own screen now: total saved against the target, the progress bar, and the goal cards. Budgets keeps the limits on spending.
- **Both reachable from More.** Budgets and Goals are listed in More under Financial tools with the count of each, so neither is only reachable from Home.

**From 1.10.18**

- **Pause a series.** A subscription you stopped for now can be paused: it keeps its next date, leaves what is due and leaves the monthly figure, and one tap resumes it. Pause state lives in the app preferences, so a paused series stays paused across restarts.
- **Move the next date.** The due chip opens a date picker; moving a payment no longer means opening the whole editor.
- **Pay or skip several at once.** The checklist in the header starts a selection, and a bar at the bottom pays or skips every selected payment through the same path a single one takes.

**From 1.10.17**

- **Rollover reads in two lines.** A rollover budget squeezed its base, the rollover and the total into one 10.5pt line that cut off with an ellipsis, and printed the base twice. The strip now carries the rollover and the total available, one per line.
- **The pacing sentence finishes.** "Safe to spend X a day for N days" wraps to a second line instead of losing its end.

**From 1.10.16**

- **A year, not an estimate.** The Recurring total showed "per week" by dividing the monthly figure by 4.33, which is an estimate dressed as a fact. It now shows the year: the same commitment twelve times, exact.

**From 1.10.15**

- **Settings speaks your language.** The Trash, What's new and Changelog rows were hard-coded English. They follow the app language now, and the trash count is a proper plural.

**From 1.10.14**

- **A day you can act on.** Open a day in the Financial Calendar and every bill, instalment and repayment due on it now opens the thing itself, where you pay, skip or record it. The rows carry a chevron so it is clear they lead somewhere.

**From 1.10.13**

- **The card total is what you owe.** On the Cards tab the header card used to repeat the accounts total. It now reports what the cards owe across the ones you count, with a line saying so, and tapping it still opens Net Worth.
- **Zero is just zero.** An expense that has not moved reads "0.00 EGP" instead of "-0.00 EGP", and an income of zero drops its plus sign. Same fix on the transaction row, the loan row and the split sheet.

**From 1.10.12**

- **The Accounts total is the one you asked for.** It used to add up every account, including the ones you had excluded from totals; it now respects those exclusions and counts card balances against the net, and a line under the figure says exactly what is in it.
- **Accounts and cards are counted apart.** The header reads "2 accounts · 1 card" instead of folding a card into an account count.
- **The total leads somewhere.** Tapping it opens Net Worth, where the same money is broken down by cash, assets and liabilities.

**From 1.10.11**

- **Outlook opens with its horizon.** The shared header states the window the whole plan covers ("until 25 Dec · 8 days", or until month end when no payday is recorded), so the hero card below no longer explains the same dates again.
- **The upcoming list opens its commitments.** The 45-day list has a way into the recurring payments that produce it, so a figure in it can be changed where it is set rather than only read.
- **Nothing about the arithmetic changed.** Safe-to-spend is still the available balance minus what is already committed, the what-if simulator still runs on the same plan, and the estimate note stays on the screen.

**From 1.10.10**

- **Instalment plans open with what they cost.** The header counts the plans running across your cards and adds up what falls due this month, both computed from the plans themselves rather than stored.
- **An empty screen offers the next step.** With no credit card there is nothing to plan, so the shared empty state now carries the button that adds a card.
- **Circles read plainly.** "Remaining 10" became "10 months left" and a finished circle says "Fully paid"; on a circle's page the amount stays on one line while the date and the actions take the room they need.

**From 1.10.9**

- **Gam3ya circles have a header that answers the question.** It counts the circles you track and how many are waiting on a payment this month, with three filters (all, due, paid up) so the count is a way in rather than a caption.
- **A circle that is waiting shows it on the card**: the next due date, the amount, and the button that records the payment, so the figure is not a dead number. The circle's own page still holds every period with its date, status and the edit, skip and pay actions.
- **Nothing about the money changed.** A contribution and the pot are neutral flows: they move the account they name and never appear as income or expense, so no circle invents a movement that did not happen.
- **The empty state is the app's shared one** now, instead of a one-off block on this screen.

**From 1.10.8**

- One Analysis screen replaces Statistics, Insights and Yearly Analysis. Four tabs, one header, one empty state: **This month**, **Trends**, **Year by year** and **Wrapped**. Each tab answers one question and none of them reports the same window twice.
- **This month** shows income, spending, the share of income kept, the net and the category split for the chosen month, with an account filter. Each figure opens the transactions behind it: the income and expense cards open the ledger filtered to that side, and every category row opens that category's transactions.
- **Trends** keeps the averages and the long view: the period against the equivalent window before it, the daily average, the forecast, income against expenses, the biggest expense, category trends, the period chart and the accounts you spend from. The Wrapped banner, the top-categories block and the net worth block are gone from it, because the Wrapped tab, the month tab and the Net Worth screen own those.
- **Year by year** is month-by-month cash flow from what was actually recorded, with the recurring, loan and lending forecast kept as a separate detail under each month instead of being added into the same number. **Wrapped** is your monthly story as a tab instead of a permanent card.
- The More screen lists one **Analysis** card where four used to be, and its header counter is computed from the cards that are really there.
- **Net Worth** gained the add-asset entry point: an action in the app bar and a labelled button in the quick row, both opening the same asset sheet the Assets screen uses.
- Fixes found while building it: two rows in the old Insights screen overflowed a phone's width with real amounts (the income/expense labels and the daily-average caption) and now share the width and ellipsize; the net worth snapshot rows do the same; the forecast sentence now inherits the app font instead of falling back to the system one; and the "saved" line now says how much income was kept, so it is true for any period, not only a month.

Tests: `test/analysis_screen_test.dart` (the merge, the tabs, the hub, the add-asset entry), `test/analysis_render_test.dart` (draws all four tabs, the hub and Net Worth at phone size), plus the existing suite.
