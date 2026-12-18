#!/usr/bin/env python3
"""1.10.19 Goals: version bump, notes, changelog, screenshot run."""

def sub(path, old, new):
    s = open(path).read()
    if old not in s:
        raise SystemExit(f'missing in {path}: {old[:60]}')
    open(path, 'w').write(s.replace(old, new, 1))

sub('.github/workflows/analysis-preview.yml',
    "          flutter test --no-pub test/budgets_render_test.dart\n",
    "          flutter test --no-pub test/budgets_render_test.dart\n          flutter test --no-pub test/goals_render_test.dart\n")
sub('pubspec.yaml', 'version: 1.10.18+63', 'version: 1.10.19+64')
sub('lib/utils/app_version.dart', "const String kAppVersion = '1.10.18';",
    "const String kAppVersion = '1.10.19';")
sub('lib/utils/app_version.dart', "const String kAppVersionName = 'Recurring actions';",
    "const String kAppVersionName = 'Goals';")

entry = """const List<ReleaseNotes> kReleaseNotes = [
  ReleaseNotes('1.10.19', 'Goals', Color(0xFFF57C00), [
    ChangeItem(Icons.call_split_rounded, 'Budgets and goals, apart',
        'Budgets asked two questions on one screen. Goals have their own screen now, and Budgets owns limits on spending only.'),
    ChangeItem(Icons.apps_rounded, 'Both reachable from More',
        'Budgets and Goals both sit in More under Financial tools, with the count of each, so neither is only reachable from Home.'),
  ]),
"""
sub('lib/screens/whats_new_screen.dart', 'const List<ReleaseNotes> kReleaseNotes = [\n', entry)

notes = open('RELEASE_NOTES.md').read()
notes = notes.replace('## Expensy Personal 1.10.18 "Recurring actions"', '## Expensy Personal 1.10.19 "Goals"')
notes = notes.replace("""**What's in this build**

- **Pause a series.**""",
"""**What's in this build**

- **Budgets and goals, apart.** Budgets used to answer two questions behind one title and a tab. Goals have their own screen now: total saved against the target, the progress bar, and the goal cards. Budgets keeps the limits on spending.
- **Both reachable from More.** Budgets and Goals are listed in More under Financial tools with the count of each, so neither is only reachable from Home.

**From 1.10.18**

- **Pause a series.**""")
open('RELEASE_NOTES.md', 'w').write(notes)

sub('CHANGELOG.md',
    "        1.10.18 Recurring actions : pause and resume, move the next date, bulk pay and skip",
    "        1.10.18 Recurring actions : pause and resume, move the next date, bulk pay and skip\n        1.10.19 Goals : goals get their own screen, both listed in More")
sub('CHANGELOG.md', "| **1.10.18** | **Recurring actions** | +63 |",
    "| **1.10.19** | **Goals** | +64 | Goals move to their own screen with their own total, and Budgets owns spending limits only; both are listed in More under Financial tools |\n| **1.10.18** | **Recurring actions** | +63 |")

detail = """## [1.10.19] Goals

Budgets and goals were one screen with a tab between them, which made the title a promise the screen could not keep: two questions, one page.

- **Goals have their own screen.** `GoalsScreen` owns the saved-against-target total, the progress bar, the goal cards and the add action. `GoalCard` moved out of the budgets screen to live there.
- **Budgets owns spending limits.** The segmented control, the goals branch of the hero, the goals list and the add-goal action are gone from `BudgetScreen`, and its title reads "Budgets".
- **Both reachable from More.** Two entries under Financial tools, with `more_budgetsSub` and `more_goalsSub` counts, so the hub reaches every function.
- **Screenshots:** `test/goals_render_test.dart` draws the new screen at phone size.

---


## [1.10.18] Recurring actions"""
sub('CHANGELOG.md', '## [1.10.18] Recurring actions', detail)

sub('README.md', 'Release-v1.10.18_Recurring-actions-blue', 'Release-v1.10.19_Goals-blue')
sub('README.md', 'Download (1.10.18 Recurring actions)', 'Download (1.10.19 Goals)')
print('1.10.19 prepared')
