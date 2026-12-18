<div align="center">

<img src="assets/splash_icon.png" alt="Expensy Logo" width="112" height="112" />

# Expensy Personal

<p align="center">
  <b>Mohamed Ashraf's daily-use finance app for Egypt.</b><br/>
  Built for one person, on one phone, in EGP.
</p>

[![Platform](https://img.shields.io/badge/Platform-Android-3DDC84?style=flat&logo=android&logoColor=white)](https://developer.android.com) [![Framework](https://img.shields.io/badge/Framework-Flutter-02569B?style=flat&logo=flutter&logoColor=white)](https://flutter.dev) [![Release](https://img.shields.io/badge/Release-v1.10.22_One-day--one-version-blue?style=flat)](https://github.com/iammohammedashraf/Expensy-Personal/releases/latest) [![License](https://img.shields.io/badge/License-GPL--3.0-black?style=flat)](LICENSE)

<p align="center">
  A local-first personal finance tracker for Android that keeps every account, transaction and balance on the device and nowhere else.
</p>

> **This is Mohamed Ashraf's app.** I'm [@iammohammedashraf](https://github.com/iammohammedashraf), and this is the finance app I use every day. It is built for myself and shaped by how money actually works in Egypt: EGP accounts, instalments, Gam3ya circles, paylater cards, and money lent to and borrowed from people. Personal use only, not a product or a service.

> **The original app is not mine.** Expensy was written by [mina-android](https://github.com/mina-android/Expensy), and the design, the architecture and the code this fork started from are theirs. The fork stays under the same **GPL-3.0** license and keeps that attribution intact. What I add sits on top of their app.

</div>

---

## What's new

Latest: **1.10.22 One day, one version**. One day of work, in three groups:

**New**
- **Analysis is one screen.** Statistics, Insights, Yearly Analysis and Wrapped are four tabs of one Analysis screen, and every figure opens the transactions behind it.
- **Budgets, goals, circles and plans have their own pages.** Budgets owns spending limits and goals have their own screen, both in More under Financial tools with their counts; a circle has a header with a due filter and can be paid from the card; an instalment plan header carries the month total.
- **Recurring and the calendar are things you can act on.** Pause and resume a series, move its next date, and pay or skip several at once; a calendar day opens the bill, the instalment or the person behind it; Outlook opens with its horizon.
- **Arabic throughout.** Tajawal ships inside the app, the About rows follow the app language, and the Home dashboard labels are translated.

**Changed**
- **The net worth card explains itself.** It states net worth, then what has already been taken off, then what moved in the window; both lines name that window (today, since a date, all time), so they cannot be read as the month of spending beside them.
- **Excluding an account now means everywhere.** Debt, spending, Analysis, Yearly, Insights and budgets all leave an excluded account out, and the Home budgets tile divides by the same rollover-adjusted allowance as the Budgets screen.
- **Every figure says what it measures.** The Accounts total respects your exclusions, cards report what you owe, debts say whose money it is, upcoming measures cash, zero amounts print without a sign, and a plan with no end date says so.
- **Checked at 360 and 400.** Every screen above is drawn at both widths in the build, so a truncated amount or label shows up before it ships.

**Fixed**
- **Typing in a split and writing a note.** The number pad comes back when you pick an account row in Split across accounts and the copy popup no longer lands on it; Enter makes a new line in a note and the field grows to six lines.
- **Figures that moved while you read them.** Every count-up starts from the value it was showing, never from zero.
- **Sentences that said the wrong thing.** A period with no change says so in the same window as the movement line, and the spent tile only calls the month quiet when it is.

Releases use the numbering **1.A.B.C.D** and each has a name. The full history, release by release, is in [CHANGELOG](CHANGELOG.md), and [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) explains how the app fits together.

## Navigation

[Features](#features) &bull; [Screenshots](#screenshots) &bull; [Downloads](#downloads) &bull; [Self Building & Local Setup](#self-building--local-setup) &bull; [Contribution](#contribution) &bull; [About the Developer](#about-the-developer) &bull; [Donate](#donate) &bull; [License](#license)

---

## Features

### Core Capabilities

- **Account & Card Balance Management**: Manage liquid bank accounts, cash wallets, debit cards, credit cards, digital wallets, investments, and physical gold holdings. Debit cards inherit balances directly from linked bank accounts to prevent ledger duplication.
- **Categories & Subcategories**: Organize expenses and income with a clean `Parent › Subcategory` hierarchy, a two-tier progressive category picker, and automatic parent roll-up across budgets and reports.
- **Term Deposits & Certificates of Deposit**: Record fixed-term deposits with customizable yield collection frequencies (daily, monthly, yearly) crediting linked accounts automatically, complete with early redemption calculations.
- **Budgeting with Roll-Over Tracking**: Establish category or subcategory budgets where unused allocations carry forward into subsequent billing cycles, complemented by a Safe-to-Spend daily allowance pacer.
- **Fast Transaction Logging**: Register routine transactions using configurable one-tap presets, split transactions across multiple categories/subcategories, a dedicated `Transfer` category for internal transfers, and an integrated expression-evaluating numeric keypad.
- **Recurring Bills, Installments, Debt & Goals**: Track recurring subscriptions and installments (with background auto-pay and skip/pay progress tracking), incoming/outgoing loans, lent/borrowed contacts, wishlists, and savings goals.
- **Analysis, in four tabs**: Statistics, Insights, Yearly Analysis and Expensy Wrapped sit in one Analysis screen, covering monthly trends, category-matched pie charts with subcategory drill-down, a financial calendar and a story-style summary. Every figure opens the transactions behind it.
- **Data Export, Encrypted Backups & Migration**: Export Excel (`.xlsx`) workbooks (with `Category` and `Subcategory` columns) and formatted PDF financial statements, create encrypted (`.enc`) or JSON backups with selective restore and scheduled SAF auto-backup, or migrate directly from **TrackWallet (`.csv`)** and **GreenStash (`.json`)**.
- **Multi-Language & Material You**: Supports Material You dynamic colors, pitch-black AMOLED mode, and 12 languages including English, Arabic, Bangla (`বাংলা`), French, German, Hindi, Spanish, Portuguese, Chinese, Japanese, Russian, and Italian.

### Architecture & Data Handling

- **Local-First Architecture**: All transactional ledgers, accounts, and preferences reside exclusively in an on-device SQLite database. No external account registration or cloud connectivity is required.
- **Zero Outbound Telemetry**: No diagnostic events, behavioral metrics, or personal financial figures are transmitted across the network. Network access is used only to fetch public currency exchange and gold rates.
- **Resource Footprint**: The published APK is about 33 MB, with near-instant startup times and no persistent background services outside optional local notification triggers.

---

## Screenshots

Every image below is rendered from the app itself: the current build, 390 dp wide, light theme, one seeded set of accounts and transactions. They are produced by the render tests in `test/` on every push, so a screen that changes shows up here as it is, not as it was.

<table width="100%" border="0" cellspacing="0" cellpadding="4">
  <tr>
    <td width="33.33%" align="center" valign="top">
      <img src="screenshots/home.png" alt="Home: net worth, the daily budget and the accounts at a glance" width="100%" />
    </td>
    <td width="33.33%" align="center" valign="top">
      <img src="screenshots/accounts.png" alt="Accounts: every balance and the total, with the cards on their own tab" width="100%" />
    </td>
    <td width="33.33%" align="center" valign="top">
      <img src="screenshots/transactions.png" alt="Transactions: the ledger grouped by day, with category chips" width="100%" />
    </td>
  </tr>
  <tr>
    <td width="33.33%" align="center" valign="top">
      <img src="screenshots/analysis.png" alt="Analysis, this month: income, spending, net and the category donut" width="100%" />
    </td>
    <td width="33.33%" align="center" valign="top">
      <img src="screenshots/analysis-trends.png" alt="Analysis, trends: how the months compare" width="100%" />
    </td>
    <td width="33.33%" align="center" valign="top">
      <img src="screenshots/budgets.png" alt="Budgets: limits, what is left and the rollover" width="100%" />
    </td>
  </tr>
  <tr>
    <td width="33.33%" align="center" valign="top">
      <img src="screenshots/calendar.png" alt="Financial calendar: what is due on each day" width="100%" />
    </td>
    <td width="33.33%" align="center" valign="top">
      <img src="screenshots/recurring.png" alt="Recurring: subscriptions and when they are next due" width="100%" />
    </td>
    <td width="33.33%" align="center" valign="top">
      <img src="screenshots/goals.png" alt="Savings goals: what is saved against each target" width="100%" />
    </td>
  </tr>
  <tr>
    <td width="33.33%" align="center" valign="top">
      <img src="screenshots/circles.png" alt="Gam3ya: each circle, what it takes a month and when the next payment is due" width="100%" />
    </td>
    <td width="33.33%" align="center" valign="top">
      <img src="screenshots/instalments.png" alt="Instalment plans: the plans, the month total and what is left" width="100%" />
    </td>
    <td width="33.33%" align="center" valign="top">
      <img src="screenshots/more.png" alt="More: total wealth, assets against liabilities, and every tool in one place" width="100%" />
    </td>
  </tr>
  <tr>
    <td width="33.33%" align="center" valign="top">
      <img src="screenshots/settings.png" alt="Settings: the theme, the accent colour and the app font" width="100%" />
    </td>
    <td width="33.33%" align="center" valign="top">
      <img src="screenshots/home-ar.png" alt="Home in Arabic" width="100%" />
    </td>
    <td width="33.33%" align="center" valign="top">
      <img src="screenshots/analysis-ar.png" alt="Analysis in Arabic" width="100%" />
    </td>
  </tr>
</table>

---
## Downloads

Every version gets its own release, dated the day it shipped, and every build within that version replaces that release's APK, so the file is always the newest build of the newest version. This link always points at it:

**https://github.com/iammohammedashraf/Expensy-Personal/releases/latest/download/app-release.apk**

| Platform | Architecture | Package Type | Download Link | Notes |
| :--- | :--- | :--- | :--- | :--- |
| **Android** | arm64-v8a | `.apk` | [Download the latest build](https://github.com/iammohammedashraf/Expensy-Personal/releases/latest/download/app-release.apk) | Modern 64-bit devices. Installs over the previous build and keeps your data. |

The original project's releases remain at [mina-android/Expensy](https://github.com/mina-android/Expensy/releases).

---

## Self Building & Local Setup

### 1. Prerequisites

Ensure your development environment has the following software installed:

- **Flutter SDK**: `3.50.1` (stable channel), the version the release is built with
- **Dart SDK**: `3.3.0` or higher, which is what the package pins
- **Android SDK**: the platform Flutter `3.50.1` pins; the project follows the Flutter default rather than fixing a level
- **Java Development Kit**: JDK `17`, which the Gradle build targets
- **Git**: `2.30+`

### 2. Repository Setup

```bash
# Clone this fork
git clone https://github.com/iammohammedashraf/Expensy-Personal.git

# Navigate into the project root
cd Expensy-Personal

# Verify Flutter environment
flutter doctor
```

### 3. Dependency Installation

```bash
# Fetch required Flutter and Dart dependencies
flutter pub get
```

### 4. Build Compilation

```bash
# Compile split per-ABI release APKs
flutter build apk --split-per-abi --release

# Or compile a single universal APK
flutter build apk --release
```

Compiled binaries will be generated inside `build/app/outputs/flutter-apk/`.

### 5. Running the Application Locally

```bash
# Connect a device or launch an emulator, then execute
flutter run --release
```

---

## Contribution

Contributions aimed at bug fixes, translation improvements, and performance optimizations are welcome.

### Contribution Process

1. **Check Issues**: Review existing GitHub Issues to verify whether a problem or enhancement is already documented.
2. **Open a Discussion**: For substantial structural or database schema alterations, open an issue first to discuss the design.
3. **Branching**: Branch off `main` using descriptive branch names (`fix/issue-description` or `feat/feature-name`).
4. **Code Quality**:
   - Ensure code passes static analysis: `flutter analyze`
   - Run unit and widget tests: `flutter test`
5. **Pull Request**: Open a pull request against `main` providing a clear breakdown of changes and relevant issue links.

---

## About the Developer

This fork is kept by **Mohamed Ashraf** ([@iammohammedashraf](https://github.com/iammohammedashraf)). It is his own daily-use finance app: built for himself, for EGP, and for the way money moves in Egypt, including instalments, paylater cards, Gam3ya circles and lending between people. It is personal use only, and not offered as a product.

The app itself was written by **[mina-android](https://github.com/mina-android/Expensy)**, the original author of Expensy. The design, the architecture and the code this fork started from are theirs, and the GPL-3.0 license and that attribution stay in place.

[![GitHub](https://img.shields.io/badge/GitHub-iammohammedashraf-181717?style=flat&logo=github&logoColor=white)](https://github.com/iammohammedashraf) [![Upstream](https://img.shields.io/badge/Upstream-mina--android%2FExpensy-181717?style=flat&logo=github&logoColor=white)](https://github.com/mina-android/Expensy)

---

## Support the original author

This fork is a personal build with nothing to sell. If you want to support the work this app is built on, support **mina-android**, who wrote Expensy:

[![PayPal](https://img.shields.io/badge/PayPal-Donate-00457C?style=flat&logo=paypal&logoColor=white)](https://paypal.me/minaashraf285) [![GitHub Sponsors](https://img.shields.io/badge/GitHub%20Sponsors-Sponsor-EA4AAA?style=flat&logo=githubsponsors&logoColor=white)](https://github.com/sponsors/mina-android) [![Ko-fi](https://img.shields.io/badge/Ko--fi-Support-FF5E5B?style=flat&logo=kofi&logoColor=white)](https://ko-fi.com/minaashraf285)

---

## License

Distributed under the **GNU General Public License v3.0**. See the [`LICENSE`](LICENSE) file in the root directory for the complete legal text. That file is the unmodified GPL-3.0 text, and its only copyright line is the Free Software Foundation's own:

```text
Copyright (C) 2007 Free Software Foundation, Inc. <https://fsf.org/>
```

The original project states its own copyright in its README, in these words:

```text
Copyright (c) 2026 mina-android
Licensed under the GNU General Public License v3.0.
```

Expensy was written by **mina-android** ([mina-android/Expensy](https://github.com/mina-android/Expensy)). This fork keeps the same licence and that attribution, as GPL-3.0 requires of a modified version, and the changes made in this fork are recorded in the repository's commit history.

## Bundled fonts

The Settings font choices ship inside the app (assets/fonts) under the SIL Open Font License 1.1: Inter, DM Sans, Nunito, Nunito Sans, Outfit, Plus Jakarta Sans, Sora, Space Grotesk and Poppins, plus Tajawal and Noto Sans Arabic for Arabic text. Copyright belongs to their respective authors; see fonts.google.com for each family's license and credits.
