# Changelog

Release numbers use the scheme **1.A.B.C.D**, and there are exactly three rules:

1. **The build number, the last group, is an install counter.** It moves by one on every build, including a build that only fixes our own work, and it is never a release.
2. **The release is the first four groups.** It changes once, when a round is finished.
3. **A round that is nothing but fixes bumps the fourth group, the fix level, not the third.**

The app shows the full number in Settings > About and on the What's new screen. The Android build metadata can only hold three parts, so it carries the release's first three (for example `1.22.0`), and the build number after the `+` always goes up so each APK installs over the last one and keeps your data.

## 1.22.2.1.135 - One Ledger

The ledger can come in from Cashew, and it cannot come in twice. The import reads Cashew's own data file or its CSV, matches the accounts it already has by name, lists the new ones, and puts every line on one review screen with its account, category, date and amount; nothing is written until Import is pressed. The screen separates what it matched, what needs a decision and what it left out, a category picked once applies to the whole selection, and a selection can be changed at once across category, account, direction, date and time, amount, description, note and currency - the same surface a single row gets. Transfers pair by Cashew's own link so the two halves stay one movement, and a Cashew balance edit arrives as a correction row of the shape the app writes for a hand edit, so it is in the account's history and deleting it is the undo. Every import is a batch with a fingerprint per row: the same file run twice offers to replace the batch already written or cancel, and never adds a second copy. The rows from build 131, written before batches existed, are recognised by account, date, amount and direction and adopted in place - no value touched, no row added - and removing a batch keeps any row edited since, clears its stamp and says how many it kept. The schema goes from 46 to 47, additively and nullable, with the two columns, the batches table and its index, and the table is in the backup. Fixed with it: the Position screen's Past band reloaded on how many rows the ledger held, so an amount edited in place, a split changed, a category renamed or rates arriving after the first paint left it on old figures while the Trends sheet was already right; it reloads on the rows themselves now. With it, four surfaces: More's nine tools are one short row each, icon and name and the one number that matters, two to a row at half the height, circles counting circles and plans counting open plans and Analysis naming its period; the instalment plans screen says what is left across every plan beside the month's figure and, on each card, what is left of what its plans started at and the month of the last payment, with a card that has nothing open showing no line; its title moves onto the block's axis, centred on the whole width instead of the space between the back arrow and the far edge; and the card page's top figure becomes the money he can still spend - the limit less the statement, the unbilled and what the running plans will still take, floored at zero - with the still-to-be-billed amount moved into the sentence under it, where it explains the figure instead of competing with the row that repeated it; the hub's own names shorten to fit its rows, and the Arabic UI stops borrowing the English code - the settings chip reads ج.م like the figures beside it, and the instalments remaining line drops the preposition that a nominative count cannot follow.

## 1.22.2.0.134 - One Door

The screens that each answered part of where the money stands are one screen, and the settings that were behind a gear are rows on the page you already open. A fourth tab, Position, sits between Transactions and More and opens on three bands: now, with safe to spend and the two lines that explain it, the shortfall when the plan goes under, net worth as a row and the reserve; next, with what is due in thirty days and its parts, the next five dues, the next three months and a month grid that starts on Saturday with a dot on every day something is due; past, with the period's spending and income, the change against the window before it, the biggest expense and the top six categories. The thirty-day total now says what it is made of - bills, instalments, loans and what he owes people, four parts that sum to the headline, with savings goals still outside it - and five sheets make the plain rows tappable: safe to spend's arithmetic, worth's composition with a door on every row and add-an-asset, the forward list, a month's projection and a day's lines. Every period figure opens the rows behind it: the transactions list takes an inclusive from and to, shows the period as a chip with a clear, counts it as one active filter, and the filter sheet gains a period row that also lands in the active strip and in reset-all. Trends moves into the Past band as a sheet - the same widget on the same engine, hosted rather than recomputed - so Analysis goes from four tabs to three, and Home's net-worth card, the net-worth history tile and the Accounts shortcut open Position with the Worth sheet already up. More becomes the one door to the settings rows: the gear, the "N tools" subtitle, the net-worth hero and the Settings card are gone, its four sections are one grid under Tools, and the settings body - four sections with the theme, language and currency chips on top - is drawn by More and nowhere else, with haptics moved into Display, currency and categories into Transactions, the display name into About and trash into Data beside the new backup and export rows and a count line, the dynamic-colour switch, the What's new row and the developer dialog cut, and the privacy row a line under About. Fixed with it: the Cashew import button was a hardcoded English label on a localised screen, and the band labels' letter-spacing pulled the Arabic word apart.

## 1.22.1.3.133 - Counted Once

Three defects he reported in one morning, and one thread through them: the app was adding up rows without asking whether a row was already part of another one, or whether two rows were the same payment. The duplicate warning compared the account, the amount, the direction and an elapsed two-day window and nothing else, so any two payments of the same size were called duplicates, and a payment made on a debit card was never caught at all because the entry form holds the card while the row stores the bank; it now compares the account the money leaves, the card it left on, the amount in its own currency, the direction, two calendar days and the words, and each row in the dialog carries the words, the category, the account when it is not the one being saved on, and the time. The account page's Money in / out chip matched nothing because a transfer carries sys_transfer rather than a deposit or a withdrawal category, and its transfer figure was a magnitude sum that counted both legs where a transfer onto a card that belongs to the account puts both legs on that account; the four chips are a partition now and one figure per transfer is summed by its group, and each day header carries what that day did to the account. A hand edit to a balance wrote a row that the account's own history never showed and never named, a reconcile wrote only a log, and the period line called a balance change income: an edit and a reconcile now write one row and name the transaction they wrote, deleting the correction is the undo, gold repricing writes none, and loans landing, savings contributions and corrections are their own figure, Balance changes, with the period net including it. The card page stops calling two figures by one name: what the issuer still allows is Credit available and what is left after the instalments is Available, on the card page, the cards header and the account pickers, a card that owes nothing says when the next statement is instead of counting down to a payment that does not exist, and the instalments tile names the month it shows.

## 1.22.1.2.132 - Glass

Every pop-up in the app comes up on the same glass: the page behind it blurs and dims instead of being replaced, and the sheet is a dark pane over it, black enough to read on with the page still faintly under it where a bright card sits behind. Twenty-one sheets that each painted their own block moved onto that one surface; three keep their own, because each is wrapped in a theme that paints an opaque box over the backdrop. Every sheet's action button takes the app's own accent in both languages instead of the theme's lavender primary, the preset and budget forms pin their button under the scroll instead of leaving it below the fold, and the account picker's group headers read in Arabic, with the letter-spacing that suits Latin capitals turned off where it would pull Arabic joins apart. Fixed with it: backups and exports carry the app's name instead of the fork's, the files already on the phone keep their old names and still restore, and the automatic backup's retention counts both names so none is stranded.

## 1.22.1.2.131 - One Figure

Every screen in this round answers one question and answers it once. The accounts row carries the balance as its figure with the month's movement under it, and says nothing when nothing moved. The account page answers the period: one net figure with the period before it beside it, income and spending on one line, the count on the list header and the four filters on one row, with the period control - still the shared one - sitting on the figure it changes. The card page answers what is owed: statement balance with its due date and its closeness beside it, available credit next to it, and statement date, unbilled and limit on one line. The add sheet asks what kind of account it is before anything else, and the set-aside switch only appears where it means something. The pencil and the pin left every row for the account page's top bar. Fixed with it: the card page's "see all" drew two solid blocks in both languages because its button style dropped the font family; the card page's reconcile row and dialog were hardcoded English and their sentence ran English words into Arabic figures; the English filter row was cut mid-word at the screen edge; and the add sheet's currency row printed the code twice with an English name on an Arabic sheet. The render tests now draw every frame of a set from one shared ledger, so two frames of the same round cannot disagree about a balance.

## 1.22.1.2.130 - Own Language

The first build since 1.22.0.0.124 that installs from the app itself, and it carries the debts and instalments round with it. The updater's download moved from the code cache, which the FileProvider has no root for, to the app's files directory, which it already declares, with the previous download cleared first and a guard test that reads the folder and the roots together. The update card draws its Markdown instead of printing it, scrolls a long body inside a bound, and shows no body at all on an Arabic screen for a build with no Arabic notes. The payment sheet's account row and help dialog read in the app's language. The territory is in full: the plans screen states its month once above the total, the calendar's forward card counts every plan and names the direction of each figure and takes the full width, the debt page reads in Arabic with its colour behind the amount, the loan page counts only payments that carried money and carries its action inside its empty state, the pay and skip sheets build their one summary line in one place, the zero-spend celebration no longer prints a box, and the haze behind every page fades out inside its own box at any width.

## 1.22.1.1.129 - Reachable

The in-app updater installs again. The APK landed in the app's code cache, which the FileProvider that hands it to Android's installer has no root for, so every install since the updater shipped failed with "Failed to find configured root that contains ..." and the phone stayed on 1.22.0.0.124 while four builds were published. It lands in the app's files directory, which the provider already declares, and a previous download is cleared before a new one starts; a guard test reads the download folder and the provider's declared roots and fails when the folder has no root behind it. The update card draws the Markdown subset the release bodies use instead of printing asterisks and backticks, and a body longer than the card scrolls inside a bound rather than running past the edge under the buttons; two render tests draw a body long enough to overflow, in both languages. This build also carries the debts and instalments round in full: the plans screen states its month once above the total, the calendar's forward card counts every plan including subscriptions with no end date and names the direction of each figure, the debt page reads in Arabic with its colour behind the amount, the loan page counts only payments that carried money and carries its action inside its empty state, the pay and skip sheets build their one summary line in one place, the zero-spend celebration no longer prints a box where an emoji should be, and the haze behind every page fades out inside its own box at any width.

## 1.22.1.0.128 - One Rule

A paid payment is one that carried money: the loan page counted every instalment in the schedule, so a plan with a skipped instalment read as further along than it was, and a test now pins the count with a skip between two real payments. A subscription with no end date contributed zero to the calendar's forward total because the walk over its dates gave up at the missing end, so every subscription was absent from the figure that card exists to answer; the walk no longer needs an end date. The debt page's two section headings were hardcoded English on an Arabic screen, the pay and skip sheets each built their own summary line (one printing a hardcoded "Varies", another 0.00, for the same variable-amount plan), and the zero-spend celebration carried an emoji the app's fonts cannot draw - the summary line is now built once, and the string carries no emoji. The haze behind every screen ended on a straight line wherever the screen was wide, because a radial gradient's zero point moves with the screen width; it is a vertical fade now, which reaches zero inside its own box at any width. The plans screen states the month once at the top above the total it belongs to, with the cards below as a breakdown of that month; the debt page's hero carries its colour behind the amount instead of filling the block; the calendar's forward card names the direction of each figure ("You owe people", not "Expected Repayments") and drops the "Due" its own title already said; the loan page's Log Payment button sits inside its empty state; and the lended and loans lists use the module's accent rather than the default purple.

## 1.22.0.3.127 - Nothing by Hand

A card's kind chip printed the stored type token whenever the switch behind it had no case for that kind, and it had none for a debit or a prepaid card - so an Arabic card read DEBIT in Latin letters while the app already carried خصم مباشر and مسبقة الدفع. Both kinds are named, and the debit card frame in the gate asserts the app's word in both languages. Both picker sheets now require the app's money formatter instead of falling back to a plain two-decimal number, which was the last way a figure could reach an Arabic screen in Western digits; the two callers that had been leaning on the fallback pass one. The intl date symbols are loaded once where the app starts and again inside the Workmanager isolate, because everything off the widget tree - the background worker, a notification, an export - formats dates with no localizations delegate and Arabic throws there; the date helper no longer loads data lazily. Two source guards join the count guard: the date symbols may only be loaded in the one file that owns them, and a file under lib/services must name the locale it formats a date in.

## 1.22.0.2.126 - One Set

A count is printed in the same numerals as everything else. Nineteen places wrote a number straight into a sentence - the ledger's selected count, a card's due-in-days line, the backup integrity count, lended's active records, wrapped's zero-spend days, the instalments header, a loan's paid payments, the export count, the changelog count, the import review's two counts, the bill's people count, the recurring skip and pay labels, and the instalment group headers - so on an Arabic screen they sat in Western digits beside Arabic-Indic figures. A guard test now fails the gate if a count reaches a sentence without the app's numeral handling. The Cards tab no longer reserves the floating button's lane outside its list, which had shortened the list by the button's height and left a dead band at the foot of the tab; the lane is reserved inside the list as the Accounts tab does, so the deck reaches the bottom edge and scrolls clear of the button. The render tests now set the language where the app reads it, so an Arabic frame is drawn with the numeral set a phone actually uses.

## 1.22.0.1.125 - One Figure

Every money figure in the app now draws through the same widget: the whole amount at the figure's own size, the fraction beside it smaller and dimmer, the currency with it. Eighty figures that still drew a plain string went through in this round - the ledger, the calendar, budgets, loans, lended and its person page, goals, the wishlist, certificates and their detail, net worth, insights, the outlook, the cards and their instalments, the sheets that ask for money, and the More screen's total. The widget keeps the colour of the line it sits on rather than forcing one, and takes an alignment for a figure that is the whole of a centred line. Two certificate heroes keep the shared treatment after a frame showed their tabular figures were not doing column work. Arabic dates on the certificates screens are spelled in Arabic - 1 مارس 2026, the day in front of the month - instead of a Latin month carried to the end of the line. The Cards tab is pinned by a test in both languages: room is the limit less what the card carries, a card over its limit reads zero, a card with no limit says what it carries, and the header pair is the sum of the faces.

## 1.19.14.1.115 - One Sheet

The category picker stops opening a second sheet on top of itself. Tapping a category now swaps the sheet's content in place: the subcategories appear where the categories were, with a way back to the full list, and the amount keypad does not follow you into the picker. Both modes, both languages. The fix that shipped in 1.19.14.0.114 are carried over unchanged in this build, including the date that stays on the sheet when it drags up into the dial, the account picker as a tree, the repeat mark that opens its rule and the darker ground under the rows.

## 1.19.15.0.116 - Small Print

The small fraction reaches more of the app, and Arabic gets it right. In Arabic the fraction keeps the figure's size and only dims, so ".٠٠" reads as two zeros rather than an ellipsis. The ledger rows, an account's balance and movement rows, the loan card's figures and the budget card's three figures now draw through the same amount widget. A tinted pill scales its label to fit instead of cutting it. The sweep is not finished: the accounts list and home overview still draw plain strings, and lended, calendar, goals, wishlist, debt detail and analysis totals are untouched.

## 1.19.16.0.117 - Own Name

The package name changes to `com.egyqirsh`, so this build installs beside the old one rather than over it: export from the old app, import into the new, uninstall the old. The updater also reads the package name of a downloaded build and refuses one that belongs to a different app, with a plain message instead of a silent second install. Published as a pre-release so the old app's update check is never offered a different app.

## 1.20.0.0.118 - What's Left

The engine tells the truth about what is left. Safe to spend is net of the bills already due rather than all of them, reserved cash stays out of the forecast, a category budget is charged only its own bills instead of other categories', a goal with no plan says so instead of drawing an empty figure, and a gam3ya circle shows beside net worth rather than inside it. The money model holds its links: a deleted entry takes its links with it, a deleted category moves its rows instead of orphaning them, the account-delete path clears what pointed at it, and a system category refuses deletion with a one-line reason; the Backup screen gains a Data integrity tile that runs the orphan census. The date and time sheet becomes two steps - the date with Next at the foot, then the time typed above the analog dial with Done at the foot, no spinners, the two bound both ways. The amount widget reaches the budget card, the ledger row, a balance, the loan figures, goals and lended, with the split fraction kept to the headline figure of a screen or a card rather than transaction rows and small items; a pill that does not fit shrinks instead of clipping; an account's entries sit in the ledger's card; and every Ember header clears the status bar. The card's money reads as the posted balance with the commitment beside it and no longer says all caught up while plans run. The update check reads the version from the asset name rather than the tag, and stays silent when there is no parseable asset.

## 1.21.0.0.119 - One Line

The account picker is rebuilt: the entry screen lists the accounts themselves, one line each, with an icon for what each account is drawn in the account's own colour instead of the dot, no instalment expansion under the selected row, and the transfer screen keeping the cards it had. The fee moves onto the amount card - the chip sits under the number, reading the fee when set and offering a quiet add when not - and opens its own sheet with the amount, the paying account and same-or-other; the Extra fee tile leaves the tile row, which carries Bill split alone. Every half-sheet rises through showGlassSheet so a field clears the keyboard, the date sheet's own inset goes with it, and a keyboard toggle sits beside Save without moving with the keypad. Fixed: a card under an account is named after that account, its kind and its last four digits with three literal asterisks, so a card no longer reads as a second copy of its bank - the two rows that both read NBE - and the accounts tree and the picker both use the rule.

## 1.21.1.0.120 - Every Line Holds

The money model holds its links. A category that still has entries is moved rather than orphaned - a subcategory now asks where its entries go, exactly as a parent does, and the provider refuses the delete as a second layer. Deleting a person clears the link on the bills that named them and leaves the line and the name standing. Four deletes run children before parents: a circle before its contributions, a plan before its history, a lend record before its payments, and an account's entries before those entries' bill shares; the dead shallow account delete is gone and the cascade is the only one. The census walks all 42 links instead of 38 and is read once at startup into the count the Backup tile shows, only above zero. Fixed: a bill that carried another person's share could not be deleted at all - the share lines go with the bill, and undo and Trash bring them back with it.

## 1.21.2.0.121 - Half Past

The fee moves under the amount in the shared transaction row, so a transaction reads the same on every screen and the fee is a quiet tab beneath the figure it belongs to. The date sheet's dial becomes one colour: the hand loses its circle, the active number loses the dark block inside its accent, and the number, ring and hand share one accent. The time gains a period - an AM/PM control beside it, صباحاً and مساءً in Arabic - with the sheet showing twelve hours and storing the twenty-four hour value, the ring and hand following it. The transfer form loses its description row and its "Transfer fee (optional)" row: the fee has its place on the amount card, so the form is the amount with its fee and date, From, and To.

## 1.21.3.0.122 - The Dot Tells

A dot and a word beside the version say where this build stands: on Home under the date, and beside the version number in Settings. Green and "Latest version" when this is the newest build, amber and "Update available" one build behind, red and "Outdated" two or more behind, compared by the build number at the end of each version rather than by a releases list that never holds the running build. The dot pulses while there is something to do about it and holds still when there is not. Tapping it asks the feed at once, past the six-hour window, and opens the update card when something newer exists; before this the app had only the automatic check and no way to ask. The six-hour window now starts when the feed answers instead of when the app asks, so a check that failed no longer buys six hours of silence.

## 1.22.0.0.124 - Whole Ledger

The round that made the books whole. **New:** a Cashew export imports through Backup - the file is read into a draft, the review screen shows what matched, what needs a call and what is left out, and nothing is written until every line has a category; a version dot on Home and in Settings says whether this build is the newest, one behind or out of date, and its tap checks at once; and a manual balance edit now posts a balance correction - a withdrawal or a deposit, never income or expense, moving that account and nothing else, out of spending, budgets and Analysis, read-only, and reversing the balance when it is deleted. **Changed:** the account picker is a tree and the money model's links read as one story; the fee sits under the amount in the shared row, transfers included; the time is the system picker, themed, with any minute reachable; and the entry screen lost its Description row. **Fixed:** the note sheet lifts once instead of twice and no longer jumps; a failed update check no longer buys six hours of silence; the date sheet is two steps instead of three; and Arabic figures read as one left-to-right run, so the sign stays in front of the number and the currency stays on the same side.

## Release map

```mermaid
timeline
    title Personal build releases (new numbering)
    section Foundations
        1.0.1 Groundwork : data layer for splits, fees and periods
        1.1 Rebuild : Add Transaction, navigation, Home and Insights rebuilt
        1.1.1 Balance Box : balance layout, Fawry+ under Fawry
    section Everyday money
        1.2 Cashew : category tree, card deck, bundled fonts, payout log
        1.2.1 Bubbles : draggable Home bubbles, instalment fee, filter strip
        1.3 New Look : shared account picker, BNPL face, tappable categories
        1.4 Money in Motion : plain confirmations, transfer hint
        1.5 Folders : debt folders
        1.6 Commitments : reconcile cards, instalment commitments
        1.7 Trash : restore and auto-delete
    section Polish and control
        1.8 Icons : icon browser, smart Auto icon, no-transaction repayments
        1.8.1 Filters : pinned Apply, multi-account, Gam3ya chip
        1.9 Interest : loan interest as expense, one add button
        1.10 Dashboard : customisable Home
        1.10.1 Parent Link : saved Fawry parent link
        1.10.1.0.1 Dip : press feedback
        1.10.2 Glide : transitions and list motion
        1.10.2.0.1 Settle : sheets, detail screens, empty states
    section Fix rounds
        1.10.5 Linked : account totals, transfer fees, Lent card, net worth, card deck, forecast
        1.10.7 Tajawal : Arabic typeface everywhere, two debt payment paths, one version on What's new
        1.10.22 One day, one version : analysis, accounts, cards, calendar, settings, recurring, budgets, goals, home, the engine sweep, and the four fixes from 20:14
```

## Version history

Oldest first, the way the app grew. The build number after the `+` is the
strictly increasing number Android uses to install one build over another, so
it is the true order even where a calendar date is missing.

**Dates.** Builds 72-81 are dated from their own commits and from the
releases this repo published. For builds 30-71 this repo carries no tags and
no dated release notes, so the calendar date is not recoverable from it and
the table says so rather than guessing; their order is by build number, which
is exact. Versions before 1.0.1 are the upstream Expensy releases by the
original author and keep their own numbers.

**One entry per day.** Everything that shipped on the same day is one entry
carrying that day's last version number, with the builds that made it up named
inside it. The early builds have no recorded date in this repository, so they
sit in one group at the end rather than being given a day. The sections below
carry the detail of each build.

| Version | Name | Build | Date | What changed |
|---|---|---|---|---|
| **1.1.0.0.30** | **Keel** | **+30** | **2026-05-05** | Data layer for splits, fees and periods |
| **1.2.0.0.31** | **Molting** | **+31** | **2026-10-03** | Draggable Home bubbles, instalment fee field, Transactions filter strip Inside the same build: 1.1 Rebuild, 1.1.1 Balance Box, 1.2 Cashew. |
| **1.10.4.0.48** | **Current** | **+48** | **2026-12-01** | A transfer shows as one row (source to destination, fee badge), long calculator expressions stay on one line and scroll, debts and loans keep a time, debt rows use coloured chips Inside the same build: 1.10 Dashboard, 1.10.2 Glide. Inside the same build: 1.10 Dashboard, 1.10.1 Parent Link, 1.10.1.0.1 Dip, 1.10.2 Glide, 1.10.2.0.1 Settle, 1.10.2.1 Ledger Check, 1.10.3 Tidy Transfers, 1.10.3.1 Tidy Rows. |
| **1.10.4.1.49** | **Detox** | **+49** | **2026-12-02** | Full audit pass (35 findings): goals count in net worth, goal moves use live rates, Gam3ya flows out of income and expense, lent-money deletes reverse exactly (schema 38), reconcile preview covers loans, savings and lending, budget header in monthly equivalents, rates fetched only when needed, transfers and fees save atomically, older backups fill missing columns safely |
| **1.12.0.0.75** | **Qalam** | **+75** | **2026-12-18** | The whole of 18 December in one build: Analysis as one screen, budgets and goals and circles and plans with their own pages, recurring and the calendar actionable, Arabic throughout, the net worth card and every other figure naming its window and its scope, exclusions honoured everywhere, count-ups starting from the value they had, and the four fixes he reported at 20:14 Inside the same build: 1.10.5 Linked, 1.10.7 Tajawal. |
| **1.14.0.0.77** | **Chorus** | **+77** | **2026-12-19** | The Accounts section on Home as one owned total split into spendable now and set aside, a per-account set-aside flag with savings on by default, and an eye that leaves an account out of every figure and keeps it one tap from coming back Inside the same build: 1.10.23 Edit together. |
| **1.17.0.0.83** | **Mother Tongue** | **+83** | **2026-12-20** | Every figure the app shows now goes through one layer that writes it the way the app's language does: Arabic-Indic digits with the Arabic decimal and thousands marks in Arabic, Latin digits everywhere else. Dates are spelled in Arabic as one phrase, and identifiers stay Latin Inside the same build: 1.10.25 Two names, 1.10.26 One column, 1.10.27 Ember entry, 1.10.28 Solid ember, 1.11.0 Ember. |
| Trellis | not dated | +32 to +39 | between 3 October and 1 December | The builds between Molting and Current. The repository has no record of the day each shipped, so they are listed together by build number: 1.3 New Look (+32), 1.4 Money in Motion (+33), 1.5 Folders (+34), 1.6 Commitments (+35), 1.7 Trash (+36), 1.8 Icons (+37), 1.8.1 Filters (+38), 1.9 Interest (+39). |

Releases before 1.0.1 are the original Expensy releases by the upstream author and keep their own numbers (see the history at the bottom).

---

## [1.19.14.0.114] Hearth

- The date and time sheet is a floating card that drags. At rest the time is digital, with the arrows kept and both the hour and the minute typed into; dragging the header up grows it into an analog dial with two hands that can be dragged, and the value stays in step above them. One drag down brings it back to rest, a second closes it.
- The dial's quarters are numbered, and the numbers follow the app's language: 12 3 6 9 in English, ١٢ ٣ ٦ ٩ in Arabic.
- The repeat mark on an edited entry opens its rule again: how often, when, and when it ends, all readable and changeable there, and saving changes that rule or stops it.
- The ground under the transaction rows is darker, so the category chips stand on it instead of sitting in the same wash as the rows.

## [1.19.14.0.113] Hearth

- An in-app updater: the app checks its own GitHub release, marks the home header when a newer build exists, and opens a card with the version, the notes and one Update button.
- The APK downloads inside the app with progress, is checked against the release's size and digest, and is handed to Android's package installer through a FileProvider.
- The permission Android wants before the first install is explained in the card, with the one system screen that grants it.
- The whole feature sits behind `kSelfUpdaterEnabled`, off for builds that must not carry it.

## [1.19.13.0.112] Hearth

- The Cards tab hero reads two figures: owed across the cards that count, and available on them.
- The line under them counts those cards and names the ones left out of the totals.
- A credit card's face carries limit, used, available and the due day with its amount; a debit or prepaid card carries its balance alone.
- The deck's front card is taller, so its last row is no longer clipped at the fold.
- A pay later card's face writes its name the right way round in an Arabic frame; the Latin name used to print reversed.
- A deck holding no credit cards reads its balance instead of two zeros.

## [1.19.12.0.111] Hearth

- Settings > Changelog groups by release instead of by build: one card per release name, printed under the newest version in that release, holding the union of what its builds did.
- A build in the middle of a release no longer gets a card of its own.
- A line a later release restates stays under the release where it first landed, so no item prints twice.

## [1.19.11.0.110] Hearth

- A future-dated entry leaves the ledger. Two quiet lines under the filters carry what is due within two days and what is coming after that, with counts.
- The coming popup groups by date; each date shows its total, the first entry's name and a count of the rest, and opens that day's entries.
- Pay and Deposit leave the list entirely. Pending amounts draw muted, and the action sits in the entry card with Edit, Duplicate and Delete.
- The entry form drops the Repeat and Withdraw rows and keeps the Description row, which this build restores. Repeat becomes an icon in the amount card opening its settings, Extra fee and Bill split become two squares, and a gold Summary box reads the entry back.
- Any split collapses to one chip carrying a gradient of its parts' colours.
- Every popup is a floating card at its content's height, lifted by dragging the header and closed by dragging past the bottom; the bill sheet and the category sheet take the same shape.
- Arabic numeric strings are isolated left to right, so the sign, the separators and the currency read in one direction.

## [1.19.10.0.109] Hearth

- Every chip under the entry form is gone. Bill split, Repeat and Withdraw are rows in the details card, each always present and showing "On" when it is on. The Upcoming switch is removed: a future date is what makes an entry upcoming.
- The bill moved into a sheet of its own, reached from its row: people, their parts, paid or owed, the account a paid part went into, and your share; it opens with what the entry already has.
- The bottom of the form is a single review box, read only: account, category or split, amount, date, bill and flags.
- Picking one category out of a split clears the split, so the sheet carries the way out.
- The category sheet carries Multiple and Pick 1 at the top, with Done and a quiet left-to-allocate line; the parents are a two-column grid, a parent opens its subcategories on their own screen, and each choice takes its amount in a small popup.
- The account sheet carries the same modes, and its accounts are grouped by kind with quiet headers, ordered by name inside each group.
- Focus is one treatment app-wide: the caret and selection are the accent and a field takes an accent underline while it holds the keyboard.

