## Expensy Personal 1.10.4 "Deep Clean"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

**What's in this build** (a full audit of the money rules and totals, 35 findings)
- Savings goals count in net worth and total assets
- Goal contributions and withdrawals convert at the live rate, and refuse to guess when rates are missing
- Gam3ya flows stay out of income and expense totals
- Deleting a lent-money record restores every account it touched, exactly (schema 38)
- The reconcile preview counts loans, savings and lending too
- Budget header shows monthly equivalents so weekly allowances compare fairly
- Exchange rates load only when needed
- Transfers with fees save atomically; trash restores fee and Gam3ya links
- Older backups restore safely, with missing columns filled in

**Recent releases**
| Version | Name | Highlights |
|---|---|---|
| 1.10.3.1 | Tidy Rows | Debt rows show "date · time" above the amount like the rest |
| 1.10.3 | Tidy Transfers | One row per transfer, calculator stays readable, coloured debt rows |
| 1.10.2.1 | Ledger Check | Audit fixes: full partial backups, loan overpayment blocked, safer releases |
| 1.10.2 | Glide | Shared-axis transitions, list entrances, press feedback |

Numbering is 1.A.B.C.D: A new feature or finished round, B improvement, C fix, D tiny tweak.
Full history with diagrams: [CHANGELOG](https://github.com/iammohammedashraf/Expensy-Personal/blob/main/CHANGELOG.md).
