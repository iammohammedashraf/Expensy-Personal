import sys

def edit(path, old, new):
    s = open(path, encoding='utf-8').read()
    if old not in s:
        sys.exit('MISSING in %s:\n%s' % (path, old[:200]))
    open(path, 'w', encoding='utf-8').write(s.replace(old, new, 1))

p = 'lib/screens/outlook_screen.dart'

# imports
edit(p, "import '../theme/app_theme.dart';",
"""import '../theme/app_theme.dart';
import '../widgets/fintech_components.dart';
import 'recurring_screen.dart';""")

# one shared header with the horizon
edit(p, """    return Scaffold(
      appBar: AppBar(title: Text(l10n.outlook_title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [""",
"""    // The header carries the horizon the whole screen is about, so the cards
    // below do not have to explain it again.
    final horizon = plan.nextPayday == null
        ? l10n.outlook_untilMonthEnd
        : l10n.outlook_untilPayday(
            DateFormat('d MMM').format(plan.horizonEnd), plan.daysLeft);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            FintechHeader(
              title: l10n.outlook_title,
              subtitle: horizon,
              padding:
                  const EdgeInsets.only(top: 8, left: 20, right: 16, bottom: 4),
            ),
            Expanded(
              child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [""")

edit(p, """          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              l10n.outlook_estimateNote,
              style: TextStyle(
                fontSize: 12,
                height: 1.4,
                color: cs.onSurface.withValues(alpha: 0.55),
              ),
            ),
          ),
        ],
      ),
    );
  }""",
"""          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              l10n.outlook_estimateNote,
              style: TextStyle(
                fontSize: 12,
                height: 1.4,
                color: cs.onSurface.withValues(alpha: 0.55),
              ),
            ),
          ),
        ],
              ),
            ),
          ],
        ),
      ),
    );
  }""")

# the upcoming card names its commitments and opens them
edit(p, """              const Spacer(),
              Text(
                l10n.outlook_next45,
                style: TextStyle(
                  fontSize: 11.5,
                  color: cs.onSurface.withValues(alpha: 0.55),
                ),
              ),
            ],
          ),""",
"""              const Spacer(),
              Text(
                l10n.outlook_next45,
                style: TextStyle(
                  fontSize: 11.5,
                  color: cs.onSurface.withValues(alpha: 0.55),
                ),
              ),
              IconButton(
                key: const Key('outlookSeeCommitments'),
                visualDensity: VisualDensity.compact,
                tooltip: l10n.outlook_upcoming,
                icon: const Icon(Icons.chevron_right_rounded, size: 18),
                onPressed: () {
                  AppHaptics.tap(context, HapticStrength.selection);
                  Navigator.push(context,
                      ExpensyRoute(builder: (_) => const RecurringScreen()));
                },
              ),
            ],
          ),""")

print('outlook patched')
