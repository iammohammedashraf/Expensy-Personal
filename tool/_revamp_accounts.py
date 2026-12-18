import json, glob, re, sys

def edit(path, old, new):
    s = open(path, encoding='utf-8').read()
    if old not in s:
        sys.exit('MISSING in %s:\n%s' % (path, old[:200]))
    open(path, 'w', encoding='utf-8').write(s.replace(old, new, 1))

p = 'lib/screens/accounts_screen.dart'

# imports for the hero action
edit(p, "import '../theme/app_theme.dart';",
"""import '../theme/app_theme.dart';
import 'net_worth_screen.dart';""")

# the header counts accounts and cards separately
edit(p,
"""          FintechHeader(
            title: l10n.accounts_accounts,
            subtitle: l10n.accounts_subtitleCount(app.accounts.length),""",
"""          FintechHeader(
            title: l10n.accounts_accounts,
            subtitle: l10n.accounts_headerSub(
                '${regularAccounts.length}', '${cardAccounts.length}'),""")

# the hero reports the net the settings ask for, and says what it includes
edit(p,
"""          FintechHeroCard(
            accentColor: tabOrange,
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),""",
"""          FintechHeroCard(
            accentColor: tabOrange,
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            onTap: () {
              AppHaptics.tap(context, HapticStrength.light);
              Navigator.push(context,
                  ExpensyRoute(builder: (_) => const NetWorthScreen()));
            },""")

edit(p,
"""                const SizedBox(height: 10),
                Text(
                  _amt(app, app.totalBalanceAll, app.settings.currency),
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                ),""",
"""                const SizedBox(height: 10),
                // The net the settings ask for: accounts the user excluded from
                // totals are left out, and card balances are counted against it.
                Text(
                  _amt(app, app.totalBalance, app.settings.currency),
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.accounts_totalBalanceSub,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: cs.onSurface.withValues(alpha: 0.6),
                  ),
                ),""")

# strings
KEYS = [
    ('accounts_headerSub', '{accounts} accounts · {cards} cards',
     '{accounts} حساب · {cards} كارت'),
    ('accounts_totalBalanceSub',
     'Cash and bank minus card balances, excluding the accounts you left out of totals',
     'الكاش والبنك ناقص أرصدة الكروت، بدون الحسابات اللي استبعدتها من الإجمالي'),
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
st = s2.index('abstract class AppLocalizations {')
en = s2.index('\n}\n', st)
block = ''
for key, e, a in KEYS:
    names = re.findall(r'\{(\w+)\}', e)
    if names:
        block += "\n  String %s(%s);\n" % (key, ', '.join('String %s' % n for n in names))
    else:
        block += "\n  String get %s;\n" % key
s2 = s2[:en] + block + s2[en:]
open(p2, 'w', encoding='utf-8').write(s2)
print('accounts patched')
