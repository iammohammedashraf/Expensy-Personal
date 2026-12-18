import json, re

# workflow: draw the instalment screen too
p = '.github/workflows/analysis-preview.yml'
s = open(p).read().replace(
    "          flutter test --no-pub test/gam3ya_render_test.dart\n",
    "          flutter test --no-pub test/gam3ya_render_test.dart\n          flutter test --no-pub test/instalments_render_test.dart\n")
open(p, 'w').write(s)

# version
p = 'pubspec.yaml'
s = open(p).read().replace('version: 1.10.9+54', 'version: 1.10.10+55')
open(p, 'w').write(s)

p = 'lib/utils/app_version.dart'
s = open(p).read().replace("const String kAppVersion = '1.10.9';", "const String kAppVersion = '1.10.10';")
s = s.replace("const String kAppVersionName = 'Circles';", "const String kAppVersionName = 'Plans';")
open(p, 'w').write(s)

# in-app what's new
p = 'lib/screens/whats_new_screen.dart'
s = open(p).read()
entry = """const List<ReleaseNotes> kReleaseNotes = [
  ReleaseNotes('1.10.10', 'Plans', Color(0xFF7D5260), [
    ChangeItem(Icons.credit_score_outlined, 'Instalment plans say what they cost',
        'The screen opens with how many plans are running and what they come to this month, both counted from the plans themselves.'),
    ChangeItem(Icons.checklist_rounded, 'A card with no plans has a way forward',
        'The empty state now carries the button that adds a card, instead of explaining the emptiness and stopping there.'),
    ChangeItem(Icons.straighten_rounded, 'Circles read plainly',
        'A circle says "10 months left" or "Fully paid" instead of "Remaining 10", and a period amount stays on one line next to its date and actions.'),
  ]),
"""
s = s.replace("const List<ReleaseNotes> kReleaseNotes = [\n", entry, 1)
open(p, 'w').write(s)

# release notes
notes = open('RELEASE_NOTES.md').read()
notes = notes.replace('## Expensy Personal 1.10.9 "Circles"', '## Expensy Personal 1.10.10 "Plans"')
notes = notes.replace("""**What's in this build**

- **Gam3ya circles have a header""",
"""**What's in this build**

- **Instalment plans open with what they cost.** The header counts the plans running across your cards and adds up what falls due this month, both computed from the plans themselves rather than stored.
- **An empty screen offers the next step.** With no credit card there is nothing to plan, so the shared empty state now carries the button that adds a card.
- **Circles read plainly.** "Remaining 10" became "10 months left" and a finished circle says "Fully paid"; on a circle's page the amount stays on one line while the date and the actions take the room they need.

**From 1.10.9**

- **Gam3ya circles have a header""")
open('RELEASE_NOTES.md', 'w').write(notes)

# changelog
p = 'CHANGELOG.md'
s = open(p).read()
s = s.replace("""        1.10.9 Circles : Gam3ya header, due filter, pay from the card""",
"""        1.10.9 Circles : Gam3ya header, due filter, pay from the card
        1.10.10 Plans : instalment header with the month's total, empty state with its action, plainer circle wording""")
s = s.replace("""| **1.10.9** | **Circles** | +54 |""",
"""| **1.10.10** | **Plans** | +55 | Instalment plans open with the count and this month's total, the shared empty state carries the add-card action, Gam3ya says "10 months left" / "Fully paid" and keeps a period amount on one line |
| **1.10.9** | **Circles** | +54 |""")
detail = """## [1.10.10] Plans

Instalment plans answer one question: what am I committed to each month, and on which card.

- **A header with the figure that matters.** `CardInstalmentsScreen` uses the shared `FintechHeader` with "N plans · X this month", both computed from the active plans across every credit-like account (converted to the main currency), so the number cannot drift from the list below it.
- **The empty state carries its action.** `EmptyState` gained an optional `action`, and the instalment screen passes the "Add card" button into it, so the app's one empty state is also the way forward instead of a dead end.
- **Gam3ya wording.** "Remaining 10" now reads "10 months left" (`gam3ya_monthsLeft`) and a finished circle says "Fully paid" (`gam3ya_fullyPaid`); the period row on a circle's page keeps its amount on one line and ellipsizes, with the date and the actions taking the rest.
- **Screenshots:** `test/instalments_render_test.dart` draws the screen at phone size with two cards and two plans.

---


## [1.10.9] Circles"""
s = s.replace("## [1.10.9] Circles", detail, 1)
open(p, 'w').write(s)

# README badge
p = 'README.md'
s = open(p).read().replace('Release-v1.10.9_Circles-blue', 'Release-v1.10.10_Plans-blue')
s = s.replace('Download (1.10.9 Circles)', 'Download (1.10.10 Plans)')
open(p, 'w').write(s)
print('1.10.10 prepared')
