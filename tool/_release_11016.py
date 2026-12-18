#!/usr/bin/env python3
"""1.10.16 Recurring: version bump, notes, changelog, screenshot run."""

def sub(path, old, new):
    s = open(path).read()
    if old not in s:
        raise SystemExit(f'missing in {path}: {old[:60]}')
    open(path, 'w').write(s.replace(old, new, 1))

sub('.github/workflows/analysis-preview.yml',
    "          flutter test --no-pub test/settings_render_test.dart\n",
    "          flutter test --no-pub test/settings_render_test.dart\n          flutter test --no-pub test/recurring_render_test.dart\n")
sub('pubspec.yaml', 'version: 1.10.15+60', 'version: 1.10.16+61')
sub('lib/utils/app_version.dart', "const String kAppVersion = '1.10.15';",
    "const String kAppVersion = '1.10.16';")
sub('lib/utils/app_version.dart', "const String kAppVersionName = 'Settings';",
    "const String kAppVersionName = 'Recurring';")

entry = """const List<ReleaseNotes> kReleaseNotes = [
  ReleaseNotes('1.10.16', 'Recurring', Color(0xFFF57C00), [
    ChangeItem(Icons.calculate_rounded, 'A year, not an estimate',
        'The Recurring total showed a per-week figure worked out by dividing the month by 4.33. It shows the year instead, which is the same commitment twelve times, with nothing estimated.'),
  ]),
"""
sub('lib/screens/whats_new_screen.dart', 'const List<ReleaseNotes> kReleaseNotes = [\n', entry)

notes = open('RELEASE_NOTES.md').read()
notes = notes.replace('## Expensy Personal 1.10.15 "Settings"', '## Expensy Personal 1.10.16 "Recurring"')
notes = notes.replace("""**What's in this build**

- **Settings speaks your language.**""",
"""**What's in this build**

- **A year, not an estimate.** The Recurring total showed "per week" by dividing the monthly figure by 4.33, which is an estimate dressed as a fact. It now shows the year: the same commitment twelve times, exact.

**From 1.10.15**

- **Settings speaks your language.**""")
open('RELEASE_NOTES.md', 'w').write(notes)

sub('CHANGELOG.md',
    "        1.10.15 Settings : the About rows follow the app language",
    "        1.10.15 Settings : the About rows follow the app language\n        1.10.16 Recurring : a year instead of an estimated week")
sub('CHANGELOG.md', "| **1.10.15** | **Settings** | +60 |",
    "| **1.10.16** | **Recurring** | +61 | The Recurring total shows the year instead of a per-week figure divided by 4.33 |\n| **1.10.15** | **Settings** | +60 |")

detail = """## [1.10.16] Recurring

The hero printed a per-week figure derived from the month by dividing by 4.33. A month is not four and a third weeks, so the number was an estimate presented as fact.

- **The year replaces it.** `recurring_perYear(fmt(_m * 12))` states the same commitment twelve times, which is arithmetic rather than an assumption.
- **Screenshots:** `test/recurring_render_test.dart` draws the list at phone size with a payment due today and two later.

---


## [1.10.15] Settings"""
sub('CHANGELOG.md', '## [1.10.15] Settings', detail)

sub('README.md', 'Release-v1.10.15_Settings-blue', 'Release-v1.10.16_Recurring-blue')
sub('README.md', 'Download (1.10.15 Settings)', 'Download (1.10.16 Recurring)')
print('1.10.16 prepared')
