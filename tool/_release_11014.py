#!/usr/bin/env python3
"""1.10.14 Financial Calendar: version bump, notes, changelog, screenshot run."""

def sub(path, old, new):
    s = open(path).read()
    if old not in s:
        raise SystemExit(f'missing in {path}: {old[:60]}')
    open(path, 'w').write(s.replace(old, new, 1))

sub('.github/workflows/analysis-preview.yml',
    "          flutter test --no-pub test/cards_render_test.dart\n",
    "          flutter test --no-pub test/cards_render_test.dart\n          flutter test --no-pub test/calendar_render_test.dart\n")
sub('pubspec.yaml', 'version: 1.10.13+58', 'version: 1.10.14+59')
sub('lib/utils/app_version.dart', "const String kAppVersion = '1.10.13';",
    "const String kAppVersion = '1.10.14';")
sub('lib/utils/app_version.dart', "const String kAppVersionName = 'Cards';",
    "const String kAppVersionName = 'Calendar';")

entry = """const List<ReleaseNotes> kReleaseNotes = [
  ReleaseNotes('1.10.14', 'Calendar', Color(0xFFF57C00), [
    ChangeItem(Icons.touch_app_rounded, 'A day you can act on',
        'Bills, instalments and repayments due on a day now open the thing itself, so the day stops being a list you can only read.'),
  ]),
"""
sub('lib/screens/whats_new_screen.dart', 'const List<ReleaseNotes> kReleaseNotes = [\n', entry)

notes = open('RELEASE_NOTES.md').read()
notes = notes.replace('## Expensy Personal 1.10.13 "Cards"', '## Expensy Personal 1.10.14 "Calendar"')
notes = notes.replace("""**What's in this build**

- **The card total is what you owe.**""",
"""**What's in this build**

- **A day you can act on.** Open a day in the Financial Calendar and every bill, instalment and repayment due on it now opens the thing itself, where you pay, skip or record it. The rows carry a chevron so it is clear they lead somewhere.

**From 1.10.13**

- **The card total is what you owe.**""")
open('RELEASE_NOTES.md', 'w').write(notes)

sub('CHANGELOG.md',
    "        1.10.13 Cards : the Cards tab reports what you owe, zero amounts lose their sign",
    "        1.10.13 Cards : the Cards tab reports what you owe, zero amounts lose their sign\n        1.10.14 Calendar : every row due on a day opens the thing itself")
sub('CHANGELOG.md', "| **1.10.13** | **Cards** | +58 |",
    "| **1.10.14** | **Calendar** | +59 | Bills, instalments and repayments due on a day open the payment, the loan or the person, so the day is a place to act rather than a list to read |\n| **1.10.13** | **Cards** | +58 |")

detail = """## [1.10.14] Calendar

The day panel in the Financial Calendar listed what was due and stopped there: a figure with no way to act on it.

- **Bills due open the payment.** Each recurring row pushes `RecurringDetailScreen`, where it is paid or skipped.
- **Loans due open the loan.** Each loan row pushes `LoanDetailScreen`.
- **Repayments due open the person.** Each repayment row pushes `LendedPersonScreen`, and stays inert when the person is missing rather than opening a blank screen.
- **The rows say so.** A chevron on the trailing edge marks the rows that lead somewhere.
- **Screenshots:** `test/calendar_render_test.dart` draws the month at phone size with a bill due today.

---


## [1.10.13] Cards"""
sub('CHANGELOG.md', '## [1.10.13] Cards', detail)

sub('README.md', 'Release-v1.10.13_Cards-blue', 'Release-v1.10.14_Calendar-blue')
sub('README.md', 'Download (1.10.13 Cards)', 'Download (1.10.14 Calendar)')
print('1.10.14 prepared')
