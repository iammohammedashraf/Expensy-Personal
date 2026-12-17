## Expensy Personal 1.10.5 "Linked"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

**What's in this build** (six screens that showed the wrong picture)

- An account can no longer show a balance with nothing recorded behind it. Its income, expense and transaction count now include the loan, savings-goal and lending movements that changed that balance, and each one is listed in the account's own history.
- A transfer fee is shown on the transfer itself instead of sitting in the list as a separate transaction, and a payment split across two accounts shows both accounts with the amount taken from each.
- The active Lent card on a person's page now opens a sheet with the amount, what is paid, what is outstanding and every payment on it, instead of doing nothing when tapped.
- Net worth counts instalments still to be billed as a liability, the stray "$0.00" in an EGP app is gone, and a line under Snapshot History says what it is for.
- The card deck no longer draws a second set of text under the front card, and a card that carries instalment plans no longer claims it has no activity.
- The spending forecast states the dates it projects over and can no longer print "0 days left", and the Wrapped banner names a month that has actually finished.

**Recent releases**
| Version | Name | Highlights |
|---|---|---|
| 1.10.4 | Deep Clean | 35 audit findings across the money rules and totals |
| 1.10.3.1 | Tidy Rows | Debt rows show "date · time" above the amount like the rest |
| 1.10.3 | Tidy Transfers | One row per transfer, calculator stays readable, coloured debt rows |
| 1.10.2.1 | Ledger Check | Audit fixes: full partial backups, loan overpayment blocked, safer releases |

Numbering is 1.A.B.C.D: A new feature or finished round, B improvement, C fix, D tiny tweak.
Full history with diagrams: [CHANGELOG](https://github.com/iammohammedashraf/Expensy-Personal/blob/main/CHANGELOG.md).
