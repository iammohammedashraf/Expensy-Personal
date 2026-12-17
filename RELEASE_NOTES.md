## Expensy Personal 1.10.7 "Tajawal"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

**What's in this build** (one version on the update screen, the whole history in Settings)

- Arabic has its own bundled typeface. Tajawal (SIL OFL, weights 400/500/700/800) ships inside the app and is the fallback for every text style, so every Arabic string and every Arabic character typed into a field renders in Tajawal instead of the device's system font. Latin text keeps the family chosen in Settings.
- Recording a debt payment now offers two labelled paths. From a tracked account: that account's balance moves with the debt. Cash or someone else paid: the payment is recorded on the debt and no balance moves. Both show in the debt's history, and the debt screen's Record payment button opens this sheet.
- The What's new sheet now opens on the version you are running and the changes in it, instead of paging through every past release.
- A new Settings entry, Changelog, lists every version as a card, newest first, in the same visual language as the sheet.
- The release name is built from the version in `pubspec.yaml` and the title in this file, so a publish no longer resets it to "Expensy Personal build".
- One transaction row for the whole app: the ledger, an account's history, a card's purchases, a calendar day and a debt's payments all draw the same row, with the same colours, chips and tabs, and long-press selects rows for bulk edit or delete.
- A fee is never a row of its own. It sits inside the transfer or payment that carried it, with a small coloured tab, in every list and every filter.
- A payment drawn from two accounts shows one faded tab naming both, with their colours blended, instead of a pill per account with its amount.
- A debt opens as a full screen: its details and notes at the top, every payment against it underneath.
- Wishlist, Time Deposits & Certificates and Assets left the More screen's Financial Tools. Existing records and their net worth contribution are unchanged.

**Also in this build** (the six screen fixes, shipped first in 1.10.5)

- An account can no longer show a balance with nothing recorded behind it. Its income, expense and transaction count now include the loan, savings-goal and lending movements that changed that balance, and each one is listed in the account's own history.
- A transfer fee is shown on the transfer itself instead of sitting in the list as a separate transaction, and a payment split across two accounts shows both accounts with the amount taken from each.
- The active Lent card on a person's page now opens a sheet with the amount, what is paid, what is outstanding and every payment on it, instead of doing nothing when tapped.
- Net worth counts instalments still to be billed as a liability, the stray "$0.00" in an EGP app is gone, and a line under Snapshot History says what it is for.
- The card deck no longer draws a second set of text under the front card, and a card that carries instalment plans no longer claims it has no activity.
- The spending forecast states the dates it projects over and can no longer print "0 days left", and the Wrapped banner names a month that has actually finished.

**Recent releases**
| Version | Name | Highlights |
|---|---|---|
| 1.10.5 | Linked | Six screens that showed the wrong picture: account totals, transfer fees, the Lent card, net worth, the card deck, the forecast |
| 1.10.4 | Deep Clean | 35 audit findings across the money rules and totals |
| 1.10.3.1 | Tidy Rows | Debt rows show "date · time" above the amount like the rest |
| 1.10.3 | Tidy Transfers | One row per transfer, calculator stays readable, coloured debt rows |

Numbering is 1.A.B.C.D: A new feature or finished round, B improvement, C fix, D tiny tweak.
Full history with diagrams: [CHANGELOG](https://github.com/iammohammedashraf/Expensy-Personal/blob/main/CHANGELOG.md).
