#!/usr/bin/env python3
"""1.10.18 Recurring actions: version bump, notes, changelog."""

def sub(path, old, new):
    s = open(path).read()
    if old not in s:
        raise SystemExit(f'missing in {path}: {old[:60]}')
    open(path, 'w').write(s.replace(old, new, 1))

sub('pubspec.yaml', 'version: 1.10.17+62', 'version: 1.10.18+63')
sub('lib/utils/app_version.dart', "const String kAppVersion = '1.10.17';",
    "const String kAppVersion = '1.10.18';")
sub('lib/utils/app_version.dart', "const String kAppVersionName = 'Budgets';",
    "const String kAppVersionName = 'Recurring actions';")

entry = """const List<ReleaseNotes> kReleaseNotes = [
  ReleaseNotes('1.10.18', 'Recurring actions', Color(0xFFF57C00), [
    ChangeItem(Icons.pause_circle_outline_rounded, 'Pause a series, resume it later',
        'A subscription you stopped for now can be paused. It keeps its next date, leaves what is due and leaves the monthly figure, and one tap brings it back.'),
    ChangeItem(Icons.edit_calendar_outlined, 'Move the next date',
        'The due chip on a payment opens a date picker, so moving a payment is one tap instead of opening the whole editor.'),
    ChangeItem(Icons.checklist_rounded, 'Pay or skip several at once',
        'Select a few payments with the checklist in the header and pay or skip them in one action.'),
  ]),
"""
sub('lib/screens/whats_new_screen.dart', 'const List<ReleaseNotes> kReleaseNotes = [\n', entry)

notes = open('RELEASE_NOTES.md').read()
notes = notes.replace('## Expensy Personal 1.10.17 "Budgets"', '## Expensy Personal 1.10.18 "Recurring actions"')
notes = notes.replace("""**What's in this build**

- **Rollover reads in two lines.**""",
"""**What's in this build**

- **Pause a series.** A subscription you stopped for now can be paused: it keeps its next date, leaves what is due and leaves the monthly figure, and one tap resumes it. Pause state lives in the app preferences, so a paused series stays paused across restarts.
- **Move the next date.** The due chip opens a date picker; moving a payment no longer means opening the whole editor.
- **Pay or skip several at once.** The checklist in the header starts a selection, and a bar at the bottom pays or skips every selected payment through the same path a single one takes.

**From 1.10.17**

- **Rollover reads in two lines.**""")
open('RELEASE_NOTES.md', 'w').write(notes)

sub('CHANGELOG.md',
    "        1.10.17 Budgets : the rollover strip stops cutting off, the pacing sentence wraps",
    "        1.10.17 Budgets : the rollover strip stops cutting off, the pacing sentence wraps\n        1.10.18 Recurring actions : pause and resume, move the next date, bulk pay and skip")
sub('CHANGELOG.md', "| **1.10.17** | **Budgets** | +62 |",
    "| **1.10.18** | **Recurring actions** | +63 | Pause and resume a series, move its next date from the due chip, and pay or skip several at once |\n| **1.10.17** | **Budgets** | +62 |")

detail = """## [1.10.18] Recurring actions

Three things the screen could not do.

- **Pause and resume.** `AppProvider.setRecurringPaused` keeps the paused ids in the preferences (`paused_recurring_ids`), and `recurringDueOnDay` skips them, so a paused series stops being due without losing its next date. The screen's monthly figure excludes paused series too. No schema change was made: pausing is a state of the user's plan, not a column of the payment.
- **Move the next date.** The due chip on each card opens `showDatePicker` and writes the picked date through `updateRecurring`.
- **Bulk pay and skip.** The header checklist turns the cards into selectable rows, and `_BulkBar` pays (`markRecurringPaid`) or skips (`skipNextRecurring`) every selected payment, reporting how many went through.
- **Screenshots:** `test/recurring_render_test.dart` seeds one paused series so the paused card is drawn.

---


## [1.10.17] Budgets"""
sub('CHANGELOG.md', '## [1.10.17] Budgets', detail)

sub('README.md', 'Release-v1.10.17_Budgets-blue', 'Release-v1.10.18_Recurring-actions-blue')
sub('README.md', 'Download (1.10.17 Budgets)', 'Download (1.10.18 Recurring actions)')
print('1.10.18 prepared')
