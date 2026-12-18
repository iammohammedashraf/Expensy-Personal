import json, glob, re, sys

def edit(path, old, new, required=True):
    s = open(path, encoding='utf-8').read()
    if old not in s:
        if required:
            sys.exit('MISSING in %s:\n%s' % (path, old[:200]))
        return
    open(path, 'w', encoding='utf-8').write(s.replace(old, new, 1))

# ── 1. shared empty state takes an action ────────────────────────────────────
edit('lib/widgets/shared_widgets.dart',
"""class EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  final String? subMessage;
  const EmptyState(
      {super.key, required this.icon, required this.message, this.subMessage});""",
"""class EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  final String? subMessage;

  /// What to do about the emptiness, when there is something to do. An empty
  /// state that only explains itself leaves the next step to guesswork.
  final Widget? action;
  const EmptyState(
      {super.key,
      required this.icon,
      required this.message,
      this.subMessage,
      this.action});""")

edit('lib/widgets/shared_widgets.dart',
"""            if (subMessage != null) ...[
              const SizedBox(height: 6),
              Text(subMessage!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 13,
                      color: cs.onSurface.withValues(alpha: 0.35))),
            ],
          ],
        ),
      ),""",
"""            if (subMessage != null) ...[
              const SizedBox(height: 6),
              Text(subMessage!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 13,
                      color: cs.onSurface.withValues(alpha: 0.35))),
            ],
            if (action != null) ...[
              const SizedBox(height: 16),
              action!,
            ],
          ],
        ),
      ),""")

# ── 2. the instalment plans screen: one header, one empty state ─────────────
p = 'lib/screens/card_instalments_screen.dart'
s = open(p, encoding='utf-8').read()
s = s.replace("""import '../widgets/card_instalments_section.dart';
import 'accounts_screen.dart';""",
"""import '../widgets/card_instalments_section.dart';
import '../widgets/fintech_components.dart';
import '../widgets/shared_widgets.dart';
import '../theme/app_theme.dart';
import 'accounts_screen.dart';""")

start = s.index("    return Scaffold(\n      appBar: AppBar(title: Text(l10n.card_instalments)),")
end = s.index("          : ListView.separated(")
new = """    // What the screen is for: how many plans are running and what they cost
    // this month. Both figures come from the plans themselves.
    final now = DateTime.now();
    final thisMonth = DateTime(now.year, now.month);
    var activePlans = 0;
    var monthTotal = 0.0;
    for (final card in cards) {
      final currency =
          card.currency.isEmpty ? app.settings.currency : card.currency;
      final plans = app.recurring.where((r) =>
          r.accountId == card.id &&
          r.recurringType == 'installment' &&
          r.paymentType == 'expense' &&
          !r.isInstallmentEnded);
      for (final plan in plans) {
        activePlans++;
        monthTotal += app.convertToMain(
            plan.amount * planDatesInMonth(plan, thisMonth).length, currency);
      }
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            FintechHeader(
              title: l10n.card_instalments,
              subtitle: l10n.card_instalmentsHeaderSub(
                  '$activePlans', formatAmount(monthTotal, app.settings.currency)),
              padding:
                  const EdgeInsets.only(top: 8, left: 20, right: 16, bottom: 4),
            ),
            Expanded(
              child: cards.isEmpty
                  ? EmptyState(
                      icon: Icons.credit_score_outlined,
                      message: l10n.card_instalmentsNoCards,
                      action: FilledButton.icon(
                        onPressed: () =>
                            AccountsScreen.openSheet(context, isCard: true),
                        icon: const Icon(Icons.add_card_rounded, size: 18),
                        label: Text(l10n.card_instalmentsAddCard),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                      itemCount: cards.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (_, i) => FadeSlideIn(
                        index: i,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding:
                                  const EdgeInsets.only(left: 4, bottom: 6),
                              child: Text(
                                cards[i].name,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: cs.onSurface.withValues(alpha: 0.65),
                                ),
                              ),
                            ),
                            CardInstalmentsSection(card: cards[i]),
                          ],
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
"""
s = s[:start] + new
open(p, 'w', encoding='utf-8').write(s)

# ── 3. Gam3ya polish ────────────────────────────────────────────────────────
edit('lib/screens/gam3ya_screen.dart',
"""                child: _stat(
                  cs,
                  l10n.gam3ya_remaining,
                  remaining == 0 ? l10n.common_none : '$remaining',
                ),""",
"""                child: _stat(
                  cs,
                  l10n.gam3ya_remaining,
                  remaining == 0
                      ? l10n.gam3ya_fullyPaid
                      : l10n.gam3ya_monthsLeft('$remaining'),
                ),""")

# the period row: the amount stays on one line
edit('lib/screens/gam3ya_detail_screen.dart',
"""        title: Text(
          '${index + 1} · ${fmt(g.monthlyAmount)}',
          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
        ),""",
"""        title: Text(
          '${index + 1} · ${fmt(g.monthlyAmount)}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
        ),""")

# ── 4. strings ──────────────────────────────────────────────────────────────
KEYS = [
    ('card_instalmentsHeaderSub', '{plans} plans · {amount} this month',
     '{plans} خطة · {amount} هذا الشهر'),
    ('gam3ya_monthsLeft', '{count} months left', 'باقي {count} شهور'),
    ('gam3ya_fullyPaid', 'Fully paid', 'مدفوعة بالكامل'),
]
for lang in ('en', 'ar'):
    q = 'lib/l10n/app_%s.arb' % lang
    d = json.load(open(q, encoding='utf-8'))
    for key, en, ar in KEYS:
        d[key] = en if lang == 'en' else ar
        if lang == 'en':
            names = re.findall(r'\{(\w+)\}', en)
            if names:
                d['@' + key] = {'placeholders': {n: {'type': 'String'} for n in names}}
    with open(q, 'w', encoding='utf-8') as f:
        json.dump(d, f, ensure_ascii=False, indent=2)
        f.write('\n')


def gen(val, key):
    names = []
    for n in re.findall(r'\{(\w+)\}', val):
        if n not in names:
            names.append(n)
    body = val
    for n in names:
        body = body.replace('{%s}' % n, '$%s' % n)
    if names:
        return "\n  @override\n  String %s(%s) {\n    return '%s';\n  }\n" % (
            key, ', '.join('String %s' % n for n in names), body)
    return "\n  @override\n  String get %s => '%s';\n" % (key, body)


for q in glob.glob('lib/l10n/app_localizations_*.dart'):
    lang = q.split('_')[-1][:-5]
    s2 = open(q, encoding='utf-8').read()
    block = ''
    for key, en, ar in KEYS:
        val = ar if lang == 'ar' else en
        block += gen(val.replace("'", "\\'"), key)
    i = s2.rstrip().rfind('}')
    open(q, 'w', encoding='utf-8').write(s2[:i] + block + s2[i:])

p2 = 'lib/l10n/app_localizations.dart'
s2 = open(p2, encoding='utf-8').read()
start2 = s2.index('abstract class AppLocalizations {')
end2 = s2.index('\n}\n', start2)
block = ''
for key, en, ar in KEYS:
    names = re.findall(r'\{(\w+)\}', en)
    if names:
        block += "\n  String %s(%s);\n" % (key, ', '.join('String %s' % n for n in names))
    else:
        block += "\n  String get %s;\n" % key
s2 = s2[:end2] + block + s2[end2:]
open(p2, 'w', encoding='utf-8').write(s2)
print('ok')