## [1.19.9.0.108] Hearth

- A split is built and finished inside the picker sheet: the same sheet turns into the split, with an amount against each category or account, what is left to allocate at the bottom, and one button to finish. Nothing closes and no other screen opens.
- A line set back to zero stops counting and is dropped from the saved split.
- The editable split block on the form is gone: a split reads there as one small line (what it is, each line's amount, the total, and "+3" when there are more), and the work happens in the sheet he opens from the Category or Account row.
- The date row opens one sheet with the calendar, the hour, the minute and AM/PM, instead of a calendar followed by a second dialog.
- The balanced strip on a split reads "Balanced" once, beside the total.

## [1.19.8.0.107] Hearth

- An existing entry shows the same controls a new one does: Split, Split accounts and Bill split, so a saved bill can take a split without being re-entered. Upcoming and Repeat stay on new entries.
- The split control lives inside the category picker and the account picker, under the sheet title, instead of only as a chip under the form.
- Every pop-up in the edit flow draws the frosted glass surface and blurs the form behind it.

## [1.19.7.0.106] Hearth

- A tap opens a detail card instead of the editor: name, amount, account, category, date, and the note or fee when there is one, with Edit at the top of the card. The form opens only from Edit.
- A bill's people read on the card as their own section, with their parts and his share.
- Splits, transfers and certificates are unchanged and keep their own sheets.

## [1.19.6.0.105] Hearth

- A bill carries the people who were in it: one line per person, with their part either already paid into an account or still owed to him as a debt against them, due date optional and open by default. The bill stays one expense for its full amount, so the paying account is right and the same money is never counted twice.
- Your share - the bill less everyone else's part - is shown on the form.
- A bill opened again lists its lines; saving replaces them, reversing what the old lines wrote before writing the new ones.
- The inflow and the receivable are folded into the bill's row rather than drawn beside it, the way a transfer carries its fee. The day counts the way he spent it, and the records underneath are unchanged.
- Arabic: the receivable reads قرض لمهند with a قرض chip, and the inflow's category reads نصيب في فاتورة.

## [1.19.5.0.104] Hearth

- Theming is the person's own: Settings > Theming holds a colour for the page, the cards and panels and the pop-up sheets, and one for each screen keyed by route - Home, Transactions, More, Settings, Accounts, Add transaction, Certificates and Gam3ya. A screen with no colour of its own follows the page colour.
- Blend and fade are two sliders under the list: blend decides how far the colour mixes into the surface, fade keeps the surface showing through it so the figures stay readable. Reset returns the app to its own palette.
- Settings and More follow the app's light or dark surface rather than the Ember ground, so a colour picked there tints the page behind the cards; the cards follow the panel colour.
- Same card: these lines join the night's card rather than opening a new one, so the history still shows one Hearth entry for 20-21 December.

## [1.19.4.0.103] Hearth

- The in-app history groups a night's work into one card: 1.19.1.0.99 through 1.19.4.0.103 ship as one entry under 1.19.4.0.103, named Hearth, instead of one card per build. The Changelog screen draws the grouped history, not the raw list.
- The transactions ground follows the filter chip: neutral warm on All, mint on Income, the expense red on Expenses, the transfer indigo on Transfers, blended over 280 ms. The ground stays dark and the figures keep their own meaning colours; the lift behind the cards and the page's add button carry the hue.

## [1.19.3.0.102] Glass

- The transactions page stands on the Ember ground: EmberPage's own black with its warm lift, instead of the flat black the restored file painted over it. The day cards now read as raised on the page. Nothing else on the screen changed.

## [1.19.3.0.101] Glass

- Every pop-up is one surface on frosted glass: the ledger's sheets, the transfer and certificate dialogs and the filters blur the page behind them and share one radius.
- The advanced filters are rebuilt: kind of entry first, then where the money moved, the amount range and debts. An active-filter strip names what is on and takes a filter off in one tap; Reset clears everything; Apply carries the running count.
- The ledger keeps its rows: the chips, the day headers with their net and the row anatomy are unchanged from 1.19.2, with only the skin and the named fixes touched.
- Arabic: the fee tag on a transfer row is localised, and a certificate row no longer begins with the English "Certificate Principal:" prefix.
- The Syrian pound (SYP, ل.س) is a selectable currency, named الليرة السورية in Arabic and Syrian Pound in English.

## [1.19.2.0.100] Ember

- Rebuilt the transactions ledger in Ember: one card per day carrying the date
  on a badge, the day's count and its net, and rows that name the category, the
  account, the time and the figure. Search, the type pills, the selection bar
  and the empty state follow the same language.
- Rebuilt the surfaces the ledger opens: the split breakdown, the transfer and
  certificate dialogs, and the advanced filters, whose section titles were
  English on an Arabic screen.
- One long English date form throughout (`Saturday, 19 December 2026`); Arabic
  day counts use the Arabic plural forms; a settled debt's figure is struck
  through, and its row always says settled, due or unsettled.

## [1.19.1.0.99] Ember

- Rebuilt Home, accounts, cards, certificates and gam3ya in Ember, with pinned save bars on their add and edit forms.
- Added the Owed filter and overdue counts on circle cards; added edit and delete actions to the circle detail header.
- The circle form computes the read-only total from contribution and cycle count, and displays dates in the app's language.
- Exposed the net-worth calculation on Home and fixed Arabic percent direction in the shared formatter. Kept the Add button clear of the card payment button and circle controls.

## [1.19.0.4.98] Ember

The seeded categories in Arabic, and the qaf for the launcher.

**Fixed**
- **Seeded category names fell through to English.** `localizeCategoryName`
  matched the pre-Cashew ids (`bills`, `food_exp`, `shopping`...) while every
  install holds the Cashew ids (`cw_bills`, `cw_food`, `cw_shopping`) with an
  empty `name_ar`, so an Arabic screen showed English for all of them and for
  the system rows (`sys_deposit`, `sys_withdraw`, `sys_loan_instalment`,
  `sys_gam3ya_contribution`, ...). The seed now carries an Arabic name -
  `kCashewCategories` (54) and a new shared `kSystemCategories` (9), which the
  seeding also inserts from so the two cannot drift - and the lookup is keyed on
  the id. A row whose stored name still equals the seed's English reads the
  seed's Arabic; a row renamed by the user keeps the name he typed. No row is
  written and there is no migration: `test/seeded_category_names_test.dart`
  asserts every seed reads Arabic, that English is unchanged, and that a rename
  survives.

**New**
- **Launcher icon: the qaf** in Tajawal Bold, coral on `#0B0B0D`. Legacy,
  round, adaptive foreground and the themed silhouette all come from one glyph
  layer, so the shapes cannot drift apart.

## [1.19.0.3.97] Ember

The icon, the recurring chip, and the field that spaced its digits.

**New**
- **Launcher icon.** A stack of coins in Ember coral on the near-black ground,
  drawn at 4x and downsampled, inside the adaptive icon's safe zone. The
  adaptive background colour moves from white to `#0B0B0D`, the legacy and
  round icons are the same art, and the themed-icon silhouette is the stack.

**Fixed**
- **`" (recurring)"` leaves the stored description.** Three paths wrote it -
  `app_provider.dart` for a processed plan and for a history entry marked paid,
  `recurring_payment_processor.dart` for an auto-pay occurrence - and
  `_findRecurringTx` matched on that string. Schema 43 adds
  `transactions.recurring_id`; the writes set the plan and store the plan's own
  name, the lookup matches the column, and the Transactions instalment filter
  matches the plan id instead of rebuilding the string. A row with a plan draws
  a coral `RecurringTab`; `test/upgrade_v43_test.dart` proves a schema-42 file
  upgrades: the suffix goes, a deleted plan's payment keeps its text minus the
  suffix and gets no plan, and a description that merely mentions the words is
  untouched.
- **The Last 4 digits field** no longer letter-spaces its digits, so it reads
  as one number like the preview above it.

## [1.19.0.2.96] Ember

The three the renders still showed after 1.19.0.1.95.

**Fixed**
- **Hindi and Bengali rows** carried `Devanagari`/`Bengali` script names, which
  the bundled fonts cannot draw, so both printed as empty boxes. Every row now
  uses a name the shipped fonts carry.
- **The first account page** overflowed under the fixed Continue bar - English
  hid the second line of Exclude from Total Balance and Arabic pushed the colour
  row below it. The title, gaps and pill padding are tighter, the pills are
  compact, and the whole form plus Skip for now clears the button in both
  languages.
- **`EmberPill` ignored its icon in compact mode** and always drew a plus, so the
  account type pills read `+ Bank`. A compact pill keeps the icon it is given;
  the plus is only for an add pill with no icon.

**Improved**
- **The colour row** moved to the bottom of the form on the account page (after
  Exclude from Total Balance) and below the fields on the card page, and the
  debit card promise sits directly under the account type pills.

## [1.19.0.1.95] Ember

The entry flow, after the first look at its renders.

**Fixed**
- **Quiet actions drew in the platform font.** `TextButton.styleFrom(textStyle:)`
  replaces the ambient style, so Skip for now and Maybe Later landed on a family
  the app does not ship and rendered as solid blocks. Both are plain `Text`
  inside an `InkWell` on the Ember ground now.
- **Chinese and Japanese named in Latin.** The bundled fonts carry Latin,
  Arabic, Devanagari, Bengali and Cyrillic; `中文` and `日本語` were empty boxes.
- **Welcome printed its description twice** - the second copy under Start Fresh
  is removed.
- **`onboarding_thisWillBeUsedAcross` in `app_en.arb` carried `\\n`**, a literal
  escape, so English printed the characters. It is a real newline now.
- **Account type pills** are a `Wrap`; the fourth was clipped at the edge.
- **The colour row** moved above the currency and balance fields on the account
  page and directly under the preview on the card page, so the fold never
  slices it.

**Improved**
- **The debit card preview's corner pill** carries the bank name rather than the
  card's own name, which already sits under it.
- **The masked number** is one left-to-right string, so the last four are not
  spaced apart into `12 34` in Arabic.

## [1.19.0.0.94] Ember

Stage one of the Ember rebuild: the entry flow.

**New**
- **All seven onboarding pages in the Ember language.** `_PageLanguage`,
  `_PageWelcome`, `_PageName`, `_PageCurrency`, `_PageAccount`,
  `_PageDebitCard` and `_PageNotification` rebuilt on `EmberPage`,
  `EmberGroup`, `EmberRow`, `EmberPill`, `EmberSaveButton` and the new
  `EmberField`.
- **`EmberField`** in the theme: label above, the field on the surface, and one
  line under it that is the error when there is one and the helper when there
  is not, so nothing below moves.
- **`_EmberStepBar` and `_EmberBackButton`**: the seven steps as one thin bar,
  and a quiet square back beside Continue.

**Improved**
- **The debit card preview** is drawn as an Ember card - near-black surface,
  warm edge, the chosen colour in the radial haze - rather than a coloured
  gradient card from the old design.
- **The welcome restore block** is one `EmberGroup` of three rows instead of
  three separate buttons, and the error is an Ember-tinted row.
- **The old `_FintechPrimaryButton`, `_FintechSecondaryButton` and
  `_fintechHeroIcon`** are gone: nothing in the file used them any more.

**Also in this build**
- `test/onboarding_render_test.dart` draws all seven pages in both languages,
  fourteen renders, so a change in the entry flow is visible before it ships.

## [1.18.0.2.93] Index

The Arabic screen mirrors the whole layout, not only its text.

**Fixed**
- **Physical insets became directional.** `EdgeInsets.fromLTRB` with unequal
  sides became `EdgeInsetsDirectional.fromSTEB`, `EdgeInsets.only(left/right)`
  became `EdgeInsetsDirectional.only(start/end)`, single-sided `Positioned`
  became `PositionedDirectional`, and content alignments became
  `AlignmentDirectional`. 53 sites over 39 files. Diagonal light sweeps stay
  physical and carry a comment saying why.
- **Accent colour names in Arabic.** `kSeedLabelsAr` alongside `kSeedLabels`,
  chosen by the locale in the settings accent row.
- **A gradient direction regression caught before shipping.** The comment added
  above each light sweep initially swallowed the `begin:`/`end:` lines in
  thirteen places, so those gradients fell back to their defaults and the sweep
  flipped. Found by diffing renders against the previous build's; repaired and
  re-diffed to zero difference in English.

**Also in this build**
- `test/settings_screen_render_test.dart` draws the settings screen in both
  languages, top and scrolled.

## [1.18.0.1.92] Index

One Add on the recurring screen.

**Improved**
- **The top-bar Add is removed.** The floating Add at the bottom stays as it
  was; the duplicate icon button in the header, added with 1.18.0.0.91, is
  gone, so the screen has a single way to add a recurring payment. No other
  change to the screen, and the pickers are untouched.

## [1.18.0.0.91] Index

Both pickers are one sheet, and the recurring form reads straight.

**New**
- **One shared picker sheet.** `EmberPickerFrame` holds the handle, the title,
  the search field and the body; `showEmberAccountSheet` and
  `showCategoryGridSheet` are both built on it, so account and category
  selection behave and look the same. Account rows: colour dot, name, balance.
  Category rows: colour and icon. The selected row gets the accent border and
  a check.
- **Search from eight rows up.** The frame shows a search field once the list
  reaches eight items and passes the query to the body. The category picker
  filters parents and their children by it.
- **Subcategories nested behind their parent.** A parent with children expands
  in place and the children sit indented underneath in the parent's colour,
  with their bare names - the indentation says whose they are.

**Improved**
- **Recurring form.** Add moved to the top bar, the duplicated amount label is
  one line, the transfer icon is off the subscription name field, and the card
  shows the next due date rather than the first.

## [1.17.3.3.90] Mother Tongue

A recurring payment dated with a time of day no longer slips a month.

**Fixed**
- **Day-precision comparison in the schedule.** The occurrence walk compared a
  day-precision cursor against a stored timestamp, so a start of 22 Dec 12:19
  read as after 22 Dec: the payment vanished from its own month and returned a
  period late. Start and end dates are compared as days now, and a bill that
  starts next month appears from its first due date and not before.

## [1.17.3.2.89] Mother Tongue

The Outlook bar measures the money in hand against the bills before payday.

**Fixed**
- **The bar is about today.** It filled with the whole forecast's commitments,
  which said nothing about the next two weeks. It now shows the share of the
  cash in hand already claimed before payday, and the line under it carries
  both figures and the payday date.
- **The colour follows the number**: calm under 60%, a warning from 60%, the
  danger colour from 85%.

## [1.17.3.1.88] Mother Tongue

The last Latin tokens inside Arabic: the bare EGP above the accounts total, the
account kind labels, and the Outlook subtitle.

**Fixed**
- **The accounts card in Arabic.** A bare EGP sat above the total and the kind
  under each account name read BANK or CASH. Both are app-owned words, both are
  Arabic now.
- **The Outlook subtitle** reads آخر ١٢ شهر الجايين; the tatweel in الـ closed
  the gap however much whitespace the string carried, so the wording changed.

## [1.17.3.0.87] Mother Tongue

Arabic reads as Arabic: no Latin token inside an Arabic sentence, the figures on
the reading edge, and the app calling itself by its own name.

**Improved**
- **The currency in the language.** ج.م replaces EGP everywhere Arabic printed
  the code, including the four places on the accounts card that wrote it
  directly. A currency with no Arabic name keeps its letters.
- **Arabic-Indic digits inside Arabic sentences**, for the sixteen Latin numbers
  that were left in Arabic strings, and a minus that stays with its figure.
- **قرش, not Expensy**, in the strings that still carried the old name,
  including the settings path that pointed at an app name that no longer exists.
- **Figures on the reading edge**, with directional insets for the clock icon,
  and the الـ spacing fixed where a number ran into the article.

**Also in this build**
- A render test draws twelve screens in both languages as the gate's repeatable
  visual check.

## [1.17.2.0.86] Mother Tongue

The app carries its own name now, and a circle with no turn month stops being
counted as a payout of zero.

**New**
- **The app is called Qirsh.** Qirsh in English and قرش in Arabic, as the
  launcher label and as the name inside the app. The package, the signing key
  and the existing APKs are unchanged.

**Fixed**
- **An unset circle is left out of the forecast.** A circle with no turn month
  had its payout counted as zero while its instalments still counted as
  spending, so the shortfall carried the whole pot as if it never came back.
  The circle now contributes nothing, and the Outlook card names the circles it
  left out and says why, in one line, without asking him to configure anything.
  When every circle is left out, the card says no circle is counted.

## [1.17.1.1.85] Mother Tongue

The keyboard and the fee follow the app: the keys read in the app's numerals,
and a fee stranded by an older build finds its way back to its transfer.

**New**
- **The keypad reads in the app's numerals.** The amount keys, the picker keys
  and the decimal key draw the numeral set of the language the app is in, while
  what they type stays the character the field parses. Arabic keys, Latin
  values: a field is still a number, never a word.
- **A stranded fee is put back.** Older builds could leave a transfer's fee
  behind as a row of its own. On load, every fee whose transfer still exists is
  re-attached to it, on the transfer's day; the ones whose transfer is gone are
  counted and reported, never guessed at or deleted.
- **A transfer can be edited for what it is.** The bulk edit sheet now carries
  the amount a transfer moved and the fee it carried, with the account that fee
  came out of. Both legs take the same amount, so the pair cannot drift apart,
  and a transfer that carried no fee offers no fee field rather than inventing
  one.

**Changed**
- **A fee belongs to its transfer.** The fee row is edited only through the
  transfer it was charged on, so a bulk pass over several rows can no longer
  leave a fee on a day of its own.

Fixtures that hold it: `test/transfer_fee_moves_test.dart`,
`test/bulk_edit_fee_test.dart`, `test/numerals_render_test.dart`.

## [1.17.0.0.83] Numerals

Every number the app writes now goes through one layer, and the numeral set is
chosen once by the language the app is drawing in.

**New**
- **One place decides how a number is written.** `lib/utils/numerals.dart` owns
  the numeral set: Arabic-Indic digits (٠١٢٣٤٥٦٧٨٩) with the Arabic decimal and
  thousands marks (٫ and ٬) in Arabic, Latin digits with a dot and a comma in
  every other language. Amounts, counts, decimals, percentages and signed
  figures all come from it.
- **Dates are written the way the language writes them.** `AppDate` is a
  `DateFormat` whose output spells the month in Arabic and marks the day ص or م
  when the app is in Arabic, with the year in full, so an Arabic date is one
  phrase rather than a mixed-direction string.
- **A signed figure is one run.** A minus is composed with its digits inside a
  left-to-right isolate, so it stays in front of the number instead of drifting
  to the far end of an Arabic line.

**Changed**
- **`formatAmount`** keeps its signature and now formats through the layer, so
  every screen that prints money followed in one change.
- **Noto Sans Arabic**, already bundled, is registered as a family and added to
  the font fallback chain: Tajawal carries the Arabic-Indic digits but not the
  Arabic separators, so without it a figure loses its decimal mark.
- **A record saved without a time** no longer prints 12:00 in the ledger row; it
  shows the day alone, which is what the rest of the app already did.
- **Numbers inside translated strings** now carry a pre-formatted string, so a
  message can no longer print Latin digits in an Arabic sentence.

**Unchanged by design**
- An account or card number, and anything typed into a field, stays Latin in
  every language: those are read back and re-typed, not counted. The date keys
  the ledger groups by stay Latin too.

Fixtures that hold it: `test/numerals_render_test.dart`,
`test/entry_flow_render_test.dart`, `test/accounts_overview_render_test.dart`.

## [1.16.2.0.82] Ember

One build for everything done on 19 and 20 December. The work below shipped as
1.10.23 through 1.10.28 while it was being made; this is the same code in one
place under the numbering that now says how big a change is.

**New**
- **The entry flow in Ember.** Three type pills, one amount card that holds the
  category, the figure and the day, and the rest of the form as rows that open
  their own picker or sheet. Splits are pills and split cards, the keypad sits
  on a frosted tray, and Save is one deep solid button in the direction's
  colour: ember for money out, mint for money in, indigo for a transfer.
- **A debt payment that reads like a receipt.** Amount at full size, who it is
  for, a line that says whether it settles the record, then Into, Date, Time and
  Note, and one mint Save.
- **The Accounts section on Home as one owned total.** Spendable now and set
  aside, every account as a full-width row with an eye that leaves it out of
  every figure, a LEFT OUT group that states what it removed, and one true
  column of figures with the currency in a fixed suffix slot.
- **A category can carry an Arabic name** beside its English one, shown by
  interface language with a fallback so nothing ever shows blank.
- **Editing several things at once** from one sheet, with a time to go with a
  new date, and a sheet that says what the selection holds and what each change
  reaches.

**Changed**
- **The Arabic entry screen writes the date and time as one phrase**, so a
  mirrored layout cannot reorder them.
- **The palette carries the meaning:** ember for money out, mint for money in,
  indigo for a transfer, and every Save button a deep solid rather than a
  gradient.

Fixtures that hold it: `test/entry_flow_render_test.dart`,
`test/accounts_overview_render_test.dart`, `test/category_editor_render_test.dart`.

## [1.16.1.0.81] Solid ember

Four corrections to the entry flow, all visible in its first minute.

**Changed**
- **`EmberSaveButton`** takes a `color` and a `labelColor` instead of a gradient: `Ember.saveExpense`, `Ember.saveIncome`, `Ember.saveTransfer`, with `Ember.saveText` on the light two. Both call sites (the entry screen and the debt payment sheet) pass the direction's colour.
- **`Ember.transfer` / `Ember.transferSoft`** join the palette, and `AddTransactionScreen` picks its accent from the direction: transfer indigo, income mint, expense ember. The page glow and the transfer pill follow the same rule.
- **`emberDateTime` / `emberDateTimeShort`** in `ember.dart` write a day and a time as one phrase. Arabic spells the month and the ص/م marker itself and keeps the app's Latin digits; the short form uses figures for day and month so the row fits.
- **`EmberRow`** gives its label the full width when it has no value, so optional-field labels are no longer truncated.

Fixtures that hold it: `test/entry_flow_render_test.dart`.

## [1.16.0.0.80] Ember entry

The entry flow is the first screen to be drawn in Ember rather than repainted: the amount leads, the rest of the form is a handful of rows, and the keypad and the Save button belong to the same hand.

**New**
- **`lib/theme/ember.dart`**: the palette and the parts a screen needs to be Ember (page with its haze, header, segmented pills, hero card, row group, row, pill, gradient save, frosted tray), plus the text and account sheets the entry flow opens. No screen gets Ember by turning a theme on; each stage brings its own screens over.
- **The debt payment sheet** (`_openPaymentDialog` in `lended_person_screen.dart`) is a bottom sheet now: amount at full size, who and what, a settle line, Into / Date / Time / Note rows, the two payment paths as pills, one Save in the direction's colour.

**Changed**
- **`AddTransactionScreen.build`** was rewritten around the hero card and a row group. The type switch is three pills, every field is a row that opens its picker or a sheet, the split and account-split editors are Ember cards, and the keypad sits on a frosted tray above one gradient button.
- **`AppNumericKeypad`** takes an `ember` flag that changes the keys' look only; every key behaves exactly as before.
- **`ExpressionAmountField`** takes `textStyle` and `textAlign` so the hero can set the amount in its own scale.
- **`issues_32_33_and_ui_fixes_test.dart` and `merged_transfer_and_home_actions_test.dart`** were rewritten where they asserted the old form (the account picker is a sheet now, the description is a row that opens a sheet, the save button is not a `FilledButton`).

Fixtures that hold it: `test/entry_flow_render_test.dart` (expense, income, transfer, split, debt payment, Arabic).

## [1.15.1.0.79] One column

The accounts section reads as a ledger now: one column of figures with the currency in the same place on every row and the eye outside it, and no second header repeating what the summary block above already says.

**Changed**
- **`_AccountRow` pins its trailing group.** A flexible name and a `Spacer` were sharing the slack, so the amount column started at a different place on every row; the name and its badge now sit in one expanded block, and the amount, the currency slot and the eye slot are fixed.
- **`_TierCard` lost its title and total.** The spendable tier starts straight at the rows; the set-aside tier carries a quiet caption instead of a repeated figure.
- **The category editor's Arabic helper line** says what it needs in five words, so it no longer truncates.

Fixtures that hold it: `test/accounts_overview_test.dart`, `test/accounts_overview_render_test.dart`.

## [1.15.0.0.78] Two names

A category now carries its English name and, if he wants one, an Arabic name. English is the primary; the Arabic field is optional and may be empty. The app shows the name for the language it is in and falls back to the other when that field is empty, so a category never shows blank.

**New**
- **`AppCategory.nameAr`** with a `name_ar` column (schema 42, additive and guarded), the field in the category editor, and `AppProvider.categoryNameForLocale` applying the rule in both directions; `localizeCategoryName` now ends there instead of returning the English name.

**Changed**
- **The accounts section on Home.** The list clears the floating + button, the tier total shares a right edge with the row figures, and a LEFT OUT group states the amount it removed from its tier.

Fixtures that hold it: `test/category_names_test.dart`, `test/accounts_overview_test.dart`.

## [1.14.0.0.77] Owned

The Accounts section on Home answers one question first: what do you own. One figure, split into the money he can spend now and the money he set aside, then every account as a full-width row with its own figure. An account can be left out of the total with the eye on its row, and it stays visible in a LEFT OUT group inside its tier, one tap from coming back.

**New**
- **An owned total with two tiers.** `AccountsOverview` replaces the bubble cluster on Home: `ownedTotal` is the two tiers added, `tierTotal` is one tier, both in the main currency and both honouring the exclusions.
- **Set aside is a flag, not a type.** `Account.setAside` defaults to true for a savings account at creation and in the schema-41 upgrade, so no existing balance changes meaning on the first launch.

**Changed**
- **Exclusion is one tap from the section.** The eye writes the existing `excludeFromTotal` through `updateAccount`, and the header line names the account and the amount it took out (`test/accounts_overview_test.dart`).

Fixtures that hold it: `test/accounts_overview_test.dart`, `test/accounts_overview_render_test.dart`, `test/handoff_passes_test.dart`.

## [1.13.0.0.76] Edit together

Editing a selection is one sheet that can change several things at once. Every field is a card with a switch: turn on the date and the category and the title, set each, and Apply writes them in a single pass. A field a row cannot take is closed with the reason on it instead of disappearing, so a split payment still takes a new date while it keeps its own category, and a transfer takes a new date, title and note on both of its legs instead of being refused outright.

**New**
- **Several fields in one edit.** `AppProvider.bulkEditTransactions` takes every field at once and applies them per row, so a row keeps the fields it can take and skips the rest; the sheet keeps the set of turned-on fields and sends them together (`test/bulk_edit_test.dart`).
- **A time to go with the date.** `date` carries the day and each row keeps its own clock time, unless `hour` and `minute` are given, which set one time for every row. The sheet shows a date slot and a time slot, each clearable on its own, and says what leaving the time alone does.
- **A transfer is editable for what its row shows.** A transfer row stands for both legs and its fee; the date, the title and the note reach all of them, and the amount, the account and the category stay with the pair so the two legs cannot drift apart.

**Changed**
- **The sheet says what you are editing.** Every field shows what the selected transactions hold now (or that they differ), how many of the selected rows the change reaches when it is fewer than all, and why a field is closed.
- **A fee moves with its payment.** A date change reaches the fee rows booked against the selected payment, so a payment and the fee it carried never land on different days.

**Fixed**
- **"None of the selected transactions can change this" is gone for transfers.** It was the sheet reading the pair's amount, account and category rules as a rule against every field.

Fixtures that hold it: `test/bulk_edit_test.dart`, `test/account_splits_and_fees_test.dart`, `test/transfer_fees_and_bulk_test.dart`.

## [1.12.0.0.75] One day, one version

A balance moved by hand is now written down: editing an account or card balance records the old balance, the new one, the difference, the date and why (a hand edit, a reconcile, a gold repricing) in the same transaction as the move, on the account page and the card page, carried in every backup, and never as a transaction, so spending, budgets and Analysis do not move.

One build carrying the whole day's work. The versions 1.10.5 to 1.10.21 were interim builds of the same day; their notes are folded in here instead of standing as seventeen separate entries, and the in-app card groups them the same way: what is new, what changed, what is fixed.

**New**
- **The turn and the pot live on the circle.** `Gam3ya.turnMonth` 0 means unset, so the forecast cannot invent a position; the card and the editor carry the turn month and the pot-received switch, `AppProvider.derivedGam3yaTurn` reads a turn off a recorded payout date, and `payoutGaps` keeps the Outlook assumption honest for a circle with neither (`test/gam3ya_turn_test.dart`).
 Statistics, Insights, Yearly Analysis and Wrapped are four tabs of one Analysis screen, and every figure opens the transactions behind it.
- **Budgets, goals, circles and plans have their own pages.** Budgets owns spending limits and goals have their own screen, both in More under Financial tools with their counts; a Gam3ya circle has a header with a due filter and can be paid from the card; an instalment plan header carries the month total.
- **Recurring and the calendar are things you can act on.** Pause and resume a series, move its next date, and pay or skip several at once; a calendar day opens the bill, the instalment or the person behind it; Outlook opens with its horizon.
- **Arabic throughout.** Tajawal ships inside the app, the About rows follow the app language, and the Home dashboard labels are translated.

**Changed**
- **Safe to spend reads the whole forecast.** `buildHorizonPlan` walks the plan day by day and `buildCashFlowPlan` takes the lowest point minus the reserve, clamped at zero, instead of today's cash minus what falls due before payday; the card names the first day under the reserve with the bills on it, says which circles it has to assume never pay out (`payoutGaps`) and links to them, and the monthly cards and the what-if read the same inputs (`test/forecast_test.dart`, `test/outlook_shortfall_render_test.dart`).
 It states net worth, then what has already been taken off, then what moved in the window; both lines name that window (today, since a date, all time), so they cannot be read as the month of spending beside them.
- **Excluding an account now means everywhere.** `totalDebtAccounts` honours the exclusion flags, `periodTotals` and `categoryTotals` skip an excluded account through `excludedAccountSource`, the Insights isolate payload carries `excludedAccountIds`, and the Home budgets tile divides by `budgetEffectiveAllowance` instead of the raw budget amount.
- **Every figure says what it measures.** The Accounts total respects exclusions, cards report what you owe, debts say whose money it is, upcoming measures cash, zero amounts print without a sign, and a plan with no end date says so.
- **Checked at 360 and 400.** Every screen above is drawn at both widths in the build (`test/width_audit_test.dart`).

**Fixed**
- **A circle's pot is in the plan.** `plannedExtras` counts a circle's instalments and now also the payout on the turn month when it has not been received, so a circle stops reading as a permanent loss.
 The number pad comes back when you pick an account row in Split across accounts and the copy popup no longer lands on it; Enter makes a new line in a note and the field grows to six lines.
- **Figures that moved while you read them.** `CountUpText` starts from the value it was showing, never from zero, so a figure is never briefly wrong on mount.
- **Sentences that said the wrong thing.** A quiet period says "No change in net worth today / since a date / all time" in the same window as the movement line, and the spent tile only calls the month quiet when it is (`monthCompareLine`).

Fixtures that hold it: `test/net_worth_card_fixture_test.dart`, `test/net_worth_exclusion_test.dart`, `test/home_period_windows_test.dart`.

---

## [1.11.0.0.52] Tajawal

One build that carries tonight's whole set: the update screen now shows only the version you are running, a fee never stands as a row of its own, one transaction row is used everywhere, a debt opens as a page, Arabic has its own bundled typeface, and recording a payment says plainly whether an account moved or only the debt did.

- **Arabic gets a real typeface.** Tajawal (SIL OFL, weights 400/500/700/800) ships inside the app and is the fallback for every text style, so every Arabic string and every Arabic character typed into a field renders in Tajawal instead of the device's system font. Latin text keeps the family chosen in Settings. The licence is bundled at `assets/fonts/licenses/tajawal-OFL.txt`.
- **A debt payment says which path it takes.** Recording a payment now offers two labelled choices: from a tracked account, which moves that account's balance with the debt, or cash / someone else paid, which records the payment on the debt and leaves every balance alone. Both appear in the debt's history.
- **What's new shows the running version.** The sheet no longer pages through every past release; it opens on the version the app is running and the changes in it. A build with no entry of its own falls back to the newest entry.
- **Settings > Changelog holds the history.** Every release as a card, newest first, with the same version chip, name and expandable rows as the sheet.
- **Release name follows the version.** The build workflow used to hardcode "Expensy Personal build"; it now builds the name from the version in `pubspec.yaml` and the title in `RELEASE_NOTES.md`, so a publish cannot reset it.
- **One transaction row everywhere.** The ledger's row became a shared widget (`lib/widgets/transactions/transaction_row.dart`) and the account history, card detail, calendar day list and debt payments all use it, so a transaction looks the same in every list. Long-press selects rows and the same bar offers bulk edit and delete with undo.
- **Fees fold into their parent.** A fee row is recognised by its category or its link and is never drawn on its own: a transfer fee folds into the transfer whatever account it was booked to, an extra fee folds into the payment that carried it, and the parent shows a small fee tab. Day totals still count the fee as an expense.
- **One blended tab for a split payment.** A payment drawn from several accounts shows a single faded tab naming them, with their colours blended, instead of a pill per account with amounts.
- **A debt opens as a full screen.** The debt's details and notes sit at the top and every payment against it is listed underneath in the shared row, with record-payment and edit entry points.
- **Fewer Financial Tools.** Wishlist, Time Deposits & Certificates and Assets left the More screen. Their data and net worth contribution are untouched.
- **The six screen fixes from 1.10.5 are in this build** and are described in that entry below: account totals, transfer fees and splits, the Lent card, net worth, the card deck and the forecast.

Tests: `test/whats_new_test.dart`, `test/changelog_test.dart`, `test/arabic_font_test.dart`.

---


## [1.10.4.2.50] Linked

Six screens that showed the wrong picture. Each was checked against the source first; the display and the totals now agree with what is stored.

- **An account adds up.** An account could show a balance with nothing recorded behind it. Loans, savings-goal and lending movements now count in its income, expense and transaction count, and each movement is listed in the account's own history.
- **Fees and splits on the row.** A transfer fee is shown on the transfer itself instead of as a separate transaction, and a payment split across two accounts names both accounts with the amount taken from each.
- **The Lent card opens.** The active Lent card on a person's page opens a sheet with the amount, what is paid, what is outstanding and every payment on it, instead of doing nothing.
- **Net worth counts what is still due.** Instalments still to be billed count as a liability, the hardcoded "$0.00" in an EGP app is gone, and a line under Snapshot History says what it is for.
- **Cards show what they hold.** The card deck no longer draws a second set of text under the front card, and a card carrying instalment plans no longer claims it has no activity.
- **The forecast states its dates.** The spending forecast names the dates it projects over and can no longer print "0 days left", and the Wrapped banner names a month that has finished.

---

## [1.10.4.1.49] Deep Clean

A full code audit of the money rules, the totals and the backup path (35 findings, all fixed or answered). What you will notice:

- Savings goals now count in net worth and in total assets.
- Contributing to or withdrawing from a goal converts at the live rate and refuses to guess when rates are missing.
- Gam3ya flows no longer leak into income and expense totals.
- Deleting a lent-money record restores every account it touched, exactly.
- The account reconcile preview now counts loans, savings and lending too.
- Budget header shows monthly equivalents, so weekly allowances compare fairly with monthly spend.
- Exchange rates load only when the app actually needs them.
- A transfer with a fee now saves all its rows in one step, and restoring it from trash brings the fee and Gam3ya links back.
- Restoring an older backup fills in columns that did not exist yet instead of failing.
- The upgrade to schema 38 is guarded so it never adds a column twice.

Tests: `test/audit_money_rules_test.dart`, `test/audit_gam3ya_neutral_test.dart`, `test/audit_lended_reversal_test.dart`, `test/audit_reconcile_test.dart`, `test/audit_budget_rates_test.dart`, `test/audit_fee_trash_test.dart`, `test/audit_backup_normalise_test.dart` plus the full suite.

---

## [1.10.4.0.48] Tidy Rows

Display tweak only. On the Lent / Borrowed, loan payment and loan received rows, the time used to sit alone under the amount with no date. It now shows as "5 Nov · 8:00 PM" above the amount, the same place and format as every other row. Records with no recorded time (saved at 00:00) show just the date. Nothing in storage or totals changed. Test: `test/debt_chips_test.dart`.

---

## [1.10.3.2.47] Tidy Transfers

From the UI/UX report. Display changes only: nothing about how balances, transfers, fees or totals are stored or calculated changed.

- **One row per transfer.** The two stored legs (money out, money in) and the optional fee row now show as a single row in Transactions: `Source -> Destination`, one icon, one time, the amount that left, the amount that arrived when it differs (for example another currency), and a fee badge when a fee was charged. Tapping it opens the same transfer dialog and deleting removes the whole transfer and puts both balances back. Long-press selects the whole transfer. A lone or odd leg (old imports) still shows as a normal row, so nothing is hidden. The day total still counts the fee as an expense and still leaves the transfer itself out.
- **Calculator field no longer clips.** In Add/Edit Transaction the amount expression stays on one line, scrolls sideways so the newest digit or operator is always visible, and the font steps down slightly as it gets long. The `= 53.00` preview stays under it.

- **Time on debts and loans.** Lent and borrowed records, their repayments, and a loan's start now carry a time as well as a date, set from the edit form (a time chip next to the date; picking a new date keeps the time). The time shows in the debt list and as a small line under the amount in Transactions. Nothing in storage changes (the saved text was already a full timestamp). Older records saved at exactly 00:00 count as "no time recorded": they show no time and the chip says Add time.
- **Debt rows use coloured chips.** The Lent / Borrowed, loan payment and loan received rows show account, type and status (Unsettled, Due, Settled) as coloured chips like the other rows, instead of grey text.

Tests: `test/transfer_pair_row_test.dart` (9), `test/expression_amount_field_test.dart` (3), `test/debt_loan_time_test.dart` (8), `test/debt_chips_test.dart` (2).

## [1.10.4.0.48] Ledger Check

A fix round after an independent code audit. No new features and no visual changes. Each finding was checked against the source first; the audit's verdicts and what was done are below.

| Finding | Verdict | What changed |
|---|---|---|
| H1 Partial backups missed tables | Confirmed | Account splits now travel with Transactions, lent-money payments with Lent contacts, and a new Gam3ya group holds circles and their payments |
| H2 Validator table list out of date | Confirmed | One table registry (`AppDatabase.backupTables`) now drives export, restore and validation. Orphan checks added for account splits, Gam3ya payments and lent-money payments |
| H3 Throwaway signing key fallback | Confirmed | The build now fails if the persistent key is missing, and checks the APK certificate fingerprint before publishing |
| M1 Trash restore lost account splits | Confirmed in code, not reachable from today's screens (account splits are only created on ordinary transactions, grouped transactions are transfers). Fixed anyway | Group delete, undo and Trash restore now keep account splits and balances |
| M2 Gam3ya and net worth | Disputed | Pending contributions are left out of assets on purpose (the payout is counted as cash once received). That was a deliberate decision after 1.7.0. The old changelog line is superseded and the code comment is corrected. A test pins the rule |
| M3 Loan schedule position | Partly confirmed | Interest follows payment dates, so out-of-order entry is fine (tested). Partial instalment payments still advance the schedule by one row. A proper fix needs a schedule-period column, which is a schema change, so it is left for a decision |
| M4 Loan overpayment | Confirmed | A payment above what is left, new or edited, is refused with a message. The default payment is capped to what is left |
| M5 Analyzer not blocking | Confirmed | `flutter analyze` is now a blocking CI step (errors and warnings). The 29 existing warnings were fixed |
| M6 Architecture too thin | Confirmed | Ledger rules and mutation entry points added to the architecture page |
| M7 AppProvider too large | Acknowledged | Not changed here. A refactor of this size is out of scope for a no-feature fix round and risky without device testing |

Regression tests: `test/integrity_round_test.dart` (15 tests). Full suite: 341 tests passing.

## [1.10.3.0.45] Settle

Finishing touches on motion.

- Bottom sheets rise and close with a smoother curve everywhere.
- Detail pages (accounts, loans, goals and others) ease in section by section.
- Empty lists show a soft badge that pops in.
- Version display moved to the 1.A.B.C.D scheme.

## [1.10.2.0.43] Glide

A motion pass across the app. Everything respects the system reduced-motion setting.

- Screens slide and fade into each other (shared-axis transition, using the `animations` package, BSD-3-Clause, from the Flutter team).
- Transactions, accounts, budgets, assets, Gam3ya, wishlist and instalments animate their first items in.
- List cards dip slightly under the finger.
- Home widget totals count up.

```mermaid
flowchart LR
    Tap[Tap a card] --> Dip[Card dips slightly]
    Dip --> Route[Route opens]
    Route --> SA[Shared-axis slide + fade]
    SA --> Stagger[First list items fade up in turn]
    Stagger --> Count[Totals count up]
    RM{{Reduced motion on?}} -. skips .-> Dip
    RM -. skips .-> SA
    RM -. skips .-> Stagger
    RM -. skips .-> Count
```

## [1.10.1.0.42] Dip

- Home tiles and the add button dip when pressed.
- Instalment and loan progress bars fill in smoothly.
- The new Home widgets and the edit screen read in Arabic.

## [1.10.0.0.41] Parent Link

- A paylater account (for example Fawry+) linked to an account in Edit stays grouped under it on Home, Accounts and pickers. With no saved link, the old same-name grouping still applies. No schema change: it uses the existing linked-account field.
- Insights sections ease in as the page opens.

```mermaid
flowchart TD
    A[Paylater account] --> B{Saved linked account?}
    B -- yes --> C[Group under that account]
    B -- no --> D{Same-name parent exists (Fawry+ and Fawry)?}
    D -- yes --> E[Group under Parent]
    D -- no --> F[Show as its own card]
```

## [1.9.0.0.40] Dashboard

A Home you arrange yourself.

- **Edit mode** from the Home header: drag to reorder, Small / Medium / Large per widget, remove, and an Add widget gallery. Reset restores the default layout.
- **Widgets**: net worth, safe to spend, accounts, debts & loans, instalment plans, Gam3ya, recurring, spent this month (against the same days last month), upcoming payments (next 7 days), budgets, cards (available credit), savings goals, insights, net worth history, quick log.
- The layout is saved in settings, so it is included in backups and restores.
- **Instalments filter** in the Transactions filter sheet shows only instalment payments.
- Net worth counts up when Home opens.
- The old Cards tile is replaced by the new widgets. Cards stay in the gallery, labelled "Available".

```mermaid
flowchart LR
    S[settings.homeLayout<br/>id:size tokens] --> P[parseHomeLayout]
    P -->|drops unknown ids,<br/>duplicates, illegal sizes| L[Ordered widget list]
    L --> R{Edit mode?}
    R -- no --> V[Home: small = half row, medium and large = full row]
    R -- yes --> E[Reorder, resize, remove, add from gallery]
    E -->|updateSetting| S
    S --> B[(Backup / restore)]
```

## [1.8.0.0.39] Interest

- **Loan interest is a real expense in reports.** Only the interest part of each loan payment counts (principal stays out).
- **Loan received row** in Transactions on the loan's start date (principal into the receiving account), shown under All only.
- **Skipped payments count into paid progress** for instalments and loans (2 of 3 when two are skipped and none paid).
- **One add button** on Borrowed / Lent with a choice between a person entry and a loan or instalment.
- Cards ease in when a list opens.

```mermaid
flowchart TD
    Pay[Loan payment recorded] --> Debit[Account debited directly]
    Pay --> Split{Split payment}
    Split -->|principal share| NoRep[Not in reports]
    Split -->|interest share| Hook[loanInterestSource hook]
    Hook --> Agg[Aggregations: periodTotals and categoryTotals]
    Agg --> Rep[Expense under Loans in reports]
```

## [1.7.1.0.38] Filters

- Apply stays pinned at the bottom of the filter sheet while you scroll.
- Filter by several accounts at once.
- One-tap Gam3ya chip shows only Gam3ya contributions.

## [1.7.0.0.37] Icons

- Icon browser: search 190+ icons in groups, tinted in the category colour. Existing categories keep their icons.
- Smarter Auto icon: scores the name (English and Arabic keywords), then the parent category, then the type. Works offline.
- Every repayment can pick an account, or update only the debt, loan or plan with no transaction.

## [1.6.0.0.36] Trash

- Deleted transactions, instalments, Gam3ya, debts, loans and accounts wait in Settings > Trash. Restore them or delete for good.
- Auto-delete after 7, 14, 30, 60 or 90 days, or never.
- A What's new screen after each update, reopenable from Settings > About.
- Database: schema 37 adds a `trash_items` table. Older backups restore unchanged.

## [1.5.0.0.35] Commitments

- Reconcile card balance: one tap shows what would change, then fixes a stale balance without touching transactions.
- Instalments on the card: what is still to be billed, the credit left after instalments, and any month's dues.
- Compact account picker with no balances shown.
- Deleting an instalment plan can also remove the payments it already posted.

## [1.4.0.0.34] Folders

- Debt folders group people (a Family folder with a few people). Saved in backups. Backup compatible.
- Next statement and due dates when a card owes nothing.
- Skip uses the payment's own due date, with no date or time to fill in.
- Settings > About credits the maintainer, with the original project acknowledged.

## [1.3.1.0.33] Money in Motion

- Debts & Lending hub: All, Owed to me, I owe and Loans, kept out of real income and spending.
- Variable bills: mark a recurring item as "amount varies" and enter the amount when you pay.
- Amounts group as you type: 12,345.50.
- Typing deposit or withdraw suggests a Transfer.

## [1.3.0.0.32] New Look

- Shared grouped account picker with nested child accounts.
- Paylater cards (Valu, Fawry+) show owed, available limit and due day instead of bank-card fields.
- Categories are tappable and open the transactions filtered to them, including from Insights.
- Gam3ya payout can be marked received without a transaction.

## [1.2.0.0.31] Bubbles

- Home bubbles are shaded, fit their text and can be dragged with push and spring.
- Instalment sheet: percent or a fixed fee (added once), proper category picker.
- Transactions top strip reduced to All, Income, Expense and Transfers; debt and account filters moved inside Advanced Filters with a count badge.

## [1.2.0.0.31] Cashew

- A category tree (main and sub-categories, with colours) and a clean start with no category on new transactions. Sub-categories follow their parent's colour unless overridden.
- Wallet card deck with fan-out and swipe.
- Fonts bundled so the font setting applies app-wide, with licences included.
- Gam3ya payout log with undo and edit.
- Account detail: period strip, filters, search and linked items.
- Money reads like 1,234.56 EGP.

## [1.2.0.0.31] Balance Box

- Balance amount box layout, Fawry+ shown under Fawry when expanded, currency chip and converter removed.

## [1.2.0.0.31] Rebuild

New navigation, rebuilt Home, deeper editing. The full notes are in the original 1.8.0 entry below.

## [1.1.0.0.30] Groundwork

Data layer for split transactions, transfer fees and the shared period. Original entry: 1.7.2 below.

---

## Earlier history (original numbering)

The entries below were written before the renumbering. Original 1.7.2 is now **1.0.1 Groundwork** and original 1.8.0 is now **1.1 Rebuild**. Original upstream releases from 1.0.0 to 1.2.6 belong to the Expensy project by its original author and keep their numbers.


## [1.8.0] - 2026-11-30

### New navigation, rebuilt Home, and deeper editing everywhere
- **Navigation**: the bottom bar is now just Home, Transactions and More, with one floating + button to add a transaction. Accounts, Cards, Instalments, Loans, Gam3ya, Debts, Recurring, Insights and Settings live under More. The rearrangeable dashboard and customizable tabs are gone in favour of one fixed, predictable layout.
- **Home, rebuilt**: a Net Worth card shows your total, transaction count and the active period with its dates. Accounts appear as overlapping circles sized by balance - tap one to open it. Compact widget cards for Debts & Loans, Instalments, Gam3ya, Cards and Recurring each show one or two numbers and open their screen. Recent Transactions moved to the Transactions screen, and the shortcut row is gone.
- **Select Period**: one period picker shared by Home and Insights - All Time, a repeating Cycle (every N weeks, months or years from a beginning date), Past Days, or a custom Date Range. The Insights chart and the new by-account numbers follow the same period.
- **Transactions**: bulk edit changes any one of date, category, amount, account, title or note across everything selected, and tells you how many transactions it applies to before you confirm. Every transaction stays selectable, editable and deletable.
- **Add Transaction**: Expense, Income and Transfer tabs with Default, Upcoming and Repetitive sub-types. The category and amount sit in one block that takes the category's icon and colour; sub-category chips appear under it. Transfers can carry extra fees charged to any account, and the keypad can be dismissed. Repetitive payments run every N days, weeks, months or years, forever, until a date, or for a set count.
- **Split transactions**: one expense can split across categories (each with its own amount and note, with a balanced check) and across accounts, paying parts from several accounts at once.
- **Accounts**: a fixed order of Cash, Bank, E-Wallet and Savings. Bank accounts can link a debit or credit card (credit adds limit, statement day and due day), e-wallets and savings keep their own fields, and long account names no longer collide with the pin icon.
- **Cards**: credit, debit and Pay-Later cards live together. Every card opens a detail screen with its transactions, statement, due date and active instalment plans, and you can add a credit card straight from the instalment plans empty state.
- **Instalment plans**: creation now offers every-N-months frequency, interest, a down payment, statement-cycle billing that posts each instalment on the card's statement day, and reminders. The picked first payment date is honored exactly.
- **Loans**: logging a payment lets you change its date and time for backdating, asks for confirmation first, and shows exactly what will change - the account charged and the remaining balance. Payment history rows open to view, edit or undo a payment.
- **Database**: schema 35 adds account-split storage; older backups restore unchanged.
- **Tests**: 272 passing, including a full create-plan regression through the real date picker.

## [1.7.2] - 2026-11-29

### Product feedback release: six modules upgraded
- **Transactions**: select multiple transactions and delete them together (with undo) or change their date in one step - transfer pairs move together. The amount keypad no longer sticks open, and Add Transaction can repeat the same payment without re-entering it.
- **Transfer fees**: transfers can carry a fee charged to the source account, the destination account, or a third account. The fee is a real expense in reports and is deleted and restored together with its transfer.
- **Accounts & cards**: new Pay-Later account type with limit, statement day and due day; wallet accounts can store a phone number; savings accounts support a target, yield and lock-until date. Tapping a card opens a full card detail view, and card instalment rows open their plan directly.
- **Instalment plans**: create plans with every-N-months frequency, interest or admin percentage, a down payment recorded as an expense, and a reminder. Live previews show the real instalment, and end dates clamp correctly at month ends.
- **Loans**: interest can be a percentage or a fixed amount, timed across all payments, upfront on the first, or deferred to the last. Quick-pay and the log-payment sheet charge the correct amount for the current month, with a live preview in the loan sheet.
- **Gam3ya (money circles)**: circle cards open a full detail view listing every contribution. Paid count follows actual payments: marking a period paid creates the expense and debits the account, deleting that transaction removes the payment, and removing a payment restores the balance. Creation supports member count, admin fee, monthly / 2-weekly / weekly frequency, linked account, reminder and auto-pay. Payout is contribution x members minus the fee.
- **Debts**: lend/borrow entries can start on a historical date, and settling asks for confirmation with a partial-or-full choice.
- **Your layout**: reorder or hide bottom-nav tabs (pin Loans, Instalments, Debts or Gam3ya) and reorder or hide home dashboard sections, from Settings.
- **Database**: schema 34, one migration with safe defaults; older backups restore unchanged, and new fields are included in backups.
- **Tests**: 40+ new tests including a real v33 to v34 upgrade, backup round trips, and Gam3ya two-way sync; 243 tests passing.

## [1.7.1] - 2026-11-29

### One signing key from now on
- The build now signs with a single persistent key stored as a repository secret, so a new build installs straight over the previous one and keeps its data. Previously each build used a throwaway key, which forced an uninstall.
- No app behaviour changed in this version.


## [1.7.0] - 2026-11-29

### Partial debt payments and a truer net worth
- **Record payment on any lend or borrow entry**: a payment can be part of the amount. The entry shows what is still outstanding, how much has already been paid, and the payment history with dates. The linked account moves by the amount received or paid, and the entry settles itself once the last instalment covers the rest. A payment never counts as income or expense, so reports stay clean.
- **Outstanding, not original, everywhere**: person balances, net worth assets and liabilities, and the cash-flow plan all use what is still owed, so a half-paid loan no longer overstates what is due.
- **جمعية savings count as an asset**: money already paid into a circle that has not paid out yet is the user's money, so it now appears in the net-worth breakdown (and opens the circles screen) instead of silently dropping out of the total.
- **Payday prefers salary**: the next-payday card picks a monthly recurring income over a bigger one-off inflow, so selling something does not move payday.
- **Database**: schema 33 (new `lended_payments` table, `lended_money.paid_amount`), with a migration and backup support. Older backups restore unchanged.
- **Tests**: 6 new partial-payment tests (outstanding maths, database round-trip, backup table list), plus a payday-choice test.

## [1.6.0] - 2026-11-29

### Credit-card instalment purchases
- **Card instalments screen** (More > Financial Tools): every instalment purchase across your credit cards in one place, grouped per card, showing how many payments are left, the monthly commitment and the next payment date.
- **New instalment purchase**: pick the card, what you bought, the total, the number of months and the first payment. The app creates the monthly instalment plan on that card, so it appears in the card list, the recurring screen and the cash-flow plan immediately. The monthly figure is the total divided by the months, shown before you save.
- Plans are ordinary recurring instalment expenses on the card, so no accounting rule changes: each instalment is still recorded as an expense when it comes due.

## [1.5.0] - 2026-11-29

### Gam3ya circles and planned savings contributions
- **Gam3ya** (More > Financial Tools): track rotating savings circles. Each circle stores the monthly instalment, how many months it runs, the first month, instalments already paid before you started tracking, and the month you take the pot. The screen shows months paid, remaining, next instalment date, the payout amount and its date, and marks the payout as received when you take it. Instalments feed the cash-flow plan and the three-month projection as dated commitments, so a جمعية no longer has to be remembered by hand.
- **Savings goals**: an optional monthly saving target per goal. When set, plans use it instead of spreading the remainder over the months to the target date.
- **Database**: schema 32 (new `gam3yas` table, `savings_goals.monthly_target`), with a migration and backup support. Older backups restore unchanged and simply have no circles.
- **Tests**: 6 new Gam3ya schedule tests, an extra-items forecast test, and the backup table check now tracks the growing table list instead of a hardcoded count.

## [1.4.0] - 2026-11-29

### Outlook becomes a payday-to-payday cash-flow planner
- **Safe to spend, now**: the top of Outlook answers one question - what is genuinely free right now. It takes the cash in your spendable accounts, subtracts everything already committed before your next payday, then subtracts your minimum reserve. A shortfall is shown as a shortfall instead of a silent zero.
- **Committed money**: a progress bar and a figure show how much of your available cash is already spoken for, with the reserve moved to its own editable row.
- **Next payday**: the plan finds your next income (the largest scheduled one, normally the salary), shows the date, how many days away it is and how much is expected, and ends the commitment window there.
- **What if**: type an amount and switch between spending it and receiving it. The card immediately shows what your free money becomes and whether the amount would eat into your reserve.
- **Upcoming**: the next 45 days of dated obligations (recurring bills, instalment plans, loan payments, card statements, savings targets, money borrowed from a person with a due date), with the ones that fall before payday marked.
- **Longer view**: the three-month projection is still there, collapsed under the planner, for the wider picture.
- **Engine**: `buildCashFlowPlan` and `simulateWhatIf` in `lib/providers/forecast.dart`, pure and unit-tested (5 new tests; 16 in the forecast suite).

## [1.3.0] - 2026-11-29

### Personal edition: three-month cash-flow outlook
- **Outlook screen**: a rolling three-month cash-flow plan. Shows cash available now, safe-to-spend for the current month and an editable minimum cash reserve, then three connected months (opening balance, scheduled income, bills, instalments, loan payments, credit-card statements, estimated variable spending with a low-high range, closing balance carried into the next month). Each month expands into its dated scheduled lines.
- **Forecast engine** (`lib/providers/forecast.dart`): pure, unit-tested projection logic. Recurring schedules are reconstructed in both directions from their next due date, so past months can be measured for the spending estimate; the estimate subtracts scheduled commitments from real monthly spending so bills are not counted twice.
- **Navigation**: Home's Forecast quick action and More > Financial Tools both open Outlook.
- **Defaults for this build**: teal accent, pure-black dark surfaces, English interface, EGP.
- **Build**: Android Gradle Plugin 9.1.0 -> 9.1.1 (required by Flutter 3.50.1); GitHub Actions workflow builds, tests and publishes the arm64 release APK.

## [1.2.6] - 2026-11-22

### Documentation & Release Notes
- **README & GitHub Releases**: Removed the Frequently Asked Questions section and navigation link from `README.md` to match `README_TEMPLATE.md`, and reformatted all GitHub release notes (`v1.0.0`–`v1.2.6`) to match the `IT-Box` structured release note format.

### Full-Codebase Audit: Backup & Restore Hardening, Dead Code Removal, UI/UX Standardization, Financial Logic & Notification Fixes
- **Backup & Restore Completeness & Backward Compatibility**:
  - Version-gated `AppDatabase.runDataMigrationDataFixes({int? fromVersion})` so destructive/legacy fixes (D1 credit-card sign flip, D3 negative balance migration, D5 split backfill) run strictly for `< v28` backups, while `_syncRecurringProgressFromHistory()` runs for `< v30` and structural self-heals remain idempotent.
  - Hardened `_normaliseBackup` with null-safe `_ensureDefault` across all 18 tables, falling back to `settings['currency']` and linked account currency for `lended_money`.
  - Added `net_worth_snapshots` and `settings` to selective backup/restore (`AppProvider.entityGroupTables`, `createSelectiveBackup`, `restoreSelective`, `BackupScreen` selective sheets) and added `settings` to pre-restore safety snapshots (`_createSafetySnapshot` & `undoLastRestore`), plus an **Undo Restore** action directly in `BackupScreen`'s status banner.
  - Added `transaction_splits` and `net_worth_snapshots` counts to `BackupScreen` and `settings` count + orphan `transaction_splits` check to `BackupValidator`.
  - Tracked `_restoredFromBackup` in `OnboardingScreen` to skip duplicate `'Main Bank'` / `'Debit Card'` creation after restoring during onboarding.
- **Dead Code Removal & Sheet Unification**:
  - Removed dead `onDone` / `showDoneButton` parameters and unreachable `'✓'` branches from `AppNumericKeypad` and all 15 call sites.
  - Pruned ~430 lines of dead card/credit/debit branches in `_AccountSheet` and dead gold branches in `_CardSheet` (`AccountsScreen`), unified `_EditPersonInlineSheet` into `LendedPersonSheet` (`LendedScreen`), replaced `_DetailStat` with `DetailStatCell` (`LoanDetailScreen`), and removed unused `dayTotals` (`aggregations.dart`), `rebuildSplitsCache`? (retained test-covered helpers while removing dead `deleteLoanPaymentsFor`, `deleteSplitsForTransaction`, `applyUpdateTransactionWithBalance`, `RecurringPayment.frequencyLabel`, `Certificate.isMatured`, and unused `BuildContext` on `savePdfReport`).
- **UI/UX Consistency & Localization**:
  - Standardized custom modal bottom sheets onto `SheetShell` (`BackupScreen`, `SplitTransactionSheet`, `CertificateSheet`, `TransactionsScreen`, `AccountsScreen`, `BudgetScreen`, `SavingsGoalDetailScreen`, `WishlistScreen`, `RecurringScreen`, `LoansScreen`, `LoanDetailScreen`, `LendedScreen`, `AssetsScreen`, `CategoriesScreen`), fixing keyboard overlap on `SavingsGoalDetailScreen._ContributionSheet`.
  - Replaced hardcoded hex colors and inline borders with semantic theme tokens (`kSuccessColor`, `kDangerColor`, `kWarningColor`, `kGoldColor`, `hairlineBorderColor`) and localized category names, priority badges, PDF report labels, and form validators across `HomeScreen`, `InsightsScreen`, `StatisticsScreen`, `WrappedScreen`, `YearlyAnalysisScreen`, `CategoriesScreen`, `WishlistScreen`, `LoansScreen`, `LoanDetailScreen`, `CertificateSheet`, and `PdfReportService`.
- **Financial Logic, Concurrency & Notifications**:
  - Wrapped remaining `AppProvider` mutations (`Category`, `Preset`, `Recurring`, `Wishlist`, `LendedPerson`, `Asset`, `Budget`) in `_serializeMutation`, replaced `splits.removeWhere` in-place mutations with immutable reassignment, and fixed `logPreset` transfer failures to throw `FormatException` instead of falling through.
  - Fixed Debit Card redirection gaps in `AppProvider._executeWidgetUpdate()` (`getEffectiveBalance`), `HomeScreen`, `TransactionsScreen` (filter, search, `_TxTile`, bulk recategorize guard), `AddTransactionScreen` (edit preservation + `sys_investment` guard), and `FinancialCalendarScreen`.
  - Fixed multi-currency display & conversions via `AppProvider.lendedCurrency` (`LendedPersonScreen`, `FinancialCalendarScreen`), `HomeScreen`, `WishlistScreen` goal progress, `NetWorthScreen` (converted snapshots + Certificates breakdown), `InsightsScreen` (`nonOverlappingBudgets`, normalized weekly budgets, expanded cache key), `BudgetScreen` (duplicate check on edit, excluding transfers/ended installments), and `RecurringScreen` / `RecurringDetailScreen` (calendar-day `daysLeft`, editable `notes`, native currency).
  - Partitioned all notification IDs into disjoint 32-bit-safe ranges across all notification services, aligned `NotificationBootstrap` budget channel (`expensy_budget`) & `CertificateReminderService` initialization, fixed `CertificateReminderService` `endDate`/frequency scheduling and `DailyReminderService` calendar-day advance, removed conflicting `WorkmanagerService` periodic backup task, and wired `NotificationPermissions.ensure` across `AccountsScreen`, `LoansScreen`, and `SettingsScreen`.
- **Documentation & Metadata**:
  - Updated `pubspec.yaml`, `README.md`, `CLAUDE.md`, and `STRUCTURE.md` to describe Expensy accurately as **local-first** (clarifying that network access is used for public exchange and gold rates, with zero outbound telemetry) rather than advertising "fully offline".

## [1.2.5] - 2026-11-22

### Unified Enter Transaction & Transfer, Home Quick Actions, Issues #32 & #33, Sheet Cleanup & Lent Money Expandable FAB
- **Issues #32 & #33, Bottom Sheet Container Fixes & Lent Money Expandable FAB**:
  - **Issue #32 (Compact Horizontal Subcategories)**: Updated `CategoryChipPicker` (`lib/widgets/shared_widgets.dart`) to render subcategories in a single horizontally scrollable `Row` (`SingleChildScrollView(scrollDirection: Axis.horizontal)`) instead of a multi-row `Wrap`, updated `TransactionsScreen._bulkChangeCategory` to expand subcategories before applying, and standardized `AddTransactionScreen._pickCategoryForSplit` onto `SheetShell`.
  - **Issue #33 (Unlinked Bank Accounts in Expense/Income)**: Added `AppProvider.spendableAccounts` and updated `AppProvider.nonBankAccounts` to automatically include Bank accounts that have no linked **Debit Card** (`a.isDebit`) or have `dontLinkToCard == true` — linking a Credit Card no longer hides the Bank account (and Credit Card creation now defaults its optional linked account to `None`, auto-selecting the first bank only when switching to Debit Card). Wired `app.spendableAccounts` across `AddTransactionScreen`, `RecurringScreen`, `PresetSheet`, `LendedPersonScreen`, `LoansScreen`, and `LoanDetailScreen`.
  - **Bottom Sheet Container Cleanup**: Replaced nested transparent/floating containers with `SheetShell` in `TransactionsScreen._showAddActionSheet`, `TransactionsScreen._bulkChangeCategory`, `BackupScreen._showRestoreModeSheet`, and `LendedPersonScreen._EditPersonInlineSheet`.
  - **Lent Money Expandable FAB**: Replaced `FintechFab` in `LendedPersonScreen` with `ExpandableFab` (**Lent** / **Borrowed**), opening `_EntrySheet` pre-selected to the chosen direction while keeping `TypeToggleChips` editable.
  - **Add Account Default Type Fix**: Fixed `_AccountSheetState.initState()` in `AccountsScreen` overwriting `_type` to `'credit'` instead of `'bank'` when adding a new non-card account.
  - **Available Credit in Form Card Pickers**: Added `Account.availableCredit` and `AppProvider.getPickerDisplayBalance(acc)` so Credit Cards with `creditLimit > 0` display their Available Credit (`creditLimit - debt`) inside `AccountCardPicker` across all forms (`AddTransactionScreen`, `RecurringScreen`, `PresetSheet`, `LoansScreen`, `LoanDetailScreen`, `LendedPersonScreen`) and `WishlistScreen`'s purchase dialog.
- **Unified Add Transaction & Transfer Screen + Home Quick Actions**:
  - Merged standalone `TransferScreen` into `AddTransactionScreen` with a unified 3-way `TypeToggleChips` (**Expense** | **Income** | **Transfer**), identical AppBar (`Add Transaction`), unified 3:2 Amount + Currency row (read-only locked currency box in Transfer mode), shared Description field (`title:` on `AppProvider.addTransfer`), From/To `AccountCardPicker` with quick swap button and balance preview, locked Transfer category card in the Category slot, shared Date & Note fields, and pinned `AppNumericKeypad` + submit button. Removed Quick Presets strip from all 3 modes of `AddTransactionScreen` (keeping Quick Log on `HomeScreen`).
  - Removed `lib/screens/transfer_screen.dart` and routed `HomeScreen` `ExpandableFab`, `TransactionsScreen` add sheet, and Android app shortcut (`QuickAddService.routeTransfer`) to `AddTransactionScreen(initialType: 'transfer')`.
  - Updated `HomeScreen` Quick Actions under Total Balance to **Converter** (`CurrencyConverterScreen`, localized `home_converterAction` across all 12 `.arb` locales), **Lent Money** (`LendedScreen`), **Calendar**, and **Forecast** (replacing Transfer and Insights).

## [1.2.4] - 2026-11-17

### Recurring Transfers, 1-Tap Transfer Presets, App-Wide Localization & UI/Performance Polish
- **Recurring Transfers & Transfer Presets (#29)**:
  - Upgraded Drift database to **Schema v31** (`recurring_payments.to_account_id`, `recurring_payments.to_amount`, `transaction_presets.to_account_id`, `transaction_presets.to_amount`), updated `_normaliseBackup` defaults, and updated `_repairTransferCategories` to match `%(Transfer out)` / `%(Transfer in)` descriptions.
  - Updated `AppTransaction.isTransfer`, `RecurringPayment` (`isTransfer`, `toAccountId`, `toAmount`, `localizedFrequencyLabel(l10n)`), and `TransactionPreset` (`isTransfer`, `toAccountId`, `toAmount`).
  - Added full transfer support to `AppProvider.addTransfer` (custom `title`/`date`), `AppProvider.logPreset`, `AppProvider.markRecurringPaid`, `AppProvider.getAccountDeletionBlockReason` (checking `toAccountId`), `RecurringPaymentProcessor.processDuePayments`, `NotificationService.scheduleReminder`, and `BackupValidator` (`to_account_id` orphan check).
  - Updated `RecurringScreen` with a 3rd **Transfers** segment, 3-way `ExpandableFab` (**Transfer** action), 3-way `TypeToggleChips` in `_RecurringSheet` (From/To `AccountCardPicker`, optional cross-currency target amount, optional end date, locked `sys_transfer` category), multi-currency monthly normalization (`convertToMain`), native account currency display, and fixed `(progress * 100)` calculation.
  - Added `AppProvider.transferableAccounts` (`!a.isCard && !a.isGold`) as the single source of truth across `TransferScreen`, `PresetSheet`, and `RecurringScreen`, ensuring transfer From/To pickers exclude Debit/Credit/Prepaid cards and Gold accounts, auto-switch to valid accounts when toggling to Transfer, and surface `RatesUnavailableException` snackbars on 1-tap preset and recurring pay execution.
  - Updated `TransactionsScreen` (new **Transfers** filter pill, excluded `t.isTransfer` from **Income**/**Expenses** pills, **Transfer** option in `+` sheet), `HomeScreen` (`NavAwareFabLocation`, **Transfer** in `ExpandableFab`), `FinancialCalendarScreen` (recurring transfers due + locale-aware weekday headers), `YearlyAnalysisScreen` (excluded `r.isTransfer`), `RecurringDetailScreen` (From/To + target amount + native currency), and `BackupScreen` (Presets count row + updated selective backup/restore entity labels).
- **App-Wide Localization (All 12 `.arb` Locales — 100% Translated)**:
  - Translated all remaining English fallback keys across all 11 non-English `.arb` files (`ar`, `bn`, `de`, `es`, `fr`, `hi`, `it`, `ja`, `pt`, `ru`, `zh`), bringing `untranslated.json` to `{}` with zero missing keys across all 1,157 `.arb` entries.
  - Added `ServiceLocalizations` (`lib/utils/service_localizations.dart`) and synchronized `Intl.defaultLocale` in `ExpensyApp.build` and `AppProvider` (`load()` / `updateSetting('languageCode', ...)`), while pinning internal SQL, backup filename, and notification-deduplication `DateFormat` patterns to `'en_US'`.
  - Localized seeded default category and subcategory display names via `AppProvider.localizeCategoryName` / `localizedCategoryName` across `AppProvider`, `CategoryChipPicker`, `CategoriesScreen`, and `BudgetNotificationService`, and localized `RatesUnavailableException` and Excel export sheet/column headers in `AppProvider.exportToExcel`.
  - Localized remaining UI, Onboarding (`'Main Bank'`, `'Debit Card'`, `'EXPENSY MEMBER'`, `'User'`, `'DEBIT'`, `showBackupPasswordDialog`), backup/accounts/transactions/loans/certificates/budget/home/split/credit-card/calendar strings and `NotificationPermissions.ensure`, plus all 8 background notification services (`AutoBackupService`, `BudgetNotificationService`, `CertificateReminderService`, `CreditReminderService`, `DailyReminderService`, `LendedNotificationService`, `LoanReminderService`, and `NotificationService`).
- **UI Consistency, Shared Widgets & Performance**:
  - Added `AccountCardPicker.disabledId`, 3-option `TypeToggleChips`, N-item `ExpandableFab` (with RTL-aware `AlignmentDirectional` menu alignment so popup items align directly above the FAB in Arabic/RTL), `DetailStatCell`, `showTransferTransactionDialog`, `showCertificateTransactionDialog`, and `showBackupPasswordDialog` in `lib/widgets/shared_widgets.dart`.
  - Fixed dark/AMOLED pastel badge backgrounds in `RecurringScreen`, wrapped `_bulkChangeCategory` in `SheetShell`, replaced `ListView.separated(shrinkWrap: true)` in `FintechContainedLedger` with `Column`, added $O(1)$ `_accountsById` / `_categoriesById` maps and parallel `Future.wait` in `AppProvider.load()`, fixed remaining in-place list mutations in `AppProvider`, unified startup notification setup into `NotificationBootstrap.init()`, and removed dead code (`restoreSay`, `budgetRemaining`, `showAddTransactionTypeSheet`) and duplicate header comments.

## [1.2.3] - 2026-11-16

### Subcategories, Transfer Category Enforcement, Chart Color Harmonization, TrackWallet Migration, Bangla & F-Droid Readiness
- **Subcategories (#26)**:
  - Upgraded Drift database to Schema v30 (`categories.parent_id` + `idx_cat_parent` index, plus `_syncRecurringProgressFromHistory` syncing `paid_payments` from `paid` + `skipped` history) supporting single-level `Parent › Subcategory` hierarchies.
  - Updated `CategoriesScreen` with nested subcategory display, `+ Subcategory` quick creation, and a **Parent Category** selector in `_CategorySheet`.
  - Updated `skipNextRecurring` to increment `paidPayments` so skipping a recurring installment advances its progress bar and remaining count.
  - Updated `LoansScreen` and `CertificatesScreen` empty-state prompts to use `EmptyState` matching `WishlistScreen`, `LendedScreen`, and `AssetsScreen`.
  - Updated `CategoryChipPicker` to a two-tier progressive parent → subcategory picker across `AddTransactionScreen` (including Split Transaction picker `_pickCategoryForSplit`), `BudgetScreen`, `RecurringScreen`, `PresetSheet`, `WishlistScreen`, and `TransactionsScreen` filters & bulk recategorization.
  - Rolled up subcategory and split-transaction spending into parent budgets (`budgetSpentInPeriod`, `_checkBudgetAlert`) with `nonOverlappingBudgets` double-count prevention, `FinancialAggregations.categoryTotals`, `InsightsScreen` (with expandable subcategory breakdown), `StatisticsScreen` (`By Category` / `By Subcategory` toggle), `WrappedScreen` (`getWrappedData`), `PdfReportService` (parent roll-up + indented subcategory rows), and `ExportScreen` Excel export (`Category` + `Subcategory` columns).
  - Updated `BackupValidator`, `AppDatabase._repairOrphanSubcategories`, and `_SelectiveRestoreSheet` (`recurring -> categories` dependency).
- **Transfer Category Enforcement & Leak Fix (#26 comment)**:
  - Enforced `'sys_transfer'` (`Transfer`) as the default and sole category for transfers across `TransferScreen`, `AddTransactionScreen`, `FinancialCalendarScreen`, `TransactionsScreen._bulkChangeCategory`, and `AppProvider.updateTransaction`, and added Schema v29 self-healing (`_repairTransferCategories`).
- **Chart Colour Palette Harmonization (#24)**:
  - Added `resolveCategoryChartColors` in `lib/theme/app_theme.dart` so `InsightsScreen` and `StatisticsScreen` pie charts, progress bars, and legends match each category's configured `colorValue` with dark/AMOLED contrast tuning and collision separation.
- **TrackWallet CSV Migration (#27)**:
  - Added `AppProvider.restoreTrackWallet` with RFC-4180 CSV parsing, smart parent category & subcategory mapping, paired/single-leg transfer handling (`sys_transfer`), atomic batch persistence, and pre-import safety snapshots.
  - Surfaced **Import from TrackWallet (.csv)** in both `BackupScreen` and `OnboardingScreen` (`_PageWelcome`).
- **Bangla (`bn`) Localization (#26 comment)**:
  - Added `lib/l10n/app_bn.arb` (`বাংলা`) and registered `বাংলা` in `SettingsScreen` and `OnboardingScreen`.
- **F-Droid & IzzyOnDroid Readiness (#6)**:
  - Disabled `dependenciesInfo` in `android/app/build.gradle`, allowed unsigned release builds when `key.properties` is absent, disabled runtime Google Fonts network fetching (`GoogleFonts.config.allowRuntimeFetching = false`), and added `fastlane/metadata/android/en-US/` store metadata.

## [1.2.2-hotfix] - 2026-10-24

### Full 7-Phase Audit Remediation (Financial Correctness, Concurrency, Backup Hardening, Theme & Reuse)
- **Phase 1 — P0 Money Correctness (`A1`–`A6`)**:
  - **Multi-Cycle Certificate Interest Catch-Up (`A1`)**: Fixed `Certificate.nextCollectionDateAt` date-only comparison (`today`), uncapped yearly collection days (`29`–`31`), and added `nextUncollectedPeriodDate` with a `while` loop in `_checkAndProcessCertificates` to process every elapsed payout period with its historical occurrence date.
  - **Loan Installment Settlement & Reversal (`A2`, `A2b`)**: Fixed `payLoanInstallment` so the newly inserted `LoanPayment` is not double-counted when checking `totalPaid >= principal`; added un-settlement (`isSettled = false`, reschedule reminder) when `deleteLoanPayment` drops total paid below principal.
  - **Transaction Currency Resolution (`A3`)**: Added `AppProvider.txCurrency(AppTransaction)` and `TransactionCurrencyResolver` to `periodTotals`, `categoryTotals`, and `dayTotals` so transactions with empty `currency` resolve via their account's currency instead of defaulting to main currency.
  - **Debit Card Currency Normalization (`A4`)**: Resolved debit card parent bank currency in `_txDelta`, normalized `t.currency` on debit-card redirect in `addTransaction`/`updateTransaction`, and resolved parent currency in `RecurringPaymentProcessor`.
  - **Cross-Currency Rate Guard (`A5`)**: Added `RatesUnavailableException` when `exchangeRates` are empty during cross-currency mutations, blocked cross-currency transfer submission in `TransferScreen` when rates are unavailable, and passed explicit `toAmount` into `AppProvider.transfer`.
  - **Paired Transfer Deletion Undo (`A6`)**: Updated `deleteTransactionWithUndo` to snapshot and restore all legs sharing `transferGroupId` along with their atomic balance deltas and transaction splits.
- **Phase 2 — P1 Concurrency & Integrity (`B1`–`B4`, `B10`)**:
  - **Serialized Account & Split Mutations (`B1`, `B3`, `B4`)**: Wrapped `addAccount`, `updateAccount` (using atomic `balanceDelta`), `deleteAccount`, `deleteAccountWithUndo` (and its undo callback), `saveTransactionSplits`, `_executeRecordNetWorthSnapshot`, `undoLastRestore`, `restoreBackupData`, `restoreSelective`, `_restoreGreenStash`, and `restoreSay` (with RFC-4180 CSV parsing) inside `_serializeMutation`.
  - **Atomic Transaction + Splits Persistence (`B3`)**: Added optional `splits` parameter to `addTransaction` and `updateTransaction`, and preserved `paidViaAccountId` and `certificateId` when editing transactions in `AddTransactionScreen`.
  - **Idempotent Manual Recurring Actions (`B10`)**: Guarded `markRecurringPaid` and `skipNextRecurring` with `RecurringPaymentProcessor.hasHistoryForDate` to prevent duplicate charges when racing with background auto-pay.
- **Phase 3 — P1 Backup & Restore Hardening (`B5`–`B9`, `B13`)**:
  - **Encrypted `.enc` Backup Restore (`B5`)**: Added `parseBackupBytes` and `onPasswordRequired` decryption flow across `AppProvider`, `BackupScreen`, and `OnboardingScreen`.
  - **Post-Import Legacy Data Repair (`B6`)**: Extracted idempotent `AppDatabase.runDataMigrationDataFixes()` (repairing `D1` paired/single-leg transfers, `D2` orphan recurring history, `D3` positive credit card balances, and `D5` debit card balances/transactions) and invoked it automatically when restoring `< v28` backups.
  - **Selective Restore Validation & Dependencies (`B7`)**: Routed `restoreSelective` through `BackupValidator.validate`, re-seeded system categories after category imports, and auto-selected `accounts` + `categories` when `transactions` is checked in `_SelectiveRestoreSheet`.
  - **`net_worth_snapshots` Backup Table (`B8`, `B13`)**: Unified `AppDatabase.currentSchemaVersion = 28` and added `net_worth_snapshots` as the 18th backup table in `AppDatabase.backupTables` and `BackupValidator.knownTables`.
  - **Pre-Restore Safety Snapshot Abort Guard (`B9`)**: Validated settings payload before database wipe and aborted restore with `StateError` if both primary and fallback safety snapshots fail.
- **Phase 4 — P1/P2 Calculation Polish (`B11`, `B12`, `C1`–`C13`)**:
  - **Credit Card Statement Carry-Over & Minimum Floor (`B11`)**: Carried unpaid prior-cycle debt into `statementBalance` and enforced a `25.0` minimum payment floor (capped at statement balance).
  - **Certificate Transaction Guard (`B12`)**: Narrowed legacy certificate transaction deletion matching in `deleteCertificate` and guarded certificate-linked (`isInvestment`) transactions in `TransactionsScreen` and `HomeScreen` with a dialog linking to `CertificateDetailScreen`.
  - **Analytics & Budget Accuracy (`C1`–`C13`)**: Made `InsightsScreen` category anomalies split-aware (`C1`), included `paidViaAccountId` in `StatisticsScreen` account filter (`C2`), converted lent/borrowed totals via `convertToMain` in `YearlyAnalysisScreen` (`C3`), normalized weekly budgets (`* 52 / 12`) with `budgetEffectiveAllowance` in `InsightsScreen` (`C4`), used elapsed days for current-month daily average in `FinancialCalendarScreen` (`C5`), guarded brand-new budget rollover against synthetic prior-period deficits (`C6`), keyed budget alerts to `getCurrentPeriodStart` (`C7`), passed user's `defaultCurrency` into `RecurringPaymentProcessor` (`C8`), normalized singular `freqUnit` values and leap-year Feb 29 dates (`C9`, `C10`), and surfaced `periodLoanPaymentsTotal` in `InsightsScreen` (`C11`).
- **Phases 5–7 — Code Hygiene, Shared Theme Constants, Reusable Widgets & Documentation (`D1`–`D8`, `E`)**:
  - Centralized semantic colors (`kSuccessColor`, `kDangerColor`, `kCertificateColor`, `kWarningColor`, `kAssetsColor`, `kGoldColor`), `paceTierColor`, `hairlineBorderColor`, and `isAmoledSurface` in `lib/theme/app_theme.dart` (`D1`, `D3`, `D4`).
  - Added reusable `SheetShell`, `StatusBadge`, and `TypeToggleChips` (with dark/AMOLED-safe unselected tints) in `lib/widgets/shared_widgets.dart` (`D2`, `D5`), and centralized `nextMonthlyReminderOccurrence` in `lib/services/date_scheduling.dart` (`D5.4`).
  - Removed dead code (`seedColor`, `TransactionSkeleton`, `shimmer` dependency, unused SQL aggregation methods in `DBHelper`/`AppDatabase`) and moved `DataCheckService` to `test/helpers/data_check_service.dart` (`D6`).
  - Fixed WorkManager disabled auto-backup return status (`result.success || result.skipped`) to prevent retry storms (`D8`) and documented all 19 low-comment files to `>= 5.3%` comment density (`E`).

### Transfer Origin Fix, Credit Card Available Limit, Pure AMOLED Theming & Upcoming Recurring Installments
- **Transfer Accounts Normalization**:
  - Removed internal account filtering from `AccountCardPicker`, ensuring it transparently displays whatever accounts are passed to it.
  - Standardized transfer accounts in `TransferScreen` to filter strictly against cards and physical gold (`!a.isCard && !a.isGold`), making all liquid bank accounts, cash, digital wallets, and savings accounts normally selectable as both origin and destination without restrictions.
- **Credit Card Available Limit on Home Screen**:
  - Added an `"Available: <amount>"` limit indicator directly below card balances in the Home Screen cards carousel for credit accounts with configured credit limits.
  - Automatically respects balance privacy obfuscation (`hideBalance`), displaying `"Available: • • •"` when hidden.
  - Enlarged card carousel container height to `124` to prevent vertical layout overflows.
- **Pitch-Black AMOLED Theming for Popups, Dialogs & Menus**:
  - Centralized popup surface rendering via `popupSurfaceColor(cs)` and `popupBorderSide(cs)` in `AppTheme`.
  - In AMOLED black mode (`brightness == dark` and `surface == black`), all dialogs, bottom sheets, date pickers, time pickers, popup menus, and dropdowns adapt to pitch black (`#000000`) with a subtle `outlineVariant` border (`alpha: 0.45`).
  - Configured global Material 3 theme properties (`dialogTheme`, `bottomSheetTheme`, `datePickerTheme`, `timePickerTheme`, `popupMenuTheme`, `dropdownMenuTheme`, `menuTheme`) to ensure uniform theme adaptation without manual per-widget overrides.
  - Harmonized custom sheets and dropdowns (`PresetSheet`, `CertificateSheet`, `CreditCardSettlementSheet`, `SelectiveBackupSheet`, `SelectiveRestoreSheet`, `LoanSheet`, `LogPaymentSheet`, `_AddTypeSheet`, `AppDropdownFormField`, `AppDropdown`).
- **Recurring Installment Schedule & Upcoming Payments**:
  - Added `upcomingPaymentDates` calculation getter to `RecurringPayment` returning chronological dates up to `endDate` constrained by `remainingPayments`.
  - Transformed `RecurringDetailScreen` body into a cohesive scrollable view preventing overflow.
  - Displayed an **Upcoming Payments** schedule section above **Payment History** for installment payments, featuring installment sequence numbers (`#i of N`), formatted dates, and amount.
  - Embedded quick actions on the next due installment: **Pay** (executes immediate payment and refreshes history) and **Skip** (prompts confirmation dialog and advances next due date).

### Enterprise Data Integrity, Financial Aggregations & Safety Architecture
- **Reactive Cross-Screen Transaction & Account State Synchronization**:
  - **Immutable Collection Publication**: Replaced in-place mutations of `transactions` and `accounts` in `AppProvider` with fresh immutable list allocations on `addTransaction`, `updateTransaction`, `deleteTransaction`, `deleteTransactionWithUndo`, `deleteAccountCascade`, `deleteCertificate`, and `_patchAccountBalance`.
  - **Cross-Screen Deletion & Edit Reactivity**: Resolved cross-screen synchronization stale caches where transactions added or deleted in `HomeScreen` remained visible in `TransactionsScreen` until app restart (and vice-versa).
  - **Defensive Memoization Invalidation**: Hardened `HomeScreen`, `TransactionsScreen`, and `StatisticsScreen` cache signatures with collection length and revision markers, guaranteeing instant recalculation across all tabs.
  - **Material Splash Conformity**: Wrapped recent transaction dismissible list items in `Material(type: MaterialType.transparency)` in `HomeScreen`, resolving framework debug assertion warnings for decorated list containers.
- **Enterprise Financial Data Integrity & Mutex System**:
  - **Zone-Based Mutex**: Implemented a re-entrant-safe async mutation mutex in `AppProvider` (`runZoned` with `#expMutex`) replacing race-prone counter locks and serializing all financial mutations without deadlocks.
  - **Complete Mutation Coverage**: Wrapped all financial mutations across savings goals, loans, and installments inside `_serializeMutation`.
  - **Atomic Balance Updates**: Transitioned transaction, transfer, lent money, loan, and savings goal balance adjustments to direct SQL atomic updates (`AppDatabase.applyBalanceDelta`, `applyTransactionEdit`), eliminating read-modify-write race conditions.
  - **Schema v28 Migration & Transfer Pairing**: Upgraded Drift database schema to version 28, adding `paid_via_account_id` and `certificate_id` to `transactions`, and `currency` to `lended_money`. Hardened legacy transfer migration to pair only transactions with matching opposite counterparts, retaining unpaired legacy records for user review.
- **Pure Financial Aggregations Engine (`lib/providers/aggregations.dart`)**:
  - **Centralized Cash Flow Logic**: Isolated financial aggregation calculations (`periodTotals`, `categoryTotals`, `dayTotals`, `isExcludedFromTotals`) into a standalone, pure Dart module.
  - **Strict Cash Flow Isolation**: Enforced strict exclusion of internal transfers (`isTransfer`), certificates/investments (`isInvestment`), and excluded accounts from income/expense statistics, cash flow summaries, and budget consumption.
  - **Global Consumer Integration**: Re-routed `AppProvider`, `HomeScreen`, `StatisticsScreen`, `TransactionsScreen`, `InsightsScreen`, and `PdfReportService` through the unified aggregation engine.
- **Idempotent Recurring Payments & Battery-Efficient Background Processing**:
  - **Transactional Processing**: Created `RecurringPaymentProcessor` guaranteeing transactional idempotency by recording history and updating occurrences inside atomic database transactions.
  - **Next-Due Auto-Pay Timer**: Replaced battery-draining continuous 1-minute periodic timer with a scheduled one-shot next-due timer.
  - **History Recovery on Undo**: Enabled full restoration of recurring payment history entries when undoing a deletion.
  - **Payment Redirection**: Automatically redirects debit-card recurring payments to linked bank accounts.
  - **Workmanager Background Dispatch**: Integrated `RecurringPaymentProcessor` and daily scheduled auto-backup tasks into `WorkmanagerService` (running daily at 02:00).
- **Credit Card Liability Semantics & Field Sanitization**:
  - **Liability Storage**: Credit card balances are consistently stored as negative liabilities, presenting owed amounts clearly to users and preventing positive balances from inflating cash totals.
  - **Stale Field Clearing**: Ensured credit-specific fields are cleared when account types change away from credit.
  - **Statement Refinement**: Removed hardcoded 25.0 USD minimum payment fallback and excluded transfers from statement billing cycles.
- **Budget Alert Throttling & Net Worth Debounce**:
  - **Throttled Budget Alerts**: Throttled budget exceeded notifications to fire once per period (monthly/weekly), eliminating repetitive alert spam on edits.
  - **Net Worth Component Sum**: Added active certificate assets to `NetWorthSnapshot.totalAssets` ensuring sum consistency (`totalAccounts + totalAssets == netWorth`), and debounced snapshot evaluations.
- **Pre-Restore Safety Snapshots & Validation Engine**:
  - **Pre-Flight Validation**: Implemented `BackupValidator` generating `RestorePreview` to detect schema version mismatches, table counts, and potential orphan references before restoration.
  - **Selective Restore Protection**: Enforced strict refusal of selective backup files in Full Restore mode to prevent unintended table truncation.
  - **Safety Snapshots & Undo**: Automatically creates rolling local pre-restore snapshots (`expensy_prerestore_<ts>.json`, keeping the 3 most recent) allowing one-tap undo of restored backups.
- **Strict UI/Database Decoupling & Hygiene**:
  - Removed direct `DBHelper` and `AppDatabase` calls from all UI screens (`insights_screen.dart`, `backup_screen.dart`, `recurring_detail_screen.dart`).
  - Achieved 0 direct DB imports in UI verified by CI guard script (`tool/ci_guard.dart --enforce`).
  - Removed unused dependencies (`archive`, `cupertino_icons`).
  - Zero analyzer errors, warnings, or deprecations (`dart analyze`).

### Transaction Relogic, Transfer Hardening & Robust Backup/Restore Engine
- **Transaction & Transfer Relogic (Account vs. Card Responsibilities)**:
  - **Cards Reflect Linked Bank Balance**: In accordance with modern banking architecture where bank accounts hold the liquid balance and cards act as payment instruments, cards in `AddTransactionScreen` and `AccountCardPicker` now display their linked bank account's effective balance (`app.getEffectiveBalance(acc)`).
  - **Transfers Show Accounts Only**: Transfers in `TransferScreen` now filter exclusively to non-card liquid accounts (`!a.isCard && !a.isGold`), preventing cards from being selected as transfer origins or destinations and ensuring transfers occur directly between bank accounts, cash, digital wallets, or savings accounts.
  - **Spendable Account Selection**: In `AddTransactionScreen`, account selection defaults to spendable instruments (cards, cash, wallet, savings) or all accounts if no cards are registered, preventing invalid `_accountId = null` submissions.
  - **Numeric Keypad & Soft Keyboard Conflict Fix**: Added `keyboardType: TextInputType.none` and `FocusScope.of(context).unfocus()` on amount tap across `AddTransactionScreen` and `TransferScreen` to prevent Android soft keyboards from obscuring the custom `AppNumericKeypad`.
- **Fault-Tolerant Backup & Restore System**:
  - **Notification Service Safe Degradation**: Wrapped notification initialization, scheduling, and cancellation in defensive `try/catch` handlers across all reminder services (`DailyReminderService`, `CertificateReminderService`, `CreditReminderService`, `LoanReminderService`, `LendedNotificationService`, `BudgetNotificationService`). This prevents platform-specific `LateInitializationError` from aborting full database restore routines.
  - **File Parsing & UTF-8 Fallback**: Refactored `pickAndParseBackupFile` in `AppProvider` to read bytes directly from `PlatformFile.readAsBytes()` (with fallback to `File(path)`), accommodating scoped storage and paths without `.json` extensions. Added safe UTF-8 decoding fallback.
  - **Universal Backup Structure Detection**: Expanded known backup key recognition to all 17 schema tables (`loans`, `savings_goals`, `certificate_records`, etc.) and metadata flags (`selective`, `version`), preventing valid backups from being misidentified as foreign or corrupted.
  - **Selective Backup Sheet Routing**: Restoring a selective backup file now automatically routes directly to `_SelectiveRestoreSheet`, displaying category checkboxes and preventing accidental execution of full `importAll()` that would delete unselected tables.
  - **Accurate Error Messaging**: Replaced generic "corrupted file" error toast with specific localized error messages showing underlying exceptions.

### Comprehensive Fintech UI/UX Polish, Core Reusability & Functional Hardening
- **Account Carousel Ordering Persistence**:
  - Implemented asynchronous batch account order persistence in SQLite (`AppDatabase.updateAccountOrder`) and `DBHelper.updateAccountOrder`.
  - Updated `AppProvider.reorderAccounts` to persist user-arranged carousel order to `order_index` in SQLite, ensuring custom carousel layouts remain intact across app closes and restarts.
- **Category Sheet Status Bar Safe Padding**:
  - Added `SafeArea(top: true)` and top clearance inside `_CategorySheet` along with `useSafeArea: true` to prevent top header elements, drag handles, and titles from sliding behind the Android device status bar icons and clock.
- **Reusable Fintech Component Suite (`fintech_components.dart`)**:
  - `FintechReminderToggle`: Standardized reusable container for reminder toggles with leading icon, title, subtitle, adaptive switch, and collapsible custom content.
  - `FintechDateField`: Unified date selection field styled with `InputDecorator`, calendar icon, and date picker modal.
  - `FintechSummaryChip`: Reusable metric chip with tinted background, border styling, and uppercase labels.
  - `CardExpiryInputFormatter`: Automatic slash formatter for card expiry dates (`MM/YY`) automatically inserting `/` after 2 digits.
  - `FintechDialog`: Standardized modern dialog with 24px border radii, tinted icon containers, high-contrast typography, and adaptive primary/destructive buttons.
- **Add Button Accent Color Synchronization**:
  - Matched `FintechFab` action buttons across all sub-tools to their respective page icon colors:
    - Wishlist: `Color(0xFF7D5260)`
    - Lent Money: `Color(0xFFE65140)`
    - Assets: `Color(0xFF1565C0)`
    - Loans: `Color(0xFF4A148C)`
- **Unified Info Cards in Lent Money & Assets**:
  - Aligned summary statistics rows in `LendedScreen` and `AssetsScreen` with the modern `FintechSummaryChip` layout from `LoansScreen`.
- **Time Deposits (Certificates) Form Polish & Empty State**:
  - Upgraded date selectors in `CertificateSheet` to `FintechDateField` matching Loans.
  - Integrated `FintechReminderToggle` in Time Deposits form.
  - Removed central piggy bank icon from `CertificatesScreen` and modernized empty state copy to match Loans.
- **Card Expiry Auto-Formatting**:
  - Attached `CardExpiryInputFormatter` to card expiry date fields in `AccountsScreen`.
- **Backup & What's Included Synchronization**:
  - Added live counts for Time Deposits & Certificates to the "What's included" section in `BackupScreen`.
- **Default App Theme on Fresh Install**:
  - Updated `AppSettings.themeMode` default to `'system'` (Follow System) on fresh installations.

## [1.2.2] - 2026-10-22

### Fintech UI Overhaul, Cards Separation & Time Deposits Restructure
- **Onboarding Fintech Aesthetics & Localization**:
  - Replaced generic Material buttons across all onboarding pages with custom `_FintechPrimaryButton` and `_FintechSecondaryButton` components featuring gradient fills, translucent glowing borders, tactile `AppHaptics` feedback, and prominent typography.
  - Redesigned Notification Permission step with localized copy across all 11 supported languages (English, Arabic, German, Spanish, French, Hindi, Italian, Japanese, Portuguese, Russian, Chinese) replacing hardcoded strings.
  - Ensured fluid responsive centering and spacing across mobile viewports.
- **Home & Accounts Cards Separation**:
  - Separated cards and accounts views on Home: The Home screen now features two distinct horizontal carousels:
    1. **Accounts Carousel**: Exclusively displays non-card liquid accounts (`!a.isCard`: Bank, Cash, Savings, Digital Wallet, Gold) with "+ Add Account" action tile.
    2. **Cards Carousel**: Exclusively displays all registered cards (`a.isCard`: Debit, Credit, Prepaid) with card numbers, contactless indicators, effective balances, and "+ Add Card" action tile.
  - Linked carousel "Manage →" actions with `accountsTabNotifier` to jump directly into the respective Accounts or Cards tab on `AccountsScreen`.
  - In `_RealWorldCard`, repositioned the card type indicator badge (Debit, Credit, Prepaid) immediately adjacent to the card name for clean visual grouping.
- **Time Deposits (Certificates) Financial Balance Restoral & UI**:
  - **Deletion Balance Recovery**: Deleting a time deposit now identifies and deletes all associated transactions (initial principal deduction expense tagged `[cert:id]` and collected yield income payouts), cleanly reversing account balance deltas via `applyDeleteTransactionWithBalance` and restoring the linked bank account to its pre-deposit balance.
  - **Redesigned Detail Page**: Completely revamped `CertificateDetailScreen` to match the structured layout of `LoanDetailScreen`, featuring a prominent balance summary card, visual maturity progress bar, 2-column key statistics grid with dividers, and early redemption / settled status indicators.
  - **UI Cleanups**: Removed "track your high-yield" header text and central add button from `CertificatesScreen`. Replaced bottom-right action button with a unified `FintechFab`.
  - **Rounded Dropdowns**: Added 16px corner radius and modern border styling to the "interest collection" frequency dropdown menu.
  - **Payout Reminders**: Added customizable reminder time selection and a "Reminder 2 days before" toggle with Drift schema bump to v27 (`reminder_early_enabled`). Registered background notification delivery through `CertificateReminderService`.
- **Settings & Category Layout Polishing**:
  - Compacted the "Week starts on" dropdown menu button in Settings with dense padding and scaled font sizing, preventing overlap with the adjacent auto-backup toggle and outer borders.
  - Added safe status-bar top padding to the category creation and editing modal sheet to eliminate clipping under the device status bar.
- **App-Wide Fintech Dialog Modernization**:
  - Updated global `DialogThemeData` with 24px border radii, elevated container shapes, and subtle borders.
  - Modernized confirmation and delete dialogs across Accounts, Categories, Loans, Recurring, and Settings tabs with fintech warning badges and standardized primary/cancel action buttons.

### Migration & Upgrade Data Integrity Fixes (1.2.1 to 1.2.2)
- **Resolved Upgrade Data Loss & Crash Traps**:
  - Maintained complete backwards compatibility across Drift schema versions v1 through v26 with robust transactional `onUpgrade` migrations.
  - Placed legacy card balance migration (`migrateLegacyCardBalances`) securely within schema `onUpgrade` (`from < 27` / `from < 26`), guarded by exception-safe boundaries to guarantee data is preserved when upgrading from version 1.2.1 to 1.2.2.
  - Aligned database versioning and isolated initialization so `load()` never clears or overwrites existing user tables.
  - Ensured all background initializers (`NotificationBootstrap.init()`, `WorkmanagerService.initialize()`) have resilient error boundaries so the app launches instantly on upgrade without splash screen hangs.

### Bank Accounts & Cards Architecture Restructure (Issue #21)
- **Bank Accounts as Primary Asset Holders**:
  - Restored full configuration and asset balance fields directly to Bank Accounts (including initial balance, currency, and total balance exclusion toggle); eliminated obsolete `dontLinkToCard` toggle.
- **Dynamic Debit Card Balance Inheritance**:
  - Debit cards dynamically mirror and inherit their balance from the parent linked Bank Account (`app.getEffectiveBalance(a)`). Setting an independent initial balance on a debit card is prohibited and hidden.
  - Transactions performed on debit cards redirect their balance adjustments in SQLite (`AppDatabase._resolveTargetAccountId`) and in-memory cache directly to the linked Bank Account.
  - Excluded debit cards from `totalBalance` and `totalLiquidAccountsValue` aggregations to eliminate double-counting of bank funds.
- **Explicit Card Types Classification**:
  - Added dedicated card types: **Debit Card** (mirrors linked bank account), **Credit Card** (standalone revolving account with credit limit, debt balance, statement/due dates, payment reminders, and optional settlement bank account), and **Prepaid Card** (standalone card holding its own independent balance).
  - Card sheets and lists render distinct badges and visual indicators for Debit, Credit, and Prepaid types.
- **Dependency Guard on Account & Card Deletion**:
  - Guarded account and card deletion against active dependencies (recurring payments, loans, presets, linked debit cards), presenting actionable conflict warnings to prevent orphaned relational records.

### Time Deposits & Certificates Tool (Financial Tools)
- **New Financial Management Screen**:
  - Introduced "Time Deposits and Certificates" under Financial Tools in the More tab ([`CertificatesScreen`](lib/screens/certificates_screen.dart), [`CertificateDetailScreen`](lib/screens/certificate_detail_screen.dart), [`CertificateSheet`](lib/widgets/certificate_sheet.dart)).
- **Financial Certificate Model & Lifecycle**:
  - Drift schema v26 table `Certificates` tracking Certificate Name, Principal Amount, Currency, Start & End Dates, Annual Interest Rate (%), Collection Frequency (`daily`, `monthly`, `yearly`), Collection Day (1–31), Linked Bank Account for payouts, Payment Reminder toggle, Notes, settled status, and custom payout overrides.
  - Periodic payout calculation and maturity progression tracking.
- **Automated Payout Collection & Maturity Settlement**:
  - Evaluates due collection dates and auto-deposits yield payouts into the linked bank account as income transactions (`checkAndProcessCertificates()`).
  - Automatically matures certificates upon reaching end date, returning principal to the linked bank account, with full support for early redemption/breaking.
  - Factors active certificate principals into `totalWealthAssets` and `liveNetWorth`.

### Selective Backup & Granular Entity Restore
- **Targeted Domain Export & Restore**:
  - Added "Selective Backup..." and "Selective Restore..." features in [`BackupScreen`](lib/screens/backup_screen.dart) supporting 10 distinct domain categories: Accounts, Recurring Payments (with occurrence history), Loans, Assets, Certificates, Budgets, Wishlist, Lent Money, Categories, and Transactions.
  - Granular restore replaces only the selected entity tables in an isolated transaction without resetting the whole database or wiping existing accounts and transactions.
  - Full backward compatibility with complete `.expensy.json` backups and GreenStash imports.

### Navigation Metrics & Dynamic FAB Clearance (FAB_FIX_PLAN)
- **`NavMetrics` Architecture**:
  - Centralized responsive bottom navigation metrics in [`NavMetrics`](lib/utils/nav_metrics.dart) (`navBarHeight`, `navBarBottomMargin`, `fabBottomOffset`, `scrollBottomPadding`).
- **`NavBarFrame` Component**:
  - Floating navigation bar with dynamic inset handling that adapts automatically to 3-button navigation, gesture navigation, and Android edge-to-edge layouts.
  - Removed frozen outer `MediaQuery` from `main.dart` that previously prevented live inset updates.
- **`NavAwareFabLocation`**:
  - Custom FAB location dynamically floating above the floating navigation bar based on `NavMetrics.fabBottomOffset(context)` and locale text direction (LTR / RTL).
- **Dynamic Scroll Padding**:
  - Replaced hardcoded scroll padding with `NavMetrics.scrollBottomPadding(context)` across Home, Recurring, Accounts, and Budget tabs.

### Fintech Onboarding Redesign & Branching Workflow
- **7-Step Fintech Onboarding Wizard**:
  - Refactored onboarding into a modern, tactile sequence: Language Selection, Welcome Hero & Backup Restore, Name Input, Currency Selection, Account Setup, Debit Card Creation, and Notification Permission Request.
- **Dynamic Branching**:
  - Restoring a backup on Step 2 skips directly to Step 7 (Notification Permission Request).
  - Selecting "Bank" account navigates to Step 6.4 (Debit Card creation with live interactive realistic card preview); other account types or skipping routes directly to Step 7.
- **Validation & Fintech Aesthetics**:
  - Instant red validation error on empty name submission, clearing immediately upon typing.
  - Popular currency quick-select chips (`USD`, `EUR`, `EGP`, `GBP`, `SAR`, `AED`) plus searchable currency sheet.
  - 52px high-contrast pill action buttons with 16px corner radius and glassmorphic elevated cards.

### Unified Fintech Dropdown Styling
- Unified dropdown menus and selection pickers across the app with consistent fintech styling, rounded corners (16px/20px border radius), subtle surface elevation, and tactile haptic feedback.

### Financial Correctness & Core Engine Hardening
- **Signed Balance Aggregations**: Fixed balance totals to sum signed values rather than absolute values, properly treating credit balances and overdrafts as liabilities.
- **Mutex Write Serialization**: Protected state mutations with an async mutex queue (`_serializeMutation`) to prevent concurrent write race conditions.
- **Atomic Balance Mutations**: Added atomic SQL-level transaction and transfer methods (`applyTransactionWithBalance`, `applyTransferWithBalances`) in [`AppDatabase`](lib/database/app_database.dart).
- **Auto-Pay Catchup Loop**: Fixed multi-cycle auto-pay evaluation with proper historical occurrence dates and end-date boundary guards.
- **Encrypted Backups**: PBKDF2 (100,000 rounds) + AES-GCM-256 authenticated encryption with password prompt.

### 11-Locale Localization Parity
- Full string parity across all 11 supported locales (`en`, `ar`, `de`, `es`, `fr`, `hi`, `it`, `ja`, `pt`, `ru`, `zh`) with 0 untranslated strings.

### Financial Correctness, Power, Architecture & Security Hardening
- **Core Financial Correctness & Atomicity (Phase 1)**:
  - Fixed total balance calculation across [`AppProvider`](lib/providers/app_provider.dart) (`totalBalance` and `totalBalanceAll`) to sum signed balances (`convertToMain(a.balance, a.currency)`) rather than unsigned `balance.abs()`, correctly factoring credit card balances and overdrafts as liabilities.
  - Added async mutation queue (`_serializeMutation`) to serialize write transactions and eliminate concurrent read-modify-write race conditions.
  - Implemented atomic multi-row database operations in [`AppDatabase`](lib/database/app_database.dart) and [`DBHelper`](lib/database/db_helper.dart): `applyTransactionWithBalance`, `applyTransactionUpdateWithBalance`, `applyTransactionDeleteWithBalance`, and `applyTransferWithBalances`.
  - Added in-memory cache patching (`_insertTransactionInMemory`, `_updateTransactionInMemory`, `_deleteTransactionInMemory`, `_patchAccountBalanceInMemory`) to eliminate redundant full DB reload sweeps (`load()`) on transaction CRUD.
  - Updated `markRecurringPaid` to accept `occurrenceDate` and fixed `checkAndProcessAutoPay()` with multi-cycle catchup loop and `endDate` boundary guard.
  - Added deletion blocking validation (`getAccountDeletionBlockReason`) and atomic account snapshot & undo restoration (`deleteAccountCascade` / `restoreAccountSnapshot`) preventing orphan recurring rules and transactions.

- **Notifications & Battery Power Optimization (Phase 2)**:
  - Created [`NotificationBootstrap`](lib/services/notification_bootstrap.dart) to consolidate notification channel setup and timezone initialization into a single unified pass during app startup.
  - Integrated `workmanager: ^0.5.2` with [`WorkmanagerService`](lib/services/workmanager_service.dart) for background periodic auto-pay checks (12-hour periodic cadence with battery constraint).
  - Replaced continuous 1-minute periodic timer with dynamic one-shot `scheduleNextAutoPayTimer()` waking only when the earliest scheduled auto-pay task is due.
  - Debounced home widget updates with 750ms trailing window in `updateHomeWidgets()` and masked widget balances with `'••••••'` when `hideBalance` is active.
  - Throttled budget alerts in `_checkBudgetAlert` to alert only once per budget period.
  - Standardized notification permission requests with floating snackbar alerts via [`NotificationPermissions.ensure`](lib/utils/notification_permissions.dart).

- **Performance & Screen Architecture (Phase 3)**:
  - Implemented lazy tab instantiation in [`MainShell`](lib/screens/main_shell.dart): non-initial tabs are held as lightweight placeholders until their tab is visited.
  - Cleaned up `tabIndexNotifier` listener in `MainShell.dispose()` to prevent memory leaks across hot reloads and shell disposal.

- **Schema v26 Transfers Model (Phase 4)**:
  - Added `transfer_group_id` column to `transactions` table in [`tables.dart`](lib/database/tables.dart) and updated [`models.dart`](lib/models/models.dart).
  - Bumped schema version to `26` with migration adding indexes (`idx_tx_date`, `idx_tx_account`, `idx_tx_category`, `idx_tx_transfer_group`) and backfilling legacy transfer pairs.
  - Updated aggregations across `budgetSpentInPeriod`, `monthTotalExpense`, `monthTotalIncome`, `getWrappedData`, and analytics screens to exclude transfer pairs.
  - Implemented paired transfer edits and atomic paired deletion in [`AppProvider`](lib/providers/app_provider.dart).

- **Accessibility & i18n (Phase 5)**:
  - Removed restrictive `accessibleNavigation: false` MediaQuery override from [`main.dart`](lib/main.dart).
  - Wrapped navigation bar destinations in `Semantics` with labels, tooltips, and button traits for screen readers.

- **Encrypted Backups (Phase 6)**:
  - Added `cryptography: ^2.7.0` and created [`BackupEncryptionService`](lib/services/backup_encryption_service.dart) implementing PBKDF2 (100,000 rounds) + AES-GCM-256 authenticated encryption.
  - Added password prompt modal to [`BackupScreen`](lib/screens/backup_screen.dart) for optional encrypted backup creation and password entry on encrypted restore.
  - Implemented pre-restore database snapshot with automatic rollback if restore encounters format or corruption errors.

- **Android Toolchain & Packaging**:
  - Migrated `plugins/workmanager` to Android Gradle Plugin 9.1.0 Built-in Kotlin DSL and removed deprecated Flutter v1 embedding APIs (`ShimPluginRegistry`, `PluginRegistrantCallback`, `Registrar`).
  - Compiled and verified production split APKs (`arm64-v8a`, `armeabi-v7a`, `x86_64`) signed with release keystore.

- **Hygiene & Build Hardening (Phase 0)**:
  - Removed machine-specific `org.gradle.java.home` from `android/gradle.properties`.
  - Enforced fail-closed release signing in `android/app/build.gradle` requiring `key.properties`.
  - Removed unused permissions `USE_EXACT_ALARM` and `READ_MEDIA_IMAGES` from `AndroidManifest.xml`.
  - Fixed 32-bit integer notification ID overflow in `CreditReminderService`.
  - Removed dead `showAddTransactionTypeSheet` and obsolete packages (`archive`, `cupertino_icons`).

## [1.2.0.0.31] - 2026-10-03

### Performance, Battery & Code Cleanups
- **Dead Code & Legacy Database Boilerplate Removal**:
  - Pruned ~700 lines of obsolete `sqflite` raw SQL database opening and migration logic from [`DBHelper`](lib/database/db_helper.dart), solidifying it as a lightweight static facade delegating exclusively to Drift's isolate-backed [`AppDatabase.instance`](lib/database/app_database.dart).
  - Streamlined undo handlers in [`AppProvider`](lib/providers/app_provider.dart) (`deleteLendedPersonWithUndo`, `deleteRecurringWithUndo`, `deleteWishlistWithUndo`) to perform targeted in-memory updates and precise mutations rather than redundant full database reload sweeps (`await load()`).
- **Battery & Background Execution Optimizations**:
  - Added lifecycle-aware timer pausing via `WidgetsBindingObserver` in [`MainShell`](lib/screens/main_shell.dart). When the app is in `paused` or `detached` states (in the background or screen off), [`AppProvider._autoPayTimer`](lib/providers/app_provider.dart) is cancelled. Upon returning to the foreground (`resumed`), auto-pay checks execute immediately and the timer resumes, preventing CPU wakeups while the app is idle.
  - Implemented request attempt tracking and retry throttling cooldown in [`ExchangeRateService`](lib/services/exchange_rate_service.dart). Stale cache refreshes now enforce a minimum 15-minute retry interval on connection errors, conserving network radio power and battery on unstable connections.
- **Rendering & Screen Performance Optimizations**:
  - Implemented memoized filtering cache (`_getFilteredItems`) in [`TransactionsScreen`](lib/screens/transactions_screen.dart). Prevents running multi-table sequential filter passes over thousands of transactions, lended items, savings contributions, and loan payments on ephemeral widget rebuilds.
- **Architecture & System Documentation**:
  - Added [`STRUCTURE.md`](STRUCTURE.md) containing comprehensive database ERD diagrams (Drift schema v25), high-level system layers, cold/warm start sequences, complete application navigation flows, core business mutation pipelines, and resource management strategies.
  - Established a mandatory project rule across [`AI_INSTRUCTIONS.md`](AI_INSTRUCTIONS.md) and [`CLAUDE.md`](CLAUDE.md) requiring automatic updates to all 5 core documentation files (`README.md`, `CHANGELOG.md`, `CLAUDE.md`, `AI_INSTRUCTIONS.md`, and `STRUCTURE.md`) after every message execution / code update.

- **Unlinked Bank Account Selection in Transactions & Transfers**:
  - Fixed an issue in [`AccountCardPicker`](lib/widgets/shared_widgets.dart) where bank accounts with "Don't link to card" (`dontLinkToCard: true`) were excluded due to an unconditional `a.type != 'bank'` filter. Updated the filter to `a.type != 'bank' || a.dontLinkToCard`, enabling unlinked bank accounts to appear in account selectors across Add Transaction (`AddTransactionScreen`), Transfers (`TransferScreen`), Recurring Payments (`RecurringScreen`), Presets (`PresetSheet`), and Loans (`LoansScreen`, `LoanDetailScreen`).
- **Floating Action Button (FAB) Navigation Bar Clearance & Spacing**:
  - Increased the gap between the Add (`+`) Expandable FAB and the floating navigation bar by 3 pixels (offset increased from `bottom: 72` to `bottom: 75`, with `right: 4`) across the Home (`HomeScreen`), Recurring (`RecurringScreen`), Budget (`BudgetScreen`), and Accounts (`AccountsScreen`) screens for improved visual clearance.
- **Keyboard Avoidance in Modal Bottom Sheets (Wishlist, Lent Money, Assets)**:
  - Fixed soft keyboard occlusion in the Wishlist item sheet (`_WishSheet` in `lib/screens/wishlist_screen.dart`), Lent Money Person sheets (`_PersonSheet` in `lib/screens/lended_screen.dart` and `_EditPersonInlineSheet` in `lib/screens/lended_person_screen.dart`), and Lended entry sheet (`_EntrySheet` in `lib/screens/lended_person_screen.dart`) by replacing static bottom padding with dynamic keyboard insets (`MediaQuery.viewInsetsOf(context).bottom + 16`).
  - Fixed Assets bottom sheet (`_AssetSheet` in `lib/screens/assets_screen.dart`) by removing the conflicting static `ConstrainedBox(maxHeight: size.height * 0.85)` constraint that previously forced the sheet title and name fields off-screen when the keyboard expanded. The sheet now lifts smoothly above the keyboard and scrolls comfortably.
- **Git Ignore Rules**:
  - Added `.metadata`, `artifacts/`, `analysis_options.yaml`, `devtools_options.yaml`, and `untranslated.json` to `.gitignore`, keeping development and local analysis metadata untracked.
- **Home Screen FAB Accent Color**:
  - Matched the Home screen Expandable FAB color to the Home navbar tab color (`tabBlue`: `#1972E8` light mode, `#64B5F6` dark mode), creating visual parity with the Recurring (`tabPurple`), Accounts (`tabOrange`), and Budgets tabs.

### Changed & Updated
- **Flutter, Gradle, AGP & Kotlin Toolchain Modernization**:
  - Upgraded Flutter SDK to `3.47.6` (Dart `3.13.5`).
  - Upgraded Gradle distribution wrapper to `9.3.1` (from `8.11.1`).
  - Upgraded Android Gradle Plugin (AGP) to `9.1.0` (from `8.9.1`).
  - Upgraded Kotlin Gradle Plugin (KGP) to `2.4.0` (from `2.1.0`).
  - Configured Gradle daemon to use JDK 21 LTS (`jdk-21.0.12`).
  - Migrated app to AGP 9.0+ **Built-in Kotlin**: removed legacy `kotlin-android` plugin and deprecated `kotlinOptions` block from `app/build.gradle`, and enabled `android.builtInKotlin=true` in `gradle.properties`.
  - Resolved AGP 9 deprecation warnings for `app`, `dynamic_color`, and `home_widget` (migrated `home_widget` to Built-in Kotlin build script via local override in `plugins/home_widget`).
  - Removed deprecated `synthetic-package: false` from `l10n.yaml`.
  - Upgraded Android `desugar_jdk_libs` to `2.1.5` in `android/app/build.gradle` for optimized Java 8+ API desugaring on Android 5.0–7.1.
  - Added native R8/Proguard rules in `android/app/proguard-rules.pro` for `drift` and `sqlite3_flutter_libs` to safeguard native FFI reflection in minified release builds.
  - Disabled legacy Jetifier (`android.enableJetifier=false` in `android/gradle.properties`), reducing Android Gradle build and compilation times.
  - Hardened `google_fonts` (`>=8.2.1 <9.0.0`) and `dynamic_color` (`>=1.9.0 <2.0.0`) version ranges to prevent type collisions with experimental `material_ui` decoupled packages while allowing non-breaking patches.
  - Maintained 100% build health with zero analyzer issues, all 79 tests passing, and verified debug, release, and split-per-ABI APK compilation (`app-arm64-v8a-release.apk`, `app-armeabi-v7a-release.apk`, `app-x86_64-release.apk`).

### Added
- **Auto Pay on Due Date for Recurring Payments & Incomes**:
  - Added `autoPayEnabled` and configurable `autoPayTime` (defaults to 09:00) to `RecurringPayment` model, SQLite schema v25, and Drift tables.
  - Added interactive "Auto pay on Due date" toggle with custom time picker in `_RecurringSheet` and status indicators in `RecurringDetailScreen`.
  - Added real-time auto-pay execution in `AppProvider` triggered upon adding or updating recurring payments, startup `load()`, and via a continuous 1-minute periodic timer so recurring payments due today at the chosen time are processed immediately without delay.
- **Enhanced Fintech Floating Navigation Bar**:
  - Upgraded floating nav bar shell with elevated glassmorphic container border (`1.2px`), outer shadow blur, and clean geometry matching rounded-square indicators.
- **Right-Aligned Purpose-Built Floating Action Buttons (FABs)**:
  - Re-aligned FABs across Home, Recurring, Accounts, and Budgets to `endFloat` (`padding: EdgeInsets.only(bottom: 84, right: 4)`).
  - Fixed expandable action buttons popup alignment to animate directly above the FAB button anchored to the right rather than popping up from the center.

### Changed & Fixed
- **Home Page**:
  - Removed emoji next to user greeting.
  - Made the "Good morning, user" header (with hide eye icon) and Total Balance card a static top bar rather than scrolling with the rest of the page.
  - Fixed excessive whitespace below the status bar in Home and More tabs by removing redundant sliver app bars and nested status bar insets.
  - Updated Total Balance card gradient in Home to dynamically follow the Home navbar tab color (`Color(0xFF64B5F6)` in dark mode, `Color(0xFF1972E8)` in light mode).
  - Added `clipBehavior: Clip.antiAlias` to Recent Transactions container so swipe-to-delete slides stay cleanly clipped within the rounded card boundaries.
- **More Tab**:
  - Made "More" header and settings button a static top bar anchored to the top of the screen with smooth non-overlapping scrolling for cards below.
- **Yearly Analysis Screen**:
  - Removed full-screen loading spinner blocker so the screen renders immediately without flash.
- **Transactions Screen**:
  - Fixed long-press item selection layout jump by rendering selection controls directly inside `FintechHeader` instead of toggling an Android `AppBar`.
  - Styled selection mode with Fintech circular tactile action buttons matching the app theme.
  - Rounded item selection highlights (`BorderRadius.circular(14)`) across `_TxTile`, `_LendedTile`, and `_LoanPaymentTile`.
- **More Tab**:
  - Removed duplicate Settings card from "Preferences & Data", keeping Settings exclusively in the top right Fintech header.
  - Fixed content scrolling behind transparent status bar using pinned background barrier.
- **Yearly Analysis Screen**:
  - Deferred heavy multi-year projection loops until after route transition finishes, eliminating screen opening animation stutter.
- **Recurring Screen**:
  - Wrapped sub-filters in `AnimatedSize` with smooth curves to eliminate layout stutter when switching between Expenses and Income tabs.
- **Wishlist**:
  - Added delete with undo snackbar inside `_WishSheet` modal in addition to item card actions.
- **Unified App-Wide Add Button Redesign & Purpose-Built Positioning Rules**:
  - **Home Screen (`HomeScreen`)**:
    - Relocated Add FAB to **Center Bottom** (`floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat`) with dedicated vertical clearance (`padding: EdgeInsets.only(bottom: 84)`) and expanded scroll viewport bottom spacing (`150px`) so no cards are obscured.
    - Updated `ExpandableFab` to support centered alignment, frosted glass capsules, hairline borders, and glowing multi-stop shadows.
  - **Transactions Screen (`TransactionsScreen`)**:
    - Repositioned Add action into the **Top App Header** as a circular frosted tactile button (`FintechCircleButton`), located on the right adjacent to the advanced filters button on its left.
    - Removed bottom FAB from Transactions to provide completely unobstructed ledger scrolling.
    - Added bottom action sheet with rounded category avatars for swift selection between Expense and Income entries.
  - **Recurring, Accounts & Budgets Tabs (`RecurringScreen`, `AccountsScreen`, `BudgetScreen`)**:
    - Retained bottom positioning while upgrading FAB to the Modern Premium Fintech capsule aesthetic with tab-specific glowing accent colors (Royal Purple for Recurring, Amber/Orange for Accounts, Rose/Pink for Budgets).
    - Adjusted vertical clearance to `bottom: 84` to float cleanly above the floating navbar.
  - **Sub-Pages & Satellite Views (`AssetsScreen`, `CategoriesScreen`, `WishlistScreen`, `LoansScreen`, `LendedScreen`, `LendedPersonScreen`, `LoanDetailScreen`)**:
    - Replaced raw Material 3 FABs with `FintechFab` (squircle container with multi-stop gradient, glassmorphic hairline border, and soft glowing shadow) and `FintechExtendedFab`.
    - Increased list bottom clearance across all sub-screens to `110px-140px` for consistent viewport accessibility.
- **Complete App-Wide Modern Premium Fintech Visual Redesign (All 6 Tabs & Status Bar)**:
  - **Guaranteed High-Contrast Edge-to-Edge Status Bar (`AppTheme`, `MainShell`):**
    - Wrapped root application shell in `AnnotatedRegion<SystemUiOverlayStyle>` and configured `ThemeData.appBarTheme.systemOverlayStyle` with `statusBarColor: Colors.transparent`, ensuring system status bar indicators (clock, battery, Wi-Fi, notifications) maintain 100% visible, high-contrast brightness (`Brightness.dark` icons in light mode, `Brightness.light` icons in dark mode) edge-to-edge across all screens without solid AppBars cutting off the viewport.
  - **Modern Reusable Fintech UI Primitives (`lib/widgets/fintech_components.dart`):**
    - `FintechHeader`: Edge-to-edge transparent top header with status-bar safe padding, bold typography, contextual metadata subtitles, and frosted circular tactile action buttons (`FintechCircleButton`).
    - `FintechHeroCard`: Elevated multi-stop gradient cards with glassmorphic hairline borders, dynamic theme-adaptive backgrounds, and tap interactions.
    - `FintechSegmentedControl<T>`: Pill-shaped segmented control replacing legacy underlined TabBars with tactile haptic feedback.
    - `FintechContainedLedger`: Rounded group containers eliminating individual card visual clutter and grouping activity with sleek inset dividers.
  - **Transactions Tab Redesign (`TransactionsScreen`):**
    - Edge-to-edge transparent header with dynamic entry count and filter button.
    - Pill-shaped soft-fill search bar (`BorderRadius.circular(22)`).
    - Modern filter pills with Emerald Green glowing active state.
    - Date-grouped contained ledgers displaying humanized day headings (Today, Yesterday, Date) paired with daily net cash flow (`+/- amount`), enclosing transaction tiles with subtle inset dividers.
    - Elevated category icons (`BorderRadius.circular(14)`) across transactions, lent money, loan repayments, and goal contributions.
  - **Accounts & Cards Tab Redesign (`AccountsScreen`):**
    - Converted to stateful view with `FintechSegmentedControl<int>` (Accounts vs Cards).
    - Amber/Orange Net Liquidity Hero Card showing aggregated balance and live multi-currency metadata.
    - Transparent fintech header with account count and live exchange rate synchronization trigger.
    - Contained account cards and credit card settlement tiles with glassmorphic borders.
  - **Recurring Cash Flow Tab Redesign (`RecurringScreen`):**
    - Converted to `FintechSegmentedControl<int>` (Expenses vs Income) with Royal Purple accent.
    - Elevated Committed Cash Flow Hero Card showing monthly burn rate, weekly rate, and real-time monthly income vs expenses breakdown.
    - Modernized subscription vs installment filter cards and rounded recurring payment containers (`BorderRadius.circular(20)`).
  - **Budgets & Savings Goals Tab Redesign (`BudgetScreen`):**
    - Rose/Pink fintech header with active budget and goal counts.
    - Elevated Safe-to-Spend Allowance Hero Card displaying daily pacing, monthly remaining allowance, dynamic pacing indicator badges, and monthly progress bar.
    - Replaced legacy TabBar with `FintechSegmentedControl<int>` for Budgets vs Savings Goals.
    - Modernized budget and savings goal cards with rounded containers (`BorderRadius.circular(20)`), subtle glass borders, and pacing indicator rows.
  - **More Hub Redesign (`MoreScreen`):**
    - Modernized header to transparent `FintechHeader` with Ocean Teal accent and live tool count metadata.
    - Elevated Total Wealth & Net Worth Hero Card (`FintechHeroCard`) with live aggregated net worth, asset vs liability breakdown, and direct 1-tap shortcut to Net Worth screen.
    - Redesigned 2-column grid cards with rounded containers (`BorderRadius.circular(20)`), subtle surface fill, hairline borders, and 38px rounded category badge icons.
  - **More Tab Sub-Screens Redesign (All 14 Screens & Satellite Flows):**
    - **Analytics & Insights Suite:**
      - `NetWorthScreen`: Replaced legacy material cards with `FintechHeroCard`, rounded trend chart container, quick nav shortcuts container, snapshot history container, and `_SectionBreakdownCard` rounded fintech container.
      - `StatisticsScreen`: Transparent AppBar, rounded month nav pill container, modern `_StatCard` rounded containers, 6-month bar chart container, and expense pie breakdown container.
      - `InsightsScreen`: Transparent AppBars, Expensy Wrapped banner container, This vs Last Month comparison container, Daily Average container, Spending Forecast container, Expense-to-Income Ratio container, Top Categories container, Biggest Expense container, Category Trends container, 12-Month Trend Chart container, and Net Worth + Loans containers modernized to Fintech containers.
      - `FinancialCalendarScreen`: Transparent AppBar, modernized month navigation header, calendar grid heatmap container, and selected day ledger & breakdown container with smooth ink splash support.
      - `YearlyAnalysisScreen`: Transparent AppBar, modernized year selector container, metric summary cards, and `_MonthCard` modernized to rounded Fintech container with dynamic net flow indicator colors.
    - **Financial Tools Suite:**
      - `LoansScreen`: Transparent AppBar, modernized summary chips, and `_LoanCard` rounded Fintech container with transparent Material InkWell.
      - `LoanDetailScreen`: Transparent AppBar, replaced solid primary header with Fintech rounded hero container, modernized metadata stats grid, and payment history items in rounded containers.
      - `LendedScreen`: Transparent AppBar, modernized summary row container, updated `_SumCol`, and `_PersonCard` rounded Fintech container.
      - `LendedPersonScreen`: Transparent AppBar, replaced solid primary header with Fintech rounded hero container, and modernized `_EntryCard` with rounded container.
      - `WishlistScreen`: Transparent AppBar, modernized `_WishCard` with rounded container and subtle celebration border.
      - `AssetsScreen`: Transparent AppBar, modernized summary row container, updated `_SumCol`, and `_AssetCard` rounded container.
      - `CurrencyConverterScreen`: Transparent AppBar, modernized swap button, converted result container, rate info container, and `_CurrencyPill`.
    - **Preferences & System Suite:**
      - `CategoriesScreen`: Transparent AppBar, modernized `_CatTile` into rounded container.
      - `ExportScreen`: Transparent AppBar, modernized summary box container, `_DateCard`, and `_Banner`.
      - `BackupScreen`: Transparent AppBar, modernized Create backup container, Restore backup container, Import from other apps container, and What's included container.
      - `SettingsScreen`: Transparent AppBar, modernized Appearance Card, App Font Card, Currency Card, Language Card, Preferences Card, Profile Card, About Card, and `_ThemeCard` into rounded containers (`BorderRadius.circular(20)`).
    - **Satellite Detail Screens & Modals:**
      - `RecurringDetailScreen`: Transparent AppBar, replaced solid primary header with Fintech rounded hero container, modernized metadata stats grid, and payment history items in rounded containers.
      - `SavingsGoalDetailScreen`: Transparent AppBar, replaced solid top banner with Fintech rounded hero card, modernized contribution tiles in rounded containers.
      - `TransferScreen` & `AddTransactionScreen`: Transparent AppBars guaranteeing edge-to-edge status bar visibility.
- **Vibrant Multi-Color Floating Navigation Bar (`MainShell`)**:
  - Replaced monochrome solid white icons in the bottom navigation bar with dedicated, theme-adaptive semantic colors for each tab destination:
    - **Home (Tab 0):** Vibrant Blue (`#1972E8` in light mode, `#64B5F6` in dark mode).
    - **Transactions (Tab 1):** Emerald Green (`#2E7D32` in light mode, `#81C784` in dark mode).
    - **Recurring (Tab 2):** Royal Violet/Purple (`#8E24AA` in light mode, `#BA68C8` in dark mode).
    - **Accounts (Tab 3):** Amber/Gold/Orange (`#F57C00` in light mode, `#FFB74D` in dark mode).
    - **Budgets (Tab 4):** Rose/Pink (`#D81B60` in light mode, `#F06292` in dark mode).
    - **More (Tab 5):** Teal/Cyan (`#00897B` in light mode, `#4DB6AC` in dark mode).
  - **Dynamic Tab Highlight & Soft Unselected State:** Unselected icons render with a soft 60% opacity tint of their respective tab color for immediate distinction without visual clutter, while the selected icon renders with 100% opacity inside a matching softly tinted rounded-corner square indicator (`indicatorColor` adapts dynamically to `tabColor.withValues(alpha: 0.16–0.22)`).
- **Modern Premium Fintech Home Screen Redesign (`HomeScreen`)**:
  - **Dynamic Time-of-Day Greeting & Native Localized Date:** Replaced the static header with a contextual time-of-day greeting ("Good morning / afternoon / evening, [Name]") accompanied by dynamic time emojis (☀️, 🌤️, 🌆, 🌙) and locale-native formatted dates (`DateFormat.MMMMEEEEd`).
  - **Elevated Hero Balance Card:** Transformed the top section into an elevated fintech hero card with dark/light adaptive gradients, subtle glassmorphic borders, currency pill badge, and high-impact balance typography (`hideBalance` masking supported).
  - **Accessible Labeled Quick Actions Row:** Replaced the overcrowded top-right icon cluster with a clean 4-button quick action row featuring circular tactile buttons with text labels for Transfer, Insights, Calendar, and Forecast (Yearly Analysis).
  - **Unified Monthly Cash Flow Card:** Replaced the 3 squished chips with a modern overview card featuring distinct Inflow and Outflow columns, real-time Net indicator badges, and a dynamic savings rate progress bar.
  - **Realistic Account Cards:** Redesigned the horizontal account carousel with realistic debit/credit card styling, card network and contactless antenna badges, cardholder last 4 digits (`•••• 1234`), gold weight stats, and converted currency amounts, alongside a dedicated "+ Add Account" card.
  - **Contained Activity Ledger:** Grouped recent transactions within an elegant rounded card container featuring category avatars, split transaction pill badges, clean item dividers, and a direct "See All →" shortcut.
  - **100% Comprehensive 11-Locale Localization:** Added all 12 new home keys (`home_goodMorning`, `home_goodAfternoon`, `home_goodEvening`, `home_transferAction`, `home_insightsAction`, `home_calendarAction`, `home_forecastAction`, `home_manage`, `home_seeAll`, `home_addAccount`, `home_monthlyOverview`, `home_savingsRate`) across all 11 languages (`en`, `ar`, `de`, `es`, `fr`, `hi`, `it`, `ja`, `pt`, `ru`, `zh`) with 0 untranslated strings.
- **Standalone Bank Accounts ("Don't link to Card", Schema v24)**:
  - Added a dedicated "Don't link to Card" toggle (`dontLinkToCard`) in Bank account creation/editing and Onboarding:
    - **Initial Balance & Exclude from Total:** When enabled, restores the starting/current balance field and the "Exclude from Total Balance" toggle for bank accounts (which are otherwise hidden under the assumption that card-linked bank balances are synthesized).
    - **Card Link Prevention:** Automatically excludes bank accounts with `dontLinkToCard == true` from card-linking selectors (`_AccountSheet` and `_CardSheet`), ensuring cards can only link to card-enabled bank accounts.
    - **Automatic Card Unlinking:** Editing an existing bank account and toggling "Don't link to Card" ON automatically unlinks any previously attached credit/debit cards in `AppProvider.updateAccount`.
    - **Onboarding Flow Integration:** Synchronized `_PageThree` (First Account) and `_finish()` in `OnboardingScreen` so users can create unlinked bank accounts with a custom starting balance and exclude preference, preventing subsequent cards in `_PageFour` from auto-linking to it.
    - **Database Migration:** Bumped schema version to `24` in `AppDatabase` (Drift) and `DBHelper` (SQLite) with an automated `dont_link_to_card` column migration and complete backup/restore serialization.
    - **Complete 11-Locale Localization:** Added `accounts_dontLinkToCard` and `accounts_dontLinkToCardDesc` across all 11 supported languages (`en`, `ar`, `de`, `es`, `fr`, `hi`, `it`, `ja`, `pt`, `ru`, `zh`).
- **100% Comprehensive App-Wide Localization Across All 11 Supported Languages**:
  - Full synchronization and coverage of 772 translation keys across all 11 supported languages: `en` (English), `ar` (Arabic), `de` (German), `es` (Spanish), `fr` (French), `hi` (Hindi), `it` (Italian), `ja` (Japanese), `pt` (Portuguese), `ru` (Russian), `zh` (Chinese).
  - Validated with `flutter gen-l10n` producing 0 missing/untranslated keys (`untranslated.json` evaluated to `{}`).
  - Extracted and localized remaining hardcoded strings across `AccountsScreen`, `TransactionsScreen`, `BudgetScreen`, `ExportScreen`, `LoansScreen`, `AddTransactionScreen`, `AssetsScreen`, `CategoriesScreen`, `HomeScreen`, `LendedPersonScreen`, `WishlistScreen`, `OnboardingScreen`, `PresetsCarousel`, `PresetSheet`, `SavingsGoalSheet`, `SavingsGoalDetailScreen`, `CreditCardSettlementSheet`, `NetWorthScreen`, `BackupScreen`, and `PdfReportService`.
  - Added new localized strings for confirmation dialogues, snackbar notifications with undo actions, card preview headers, settlement actions, statement cycle labels, and split-transaction validation errors.
- **Global Dedicated In-App Numeric Keypad & Calculator (`AppNumericKeypad`)**: Applied across every single numeric and monetary amount input in the entire application, eliminating Android system keyboard popups, lag, layout jumping, and viewport obstruction:
  - **In-App Calculator Engine with Percentage Calculation (`ExpressionEvaluator`):** Added a dedicated `%` key on the bottom-right of the keypad to calculate percentages seamlessly: direct percentages (`50%` $\rightarrow$ `0.5`), portion multiplication (`200 × 15%` $\rightarrow$ `30`), percentage markups and taxes (`100 + 15%` $\rightarrow$ `115`), and discount calculations (`100 − 20%` $\rightarrow$ `80`). Built-in real-time arithmetic operations (`+`, `−`, `×`, `÷`, `=`, `%`) with operator precedence parsing, evaluation preview, and haptic feedback.
  - **Compact Responsive Design:** Equipped `AppNumericKeypad` with a `compact: bool` mode (~200px height with 36px tactile button rows) specifically engineered for Material 3 modal bottom sheets and compact viewports.
- **Streamlined Quick Presets Carousel (`PresetsCarousel`)**: When presets exist, removed the duplicate "+ New" chip from the left of the horizontal scroll view, preserving a clean preset row alongside the header's "+ Add" button on the right.
  - **Complete 100% App-Wide Coverage:**
    - `AddTransactionScreen`: Main amount and multi-category split amounts.
    - `CurrencyConverterScreen`: Converted amount input with permanently docked keypad.
    - `PresetSheet`: Preset creation amount.
    - `SavingsGoalSheet`: Target savings goal amount.
    - `SavingsGoalDetailScreen` (`_ContributionSheet`): Contribution and withdrawal amounts.
    - `CreditCardSettlementSheet`: Custom settlement payment amount.
    - `BudgetScreen` (`_BudgetSheet`): Monthly budget allowance.
    - `LendedPersonScreen` (`_EntrySheet`): Lent and borrowed amounts.
    - `WishlistScreen`: Target price in `_WishSheet` and deduction amount in purchase dialog.
    - `AssetsScreen` (`_AssetSheet`): Asset valuation amount.
    - `TransactionsScreen` (`_AdvancedFilterSheet`): Minimum and maximum filter amounts.
    - `OnboardingScreen` (`_PageThree` & `_PageFour`): Initial account balance, card credit limit, and card amount used.
  - **Seamless Text/Keypad Focus Coordination:** Setting `readOnly: true` and `showCursor: true` eliminates system soft-keyboard popups on numeric fields, while tapping text fields (Title, Notes, Name) cleanly dismisses the numeric pad and restores the soft-keyboard smoothly.
- **Professional PDF Financial Report Generator (`PdfReportService`)**: Multi-page vector PDF financial statement generation built 100% offline with zero cloud tracking:
  - **Comprehensive Report Layout:** Features Expensy branding header, date range filter, base currency indicator, Executive Summary table (Total Inflow, Total Outflow, Net Savings, Savings Rate, Transaction count), Assets & Liabilities snapshot, Category Breakdown table with expense percentage allocations, and an Itemized Transaction Ledger with color-coded badges.
  - **ExportScreen Format Switcher:** Added a modern SegmentedButton to `ExportScreen` allowing users to toggle between Excel (.xlsx) and PDF Report (.pdf).
  - **Print, Preview & Share:** Integrated direct 1-tap print/preview sheets (`Printing.layoutPdf`), system share sheets (`Printing.sharePdf`), and local storage saving via platform file picker (`FilePicker.platform.saveFile`).
  - **Complete 11-Locale Localization:** Added `export_pdf*` keys across all 11 supported languages (`en, ar, de, es, fr, hi, it, ja, pt, ru, zh`).
- **Android App Shortcuts & Quick Settings Tile (`QuickAddTileService`, `shortcuts.xml`)**: Instant entry points directly from the Android operating system without navigating the full app first:
  - **Static App Shortcuts (`shortcuts.xml`):** Long-pressing the Expensy app launcher icon provides 1-tap shortcuts for Add Expense (`com.ma.expensy.ACTION_ADD_EXPENSE`), Add Income (`com.ma.expensy.ACTION_ADD_INCOME`), Transfer (`com.ma.expensy.ACTION_TRANSFER`), and Quick Presets (`com.ma.expensy.ACTION_PRESETS`).
  - **Theme-Adaptive Shortcut Icons:** Converted shortcut icons to Android Adaptive Icons (`ic_shortcut_expense`, `ic_shortcut_income`, `ic_shortcut_transfer`, `ic_shortcut_presets` in `res/drawable-anydpi-v26/` and fallback vectors in `res/drawable/`). The circular container background dynamically adapts to the device theme (`@color/shortcut_background` — light surface in light mode, dark surface in dark mode), while the refined line drawings adapt to pure black in light mode and pure white in dark mode (`@color/shortcut_icon_color`).
  - **"Quick Add" Quick Settings Tile (`QuickAddTileService`, `ic_qs_quick_add.xml`):** Dedicated quick tile in Android's notification shade for 1-tap quick expense logging titled "Quick Add" with Android 14+ (API 34) `PendingIntent` compatibility, featuring a theme-adaptive vector plus icon that dynamically adapts to pure black in light mode and pure white in dark mode (`@color/quick_tile_icon_color`).
  - **Dynamic Routing in `main.dart` & `MainActivity.kt`:** Automatically extracts intents on both cold starts and warm background resumes, seamlessly pushing slide-up routes to `AddTransactionScreen` (pre-configured for expense or income), `TransferScreen`, or opening `PresetSheet`.
- **"Expensy Wrapped" Monthly Story Digest (`WrappedScreen`)**: Spotify-Wrapped-style interactive monthly financial recap computed 100% locally from the on-device database:
  - **5 Interactive Story Slides:** The Big Picture (Inflows, Outflows, Net Saved, Savings Rate), Where Did It Go (dominant spending category and percentage share), Biggest Splurge (single largest expense highlight card), Hero Habit (Zero-Spend days count and discipline streak), and Shareable Monthly Receipt Card.
  - **Story Controls & Gestures:** 5-segment animated top progress indicators, left/right tap navigation, long-press to pause, and a 1-tap Replay button.
  - **Privacy-First Obscure Amounts Toggle:** A prominent "Hide amounts for sharing" action on the final receipt card replaces monetary figures with `***` while preserving percentages and streak stats for safe sharing on social media.
  - **Navigation Integration:** Prominently featured via an Expensy Wrapped banner card in `InsightsScreen` and as a permanent tool in `MoreScreen`.
  - **Full 11-Locale Localization:** Added all 22 `wrapped_*` keys across all 11 supported languages (`en, ar, de, es, fr, hi, it, ja, pt, ru, zh`).
- **Smart "Safe-to-Spend" Daily Budget Pacer (`BudgetPacingInfo`, `BudgetPacingStatus`)**: Replaces passive budget progress bars with actionable daily spending guidance:
  - **Mathematical Pacing Engine:** Computes real-time Safe Daily Allowance ($\frac{\max(0, \text{Allowance} - \text{Spent})}{\text{Days Remaining}}$) and Pacing Ratio ($\frac{\text{Spent} / \text{Allowance}}{\text{Elapsed} / \text{Total Days}}$) across monthly and 7-day weekly budget cycles.
  - **Dynamic Pacing Classification (`BudgetPacingStatus`):** Classifies spending into `onTrack` ($\le 1.0$, emerald), `caution` ($1.01 - 1.25$, amber), `overPaced` ($> 1.25$, coral/red), and `exceeded` (budget exhausted).
  - **BudgetCard Pacing Indicator (`_BudgetPacingRow`):** In `BudgetScreen`, category cards feature a dedicated pacing badge with status icon, safe daily spending rate, and remaining days.
  - **Budget Screen Summary Strip:** Top horizontal strip includes a live Safe-to-Spend aggregate chip alongside total budgeted, spent, and left-to-spend.
  - **HomeScreen Smart Pacer Integration:** Revamped the home Daily Pace card into an interactive Safe-to-Spend Daily Pacer card with visual status tinting, status badges, daily allowance, countdown, and 1-tap haptic navigation to the Budgets tab.
  - **Full 11-Locale Localization:** Added all necessary strings across all 11 supported languages.
- **Wishlist-to-Savings Goal Bridge ("Dream & Fund", Schema v23)**: Connects desires in the Wishlist directly to structured Savings Goals:
  - **Database Expansion:** Added `goal_id` to `wishlist` and `wishlist_item_id` to `savings_goals` tables with automatic migrations and backup interoperability.
  - **"Fund Item" 1-Tap Bridge:** Wishlist cards for unpurchased items feature a 1-tap "Fund Item" action that opens the goal creation sheet prefilled with the item's name and target price.
  - **Live Savings Progress & Quick Navigation:** Linked wishlist cards display real-time savings progress bars with itemized amounts and percentages, linking directly to `SavingsGoalDetailScreen`.
  - **Celebration State & "Buy Now":** When linked savings reach 100% or the goal completes, wishlist cards highlight with an emerald celebration border, celebration badge, and a prominent "Buy Now" button.
  - **Lifecycle Purchase & Account Deduction Flow:** Marking an item as purchased offers an interactive dialog to record an expense transaction, choose the funding account and category, deduct the balance, and complete the linked savings goal.
  - **Bidirectional Cascade Handling:** Deleting a savings goal safely unlinks its wishlist item, and deleting a wishlist item safely unlinks its savings goal.
  - **SavingsGoalDetailScreen Indicator:** Shows an emerald banner when a savings goal is linked to a wishlist item with current status.
  - **Full 11-Locale Localization:** Localized across all 11 languages.
- **Rollover (Envelope) Budgeting (Schema v22)**: Carries over unspent surplus or overspending deficits into subsequent budget periods:
  - **Calculation Engine:** Computes previous period's unspent surplus or deficit and adjusts current period allowance: $\text{EffectiveAllowance} = \max(0.0, \text{BaseBudget} + \text{Rollover})$.
  - **Visual Breakdown:** Budget cards display "Rollover" badges and itemized strips: *"Base: \$300.00 • Rollover (Aug): +\$45.00 • Total Available: \$345.00"*.
  - **Envelope Toggle:** Material 3 SwitchListTile in budget sheet allows enabling rollover per category.
  - **Notifications & Home Widget:** Budget alert thresholds and widget sync track dynamic effective allowances.
- **Credit Card Statement & Settlement Workflow (`CreditCardSettlementSheet`)**: Fully integrated statement billing cycle tracker and 1-tap bill payment workflow:
  - **Statement Billing Cycle Engine (`getCreditCardStatement`):** Calculates statement date, statement period expenses vs. unbilled charges, available credit, and credit utilization percentage ($\text{Current Outstanding Debt} / \text{Credit Limit}$).
  - **AccountsScreen Credit Card UI Overhaul:** Rendered cards in the "Cards" tab feature a multi-tier color-coded utilization progress bar (Green: $< 30\%$, Amber: $30\% - 70\%$, Red: $> 70\%$), statement cycle vs. unbilled breakdown, due date countdown with overdue/due-soon alerts, and an "All caught up" banner when debt-free.
  - **1-Tap Settlement Modal (`CreditCardSettlementSheet`):** Seamless bill payment sheet auto-selecting the user's linked/primary funding account, offering 1-tap choices (Full Statement Balance, Total Balance, Minimum Payment, or Custom Amount), performing an instant bank-to-card transfer, and rescheduling reminders.
  - **Credit Card Setup Parity:** Added Statement Day and Minimum Payment Amount fields to `_CardSheet` and `_AccountSheet`.
  - **Notification Synchronization:** Updated `CreditReminderService` to automatically cancel due reminders when a credit card's outstanding balance is paid in full.
  - **Full 11-Locale Localization:** Added `creditCard_*` keys across all 11 supported languages.
- **Wealth Management Engine & Net Worth Reactivation (`NetWorthScreen`, `NetWorthSnapshot`)**: Fully implemented accurate Assets vs. Liabilities financial mathematics in `AppProvider`:
  - **Assets Breakdown:** Liquid bank/cash/wallet balances (`totalLiquidAccountsValue`), physical gold spot valuation (`totalGoldValue`), fixed and financial assets (`totalAssetsValue`), and unsettled money lent to others (`totalLentMoneyValue`).
  - **Liabilities Breakdown:** Negative account balances / credit card debts (`totalDebtAccounts`), outstanding loan balances payable (`totalOutstandingLoanDebt`), and unsettled money borrowed from others (`totalBorrowedMoneyValue`).
  - **Live Net Worth:** Dynamically computed as $\text{Total Assets} - \text{Total Liabilities}$.
  - **Automated Daily Snapshots (`recordNetWorthSnapshot`):** Automatically captures and updates daily net worth snapshots in `net_worth_snapshots` on startup and on any balance-affecting transaction, transfer, account, loan, loan payment, asset, or debt change.
  - **Modernized Net Worth Screen (`NetWorthScreen`):** Revamped standalone view featuring a hero card with debt-to-asset ratio badges, interactive trend chart with multi-timeframe filter chips (`7D, 30D, 90D, 1Y, ALL`), touch tooltips, proportional visual distribution bars, itemized asset/liability cards with direct drill-down navigation, quick action shortcuts, and historical snapshot ledger with day-over-day deltas.
  - **Navigation Integration:** Prominently exposed `NetWorthScreen` in `MoreScreen` and updated the `InsightsScreen` Net Worth card with live assets/liabilities breakdown and 1-tap routing.
  - **Complete 11-Locale Localization:** Added `netWorth_*` keys across all 11 supported languages.
- **Split Transactions (Multi-Category Splitting, `SplitTransactionSheet`)**:
  - Distributed expense logging across multiple categories in `AddTransactionScreen` with live validation header (`Total | Allocated | Remaining`), 1-tap "Fill Remaining" balance auto-fill, individual split category selectors and note fields, and full integration with the docked `AppNumericKeypad`.
  - **Split Breakdown Bottom Sheet (`SplitTransactionSheet`):** Interactive inspection modal showing itemized breakdown with category dots, percentage allocation pills, item notes, and 1-tap edit navigation.
  - **Split-Aware Financial Aggregations:** `AppProvider.budgetSpent`, budget alert notifications, and `StatisticsScreen` category breakdown charts now itemize split transactions into their respective category amounts rather than lumping into a single category.
  - **Complete 11-Locale Localization:** Added localized translations for split transactions across all 11 languages.
- **Quick Presets & 1-Tap Transaction Logging (Schema v21, `PresetsCarousel`, `PresetSheet`)**: Added `transaction_presets` and `transaction_splits` tables with automated Drift schema migration from v20 to v21. Users can create reusable presets for frequent expenses (e.g., daily coffee, commute fare, lunch), log them with 1-tap directly from `HomeScreen` via `PresetsCarousel` (with instant Undo snackbar), and quick-fill `AddTransactionScreen` via preset chips. Includes full management modal `PresetSheet`.
- **Database Engine Upgrade to Drift (`AppDatabase`)**: Migrated database layer from legacy Sqflite to Drift (`drift: ^2.35.0` + `sqlite3_flutter_libs`) running asynchronously via Dart FFI in a background isolate, delivering type-safe queries, isolate multi-threading, and robust compile-time schema validation.
  - **Zero-Downtime Database Bridge:** `DBHelper` now seamlessly routes all CRUD queries, aggregations, transactions, and JSON backup/restore methods through `AppDatabase.instance`, preserving 100% backward compatibility with all providers and UI screens.
  - **Comprehensive Drift In-Memory Unit Test Suite:** Added tests covering table schema generation, category seeding, account and transaction CRUD, and JSON backup/restore integrity.
- **More Tab 2-Column Sectioned Grid (`MoreScreen`)**: Reorganized the entire More screen into an intuitive, responsive 2-column grid categorized into three distinct functional sections with standard 140px bottom spacing:
  - **Financial Tools:** Currency Converter, Wishlist, Lent Money, Assets, and Loans.
  - **Analytics & Insights:** Net Worth, Statistics, Insights, Yearly Analysis, Financial Calendar, and Expensy Wrapped.
  - **Preferences & Data:** Categories, Export Transactions, Backup & Restore, and Settings.
  - Features compact card tiles with semantic icon badges, chevron indicators, and haptic feedback.
- **Floating Rounded-Corners Navigation Bar**: Redesigned floating navigation bar (`extendBody: true`) to a floating rounded corners rectangle (`BorderRadius.circular(22)`), enlarged height (64px) and comfortable width (20px horizontal margins), with the active tab selection highlight redesigned to a rounded corner square (`RoundedSquareBorder(borderRadius: 14, size: 40)`), 24px icon-only destinations (`alwaysHide` labels), and elevation shadow.
- **Expanded `ExpandableFab` (`ExpandableFabItem` list model)**: Added to the Transactions screen (Income/Expense actions) and the Budgets & Goals screen (Add Budget / Add Savings Goal actions, with matching green `0xFF2E7D32` buttons).
- **Redesigned Yearly Analysis Monthly Cards (`YearlyAnalysisScreen`)**: Month-by-month planned cash flow forecast for a 24-month horizon, featuring visually readable summary grid cards for inflows and outflows, net cash flow balance pills, custom section icons, larger typography, and smooth expand animations.
- **Loan Transfer Account Feature**: Setting up a loan automatically deposits the principal into a selected account, and deleting the loan (or undoing it) reverses the deposit.
- **Redesigned Recurring Payment UI (`RecurringDetailScreen`)**: Payment history and recurring payment details are now shown in a dedicated `RecurringDetailScreen` with stats grids and card-based payment history lists. Restored progress bars inside installment recurring cards.

### Changed
- **Transaction Form Save Button Repositioned Under Keypad (`AddTransactionScreen`)**: Moved the primary submit / Save action ("Save Changes" / "Add Transaction") out of the scrollable form body and docked it directly underneath the permanently docked `AppNumericKeypad` (and floating above the soft-keyboard when editing text fields), providing effortless 1-tap accessibility without requiring users to scroll through the form.
- **Backup & Restore Action Hierarchy Optimization (`BackupScreen`)**: Moved actionable cards ("Create Backup", "Restore Backup", and "Import from Other Apps") to the very top of the screen, placing the informational "What's Included" breakdown and count indicators underneath them for a significantly faster user workflow.
- **Floating Navigation Bar Layout Clearances**: Shifted all Floating Action Buttons (FABs) down to a 76px bottom padding offset to float cleanly right above the new floating navigation bar, and updated main screen scroll view bottom paddings to 140px to ensure full scrolling space above the bar.
- **Loan Management**: Moved the delete button in the loan sheet form from the sheet header to a dedicated AppBar action in `LoanDetailScreen`.
- **Budget Metrics**: Restored the "Left to Spend" calculation on the budgets tab to show the subtraction between total monthly recurring income and total monthly budgeted amount.
- **Card Styling Parity**: Restyled the budgets and goals cards to match the exact card style used in recurring payments, and changed summary strip backgrounds to transparent to cleanly blend with the black AMOLED theme.
- **Savings Goal Date Selection**: Updated the Savings Goal sheet target date text field to open a native calendar date picker dialog instead of manual text input.

### Fixed
- **Navigation Bar Tab Press Highlight Artifact (`MainShell`, `AppTheme`)**: Fixed a visual glitch where tapping or pressing any navigation destination rendered an unshaped rectangular Material ink splash/highlight overlay inside the rounded-corner square indicator. Configured `overlayColor: WidgetStateProperty.all(Colors.transparent)` on `NavigationBarThemeData` and wrapped the navigation bar with `splashFactory: NoSplash.splashFactory`, ensuring only the clean rounded-square selection indicator (`RoundedSquareBorder(borderRadius: 14, size: 40)`) displays without rectangular state layer clipping artifacts.
- **Onboarding Skip for Now Button (`OnboardingScreen`)**: Fixed a page index mismatch in the onboarding wizard where the "Skip for now" button was improperly displayed on the Currency selection screen and missing from the "Add a Card" screen. Corrected step index routing (`_page == 4` for Account, `_page == 5` for Card) so users can skip card creation cleanly, and localized the button across all 11 supported languages (`onboarding_skipForNow`).
- **Gold Purity Percentage Above 100% (`AccountsScreen`)**: Fixed a calculation typo where gold karat purity was multiplied by 140 instead of 100 (`karat / 24 * 100`), which caused 24k gold to erroneously show as 140% and inflated all karat chips, account cards, and live breakdown percentages. Karat chips and cards now properly show 100% (24k), 92% (22k), 88% (21k), 75% (18k), 58% (14k), 42% (10k), and 38% (9k).
- **Gold Sheet Character Encoding Artifact (`_GoldPreviewCard`)**: Fixed an encoding issue where the multiplication sign in the live gold breakdown was displaying as a corrupted `Ã—` (`Weight Ã— purity` and `${grams} g Ã— ${purity}%`), replacing it with a clean Unicode multiplication sign (`×`).
- **Transaction Form Amount Field Highlight Alignment (`AddTransactionScreen`)**: Resolved an issue where tapping the amount input caused an ink highlight to appear underneath the input container in the helper text area rather than surrounding the field. Replaced the outer `InkWell` and `IgnorePointer` wrapper with direct `TextField` focus management and a focused primary border outline cleanly surrounding the field boundaries.
- **Transactions Screen Multi-Selection Back Gesture**: Pressing/swiping back while in multi-selection mode on the Transactions screen now gracefully exits the selection mode instead of popping back to the home page.
- **Budget & Savings Goal Deletion Undo**: Added Undo snackbar support when deleting budgets and savings goals, aligning them with the rest of the application's delete-undo pattern.
- **Home Screen Stale Record on Edit**: Fixed an issue where editing a transaction without changing its amount caused the home screen to display the stale record until app restart or adding a new record.
- **Recurring Payments Installment Reset**: Fixed an issue where clicking Pay or Skip on an installment recurring payment reset its type to subscription and incorrectly moved it to the Subscriptions tab.
- **ProGuard / R8 Hardening**: Resolved app crashes and black-screen issues in Release builds by configuring `proguard-rules.pro` to keep GSON type parameters (resolving alarm manager trigger crash) and protecting `home_widget` communications from obfuscation.
- **Resource Shrinking Protection**: Prevented background service crashes by creating `keep.xml` to protect custom notification icons (`ic_notification`) from resource shrinking, and updating reminder services to use proper resource paths.
- **Savings Goal Detail Screen Cast Exception**: Fixed a white screen rendering crash caused by an invalid runtime cast of `DateTime` targetDate to `String?`.
- **UI Spacing Adjustments**: Optimized layout item spacing on the Transactions list screen to clean up empty spaces around date headers.
- **Codebase Cleanups**: Resolved 30+ compiler warnings and linting issues.

## [1.0.9] - 2026-08-07
### Added
- Linked Accounts feature: Cards can now be linked directly to Bank accounts.
- Bank accounts now compute their total balance, income, expense, and transaction history dynamically by summing up all their linked debit and credit cards.
- Added option to write card expiration dates (MM/YY) and display it on the real-world card UI.
- Added a toggle to exclude a specific linked card's balance from the bank account's total.
- Added an Advanced Filter sheet in the Transactions Screen to allow granular transaction searching by Amount Range (Min/Max) and Category.
- Added Bulk Selection mode in the Transactions Screen: Long-press to select multiple transactions and perform bulk category changes or bulk deletions.
- Global Form Keyboard Navigation: Added `TextInputAction.next` and `onSubmitted` handlers to text fields across the app (Add Transaction, Accounts, Categories, etc.) allowing users to smoothly advance to the next field using the soft keyboard's "Next/Enter" button.
- Drag-and-drop account and category reordering with strong/light haptic feedback globally synced across the app.
- Advanced reminder scheduling for Credit Cards (2 days early + specific time).
- Insights Screen: Added a new "Spending Forecast" card to project monthly expenses against the total budget.
- Insights Screen: Added projected spending amounts and budget percentage usage to the "Top Spending Categories" list.
- Insights Screen: Added a new "Net Worth" section displaying live totals for Accounts and Assets, alongside a historical trend graph.

- Unified all snackbars (including undo actions) across the app to force auto-hide strictly after 3 seconds.
- Fixed Home Page top bar alignment to sit cleanly behind the summary cards and properly spaced above the accounts text.

- Added left-to-right swipe-to-delete gesture and click-to-edit for recent transactions in the Home Screen.
- Home page account cards now retain beautifully rounded corners during the drag-and-drop reordering animation.
- Modified the bottom navigation bar to have circular top edges for a modern, softer look.
- Standardized haptics globally using a custom AppHaptics utility to ensure consistency.
- Fine-tuned the trash icon position on the Real Card UI.
- Fixed an issue where the Excel export screen showed a false "Export Complete" message when the system file picker was cancelled.
- Fixed an issue in the Transactions screen where long-pressing a transaction to select it would falsely prompt to delete it. Long-press now properly only selects the transaction.
- Fixed a rendering issue where bottom sheets pop-ups remained visible after switching navigation tabs.
- Onboarding updated: the 'Add a Credit Card' step is now 'Add a Card' with options for both Credit and Debit cards.
- Added a 'Skip for now' button to the Add Account and Add Card steps during onboarding.
- Replaced buggy automatic form slide-up effects with robust dynamic padding across all major forms (Budgets, Assets, Wishlists, Lent Money, Accounts) to ensure forms smoothly glide above the keyboard without layout stability issues.
- Tweaked home screen spacing by reducing the padding of the top header and tightening the space above the Accounts section.
- Replaced the two-tap delete confirmation dialog with a seamless one-tap delete action featuring an undo AppSnackbar across all major entities app-wide (Transactions, Assets, Budgets, Savings Goals, Wishlists, Lended Money, Accounts, Categories).
- Transactions Screen: Selection mode can now be exited cleanly using the system back swipe gesture or back button.
- Transactions Screen: The 'Change Category' button is dynamically hidden when the bulk selection contains Lent/Borrowed entries, preventing invalid category assignments.

### Changed
- Re-architected Accounts ordering: Accounts now accurately restore their user-defined layout ordering after an app restart instead of falling back to creation date.
- Redesigned Card Details UI: Swapped the generic wallet icon for a streamlined inline Delete icon for better accessibility, and made card corners smoothly rounded.
- Refined Card UI: Replaced the large central balance on Credit Cards with the credit limit elegantly displayed directly above the small bottom-right balance.
- Perfectly aligned the trash icon on the Card UI to be perfectly centered inside the top-right circular element.
- Improved the 'Linked Bank Account' chips in the Add Card form to be larger and more tactile.
- Decoupled the Add Card form from the Add Account form to ensure cleaner UI logic scaling and independent updates.
- Increased the speed of the Expandable FAB pop-up animations for a snappier, more responsive feel.
- Categories filter redesigned: Moved from a horizontal slider to scrollable chips integrated directly inside the Advanced Filter bottom sheet.
- Tabbed Account layout: Cleanly separated Cards from regular Accounts.
- Bank accounts now function strictly as containers and do not appear in transaction forms.
- Updated Onboarding: Now supports adding cards directly on the first launch instead of generic accounts.
- Simplified Net Worth Insights layout by removing redundant trend lines.
- **Architectural Overhaul**: Converted major screens to use `context.select` instead of `context.watch` to prevent full-app rebuilds.
- **Optimized Rendering**: Memoized heavy calculations and flattened nested lists in Transactions and Home screens to guarantee 120Hz smooth scrolling.

### Fixed
- Fixed an edge-case bug where users couldn't deselect a Linked Account once one was set (selecting "None" wouldn't save).
- Fixed an issue where the global Total Balance would double-count linked cards.
- Fixed Expandable FAB alignment by letting it naturally align to the ambient RTL/LTR layout instead of forcing LTR, keeping the popups perfectly stacked over the FAB across all languages.
- Fixed Credit Card 'Due Day' text fields across the app by capping length at 2 characters to prevent accidental long inputs.
- Fixed an issue where paying an installment erroneously converted it into a subscription.
- Fixed persistent Snackbars remaining on screen indefinitely; all Snackbars are now strictly enforced to vanish after 3 seconds by bypassing system accessibility overrides.
- Fixed background silent crashes caused by unhandled async and database exceptions by fully revamping `models.dart` to be 100% null-safe during database initialization.
- **Database I/O Spikes**: Fixed severe lag when saving transactions by implementing optimistic in-memory list updates instead of fully re-querying SQLite tables on every CRUD operation.
- Fixed backup normalisation to support new fields like `linked_account_id` and `order_index`.
- Cleaned up the codebase by removing numerous unused variables (e.g., `l10n`).
- Fixed an issue where the keyboard "Next"/"Done" button was not correctly adapting to the dynamic number of fields in the Account creation sheet, ensuring a smooth keyboard navigation experience across all account types (Bank, Cash, Gold, etc.).

## [1.0.8] — 2026-07-28

### Fixed
- **Android Builds** — Fixed issues related to invalid APK builds.

### Removed
- **Auto Backup** — Completely removed the automatic backup feature, background workers, and associated dependencies to streamline the application architecture.

### Added
- **Spanish Language (Español)** — Fully translated the app into Spanish with 100% string coverage (512 strings), bringing the total supported languages to 6.
- **Brazilian Real (BRL)** — Added BRL (R$) to the built-in currency list and promoted it to the popular currencies row in the Currency Converter.

### Changed
- **Recurring Page UI** — Added a combined "Income / Expenses" summary label at the top of the Recurring page to match the visual styling of the Accounts page total balance.

---

## [1.0.8] — 2026-07-26

### Added
- **Savings Goals** — Create and track savings goals alongside your budgets, with visual progress bars and goal completion alerts.
- **Budget Alerts** — Receive instant push notifications the moment an expense pushes a category over its budgeted limit.
- **Daily Reminders** — Added a 10:00 PM daily reminder to log transactions, which can be toggled via Settings.
- **Haptic Feedback** — Implemented system haptic feedback for major navigation actions, button taps, and destructive confirmations.
- **Contributions & Withdrawals** — Goal contributions and withdrawals are natively recorded and interleaved seamlessly into the main Transactions list.
- **Global Validation** — Implemented global validation across all app forms to ensure mandatory fields are filled before saving.
- **Recurring Payment UI Improvements** — The Recurring Expenses tab has been split into 'Subscriptions' (ongoing) and 'Installments' (finite payments) for better categorization, featuring larger, more colorful toggle cards. The Add Recurring screen now also uses card selectors instead of a dropdown.
- **Import from Other Apps** — Added a dedicated "Import from Other Apps" section in the Backup & Restore screen to easily pull in GreenStash backups.

### Fixed
- **GreenStash Balance & File Picker** — Fixed an issue where the file picker menu was shown twice, and GreenStash imports now correctly calculate the goal balance based on contributions and withdrawals.
- **Recurring Filter UI** — The 'Subscriptions' and 'Installments' toggle buttons have been refined to be smaller, keeping text and icons neatly aligned on one line.
- **Predictive Back** — Enabled Android 15+ predictive back animations app-wide for a smoother navigation experience.
- **Haptic Feedback** — Expanded haptic feedback to plus icons and all 'Save' button actions across the app.
- **Fade Transitions** — Smooth fade animations are now used when switching between the main bottom navigation tabs.
- Fixed the Daily Reminder scheduling logic to fire reliably at the selected time.
- Fixed the Savings Goal sheet to dynamically follow the app's selected theme color instead of defaulting to purple.
- Fixed the 'Transactions' label text wrapping in the NavigationBar by slightly reducing the global navigation bar label font size.
- Added support for migrating and restoring backups from external apps like GreenStash (.json) directly from the Onboarding Screen.
- Introduced a new minimalist Android Homescreen Widget ("Quick Add - Nothing Style") to instantly launch the Add Transaction screen directly from your launcher. Features a 1x1 default size that is fully resizable, a custom sleek vector icon, and an accurate layout preview in the widget picker.
- Extended the global mandatory fields validation feature to the Assets screen.
- Fixed a visual jumping bug in the Add Transaction and Add Asset screens where the currency card would shift out of alignment when the mandatory field error text appeared, fixing it with a robust layout calculation.
- **GreenStash Restore Cancellation** — Fixed an issue where cancelling the file picker during GreenStash backup import would falsely show a "data restored successfully" message.
- **Android File Picker Glitch Fixed** — Removed `withData: true` from the `file_picker` config on the Onboarding screen to bypass a known Android intent bug that popped up the "Open With..." app chooser menu before the document picker.
- **Say App Support Removed** — Cleanly deprecated and removed all data import routes for the "Say" app per user preference.
- **GreenStash Withdrawals & Balance** — GreenStash imports now correctly parse 'Withdraw' and 'Deposit' type strings to accurately calculate the goal balance.
- **Dynamic Color Toggle** — Decoupled Dynamic Color from the System theme mode. A new independent toggle in Settings allows Material You wallpaper colors to be applied regardless of light/dark/system selection, and hides the accent color picker when enabled.
- **Haptic Feedback (VIBRATE Permission)** — Added the missing VIBRATE permission in AndroidManifest to ensure new tactile feedback works across all Android devices.
- **Predictive Back & Page Transitions** — Replaced the heavy Android Zoom transition with the smooth, iOS-style left-to-right `CupertinoPageTransitionsBuilder` across the app. This provides a clean, fluid swipe-to-go-back gesture that scales perfectly with the system's animation speed settings, natively tracking your finger's exact drag speed linearly.
- **Add Transaction Animation** — Restored the vertical slide-up animation for the Add Transaction and Transfer screens using a dedicated `ExpensySlideUpRoute`, keeping form screens visually distinct from regular page navigations.
- **Tab Switching** — Removed the tab switching fade animations in favor of a standard, instant `IndexedStack` switch for a snappier, more native feel without any stutter.
- **Recurring Income End Date** — Removed the unnecessary end date field from the Add Recurring Income form; income entries are now always ongoing.
- **Recurring Tab Switching** — Animated the monthly/weekly summary cards and subscriptions/installments filter cards with crossfade transitions for instant visual feedback when swiping between Expenses and Income tabs.
- **Currency Picker Autofocus** — Disabled the automatic keyboard popup when opening the currency picker to allow users to smoothly scroll the list without interruption.


## [1.0.7] — 2026-07-21

### Added
- **Localization Support** — Fully localized the app into 4 new languages: Arabic (ar), French (fr), German (de), and Hindi (hi). Translated over 450 UI strings and configured dynamic language switching.
- **Onboarding Language Selector** — Added a new Language Selection page to the start of the onboarding flow to immediately adapt the app to the user's preferred language.
- **Developer Links Dialog** — The "Developer" tile in Settings now opens a dialog offering links to both the GitHub Profile and the Developer Website (portfolio.minaashraf285.workers.dev).

### Changed
- **Bottom Navigation Bar** — Localized the `NavigationBar` labels (`Home`, `Transactions`, `Recurring`, etc.) which were previously hardcoded.
- **Refined English Text** — Polished English headers across several creation screens ("Enter Transaction", "Add a Recurring Payment", "Add New Account", "Add New Budget") for better clarity.
- **Back Navigation** — Pressing the back button from any tab now returns to the Home tab (Dashboard) instead of immediately exiting the app.

---

## [1.0.6] — 2026-07-14

### Fixed

- **Lent/borrowed reminders not firing.** `scheduleLendedReminder()` had drifted from `scheduleReminder()` (the recurring-payment reminder function it was modeled on) in a way that made a boot-time reschedule pass actively cancel legitimate lent/borrowed reminders without reliably re-adding them. Rewrote `scheduleLendedReminder()`, `rescheduleAll()`, and the lended notification-details builder to be a structural mirror of the recurring-payment path: identical guard clauses, identical `_toUtcTZDate()` skip-if-in-the-past behaviour, identical `zonedSchedule()` call shape, and reminders scheduled only from the same event-driven call sites (add/edit/restore) that recurring uses — no extra boot-time re-registration pass that recurring doesn't also have. If a lent/borrowed reminder still doesn't fire, the record's due date, reminder time, or the OS-level exact-alarm/notification permission is the next thing to check, since the two reminder types now share identical scheduling code.
- **"Add Record" silently failing for lent/borrowed people after updating from a pre-1.0.6 install.** The `lended_money` table upgrade path left the old `person_name TEXT NOT NULL` column physically in place; new rows never wrote a value for it (the model was rewritten to use `person_id`), so every insert failed a NOT NULL constraint and was swallowed by the app with no error shown. The v9→v10 migration now rebuilds `lended_money` to match the fresh-install schema (no `person_name` column) inside a single transaction, so upgraded installs behave identically to a fresh install. Hardened with proper error logging instead of a silent catch, in case a future device ever hits an edge case.
- **Backup screen out of date with the actual backup format.** The "what's included" counts only covered 8 of the (already) 10 backed-up tables and never mentioned Budgets, Recurring History, or the per-person lending structure, even though `exportAll()` always correctly included them. The screen is now fully data-driven off the live provider state, includes every table, and the stale hardcoded schema-version constant was replaced with a single source of truth (`DBHelper.schemaVersion`). Also removed the "Backup format · JSON · Generated on …" footer text.

### Added

- **Unified Transactions & Lent/Borrowed Money integration.** Surfaced `LendedMoney` ledger entries directly in the main `TransactionsScreen` list view alongside standard `AppTransaction` objects using a lightweight wrapper, preserving chronological date ordering and grouping.
- **Lent & Borrowed filters.** Added "Lent" (deep blue) and "Borrowed" (deep orange) filter pills to the top selection bar, allowing users to isolate personal debt ledger entries.
- **Interactive `_LendedTile` UI.** Built a custom list tile displaying custom colored avatar containers, direction-coded arrows (Upward/outflow for Lent, Downward/inflow for Borrowed), settlement badges with visual fading, and support for quick actions: `onTap` (opens `LendedPersonScreen` detail ledger) and `onLongPress` (delete confirmation dialog).
- **Search & Account Filter compatibility.** Extended search queries to match notes, person names, and type strings on lended items, and allowed account-filtering based on the lended record's source/target funding account.
- **"Restore a Backup" step at the very start of onboarding.** New users (or anyone reinstalling/switching devices) can now restore an existing Expensy backup file immediately, before filling in a name/currency/first account, instead of clicking through the whole setup wizard with throwaway data first.

### Changed

- **Stripped release APK build optimization.** Removed the debug symbol retention workaround (`keepDebugSymbols`) in `build.gradle` to re-enable native `llvm-strip`. This successfully reduced production signed split-per-ABI APK sizes back to `~23-26 MB` (down from `~154 MB`) and the universal APK size to `~62 MB` (down from `~440 MB`).

### Architectural Rework & Build Improvements (v1.0.6)

- **Standalone `LendedNotificationService` (`lib/services/lended_notification_service.dart`).** Decoupled all lent/borrowed money reminder logic out of the combined `NotificationService`. The new service is a dedicated singleton that manages its own `expensy_lended` channel (`Lent & Borrowed Reminders`), initializes eagerly at startup (`main.dart`), and exposes direct permission methods (`hasPermission()`, `requestPermissions()`) invoked by `LendedPersonScreen`. `NotificationService` (`notification_service.dart`) is now 100% focused on recurring payment reminders without cross-concern interference.
- **Dynamic Production Release Signing Setup.** Configured `android/app/build.gradle` and `android/key.properties` to dynamically enable production signing (`signingConfigs.release`) with `expensy.jks` when available, gracefully falling back to debug signing if key files are omitted (`signingConfig = keystorePropertiesFile.exists() ? signingConfigs.release : signingConfigs.debug`).

---

## [1.0.5] — 2026-06-20

### Added

#### Budgets (new bottom-nav tab)
- **Per-category spending limits** — set a Monthly or Weekly amount against any expense category from a new **Budgets** tab in the bottom navigation bar
- **Progress bar per budget** — colour-coded green → orange (≥75%) → red (≥100% / exceeded), with "X left" or "X over" label
- **Summary strip** — total Budgeted, total Spent, and a live "Over limit" count across all budgets
- **Live preview while creating a budget** — shows current spend against the entered amount before saving
- **Budgets surfaced on the Statistics pie chart** — each category's legend row shows "% of budget" and a mini progress bar when a budget exists for that category

#### Insights (More tab)
- **New Insights screen** — month-over-month spending comparison with an up/down trend badge
- **Daily average spend** — this month's expense total divided by days elapsed
- **Biggest single transaction** this month, with description and date
- **Top 3 spending categories** with amount and share of total
- **Category trends vs last month** — per-category up/down comparison rows
- **12-month trend line chart** — income vs expense over the last year

#### Currency Converter (More tab)
- **New Currency Converter screen** — instant conversion between any two supported currencies using live exchange rates
- **Swap button** to flip the From/To currencies instantly
- **Offline banner** shown when rates have not loaded yet


#### Category Icons
- **57 selectable icons** (Finance, Food & Home, Transport, Shopping, Health, Entertainment & Education, Work & Business, Misc groups) plus an **"Auto" mode** that picks an icon from the category name, shown in a 7-column grid in the Add/Edit Category sheet with a live preview chip
- Stored as a **1-based index** (`icon_code_point`) into a constant icon list rather than a raw `IconData` — keeps Flutter's release-mode icon tree-shaking intact
- **Category colour palette expanded from 12 to 40 colours**, grouped into Purples, Blues, Teals, Greens, Reds/Pinks, Oranges/Ambers, Browns, and Slates

#### Recurring Payment History
- Every **Pay** or **Skip** action on a recurring payment is now logged with its date, amount, and currency
- Each recurring card has an expandable **"Payment history"** panel listing every past Pay/Skip entry, loaded on demand and cached in memory
- History entries for a payment are deleted automatically when the payment itself is deleted

#### Lent / Borrowed Due-Date Reminders
- **Optional reminder notification** on a lent/borrowed record's due date, with a time picker (same permission flow as recurring reminders)
- **"Overdue!" badge** replaces the due-date label once the date has passed without being settled
- Dedicated **`expensy_lended`** notification channel, separate from recurring payment reminders
- Reminder is automatically cancelled on settle or delete, and re-scheduled on edit or backup restore

#### Material You Dynamic Colour
- When theme mode is **"System"** on Android 12+, Expensy now extracts its colour scheme from the device wallpaper (Material You) instead of the chosen accent seed
- Falls back to the selected seed colour automatically on older devices, or whenever System mode is not active

#### App Fonts
- **10 font options** in Settings: System Default plus 9 Google Fonts — Plus Jakarta Sans, DM Sans, Inter, Nunito Sans, Space Grotesk, Outfit, Sora, Poppins, Nunito

#### Statistics
- **Per-account filter pills** above the month navigator — restrict the summary cards, 6-month bar chart, and expense pie chart to a single account

#### Other
- **AUD (Australian Dollar)** added to the currency list
- **Custom page transitions** — a new `ExpensyRoute` (220 ms push / 160 ms pop, upward 8 px slide + fade, `easeOutCubic` / `easeIn`) replaces `MaterialPageRoute` for every screen-to-screen navigation in the app

### Changed
- **AMOLED decoupled from theme mode** — "Black AMOLED" is now an independent `amoledSurfaces` toggle layered on top of System / Light / Dark, instead of being its own theme-mode value. Settings now shows a single row of 3 cards (**System / Light / Dark**) instead of a 2×2 grid of 4; the AMOLED switch appears below it and is hidden while Light mode is selected
- **Themed filter pills** — the Transactions screen's type/account filters and the new Statistics account filter now use coloured pill buttons matching each item's own colour, replacing the default Material `FilterChip`
- **Snappier micro-interactions** — most pill/chip/colour-swatch tap animations were shortened (typically 140 ms → 100 ms, 80 ms → 60 ms) for a more responsive feel
- **Assets screen header simplified** — removed the redundant "Currency" summary column; now shows only Total Value and Item count
- **Bottom navigation** — now 6 tabs: Home · Transactions · Recurring · Accounts · **Budgets** · More
- **Backup format** — exported JSON now includes `budgets` and `recurring_history`; `_normaliseBackup()` patches both new tables (and the new `categories.icon_code_point` / `lended_money.reminder_enabled`/`reminder_time` columns) for every older backup version
- **`AppSettings`** gained `appFont` and `amoledSurfaces`; legacy `themeMode: 'amoled'` values are migrated automatically to `themeMode: 'dark'` + `amoledSurfaces: true` on load
- **Version** — bumped to `1.0.5+6`
- **DB schema** — version bumped from 7 to **9**, adding the `budgets` and `recurring_history` tables, `categories.icon_code_point`, and `lended_money.reminder_enabled` / `reminder_time`

### Fixed
- **Exchange rates lagging one refresh cycle behind** — `ExchangeRateService.getRates()` previously kicked off a stale-cache background refresh and returned immediately without ever surfacing the result, so the freshly fetched rates only appeared on the *next* app launch. Rate loading was rewritten in `AppProvider._loadRates()` as an explicit two-phase stale-while-revalidate: cached rates are served and rendered immediately, then a background `forceRefresh()` runs when the cache is stale and the UI is notified a second time when it completes. `ExchangeRateService` gained `getCached()` and `isFresh()` so the provider can drive this without triggering an implicit fetch

### Known Issues
- The **Backup screen**'s "what's included" live-count list was not updated for this release — it still shows the original categories (Accounts, Transactions, Recurring, Wishlist, Lent & Borrowed, Assets, Categories, Settings) and does not yet display a row for Budgets or Recurring History, even though both are now included in the exported JSON and fully restored

### Technical
- **New screens** — `budget_screen.dart`, `currency_converter_screen.dart`, `insights_screen.dart`
- **New models** — `Budget`, `RecurringHistoryEntry`; `AppCategory` gained `iconCodePoint`; `LendedMoney` gained `reminderEnabled` / `reminderTime`
- **New provider state** — `budgets` list, recurring-history cache + `getHistoryFor()`, budget CRUD (`addBudget`/`updateBudget`/`deleteBudget`) and `budgetSpent()` / `budgetRemaining()` / `budgetProgress()` / `budgetExceeded()`
- **New widget catalogue** — `kCategoryIconOptions` (57 entries) and `CategoryIconOption` in `shared_widgets.dart`
- **New theme additions** — `kFonts` map + `_applyFont()`, `dynamicScheme` parameter on `buildTheme()`, `ExpensyRoute` and `_FadeUpTransitionBuilder` in `app_theme.dart`
- **`main.dart`** wrapped in `DynamicColorBuilder` to source the Material You palette on supported devices
- **New packages** — `google_fonts ^6.2.1`, `dynamic_color ^1.7.0`

---

## [1.0.4] — 2026-05-27

### Added

#### Gold Accounts
- **Gold account type** — New account type alongside Bank / Cash / Savings / Credit Card / E-Wallet. Gold accounts track a physical gold holding by karat and grams rather than a manual balance
- **Karat picker** — Pill cards for 24 / 22 / 21 / 18 / 14 / 10 / 9 karat, each labelled with its purity percentage
- **Live gold value preview** — A preview card in the add/edit sheet shows the current market value as you enter grams and karat, sourced from live XAU rates
- **Auto-calculated balance** — Gold account balance is computed from `grams × (karat/24) / 31.1035 × XAU_rate` and refreshed every time exchange rates load or refresh; the balance can never be set manually
- **Gold badge on cards** — Account cards show a `"Xk · Y.YY g"` pill badge (e.g. `21k · 10.00 g`). Home screen account scroll and Accounts screen both display this sub-label in place of a converted amount
- **Dedicated stats row** — Gold account cards in the Accounts screen show Value / Karat / Weight / Per-gram stats instead of the standard Income / Expense / Txs row
- **Gold filtered from pickers** — Gold accounts are excluded from the account picker in Add Transaction, Transfer, Recurring Payments, and Lent Money, since their balance is always synthetic

#### Live Exchange Rates
- **Daily exchange rates** — Rates fetched from `open.er-api.com/v6/latest/USD` (free tier, no API key, USD pivot). Results cached in `SharedPreferences` for 24 hours; stale cache is served immediately while a background refresh runs
- **XAU / Gold price** — Gold price fetched separately from the fawaz currency API (`cdn.jsdelivr.net/npm/@fawazahmed0/currency-api`) with an automatic fallback URL. Injected into the rates map and persisted alongside the other rates
- **Multi-currency total balance** — `totalBalance` (Home) and `totalBalanceAll` (Accounts tab) now convert each account's balance to the main currency before summing, using live rates. When rates are unavailable, native amounts are summed directly
- **`totalBalanceAll`** — New computed property that always includes every account regardless of the "Exclude from Total" toggle. The Accounts tab AppBar shows this value; the Home screen continues to use the filtered `totalBalance`
- **Accounts rates banner** — A thin strip below the Accounts AppBar shows the rates status: fetching spinner, last-updated timestamp, or an offline warning when rates could not be loaded
- **Sync button in Accounts AppBar** — A `↺` icon appears whenever at least one account uses a currency different from the main currency. Tapping it triggers a forced network refresh; the icon is replaced by a spinner while fetching
- **Transfer cross-currency preview** — When FROM and TO accounts have different currencies, the Transfer screen shows a live conversion preview card below the amount field
- **GEL (Georgian Lari ₾) added** — Currencies list grows from 64 to 65

#### Recurring Payment Reminders (Notifications)
- **On-day reminder** — Each recurring payment can have a daily notification at a chosen time on its due date. The reminder shows the payment name and amount
- **2-day advance reminder** — An optional second notification fires at the same time 2 days before the due date, giving early notice for bills and subscriptions
- **Time picker** — Tapping the reminder time in the add/edit sheet opens a system time picker
- **Reminder badges on cards** — Active reminders are indicated by a bell icon + time label on the recurring payment card. Advance reminders show an additional `2d` badge
- **Permission flow** — Enabling a reminder checks for `POST_NOTIFICATIONS` and `SCHEDULE_EXACT_ALARM` permissions at runtime and prompts if missing. The toggle stays off if the user denies
- **Reschedule on restore** — After a backup restore, all active reminders are rescheduled automatically
- **Boot persistence** — A boot receiver in the manifest reschedules all reminders after device reboot

#### Assets Tracker
- **New Assets screen** — Track physical and financial assets (property, equipment, investments, collectibles) with a name, value, currency, and optional notes
- **Currency-aware total** — The Assets summary bar shows total value converted to the main currency using live exchange rates
- **Assets in More tab** — Assets is listed between Lent Money and Categories in the More tab menu
- **Assets in backup** — The full backup JSON includes all asset records; restoring a backup fully restores assets

#### Multi-currency Transactions
- **Per-transaction currency** — The Add Transaction screen includes a currency picker. The selected currency is stored on the transaction; if it differs from the account currency, the balance delta is converted via live exchange rates before being applied
- **Currency column in export** — The Excel export now includes a `Currency` column showing the effective currency of each transaction

#### Settings → About
- **Developer link** — New tile below the GitHub row: "Discover more projects by Mina Android" opens `https://github.com/mina-android` in the browser

### Changed
- **Startup flow** — `main()` is now `async`. It awaits `NotificationService().initialize()` then `provider.load()` (DB reads) before calling `runApp()`. The native launch background stays visible during startup; Flutter draws the real app as its very first frame — no intermediate loading screen
- **Loading screen removed** — The `_LoadingScreen` widget and its `!app.loaded` guard are gone. `ChangeNotifierProvider.value` is used instead of `create` so the already-loaded provider is passed directly
- **`restoreBackup()` returns `int`** — Previously returned `bool`. Now returns `0` if the user cancelled the file picker (no message shown), or the source backup's version number on success. Throws `FormatException` with a human-readable message for invalid files
- **Backup screen live counts** — The "what's included" section now shows live item counts for all 8 categories: Accounts, Transactions, Recurring, Wishlist, Lent & Borrowed, Assets, Categories, Settings
- **Backup upgrade label** — When restoring from an older backup version, the success message includes `"upgraded from vX → vY"`
- **Accounts tab shows `totalBalanceAll`** — The Accounts tab AppBar total now always includes every account, matching the account cards listed below it
- **`_AccountCard` watches provider** — Changed from `context.read` to `context.watch` so each card rebuilds automatically when exchange rates arrive after the initial load
- **Version** — Bumped to `1.0.4+5`
- **DB schema** — Version bumped from 2 (old zip) to 7, adding: `reminder_time` on recurring, `currency` on transactions, `assets` table, `gold_karat`/`gold_grams` on accounts, `early_reminder_enabled` on recurring

### Fixed
- **Notification icon too small** — `ic_notification` PNG assets had 32 px of transparent padding on all sides, making the graphic fill only 36 % of the canvas. All five density variants (mdpi → xxxhdpi) plus the `drawable/` fallback have been regenerated with content scaled to fill the full canvas (94–100 % fill)
- **Themed icon oversized after notification icon fix** — The adaptive icon `<monochrome>` layer was pointing at `@drawable/ic_notification`. After the notification icon was made full-canvas, the themed icon on Android 13+ appeared too large. The `<monochrome>` attribute now references `@drawable/ic_launcher_monochrome` (the correct ~29 % fill inset asset). `@drawable/ic_notification` is now used exclusively by `NotificationService`
- **Backup restore validation** — `restoreBackup()` now validates that the decoded JSON is a `Map` and contains at least one recognisable Expensy key before touching the database. Previously any valid JSON would pass
- **Backup normalisation** — `_normaliseBackup()` patches every table in every old backup so missing columns (from any version) are filled with safe defaults before the DB insert. This prevents `NOT NULL` constraint failures when restoring v1 or v2 backups into the current v7 schema
- **Transfer multi-currency** — `addTransfer()` now accepts separate `fromAmount` / `toAmount`. When currencies differ, the credit amount is independently converted rather than assuming a 1:1 rate
- **Transaction balance conversion** — `addTransaction` and `deleteTransaction` convert the transaction currency to the account's currency via exchange rates before applying or reversing the balance delta

### Technical
- **New packages** — `http ^1.2.0`, `url_launcher ^6.3.0`, `flutter_local_notifications ^18.0.0`, `timezone ^0.9.4`
- **New services** — `ExchangeRateService` (singleton, rate fetch + gold price + cache) and `NotificationService` (singleton, schedule/cancel/reschedule, exact alarms, timezone via `DateTime.now().timeZoneOffset`)
- **New screen** — `assets_screen.dart`
- **Android permissions added** — `INTERNET`, `ACCESS_NETWORK_STATE`, `POST_NOTIFICATIONS`, `SCHEDULE_EXACT_ALARM`, `USE_EXACT_ALARM`, `RECEIVE_BOOT_COMPLETED`
- **Boot receiver registered** — `ScheduledNotificationBootReceiver` declared in `AndroidManifest.xml`
- **AGP** — bumped to 8.9.1 (required by `url_launcher_android` which pulls in `androidx.browser:1.9.0` and `androidx.core:1.17.0`)
- **`coreLibraryDesugaringEnabled: true`** — added to `app/build.gradle` for `flutter_local_notifications` compatibility on API < 26

## [1.0.3] — 2026-05-11

### Added
- **Recurring Income** — Recurring Payments now supports both `expense` and `income` payment types. A type toggle (Expense / Income) is shown in the add/edit sheet
- **Tabbed Recurring screen** — The Recurring tab is split into two pages: **Expenses** and **Income**, each with its own count badge in the tab label. Summary cards (Monthly / Weekly) update per active tab. The FAB label changes to "Add Expense" or "Add Income" accordingly
- **64 currencies** — Currency list expanded from 8 to 64, covering Global, Middle East & North Africa, Sub-Saharan Africa, Asia, and Europe. All currencies are searchable by code or name
- **Searchable currency dialog** — Default currency in Settings now opens a searchable popup dialog instead of a dropdown. Account currency picker also uses this dialog
- **Account type as cards** — Account type selection (Bank / Cash / Savings / Credit Card / E-Wallet) in Add Account and Onboarding uses pill cards instead of a dropdown
- **Exclude Account from Total Balance** — New toggle in Add/Edit Account. Excluded accounts are hidden from the home screen and accounts screen total, and are labelled with an "Excluded" badge on their card
- **Excel export (.xlsx)** — Export Transactions now generates a proper Excel file instead of CSV, with bold header row. Exported via the **file picker** so you choose the save location
- **Date range filter for export** — Export screen now has **From → To** date pickers. Only transactions in the chosen range are included; a live count is shown before exporting
- **File picker for backup** — Create Backup now uses the file picker so you choose exactly where the `.json` is saved, instead of the system share sheet
- **4-mode theme selector** — Settings now shows a 2×2 grid of pill cards: **Follow System**, **Light Mode**, **Dark Mode**, **Black AMOLED**
- **Black AMOLED theme** — Pure `#000000` surfaces for OLED displays. Still uses your chosen accent colour for interactive elements
- **29 accent colours** — Added 8 new colours: Forest, Mint, Olive, Sage (greens) + Sky Blue, Navy, Cobalt, Ocean (blues). Removed Pitch Black (replaced by AMOLED mode)
- **AMOLED accent colour support** — Black AMOLED mode now inherits the selected accent colour for primary/secondary elements; it only forces surfaces to pure black
- **Lent money accent bar** — The "They Owe Me / I Owe Them / Net" summary bar now uses the app's primary accent colour as its background
- **`CLAUDE.md`** — Developer reference file added at the project root, covering architecture, models, DB schema, theme system, screen-by-screen notes, and coding conventions

### Changed
- **Home screen header** — Reduced from a large `SliverAppBar` with `expandedHeight: 200` to a compact `SliverToBoxAdapter` that wraps tightly around the greeting and balance text. No empty scroll space above content
- **Transfer icon colour** — Now uses `cs.onPrimary` (adapts to theme) instead of hardcoded `Colors.white`
- **Total balance** — Now sums `balance.abs()` for all non-excluded accounts, so stored negative balances (from overspending past initial balance) no longer subtract from the displayed total
- **`formatAmount()`** — Now correctly prepends a `−` sign for negative amounts rather than always using `abs()`
- **Onboarding** — Redesigned as a clean 3-step `PageView` (Name → Currency → First Account) with a progress bar at the top. Account type selector uses pill cards. Colour picker horizontally scrollable with all 24 colours visible
- **Backup false positive fixed** — "Backup created" message is only shown when the user confirms a save location. Cancelling the file picker shows no message
- **Model names** — `Category` renamed to `AppCategory` and `Transaction` renamed to `AppTransaction` to eliminate ambiguous import conflicts with `sqflite` and `flutter/foundation.dart`
- **Version** — Bumped to `1.0.3+4`
- **Gradle** — Downgraded from 9.5.0 to **8.11.1** to fix `BuildOperationDescriptor.metadata()` crash with Kotlin 2.1.0 + AGP 8.7.3

### Fixed
- **Multiple heroes error** — `heroTag: null` added to every `FloatingActionButton` and `FloatingActionButton.extended` across all screens, eliminating the "multiple heroes share the same tag" warning that appeared on navigation
- **Account / Recurring / Lent submit buttons not working** — All bottom sheet `_submit()` methods now use `context.read<AppProvider>()` instead of the stale `widget.app` snapshot
- **Currency display showing raw code** — Fixed Python string-escaping corruption that caused currency picker to show `$_currency ${currencyInfo(_currency).symbol}` literally as text instead of interpolating the values
- **`ambiguous_import` for `Border`** — `excel` package imports now use `hide Border` to prevent collision with Flutter's `Border` class
- **`ambiguous_import` for `Transaction`** — `sqflite` imported with `hide Transaction`; model class renamed to `AppTransaction`
- **`deprecated 'value:'` in DropdownButtonFormField** — Replaced with `initialValue:` in Recurring sheet frequency dropdown
- **Curly braces in bare `if` statements** — Recurring card action buttons now wrap bodies in `{}`
- **Backup restore** — `importAll()` wraps all table operations in a single SQLite transaction; settings are correctly reloaded after restore
- **Unused import warnings** — Removed `dart:convert` from `db_helper.dart`, `path_provider` and `app_theme` from `app_provider.dart`, `typed_data`/`file_picker`/`excel`/`app_theme` from the old `export_screen.dart`, `shared_widgets` from `statistics_screen.dart`
- **Unnecessary casts** — `_kTypeOptions` in accounts screen changed from `List<Object>` to `List<String>`, removing the need for `as String` casts

---

## [1.0.2] — 2026-05-06

### Added
- **Themed monochrome icon (Android 13+)** — `ic_launcher_monochrome` layer using a clean wallet outline silhouette. On Android 13+ with Themed Icons enabled, the launcher recolours the icon to match your wallpaper palette
- **Adaptive icon — all density buckets** — Monochrome layer generated at all 5 density sizes (mdpi → xxxhdpi) at 32/108dp fill ratio
- **Account cards in Recurring Payments** — Account selection in the add/edit sheet replaced with horizontal scrollable coloured cards
- **Account cards in Lent Money** — Card-based account picker (includes a "None" card for optional linking)
- **Account cards in Transfer** — FROM and TO each have their own horizontal card row; same-as-FROM account is dimmed and non-tappable
- **Category chips in Recurring Payments** — Coloured pill chips in a wrapping layout replace the category dropdown
- **24 account colours** — Colour picker expanded from 8 to 24 colours

### Changed
- **App icon** — New 3D wallet PNG with white background, 45/108dp fill ratio, +1px right / −1px up offset
- **Splash screen** — Icon shown directly on app surface, no background container
- **Navigation restructured** — Bottom bar: Home · Transactions · **Recurring** · Accounts · More. Statistics moved to the More tab
- **Recurring — Monthly/Weekly** — Moved from inside the AppBar into two separate summary cards below the title bar
- **Skip button** — Now increments `paidPayments` (advances progress bar) without touching the account balance or recording a transaction
- **Description field** — No longer required when adding a transaction
- **Colour picker scrollable** — All 24 account colours now horizontally scrollable; no longer clipped on small screens
- **Version** — Bumped to `1.0.2+3`

### Fixed
- Account colour picker clipped on narrow screens — wrapped in `SingleChildScrollView`
- Monthly/Weekly estimates were inside the AppBar rectangle; now below it

---

## [1.1.0.0.30] — 2026-05-05

### Added
- **Account currency** — each account has its own independent currency setting
- **10 new theme colours** — total 25: Sky Blue, Forest, Coral, Gold, Slate, Magenta, Turquoise, Brown, Olive, Lavender
- **Account cards in Add Transaction** — horizontal scrollable cards replace the account dropdown

### Changed
- **Dark mode on by default** — new installs start in dark mode
- **"Hi, [name]" greeting** — font size 14 → 22px, weight w500 → w800
- **Recurring payment cards** — padding 16 → 20px, icon 44 → 50px, fonts larger
- **App icon** — updated to new 3D wallet PNG with white background
- **Version** — bumped to `1.0.1+2`

### Fixed
- Monthly/Weekly estimates in Recurring header slightly top-aligned; now centred

---

## [1.0.0] — 2026-05-03

### Initial Release

#### Core features
- Multi-account management (Bank, Cash, Savings, Credit Card, E-Wallet; custom colours)
- Transactions — add, edit, delete, search, filter by type/account, grouped by date
- Account transfers — live balance preview, auto debit + credit records
- Statistics — 6-month bar chart, expense pie chart, month navigation
- Recurring payments — First/Last payment dates, inclusive count, skip, pay, edit, delete
- Wishlist — target price, priority, mark purchased
- Lent Money — lent/borrowed, link account, due dates, settle
- Categories — custom income/expense categories, colour picker, default categories editable
- Export — CSV via share sheet
- Backup & Restore — full JSON backup

#### Settings
- Dark mode, 15 theme colours, 8 currencies, per-account currency, week start day, hide balance, display name

#### Technical
- 100% offline, SQLite, Material You, Provider state management
- Adaptive launcher icon, `com.ma.expensy`, min Android 5.0 (API 21)

