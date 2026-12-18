#!/usr/bin/env python3
"""1.10.20 Home: version bump, notes, changelog."""

def sub(path, old, new):
    s = open(path).read()
    if old not in s:
        raise SystemExit(f'missing in {path}: {old[:60]}')
    open(path, 'w').write(s.replace(old, new, 1))

sub('pubspec.yaml', 'version: 1.10.19+64', 'version: 1.10.20+65')
sub('lib/utils/app_version.dart', "const String kAppVersion = '1.10.19';",
    "const String kAppVersion = '1.10.20';")
sub('lib/utils/app_version.dart', "const String kAppVersionName = 'Goals';",
    "const String kAppVersionName = 'Home';")

entry = """const List<ReleaseNotes> kReleaseNotes = [
  ReleaseNotes('1.10.20', 'Home', Color(0xFFF57C00), [
    ChangeItem(Icons.wrap_text_rounded, 'Home fits a smaller phone',
        'On a 360pt screen the Debts and Loans tile cut its second figure off. The line carries both figures and now wraps instead of truncating.'),
    ChangeItem(Icons.edit_calendar_outlined, 'The month tile names the right month',
        'The Spent this month tile said "No spending last month yet" when this month was empty.'),
  ]),
"""
sub('lib/screens/whats_new_screen.dart', 'const List<ReleaseNotes> kReleaseNotes = [\n', entry)

notes = open('RELEASE_NOTES.md').read()
notes = notes.replace('## Expensy Personal 1.10.19 "Goals"', '## Expensy Personal 1.10.20 "Home"')
notes = notes.replace("""**What's in this build**

- **Budgets and goals, apart.**""",
"""**What's in this build**

- **Home fits a smaller phone.** The Debts and Loans tile prints two figures on its second line; at 360pt the second one was cut off with an ellipsis. The line wraps now, checked at 360, 390 and 400.
- **The month tile names the right month.** The Spent this month tile said "No spending last month yet" when this month was empty.

**From 1.10.19**

- **Budgets and goals, apart.**""")
open('RELEASE_NOTES.md', 'w').write(notes)

sub('CHANGELOG.md',
    "        1.10.19 Goals : goals get their own screen, both listed in More",
    "        1.10.19 Goals : goals get their own screen, both listed in More\n        1.10.20 Home : the two-fact tile line wraps at 360, the month tile names its month")
sub('CHANGELOG.md', "| **1.10.19** | **Goals** | +64 |",
    "| **1.10.20** | **Home** | +65 | Home is checked at 360, 390 and 400: the Debts and Loans line wraps instead of truncating, and the month tile names the month it means |\n| **1.10.19** | **Goals** | +64 |")

detail = """## [1.10.20] Home

Home is the screen opened every day, so it is now drawn at three widths in CI (`test/home_render_test.dart`, 360 / 390 / 400) and the pass fixed what that showed.

- **The two-fact line wraps.** The Debts and Loans tile prints "Owed to you X · You owe Y" under its title; at 360pt the second figure was truncated. It allows two lines now.
- **The month tile names its month.** The Spent this month tile's empty text said "No spending last month yet"; it says "No spending yet this month", in both languages.
- **Checked and left alone:** the Net Worth card's count excludes transfers, which is why it can read 0 while an account circle counts the transfer that moved money between your own accounts. The tiles that read 0.00 are each a way into their own screen.

---


## [1.10.19] Goals"""
sub('CHANGELOG.md', '## [1.10.19] Goals', detail)

sub('README.md', 'Release-v1.10.19_Goals-blue', 'Release-v1.10.20_Home-blue')
sub('README.md', 'Download (1.10.19 Goals)', 'Download (1.10.20 Home)')
print('1.10.20 prepared')
