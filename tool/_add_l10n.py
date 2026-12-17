import json, glob, os, io

KEYS = [
    ('analysis_title', 'Analysis', 'التحليل'),
    ('analysis_subtitle', 'This month, trends, year by year, Wrapped',
     'هذا الشهر والاتجاهات وسنة بسنة والملخص'),
    ('analysis_tabMonth', 'This month', 'هذا الشهر'),
    ('analysis_tabTrends', 'Trends', 'الاتجاهات'),
    ('analysis_tabYear', 'Year by year', 'سنة بسنة'),
    ('analysis_tabWrapped', 'Wrapped', 'الملخص'),
    ('analysis_savingsRate', 'Savings rate', 'نسبة التوفير'),
    ('analysis_empty', 'Nothing to analyse yet', 'لا يوجد ما نحلله بعد'),
    ('analysis_emptySub',
     'Record one transaction and this screen fills in on its own',
     'سجّل معاملة واحدة وستمتلئ هذه الشاشة تلقائياً'),
    ('analysis_addAsset', 'Add asset', 'إضافة أصل'),
    ('analysis_cashFlow6m', 'Cash flow, last 6 months', 'التدفق النقدي، آخر 6 أشهر'),
    ('analysis_cashFlow6mSub', 'Tap for the transactions behind it',
     'اضغط لعرض المعاملات'),
]

# 1. ARB files (template + Arabic carry real strings; other locales fall back
#    to the template the way gen-l10n does).
for lang, idx in (('en', 1), ('ar', 2)):
    p = 'lib/l10n/app_%s.arb' % lang
    d = json.load(open(p, encoding='utf-8'))
    for row in KEYS:
        d[row[0]] = row[idx]
    with open(p, 'w', encoding='utf-8') as f:
        json.dump(d, f, ensure_ascii=False, indent=2)
        f.write('\n')

# 2. generated locale classes
for p in sorted(glob.glob('lib/l10n/app_localizations_*.dart')):
    lang = os.path.basename(p)[len('app_localizations_'):-len('.dart')]
    idx = {'en': 1, 'ar': 2}.get(lang, 1)
    s = open(p, encoding='utf-8').read()
    block = ''
    for row in KEYS:
        val = row[idx].replace("'", "\\'").replace('$', '\\$')
        block += "\n  @override\n  String get %s => '%s';\n" % (row[0], val)
    i = s.rstrip().rfind('}')
    s = s[:i] + block + s[i:]
    open(p, 'w', encoding='utf-8').write(s)

# 3. the abstract class
p = 'lib/l10n/app_localizations.dart'
s = open(p, encoding='utf-8').read()
start = s.index('abstract class AppLocalizations {')
end = s.index('\n}\n', start)
block = ''.join('\n  String get %s;\n' % row[0] for row in KEYS)
s = s[:end] + block + s[end:]
open(p, 'w', encoding='utf-8').write(s)
print('l10n done')
