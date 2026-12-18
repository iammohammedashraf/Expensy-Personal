#!/usr/bin/env python3
"""1.10.13 Cards: the hero follows the tab, so the Cards tab reports what the
cards owe instead of repeating the accounts total."""
import json
import pathlib
import re

L10N = pathlib.Path('lib/l10n')

EN = {
    'accounts_cardsOwed': 'Card balances',
    'accounts_cardsOwedSub':
        'What you owe across your cards, excluding the cards you left out of totals',
}
AR = {
    'accounts_cardsOwed': 'أرصدة الكروت',
    'accounts_cardsOwedSub':
        'اللي عليك في الكروت، بدون الكروت اللي استبعدتها من الإجمالي',
}


def patch_arb(name, keys, template=False):
    p = L10N / name
    data = json.loads(p.read_text())
    for k, v in keys.items():
        data[k] = v
        if template:
            data['@' + k] = {'description': 'Cards tab hero'}
    p.write_text(json.dumps(data, ensure_ascii=False, indent=2) + '\n')


patch_arb('app_en.arb', EN, template=True)
patch_arb('app_ar.arb', AR)

for p in sorted(L10N.glob('app_localizations_*.dart')):
    text = p.read_text()
    if 'accounts_cardsOwed' in text:
        continue
    ar = p.name.endswith('_ar.dart')
    vals = AR if ar else EN
    block = ''
    for k, v in vals.items():
        block += f"  @override\n  String get {k} => '{v}';\n\n"
    anchor = '  @override\n  String get accounts_totalBalanceSub'
    if anchor not in text:
        raise SystemExit(f'anchor missing in {p}')
    p.write_text(text.replace(anchor, block + anchor, 1))

abstract = L10N / 'app_localizations.dart'
text = abstract.read_text()
if 'accounts_cardsOwed' not in text:
    anchor = '  String get accounts_totalBalanceSub;'
    decl = ('  String get accounts_cardsOwed;\n\n'
            '  String get accounts_cardsOwedSub;\n\n')
    if anchor not in text:
        raise SystemExit('abstract anchor missing')
    abstract.write_text(text.replace(anchor, decl + anchor, 1))

# ── provider: what the cards owe, honouring exclusions ───────────────────
prov = pathlib.Path('lib/providers/app_provider.dart')
text = prov.read_text()
anchor = '  double get totalBalanceAll {'
getter = '''  /// What the credit and paylater cards owe, as a positive number, honouring
  /// the accounts the user left out of totals. Debit cards are skipped: their
  /// spending already sits in the bank account behind them.
  double get totalCardsOwed {
    double sum = 0.0;
    for (final a in accounts) {
      if (a.isDebit) continue;
      if (!(a.isCard || a.isPaylater)) continue;
      if (a.excludeFromTotal || a.excludeFromBankTotal) continue;
      final owed = -a.balance;
      if (owed > 0) sum += convertToMain(owed, a.currency);
    }
    return sum;
  }

'''
if 'totalCardsOwed' not in text:
    prov.write_text(text.replace(anchor, getter + anchor, 1))

# ── screen: hero follows the tab ─────────────────────────────────────────
scr = pathlib.Path('lib/screens/accounts_screen.dart')
s = scr.read_text()

old_icon = """                          Icon(Icons.account_balance_wallet_rounded,
                              size: 12, color: tabOrange),"""
new_icon = """                          Icon(
                              _tabIndex == 0
                                  ? Icons.account_balance_wallet_rounded
                                  : Icons.credit_card_rounded,
                              size: 12,
                              color: tabOrange),"""
assert old_icon in s
s = s.replace(old_icon, new_icon, 1)

old_label = """                          Text(
                            l10n.accounts_totalBalance.toUpperCase(),"""
new_label = """                          Text(
                            (_tabIndex == 0
                                    ? l10n.accounts_totalBalance
                                    : l10n.accounts_cardsOwed)
                                .toUpperCase(),"""
assert old_label in s
s = s.replace(old_label, new_label, 1)

old_amount = """                Text(
                  _amt(app, app.totalBalance, app.settings.currency),"""
new_amount = """                Text(
                  _amt(
                      app,
                      _tabIndex == 0
                          ? app.totalBalance
                          : app.totalCardsOwed,
                      app.settings.currency),"""
assert old_amount in s
s = s.replace(old_amount, new_amount, 1)

old_sub = """                Text(
                  l10n.accounts_totalBalanceSub,"""
new_sub = """                Text(
                  _tabIndex == 0
                      ? l10n.accounts_totalBalanceSub
                      : l10n.accounts_cardsOwedSub,"""
assert old_sub in s
s = s.replace(old_sub, new_sub, 1)
scr.write_text(s)
print('cards hero ok')
