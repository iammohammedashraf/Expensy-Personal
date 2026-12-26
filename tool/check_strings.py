#!/usr/bin/env python3
"""The mechanical check behind a string-only pull request (docs/DECISIONS.md D-011).

A copy head cannot be read by the diff reviewer, so a head whose diff touches nothing
but the ARB files and their generated output is checked here instead, and reviewed by
its from-to table. This proves that every ARB parses; that no key was added or removed;
that every placeholder kept its name, its number of uses and its form; that every plural
in an Arabic string carries Arabic's branches; that no key is repeated; and that no
Arabic value is empty where English has text. The generated file matching
`flutter gen-l10n` is the required `preview` check's job and is not repeated here.

Usage: check_strings.py <base-ref> <head-ref>. Prints NOT-STRING-ONLY and exits 0 when
the diff reaches outside the strings, STRING-ONLY OK and exits 0 when every check
passes, and FAILED with the first failure and exit 1 otherwise.
"""

import json
import re
import subprocess
import sys

FILES = re.compile(r"^lib/l10n/(app_[A-Za-z_]+\.arb|app_localizations[A-Za-z_]*\.dart)$")

# Arabic's plural branches. =1 and =2 are how this project's ARB files write one and
# two; few, many and other cannot be written any other way.
NEEDED = {"one": ("one", "=1"), "two": ("two", "=2"),
          "few": ("few",), "many": ("many",), "other": ("other",)}


def git(*args):
    return subprocess.run(["git", *args], capture_output=True, text=True, check=True).stdout


def load(text, path):
    """The ARB as a dict, refusing one that repeats a key."""
    dupes = []

    def hook(pairs):
        keys = [key for key, _ in pairs]
        dupes.extend(key for key in keys if keys.count(key) > 1)
        return dict(pairs)

    data = json.loads(text, object_pairs_hook=hook)
    if dupes:
        raise ValueError("%s repeats %s" % (path, ", ".join(sorted(set(dupes)))))
    return data


def args_of(value):
    """Every placeholder in a message: how often it appears, and in which form."""
    counts, forms, i = {}, {}, 0
    while i < len(value):
        if value[i] == "{":
            match = re.match(r"\s*([A-Za-z_][A-Za-z0-9_]*)\s*", value[i + 1:])
            if match:
                name = match.group(1)
                kind = re.match(r",\s*([A-Za-z]+)", value[i + 1 + match.end():])
                counts[name] = counts.get(name, 0) + 1
                forms.setdefault(name, set()).add(kind.group(1) if kind else "plain")
                i += 1 + match.end()
                continue
        i += 1
    return counts, forms


def branches(value):
    """The branch labels of every plural in a message."""
    found = set()
    for match in re.finditer(r",\s*(plural|selectordinal)\s*,", value):
        depth, i, start = 1, match.end(), match.end()
        while i < len(value) and depth:
            depth += {"{": 1, "}": -1}.get(value[i], 0)
            i += 1
        found |= {b.group(1) for b in
                  re.finditer(r"(?:^|\s)(=\d+|[A-Za-z]+)\s*\{", value[start:i - 1])}
    return found


def main():
    base, head = sys.argv[1], sys.argv[2]
    files = [f for f in git("diff", "--name-only", base, head).split() if f]
    if not files:
        print("NOT-STRING-ONLY: the diff is empty")
        return 0
    outside = [f for f in files if not FILES.match(f)]
    if outside:
        print("NOT-STRING-ONLY: %d file(s) outside lib/l10n, first is %s"
              % (len(outside), outside[0]))
        return 0

    changed = 0
    for path in sorted(f for f in files if f.endswith(".arb")):
        try:
            old = load(git("show", "%s:%s" % (base, path)), path)
            new = load(git("show", "%s:%s" % (head, path)), path)
            english = (load(git("show", "%s:%s" % (head, path.replace("_ar.arb", "_en.arb"))), path)
                       if path.endswith("_ar.arb") else {})
        except Exception as error:
            print("FAILED: %s" % error)
            return 1
        if set(old) != set(new):
            print("FAILED: %s keys added %s removed %s"
                  % (path, sorted(set(new) - set(old))[:5] or "none",
                     sorted(set(old) - set(new))[:5] or "none"))
            return 1
        for key in sorted(old):
            if old[key] == new[key] or key.startswith("@"):
                continue
            was, now = args_of(old[key]), args_of(new[key])
            if was[0] != now[0]:
                print("FAILED: %s %s placeholders %s -> %s" % (path, key, was[0], now[0]))
                return 1
            for name, form in was[1].items():
                if now[1].get(name) != form:
                    print("FAILED: %s %s {%s} form %s -> %s"
                          % (path, key, name, sorted(form), sorted(now[1].get(name, []))))
                    return 1
            if path.endswith("_ar.arb"):
                if english.get(key, " ").strip() and not new[key].strip():
                    print("FAILED: %s %s is empty where English has text" % (path, key))
                    return 1
                for name, form in now[1].items():
                    if form & {"plural", "selectordinal"}:
                        missing = [n for n, ok in NEEDED.items()
                                   if not branches(new[key]).intersection(ok)]
                        if missing:
                            print("FAILED: %s %s plural {%s} missing %s"
                                  % (path, key, name, ", ".join(sorted(missing))))
                            return 1
            changed += 1

    if not changed:
        print("FAILED: no string changed, so there is nothing to review")
        return 1
    print("STRING-ONLY OK: %d file(s), %d string(s) changed, placeholders and keys intact, "
          "Arabic branches present" % (len(files), changed))
    return 0


if __name__ == "__main__":
    sys.exit(main())
