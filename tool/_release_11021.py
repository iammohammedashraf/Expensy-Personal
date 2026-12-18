#!/usr/bin/env python3
"""1.10.21 Net worth card: version bump, notes, changelog."""

def sub(path, old, new):
    s = open(path).read()
    if old not in s:
        raise SystemExit(f'missing in {path}: {old[:60]}')
    open(path, 'w').write(s.replace(old, new, 1))

sub('pubspec.yaml', 'version: 1.10.20+65', 'version: 1.10.21+66')
sub('lib/utils/app_version.dart', "const String kAppVersion = '1.10.20';",
    "const String kAppVersion = '1.10.21';")
sub('lib/utils/app_version.dart', "const String kAppVersionName = 'Home';",
    "const String kAppVersionName = 'Net worth';")

entry = """const List<ReleaseNotes> kReleaseNotes = [
  ReleaseNotes('1.10.21', 'Net worth', Color(0xFFF57C00), [
    ChangeItem(Icons.auto_graph_rounded, 'One question, one card',
        'The Home card answered three: net worth, a transaction count and two zeros for income and expenses. It states the net worth and what moved it in the period, with the direction, and says so in one line when nothing moved. Income, expenses and the count live in Analysis, which owns them.'),
  ]),
"""
sub('lib/screens/whats_new_screen.dart', 'const List<ReleaseNotes> kReleaseNotes = [\n', entry)

notes = open('RELEASE_NOTES.md').read()
notes = notes.replace('## Expensy Personal 1.10.20 "Home"', '## Expensy Personal 1.10.21 "Net worth"')
notes = notes.replace("""**What's in this build**

- **Home fits a smaller phone.**""",
"""**What's in this build**

- **One question, one card.** The Home card showed the net worth, then a transaction count, then income and expenses. It now states the net worth and what moved it since the period started, with the direction, and says "Nothing moved in this period" in one line when nothing did. Income, expenses and the count of transactions stay in Analysis, where they already live.

**From 1.10.20**

- **Home fits a smaller phone.**""")
open('RELEASE_NOTES.md', 'w').write(notes)

sub('CHANGELOG.md',
    "        1.10.20 Home : the two-fact tile line wraps at 360, the month tile names its month",
    "        1.10.20 Home : the two-fact tile line wraps at 360, the month tile names its month\n        1.10.21 Net worth : the Home card states the change, not three figures")
sub('CHANGELOG.md', "| **1.10.20** | **Home** | +65 |",
    "| **1.10.21** | **Net worth** | +66 | The Home card states net worth and what moved it in the period, one line, and leaves income, expenses and the count to Analysis |\n| **1.10.20** | **Home** | +65 |")

detail = """## [1.10.21] Net worth

The first card on Home answered three questions at once: the net worth, how many transactions there were, and income against expenses. Two zeros under a six-figure total read as if the total were wrong.

- **It states the change.** `totals.net` for the shared period, printed with its direction and colour, through `home_netChanged`. When nothing moved it prints `home_netUnchanged` in one line instead of three figures.
- **The rest moved out.** The transaction count and the income/expense chips are gone from the card; the Analysis month tab already owns those figures, and the card still opens Insights.
- **Checked:** the width audit (`test/width_audit_test.dart`) draws it at 360 and 400.

---


## [1.10.20] Home"""
sub('CHANGELOG.md', '## [1.10.20] Home', detail)

sub('README.md', 'Release-v1.10.20_Home-blue', 'Release-v1.10.21_Net-worth-blue')
sub('README.md', 'Download (1.10.20 Home)', 'Download (1.10.21 Net worth)')
print('1.10.21 prepared')
