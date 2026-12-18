#!/usr/bin/env python3
"""1.10.15 Settings: version bump, notes, changelog, screenshot run."""

def sub(path, old, new):
    s = open(path).read()
    if old not in s:
        raise SystemExit(f'missing in {path}: {old[:60]}')
    open(path, 'w').write(s.replace(old, new, 1))

sub('.github/workflows/analysis-preview.yml',
    "          flutter test --no-pub test/calendar_render_test.dart\n",
    "          flutter test --no-pub test/calendar_render_test.dart\n          flutter test --no-pub test/settings_render_test.dart\n")
sub('pubspec.yaml', 'version: 1.10.14+59', 'version: 1.10.15+60')
sub('lib/utils/app_version.dart', "const String kAppVersion = '1.10.14';",
    "const String kAppVersion = '1.10.15';")
sub('lib/utils/app_version.dart', "const String kAppVersionName = 'Calendar';",
    "const String kAppVersionName = 'Settings';")

entry = """const List<ReleaseNotes> kReleaseNotes = [
  ReleaseNotes('1.10.15', 'Settings', Color(0xFFF57C00), [
    ChangeItem(Icons.translate_rounded, 'Settings speaks your language',
        'Trash, What is new and Changelog were hard-coded in English. They follow the app language now, including the count of items in the trash.'),
  ]),
"""
sub('lib/screens/whats_new_screen.dart', 'const List<ReleaseNotes> kReleaseNotes = [\n', entry)

notes = open('RELEASE_NOTES.md').read()
notes = notes.replace('## Expensy Personal 1.10.14 "Calendar"', '## Expensy Personal 1.10.15 "Settings"')
notes = notes.replace("""**What's in this build**

- **A day you can act on.**""",
"""**What's in this build**

- **Settings speaks your language.** The Trash, What's new and Changelog rows were hard-coded English. They follow the app language now, and the trash count is a proper plural.

**From 1.10.14**

- **A day you can act on.**""")
open('RELEASE_NOTES.md', 'w').write(notes)

sub('CHANGELOG.md',
    "        1.10.14 Calendar : every row due on a day opens the thing itself",
    "        1.10.14 Calendar : every row due on a day opens the thing itself\n        1.10.15 Settings : the About rows follow the app language")
sub('CHANGELOG.md', "| **1.10.14** | **Calendar** | +59 |",
    "| **1.10.15** | **Settings** | +60 | Trash, What's new and Changelog follow the app language, with a proper plural for the trash count |\n| **1.10.14** | **Calendar** | +59 |")

detail = """## [1.10.15] Settings

The About section was the last place with English baked into the widget.

- **The rows follow the app language.** `settings_trash`, `settings_trashEmptySub`, `settings_whatsNew`, `settings_whatsNewSub`, `settings_changelog` and `settings_changelogSub` replace the hard-coded strings, in every locale file.
- **The trash count is a plural.** `settings_trashCount` reads "1 item" or "12 items" instead of "12 item(s)".
- **Screenshots:** `test/settings_render_test.dart` draws the screen at phone size.

---


## [1.10.14] Calendar"""
sub('CHANGELOG.md', '## [1.10.14] Calendar', detail)

sub('README.md', 'Release-v1.10.14_Calendar-blue', 'Release-v1.10.15_Settings-blue')
sub('README.md', 'Download (1.10.14 Calendar)', 'Download (1.10.15 Settings)')
print('1.10.15 prepared')
