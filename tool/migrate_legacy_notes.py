#!/usr/bin/env python3
"""Move the hand-written What's new entries into the record, once.

It reads the list in lib/screens/whats_new_screen.dart (kReleaseNotes), the
ship dates (kShipDates) and the old-to-new number map (kVersionAliases), and
writes CHANGELOG.md in the record's format: one entry per build, full number,
date, work key, four kinds, English then <!-- ar --> then Arabic.

Run it once. It refuses to run again over a record it has already written, so
no number is ever migrated twice and no entry is ever rewritten.
"""
import re
import sys
from pathlib import Path

SRC = Path('lib/screens/whats_new_screen.dart')
OUT = Path('CHANGELOG.md')
MARK = '<!-- migrated: legacy-notes -->'

KIND = {'fix': 'Fixed', 'change': 'Changed', 'add': 'Added', 'new': 'Added',
        'removed': 'Removed', 'improved': 'Changed'}


def unescape(s: str) -> str:
    return s.replace("\\'", "'").replace('\\\\', '\\')


def slug(name: str) -> str:
    s = re.sub(r'[^a-z0-9]+', '-', name.lower()).strip('-')
    return s or 'work'


def parse_maps(text: str):
    dates = dict(re.findall(r"'([0-9][0-9.]*)': '(undated|[0-9-]+)'", text))
    names_ar = {}
    block = re.search(r'kWindowNamesAr = \{(.*?)\};', text, re.S)
    if block:
        for ver, name in re.findall(r"'([0-9.]+)': '((?:[^'\\]|\\.)*)'", block.group(1)):
            names_ar[ver] = name.replace("\\'", "'")
    aliases = {}
    block = re.search(r'kVersionAliases = \{(.*?)\};', text, re.S)
    if block:
        for old, new in re.findall(r"'([0-9.]+)': '([0-9.]+)'", block.group(1)):
            aliases[old] = new
    return dates, aliases, names_ar


def parse_entries(text: str):
    start = text.index('const List<ReleaseNotes> kReleaseNotes = [')
    body = text[start:]
    blocks = []
    for m in re.finditer(r'^  ReleaseNotes\(', body, re.M):
        blocks.append(m.start())
    out = []
    for i, at in enumerate(blocks):
        end = blocks[i + 1] if i + 1 < len(blocks) else len(body)
        chunk = body[at:end]
        head = re.match(
            r"\s*ReleaseNotes\(\s*'([^']*)',\s*'((?:[^'\\]|\\.)*)'", chunk, re.S)
        if not head:
            raise SystemExit('cannot read a ReleaseNotes header: ' + chunk[:80])
        version, headline = head.group(1), unescape(head.group(2))
        ar = re.search(r"headlineAr:\s*'((?:[^'\\]|\\.)*)'", chunk, re.S)
        headline_ar = unescape(ar.group(1)) if ar else ''
        items = []
        cuts = [m.start() for m in re.finditer(r'ChangeItem\(', chunk)]
        for i, at in enumerate(cuts):
            blob = chunk[at:(cuts[i + 1] if i + 1 < len(cuts) else len(chunk))]
            strs = re.findall(r"'((?:[^'\\]|\\.)*)'", blob)
            if len(strs) < 2:
                continue
            kind = re.search(r'kind:\s*ChangeKind\.(\w+)', blob)
            tar = re.search(r"titleAr:\s*'((?:[^'\\]|\\.)*)'", blob, re.S)
            dar = re.search(r"detailAr:\s*'((?:[^'\\]|\\.)*)'", blob, re.S)
            items.append({
                'title': unescape(strs[0]),
                'detail': unescape(strs[1]),
                'kind': KIND.get(kind.group(1) if kind else 'change', 'Changed'),
                'titleAr': unescape(tar.group(1)) if tar else '',
                'detailAr': unescape(dar.group(1)) if dar else '',
            })
        out.append({'version': version, 'headline': headline,
                    'headlineAr': headline_ar, 'items': items})
    return out


def main():
    if OUT.exists() and MARK in OUT.read_text():
        raise SystemExit('CHANGELOG.md already carries the migration; refusing to run twice.')
    text = SRC.read_text()
    dates, aliases, names_ar = parse_maps(text)
    entries = parse_entries(text)

    works = {}
    for e in entries:
        key = slug(e['headline'])
        ar_name = e['headlineAr'] or names_ar.get(e['version']) or e['headline']
        works.setdefault(key, {'en': e['headline'], 'ar': ar_name, 'opened': ''})

    rows = []
    for e in entries:
        version = aliases.get(e['version'], e['version'])
        if version.count('.') != 4:
            print(f'  skipping {version}: not a five-group number', file=sys.stderr)
            continue
        window = '.'.join(version.split('.')[:4])
        date = dates.get(window) or dates.get(version) or 'undated'
        key = slug(e['headline'])
        rows.append({'version': version, 'date': date, 'key': key, 'items': e['items']})

    rows.sort(key=lambda r: [int(p) for p in r['version'].split('.')], reverse=True)
    for r in reversed(rows):  # oldest first: opened is the work's first build
        works[r['key']]['opened'] = r['version']

    def head():
        b = ['# Changelog', '', MARK, '', '<!-- works']
        for key, w in works.items():
            b += [f'{key}:', f'  en: {w["en"]}', f'  ar: {w["ar"]}',
                  f'  opened: {w["opened"]}']
        b += ['-->', '']
        return b

    en, ar = head(), head()
    for r in rows:
        en += [f'## [{r["version"]}] - {r["date"]} · {r["key"]}', '']
        ar += [f'## [{r["version"]}] - {r["date"]} · {r["key"]}', '']
        for kind in ['Added', 'Changed', 'Fixed', 'Removed']:
            lines = [i for i in r['items'] if i['kind'] == kind]
            if not lines:
                continue
            en += [f'### {kind}']
            ar += [f'### {kind}']
            for i in lines:
                en.append(f'- **{i["title"]}.** {i["detail"]}')
                ar.append(f'- **{i["titleAr"] or i["title"]}.** {i["detailAr"] or i["detail"]}')
            en.append('')
            ar.append('')

    out = '\n'.join(en).rstrip() + '\n\n<!-- ar -->\n' + '\n'.join(ar).rstrip() + '\n'
    OUT.write_text(out)
    print(f'migrated {len(rows)} builds into {OUT}')


if __name__ == '__main__':
    main()
