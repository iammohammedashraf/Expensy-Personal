#!/usr/bin/env python3
"""1.10.12 fixes: plural header counts, and the account stats row drops the
transaction count so the balance amount stops truncating."""
import json
import re
from pathlib import Path

ROOT = Path('.')
L10N = ROOT / 'lib' / 'l10n'

EN_PLURAL = {
    'accounts_countLabel': '{count, plural, =1{1 account} other{{count} accounts}}',
    'accounts_cardCountLabel': '{count, plural, =1{1 card} other{{count} cards}}',
}
AR_PLURAL = {
    'accounts_countLabel': '{count, plural, =1{حساب واحد} other{{count} حسابات}}',
    'accounts_cardCountLabel': '{count, plural, =1{كارت واحد} other{{count} كروت}}',
}


def patch_arb(name, plurals, header):
    path = L10N / name
    text = path.read_text()
    data = json.loads(text)
    if header:
        data['accounts_headerSub'] = header
    for key, value in plurals.items():
        data[key] = value
        if name == 'app_en.arb':
            data['@' + key] = {'placeholders': {'count': {'type': 'int'}}}
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + '\n')
    print('arb', name, 'ok')


def plural_method(name, one, other):
    return (
        f'  String {name}(num count) {{\n'
        '    String _temp0 = intl.Intl.pluralLogic(\n'
        '      count,\n'
        '      locale: localeName,\n'
        f"      other: '{other}',\n"
        f"      one: '{one}',\n"
        '    );\n'
        "    return '$_temp0';\n"
        '  }\n\n'
    )


def patch_generated(path, plurals_en, header_body, arabic=False):
    text = path.read_text()
    # header subtitle now takes pre-formatted counts
    text = re.sub(
        r"  String accounts_headerSub\(String accounts, String cards\) \{\n"
        r"    return '[^']*';\n  \}\n",
        "  String accounts_headerSub(String accounts, String cards) {\n"
        f"    return '{header_body}';\n  }}\n",
        text,
    )
    if 'accounts_countLabel' in text:
        path.write_text(text)
        return
    if arabic:
        block = (plural_method('accounts_countLabel', 'حساب واحد', '{count} حسابات')
                 + plural_method('accounts_cardCountLabel', 'كارت واحد', '{count} كروت'))
    else:
        block = (plural_method('accounts_countLabel', '1 account', '{count} accounts')
                 + plural_method('accounts_cardCountLabel', '1 card', '{count} cards'))
    anchor = '  String accounts_headerSub(String accounts, String cards) {'
    if anchor not in text:
        raise SystemExit(f'no anchor in {path}')
    text = text.replace(anchor, block + anchor, 1)
    path.write_text(text)


def patch_abstract():
    path = L10N / 'app_localizations.dart'
    text = path.read_text()
    if 'String accounts_countLabel(num count);' in text:
        return
    anchor = '  /// {accounts} accounts · {cards} cards'
    anchor2 = '  String accounts_headerSub(String accounts, String cards);'
    decl = ('  String accounts_countLabel(num count);\n\n'
            '  String accounts_cardCountLabel(num count);\n\n')
    if anchor2 not in text:
        raise SystemExit('no abstract anchor')
    text = text.replace(anchor2, decl + anchor2, 1)
    path.write_text(text)
    print('abstract ok')


patch_arb('app_en.arb', EN_PLURAL, '{accounts} · {cards}')
patch_arb('app_ar.arb', AR_PLURAL, '{accounts} · {cards}')

for path in sorted(L10N.glob('app_localizations_*.dart')):
    patch_generated(path, EN_PLURAL, '$accounts · $cards',
                    arabic=path.name.endswith('_ar.dart'))
    print('gen', path.name, 'ok')
patch_abstract()

# ── accounts_screen: plural counts, no transaction-count column ───────────
screen = ROOT / 'lib' / 'screens' / 'accounts_screen.dart'
text = screen.read_text()
old_call = """            subtitle: l10n.accounts_headerSub(
                '${regularAccounts.length}', '${cardAccounts.length}'),"""
new_call = """            subtitle: l10n.accounts_headerSub(
                l10n.accounts_countLabel(regularAccounts.length),
                l10n.accounts_cardCountLabel(cardAccounts.length)),"""
if old_call not in text:
    raise SystemExit('header call not found')
text = text.replace(old_call, new_call, 1)

old_txs = """      _Divider(),
      _Stat(
          label: l10n.accounts_txs,
          value: '${app.getAccountTransactions(acc.id).length}',
          color: cs.secondary),
    ]);"""
new_txs = """    ]);"""
if old_txs not in text:
    raise SystemExit('txs stat not found')
text = text.replace(old_txs, new_txs, 1)
screen.write_text(text)
print('accounts_screen ok')
