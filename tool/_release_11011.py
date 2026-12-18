import json, re

p = '.github/workflows/analysis-preview.yml'
s = open(p).read().replace(
    "          flutter test --no-pub test/instalments_render_test.dart\n",
    "          flutter test --no-pub test/instalments_render_test.dart\n          flutter test --no-pub test/outlook_render_test.dart\n")
open(p, 'w').write(s)

p = 'pubspec.yaml'
s = open(p).read().replace('version: 1.10.10+55', 'version: 1.10.11+56')
open(p, 'w').write(s)

p = 'lib/utils/app_version.dart'
s = open(p).read().replace("const String kAppVersion = '1.10.10';", "const String kAppVersion = '1.10.11';")
s = s.replace("const String kAppVersionName = 'Plans';", "const String kAppVersionName = 'Outlook';")
open(p, 'w').write(s)

p = 'lib/screens/whats_new_screen.dart'
s = open(p).read()
entry = """const List<ReleaseNotes> kReleaseNotes = [
  ReleaseNotes('1.10.11', 'Outlook', Color(0xFF006874), [
    ChangeItem(Icons.insights_outlined, 'The horizon is the header',
        'Outlook opens with the window it is planning for, so the cards below do not explain the same dates again.'),
    ChangeItem(Icons.event_note_rounded, 'Upcoming names its source',
        'The upcoming list now opens the commitments behind it, so the figures in it can be changed where they are set.'),
    ChangeItem(Icons.calculate_outlined, 'Estimates stay labelled',
        'What the plan works out stays an estimate and says so, and nothing is counted twice between the plan and the projection.'),
  ]),
"""
s = s.replace("const List<ReleaseNotes> kReleaseNotes = [\n", entry, 1)
open(p, 'w').write(s)

notes = open('RELEASE_NOTES.md').read()
notes = notes.replace('## Expensy Personal 1.10.10 "Plans"', '## Expensy Personal 1.10.11 "Outlook"')
notes = notes.replace("""**What's in this build**

- **Instalment plans open with what they cost.**""",
"""**What's in this build**

- **Outlook opens with its horizon.** The shared header states the window the whole plan covers ("until 25 Dec · 8 days", or until month end when no payday is recorded), so the hero card below no longer explains the same dates again.
- **The upcoming list opens its commitments.** The 45-day list has a way into the recurring payments that produce it, so a figure in it can be changed where it is set rather than only read.
- **Nothing about the arithmetic changed.** Safe-to-spend is still the available balance minus what is already committed, the what-if simulator still runs on the same plan, and the estimate note stays on the screen.

**From 1.10.10**

- **Instalment plans open with what they cost.**""")
open('RELEASE_NOTES.md', 'w').write(notes)

p = 'CHANGELOG.md'
s = open(p).read()
s = s.replace("""        1.10.10 Plans : instalment header with the month's total, empty state with its action, plainer circle wording""",
"""        1.10.10 Plans : instalment header with the month's total, empty state with its action, plainer circle wording
        1.10.11 Outlook : the horizon in the header, upcoming opens its commitments""")
s = s.replace("""| **1.10.10** | **Plans** | +55 |""",
"""| **1.10.11** | **Outlook** | +56 | Outlook opens with the horizon it plans for, the upcoming list opens the recurring payments behind it, and the arithmetic and the estimate note are unchanged |
| **1.10.10** | **Plans** | +55 |""")
detail = """## [1.10.11] Outlook

Outlook answers one question: what can I spend before the next payday without breaking what is already committed.

- **The header states the horizon.** `FintechHeader` carries "until 25 Dec · 8 days" (or until month end when no payday is recorded), so the hero card no longer restates the window.
- **The upcoming list opens its commitments.** A chevron in the card header (`outlookSeeCommitments`) opens `RecurringScreen`, where the payments that make up the list are set, so the figures lead to their source.
- **Unchanged on purpose:** safe-to-spend stays available minus committed, the what-if simulator still runs on the same plan, and the estimate note remains on screen. `test/outlook_screen_test.dart` still passes.
- **Screenshots:** `test/outlook_render_test.dart` draws the screen at phone size with a salary, rent and a subscription.

---


## [1.10.10] Plans"""
s = s.replace("## [1.10.10] Plans", detail, 1)
open(p, 'w').write(s)

p = 'README.md'
s = open(p).read().replace('Release-v1.10.10_Plans-blue', 'Release-v1.10.11_Outlook-blue')
s = s.replace('Download (1.10.10 Plans)', 'Download (1.10.11 Outlook)')
open(p, 'w').write(s)
print('1.10.11 prepared')
