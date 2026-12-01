## Expensy Personal 1.10.2.1 "Ledger Check"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

**What's in this build** (a fix round after an independent code audit, no new features)
- Partial backups now include Gam3ya circles and payments, lent-money payments and split-account payments
- One backup table list for export, restore and validation, with orphan checks
- Trash restore of grouped payments keeps account splits and balances
- A loan payment larger than what is left is refused (new or edited)
- Releases fail unless signed with the persistent key and its fingerprint matches
- Code checks (analyzer) now block a release; 341 tests pass

**Recent releases**
| Version | Name | Highlights |
|---|---|---|
| 1.10.2.0.1 | Settle | Sheet motion, detail entrances, animated empty states |
| 1.10.2 | Glide | Shared-axis transitions, list entrances, press feedback |
| 1.10 | Dashboard | Customisable Home, instalments filter |
| 1.9 | Interest | Loan interest as expense, skipped counts as paid |

Numbering is 1.A.B.C.D: A new feature or finished round, B improvement, C fix, D tiny tweak.
Full history with diagrams and the audit verdicts: [CHANGELOG](https://github.com/iammohammedashraf/Expensy-Personal/blob/main/CHANGELOG.md).
