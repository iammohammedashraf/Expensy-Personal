import json, re

p = '.github/workflows/analysis-preview.yml'
s = open(p).read().replace(
    "          flutter test --no-pub test/outlook_render_test.dart\n",
    "          flutter test --no-pub test/outlook_render_test.dart\n          flutter test --no-pub test/accounts_render_test.dart\n")
open(p, 'w').write(s)

p = 'pubspec.yaml'
s = open(p).read().replace('version: 1.10.11+56', 'version: 1.10.12+57')
open(p, 'w').write(s)

p = 'lib/utils/app_version.dart'
s = open(p).read().replace("const String kAppVersion = '1.10.11';", "const String kAppVersion = '1.10.12';")
s = s.replace("const String kAppVersionName = 'Outlook';", "const String kAppVersionName = 'Balances';")
open(p, 'w').write(s)

p = 'lib/screens/whats_new_screen.dart'
s = open(p).read()
entry = """const List<ReleaseNotes> kReleaseNotes = [
  ReleaseNotes('1.10.12', 'Balances', Color(0xFFF57C00), [
    ChangeItem(Icons.account_balance_wallet_outlined, 'The total is the one you asked for',
        'The Accounts total now respects the accounts you excluded from totals instead of quietly adding them back in, and the line under it says what the figure includes.'),
    ChangeItem(Icons.credit_card_rounded, 'Accounts and cards counted apart',
        'The header counts accounts and cards separately, so "3 accounts" can no longer hide a card.'),
    ChangeItem(Icons.open_in_new_rounded, 'The total leads somewhere',
        'Tapping the total opens Net Worth, where the same money is broken down.'),
  ]),
"""
s = s.replace("const List<ReleaseNotes> kReleaseNotes = [\n", entry, 1)
open(p, 'w').write(s)

notes = open('RELEASE_NOTES.md').read()
notes = notes.replace('## Expensy Personal 1.10.11 "Outlook"', '## Expensy Personal 1.10.12 "Balances"')
notes = notes.replace("""**What's in this build**

- **Outlook opens with its horizon.**""",
"""**What's in this build**

- **The Accounts total is the one you asked for.** It used to add up every account, including the ones you had excluded from totals; it now respects those exclusions and counts card balances against the net, and a line under the figure says exactly what is in it.
- **Accounts and cards are counted apart.** The header reads "2 accounts · 1 card" instead of folding a card into an account count.
- **The total leads somewhere.** Tapping it opens Net Worth, where the same money is broken down by cash, assets and liabilities.

**From 1.10.11**

- **Outlook opens with its horizon.**""")
open('RELEASE_NOTES.md', 'w').write(notes)

p = 'CHANGELOG.md'
s = open(p).read()
s = s.replace("""        1.10.11 Outlook : the horizon in the header, upcoming opens its commitments""",
"""        1.10.11 Outlook : the horizon in the header, upcoming opens its commitments
        1.10.12 Balances : the Accounts total respects your exclusions, accounts and cards counted apart""")
s = s.replace("""| **1.10.11** | **Outlook** | +56 |""",
"""| **1.10.12** | **Balances** | +57 | The Accounts total respects accounts excluded from totals and counts card balances against the net, with a line saying what it includes; the header counts accounts and cards apart; the total opens Net Worth |
| **1.10.11** | **Outlook** | +56 |""")
detail = """## [1.10.12] Balances

The Accounts screen answers one question: how much is actually mine right now, across which accounts.

- **The total respects your settings.** The hero used `totalBalanceAll`, which summed every account and silently ignored `excludeFromTotal` and `excludeFromBankTotal`. It now uses `totalBalance`: liquid accounts minus card balances, with the accounts you excluded left out. A line under the figure states that in words (`accounts_totalBalanceSub`).
- **Accounts and cards are counted apart.** The header subtitle is `accounts_headerSub('{accounts}', '{cards}')`, so a card can no longer hide inside an account count.
- **The total is a way in.** Tapping the hero opens Net Worth, where the same money is broken down by cash, assets and liabilities.
- **Screenshots:** `test/accounts_render_test.dart` draws the screen at phone size with two accounts and one card.

---


## [1.10.11] Outlook"""
s = s.replace("## [1.10.11] Outlook", detail, 1)
open(p, 'w').write(s)

p = 'README.md'
s = open(p).read().replace('Release-v1.10.11_Outlook-blue', 'Release-v1.10.12_Balances-blue')
s = s.replace('Download (1.10.11 Outlook)', 'Download (1.10.12 Balances)')
open(p, 'w').write(s)
print('1.10.12 prepared')
