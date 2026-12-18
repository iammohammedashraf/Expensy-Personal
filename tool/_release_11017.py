#!/usr/bin/env python3
"""1.10.17 Budgets: version bump, notes, changelog, screenshot run."""

def sub(path, old, new):
    s = open(path).read()
    if old not in s:
        raise SystemExit(f'missing in {path}: {old[:60]}')
    open(path, 'w').write(s.replace(old, new, 1))

sub('.github/workflows/analysis-preview.yml',
    "          flutter test --no-pub test/recurring_render_test.dart\n",
    "          flutter test --no-pub test/recurring_render_test.dart\n          flutter test --no-pub test/budgets_render_test.dart\n")
sub('pubspec.yaml', 'version: 1.10.16+61', 'version: 1.10.17+62')
sub('lib/utils/app_version.dart', "const String kAppVersion = '1.10.16';",
    "const String kAppVersion = '1.10.17';")
sub('lib/utils/app_version.dart', "const String kAppVersionName = 'Recurring';",
    "const String kAppVersionName = 'Budgets';")

entry = """const List<ReleaseNotes> kReleaseNotes = [
  ReleaseNotes('1.10.17', 'Budgets', Color(0xFFF57C00), [
    ChangeItem(Icons.view_headline_rounded, 'Rollover reads in two lines',
        'A rollover budget packed its base, the rollover and the total into one small line that cut off. The base is already printed beside the period, so the strip now shows the rollover and the total, one per line.'),
    ChangeItem(Icons.wrap_text_rounded, 'The pacing sentence finishes',
        'The line telling you what is safe to spend a day wrapped to a second line instead of losing its end.'),
  ]),
"""
sub('lib/screens/whats_new_screen.dart', 'const List<ReleaseNotes> kReleaseNotes = [\n', entry)

notes = open('RELEASE_NOTES.md').read()
notes = notes.replace('## Expensy Personal 1.10.16 "Recurring"', '## Expensy Personal 1.10.17 "Budgets"')
notes = notes.replace("""**What's in this build**

- **A year, not an estimate.**""",
"""**What's in this build**

- **Rollover reads in two lines.** A rollover budget squeezed its base, the rollover and the total into one 10.5pt line that cut off with an ellipsis, and printed the base twice. The strip now carries the rollover and the total available, one per line.
- **The pacing sentence finishes.** "Safe to spend X a day for N days" wraps to a second line instead of losing its end.

**From 1.10.16**

- **A year, not an estimate.**""")
open('RELEASE_NOTES.md', 'w').write(notes)

sub('CHANGELOG.md',
    "        1.10.16 Recurring : a year instead of an estimated week",
    "        1.10.16 Recurring : a year instead of an estimated week\n        1.10.17 Budgets : the rollover strip stops cutting off, the pacing sentence wraps")
sub('CHANGELOG.md', "| **1.10.16** | **Recurring** | +61 |",
    "| **1.10.17** | **Budgets** | +62 | The rollover strip shows the rollover and the total on two lines instead of one truncated sentence, and the pacing line wraps |\n| **1.10.16** | **Recurring** | +61 |")

detail = """## [1.10.17] Budgets

The rollover strip on a budget card was a single 10.5pt sentence of three figures separated by dots, truncated with an ellipsis, and it repeated the base amount already printed beside the period.

- **Two figures, two lines.** The strip now prints the rollover from the previous period and the total available, each on its own line with room to be read.
- **The pacing line wraps.** `_BudgetPacingRow` allows two lines, so the amount and the number of days both survive.
- **Screenshots:** `test/budgets_render_test.dart` draws a monthly rollover budget and a weekly one at phone size.

---


## [1.10.16] Recurring"""
sub('CHANGELOG.md', '## [1.10.16] Recurring', detail)

sub('README.md', 'Release-v1.10.16_Recurring-blue', 'Release-v1.10.17_Budgets-blue')
sub('README.md', 'Download (1.10.16 Recurring)', 'Download (1.10.17 Budgets)')
print('1.10.17 prepared')
