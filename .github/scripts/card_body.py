#!/usr/bin/env python3
"""Compose a release card's body: one version number, four sections, no build
headings.

The card is a reading copy, not the archive. It is generated on every publish
from two sources: the card's curated copy (.github/cards/<card>.md), which owns
the wording, and the notes of every build that sits on the card in
RELEASE_NOTES.md, which supply anything the curated copy does not already say.
CHANGELOG.md stays the full per-build record and is never read here.

Nothing in this script may fail a publish. It always writes a body file: if
anything goes wrong it writes the body the release already had, says so on
stdout as a warning, and exits 0.
"""
import json
import os
import re
import sys
import urllib.request

SECTIONS = ['New', 'Changed', 'Fixed', 'Improved']
VERSION_RE = re.compile(r'\b\d+\.\d+(?:\.\d+)+\b')
INSTALL = ('Personal Android build (arm64 release APK). Installs over the '
           'previous build and keeps your data. Fork of '
           '[mina-android/Expensy](https://github.com/mina-android/Expensy), '
           'GPL-3.0, original attribution kept.')


def warn(msg):
    print('::warning::' + msg)


def api(path, token, repo):
    url = 'https://api.github.com/repos/%s/%s' % (repo, path)
    req = urllib.request.Request(url)
    req.add_header('Authorization', 'Bearer ' + token)
    req.add_header('Accept', 'application/vnd.github+json')
    with urllib.request.urlopen(req, timeout=60) as r:
        return json.loads(r.read() or b'{}')


def parse_sections(text):
    """{section name: [item, ...]} from a markdown block of **Section** lists."""
    out = {s: [] for s in SECTIONS}
    current = None
    for line in text.split('\n'):
        s = line.strip()
        m = (re.match(r'^\*\*(New|Changed|Fixed|Improved)\*\*$', s)
             or re.match(r'^<summary><strong>(New|Changed|Fixed|Improved)</strong></summary>$', s))
        if m:
            current = m.group(1)
            continue
        if s.startswith('## ') or s.startswith('<details') or s.startswith('</details>') or s.startswith('<!--'):
            current = None
            continue
        if current and s.startswith('- '):
            out[current].append(s)
    return out


def lead(item):
    m = re.search(r'\*\*(.+?)\*\*', item)
    return re.sub(r'\s+', ' ', (m.group(1) if m else item)).strip().lower().rstrip('.')


def scrub(item):
    """No version number may appear in the body."""
    item = VERSION_RE.sub('', item)
    return re.sub(r'\s{2,}', ' ', item).replace(' ,', ',').strip()


def covers_of(path):
    """The last build the curated copy already speaks for, from its marker."""
    try:
        head = open(path, encoding='utf-8').read(400)
    except OSError:
        return 0
    m = re.search(r'covers:\s*(\d+)', head)
    return int(m.group(1)) if m else 0


def build_notes(path):
    """{build number: {section: [items]}} from RELEASE_NOTES.md."""
    try:
        text = open(path, encoding='utf-8').read()
    except OSError:
        return {}
    out = {}
    parts = re.split(r'^## Expensy Personal (\S+) "([^"]*)"\s*$', text, flags=re.M)
    for i in range(1, len(parts), 3):
        version, _name, body = parts[i], parts[i + 1], parts[i + 2]
        digits = version.split('.')
        try:
            build = int(digits[-1])
        except ValueError:
            continue
        out[build] = parse_sections(body)
    return out


def main():
    out_path = os.environ['BODY_OUT']
    version = os.environ.get('VERSION', '')
    card = os.environ.get('CARD', 'qirsh')
    repo = os.environ.get('REPO', '')
    token = os.environ.get('GH_TOKEN', '')
    tag = 'card-' + card
    curated_path = os.path.join('.github', 'cards', card + '.md')

    # The body the release has now: the fallback, and never a reason to fail.
    fallback = ''
    try:
        rel = api('releases/tags/' + tag, token, repo)
        fallback = rel.get('body') or ''
        from_build = int(os.environ.get('FROM_BUILD', '0'))
    except Exception as e:  # noqa: BLE001 - any failure keeps the old body
        warn('could not read %s (%s); the body is left as it is' % (tag, e))
        open(out_path, 'w', encoding='utf-8').write(fallback)
        return 0

    try:
        curated = parse_sections(open(curated_path, encoding='utf-8').read())
        # Notes are read from the builds the curated copy does not already
        # speak for, so a build's line is never on the card twice in two
        # wordings.
        from_build = max(from_build, covers_of(curated_path) + 1)
        notes = build_notes('RELEASE_NOTES.md')
        merged = {s: [] for s in SECTIONS}
        seen = set()
        for s in SECTIONS:
            for item in curated[s]:
                item = scrub(item)
                if lead(item) in seen:
                    continue
                seen.add(lead(item))
                merged[s].append(item)
        current = int(version.split('.')[-1]) if version else 0
        read, skipped = [], []
        for b in sorted(notes):
            if b < from_build or b > current:
                continue
            read.append(b)
            for s in SECTIONS:
                for item in notes[b][s]:
                    item = scrub(item)
                    if lead(item) in seen:
                        continue
                    seen.add(lead(item))
                    merged[s].append(item)
        for b in range(from_build, current + 1):
            if b not in notes:
                skipped.append(b)

        body = ['**Qirsh %s** - the newest build on this card.' % version, '', INSTALL, '']
        for s in SECTIONS:
            body.append('<details open>')
            body.append('<summary><strong>%s</strong></summary>' % s)
            body.append('')
            body.extend(merged[s])
            body.append('')
            body.append('</details>')
            body.append('')
        text = '\n'.join(body)

        found = VERSION_RE.findall(text)
        if found != [version]:
            warn('the composed body carries %r; leaving the body as it is' % (found,))
            open(out_path, 'w', encoding='utf-8').write(fallback)
            return 0

        open(out_path, 'w', encoding='utf-8').write(text)
        print('card body composed from builds %s%s' %
              (read, '' if not skipped else '; no notes for %s, skipped' % skipped))
    except Exception as e:  # noqa: BLE001 - composing may never fail a publish
        warn('could not compose the card body (%s); it is left as it is' % e)
        open(out_path, 'w', encoding='utf-8').write(fallback)
    return 0


if __name__ == '__main__':
    sys.exit(main())
