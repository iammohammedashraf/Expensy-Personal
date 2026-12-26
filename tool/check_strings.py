#!/usr/bin/env python3
"""The mechanical check behind a string-only pull request (docs/DECISIONS.md D-011).

A copy head cannot be read by the diff reviewer - Arabic costs about 1.6 tokens a
character against Dart and a copy head is many small hunks - so a head whose diff
touches nothing but the ARB files and their generated output is checked here instead,
and reviewed by its from-to table. This proves that every ARB parses, that no key was
added or removed, that every placeholder kept its name, its number of uses and its
form, that every plural in an Arabic string carries Arabic's branches, and that no key
is repeated or left empty where English has text. The generated file matching
`flutter gen-l10n` is the required `preview` check's job and is not repeated here.

Usage: python3 tool/check_strings.py <base-ref> <head-ref>
Prints NOT-STRING-ONLY and exits 0 when the diff reaches outside the strings, prints
STRING-ONLY OK and exits 0 when every check passes, and exits 1 naming the first
failure.
"""

import json
import re
import subprocess
import sys

STRING_FILE = re.compile(r"^lib/l10n/(app_[A-Za-z_]+\.arb|app_localizations[A-Za-z_]*\.dart)$")

# Arabic's plural branches. `one` and `two` may be written as the exact matches =1 and
# =2, which is how this project's ARB files write them; few, many and other cannot be.
BRANCHES = {"one": ("one", "=1"), "two": ("two", "=2"),
            "few": ("few",), "many": ("many",), "other": ("other",)}


def changed_files(base, head):
    out = subprocess.run(["git", "diff", "--name-only", base, head],
                         capture_output=True, text=True, check=True).stdout
    return [line.strip() for line in out.splitlines() if line.strip()]


def read(ref, path):
    return subprocess.run(["git", "show", "%s:%s" % (ref, path)],
                          capture_output=True, text=True, check=True).stdout


def parse_arb(text, path):
    repeated = []

    def hook(pairs):
        keys = [key for key, _ in pairs]
        for key in keys:
            if keys.count(key) > 1:
                repeated.append(key)
        return dict(pairs)

    data = json.loads(text, object_pairs_hook=hook)
    if repeated:
        raise ValueError("%s repeats %s" % (path, ", ".join(sorted(set(repeated)))))
    return data


def placeholders(value):
    """Every argument the message takes: how often, and in which form."""
    counts, forms, i = {}, {}, 0
    while i < len(value):
        if value[i] != "{":
            i += 1
            continue
        match = re.match(r"\s*([A-Za-z_][A-Za-z0-9_]*)\s*", value[i + 1:])
        if not match:
            i += 1
            continue
        name = match.group(1)
        kind = re.match(r",\s*([A-Za-z]+)", value[i + 1 + match.end():])
        counts[name] = counts.get(name, 0) + 1
        forms.setdefault(name, set()).add(kind.group(1) if kind else "plain")
        i = i + 1 + match.end()
    return counts, forms


def branches(value):
    """The branch labels of every plural in the message."""
    found = set()
    for match in re.finditer(r",\s*(plural|selectordinal)\s*,", value):
        depth, i, start = 1, match.end(), match.end()
        while i < len(value) and depth:
            if value[i] == "{":
                depth += 1
            elif value[i] == "}":
                depth -= 1
            i += 1
        for branch in re.finditer(r"(?:^|\s)(=\d+|[A-Za-z]+)\s*\{", value[start:i - 1]):
            found.add(branch.group(1))
    return found


def main():
    if len(sys.argv) != 3:
        print("usage: check_strings.py <base-ref> <head-ref>")
        return 2
    base, head = sys.argv[1], sys.argv[2]
    files = changed_files(base, head)
    if not files:
        print("NOT-STRING-ONLY: the diff is empty")
        return 0
    outside = [path for path in files if not STRING_FILE.match(path)]
    if outside:
        print("NOT-STRING-ONLY: %d file(s) outside lib/l10n, first is %s"
              % (len(outside), outside[0]))
        return 0

    changed = 0
    for path in sorted(files):
        if not path.endswith(".arb"):
            continue
        try:
            old = parse_arb(read(base, path), path)
            new = parse_arb(read(head, path), path)
        except Exception as error:
            print("FAILED: %s" % error)
            return 1
        added = sorted(set(new) - set(old))
        removed = sorted(set(old) - set(new))
        if added or removed:
            print("FAILED: %s keys added %s removed %s"
                  % (path, added[:5] or "none", removed[:5] or "none"))
            return 1
        english = {}
        if path.endswith("_ar.arb"):
            try:
                english = parse_arb(read(head, path.replace("_ar.arb", "_en.arb")), path)
            except Exception:
                english = {}
        for key in sorted(old):
            if old[key] == new[key] or key.startswith("@"):
                continue
            before_counts, before_forms = placeholders(old[key])
            after_counts, after_forms = placeholders(new[key])
            if before_counts != after_counts:
                print("FAILED: %s %s placeholders %s -> %s"
                      % (path, key, before_counts, after_counts))
                return 1
            for name in before_forms:
                if before_forms[name] != after_forms[name]:
                    print("FAILED: %s %s {%s} form %s -> %s"
                          % (path, key, name, sorted(before_forms[name]),
                             sorted(after_forms[name])))
                    return 1
            if path.endswith("_ar.arb"):
                if english.get(key, " ").strip() and not new[key].strip():
                    print("FAILED: %s %s is empty where English has text" % (path, key))
                    return 1
                for name, form in after_forms.items():
                    if "plural" not in form and "selectordinal" not in form:
                        continue
                    present = branches(new[key])
                    missing = [need for need, forms_ok in BRANCHES.items()
                               if not present.intersection(forms_ok)]
                    if missing:
                        print("FAILED: %s %s plural {%s} missing %s"
                              % (path, key, name, ", ".join(sorted(missing))))
                        return 1
            changed += 1

    if not changed:
        print("FAILED: no string changed, so there is nothing to review")
        return 1
    print("STRING-ONLY OK: %d file(s), %d string(s) changed, placeholders and keys intact, "
          "Arabic branches present, no duplicate or empty key" % (len(files), changed))
    return 0


if __name__ == "__main__":
    sys.exit(main())
