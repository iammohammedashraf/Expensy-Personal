#!/usr/bin/env python3
"""1.10.13 Cards: version bump, notes, changelog and the screenshot run."""

def sub(path, old, new, count=1):
    s = open(path).read()
    if old not in s:
        raise SystemExit(f'missing in {path}: {old[:60]}')
    open(path, 'w').write(s.replace(old, new, count))

sub('.github/workflows/analysis-preview.yml',
    "          flutter test --no-pub test/accounts_render_test.dart\n",
    "          flutter test --no-pub test/accounts_render_test.dart\n          flutter test --no-pub test/cards_render_test.dart\n")

sub('pubspec.yaml', 'version: 1.10.12+57', 'version: 1.10.13+58')
sub('lib/utils/app_version.dart', "const String kAppVersion = '1.10.12';",
    "const String kAppVersion = '1.10.13';")
sub('lib/utils/app_version.dart', "const String kAppVersionName = 'Balances';",
    "const String kAppVersionName = 'Cards';")

entry = """const List<ReleaseNotes> kReleaseNotes = [
  ReleaseNotes('1.10.13', 'Cards', Color(0xFFF57C00), [
    ChangeItem(Icons.credit_card_rounded, 'The card total is what you owe',
        'The header card on the Cards tab now reports what the cards owe across the ones you count, instead of repeating the accounts total.'),
    ChangeItem(Icons.remove_circle_outline_rounded, 'Zero is just zero',
        'An expense that has not moved yet reads 0.00 EGP, not -0.00 EGP, and income that has not moved drops its plus sign.'),
  ]),
"""
sub('lib/screens/whats_new_screen.dart', 'const List<ReleaseNotes> kReleaseNotes = [\n', entry)

notes = open('RELEASE_NOTES.md').read()
notes = notes.replace('## Expensy Personal 1.10.12 "Balances"', '## Expensy Personal 1.10.13 "Cards"')
notes = notes.replace("""**What's in this build**

- **The Accounts total is the one you asked for.**""",
"""**What's in this build**

- **The card total is what you owe.** On the Cards tab the header card used to repeat the accounts total. It now reports what the cards owe across the ones you count, with a line saying so, and tapping it still opens Net Worth.
- **Zero is just zero.** An expense that has not moved reads "0.00 EGP" instead of "-0.00 EGP", and an income of zero drops its plus sign. Same fix on the transaction row, the loan row and the split sheet.

**From 1.10.12**

- **The Accounts total is the one you asked for.**""")
open('RELEASE_NOTES.md', 'w').write(notes)

sub('CHANGELOG.md',
    "        1.10.12 Balances : the Accounts total respects your exclusions, accounts and cards counted apart",
    "        1.10.12 Balances : the Accounts total respects your exclusions, accounts and cards counted apart\n        1.10.13 Cards : the Cards tab reports what you owe, zero amounts lose their sign")
sub('CHANGELOG.md', "| **1.10.12** | **Balances** | +57 |",
    "| **1.10.13** | **Cards** | +58 | The Cards tab hero reports what the cards owe across the cards you count, with a line saying so; zero amounts print without a sign everywhere |\n| **1.10.12** | **Balances** | +57 |")

detail = """## [1.10.13] Cards

The Cards tab was reporting the accounts total above a deck of cards.

- **The hero follows the tab.** On Cards it reads "Card balances", the amount is `totalCardsOwed` (what the cards owe, as a positive figure, honouring the accounts left out of totals), and the line under it says what that number covers. Tapping it still opens Net Worth.
- **Zero is just zero.** A new shared `signedAmount(amount, currency, sign)` prints a zero amount with no sign, so an expense that has not moved reads "0.00 EGP" rather than "-0.00 EGP", and zero income drops its plus. Applied on the account stats row, the transaction row, the loan row and the split sheet.
- **Screenshots:** `test/cards_render_test.dart` draws the Cards tab at phone size.

---


## [1.10.12] Balances"""
sub('CHANGELOG.md', '## [1.10.12] Balances', detail)

sub('README.md', 'Release-v1.10.12_Balances-blue', 'Release-v1.10.13_Cards-blue')
sub('README.md', 'Download (1.10.12 Balances)', 'Download (1.10.13 Cards)')
print('1.10.13 prepared')
