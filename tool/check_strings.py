#!/usr/bin/env python3
"""The mechanical check behind a string-only pull request.

A copy head cannot be read by the diff reviewer. Arabic costs about 1.6 tokens a
character against Dart, and a copy head is many small hunks - one per string, in the
ARB and again in the generated file - so it pays the reviewer's context overhead once
per string where a Dart head pays it once. A head whose diff touches nothing but the
ARB files and their generated output is therefore reviewed by its from-to table and by
this check instead. See docs/DECISIONS.md D-011.

What this proves, and nothing more:

  1. every ARB in the diff parses;
  2. no key was added or removed;
  3. every placeholder a changed string had, it still has, with the same name and the
     same number of uses;
  4. every placeholder keeps its form: a plural rewritten as a plain placeholder keeps
     its name and loses its branches, and that is the silent break;
  5. every plural in an Arabic string carries the branches Arabic needs, so a count
     landing in `many` does not throw at runtime;
  6. no duplicate key, and no empty Arabic value where English has text.

The seventh check, that the generated localizations match `flutter gen-l10n`, is the
required `preview` check: it runs gen-l10n and fails when the output differs, on every
head. It is not repeated here.

Usage: python3 tool/check_strings.py <base-ref> <head-ref>

Prints `NOT-STRING-ONLY` and exits 0 when the diff reaches outside strings: the policy
does not apply and the diff reviewer decides that head. Prints `STRING-ONLY OK ...` and
exits 0 when every check passes. Exits 1 with the first failure named otherwise.
"""

import json
import re
import subprocess
import sys

STRING_FILE = re.compile(r"^lib/l10n/(app_[A-Za-z_]+\.arb|app_localizations[A-Za-z_]*\.dart)$")

# What a count in Arabic can land in. `one` and `two` may be written as the exact
# matches =1 and =2, which is how this project's ARB files are written; few, many and
# other have no exact form and must be present by name.
ARABIC_BRANCHES = {"few": ("few",), "many": ("many",), "other": ("other",),
                   "one": ("one", "=1"), "two": ("two", "=2")}


def changed_files(base, head):
    out = subprocess.run(["git", "diff", "--name-only", base, head],
                         capture_output=True, text=True, check=True).stdout
    return [line.strip() for line in out.splitlines() if line.strip()]


def read(ref, path):
    return subprocess.run(["git", "show", "%s:%s" % (ref, path)],
                          capture_output=True, text=True, check=True).stdout


def parse_arb(text, path):
    """The ARB as a dict, refusing a file that repeats a key."""
    seen = []

    def hook(pairs):
        keys = [key for key, _ in pairs]
        for key in keys:
            if keys.count(key) > 1:
                seen.append(key)
        return dict(pairs)

    data = json.loads(text, object_pairs_hook=hook)
    if seen:
        raise ValueError("%s repeats the key(s) %s" % (path, ", ".join(sorted(set(seen)))))
    return data


def placeholders(value):
    """Every argument the message takes, with its form and how often it appears."""
    counts, forms = {}, {}
    i = 0
    while i < len(value):
        if value[i] != "{":
            i += 1
            continue
        match = re.match(r"\s*([A-Za-z_][A-Za-z0-9_]*)\s*", value[i + 1:])
        if not match:
            i += 1
            continue
        name = match.group(1)
        rest = value[i + 1 + match.end():]
        form = "plain"
        kind = re.match(r",\s*([A-Za-z]+)", rest)
        if kind:
            form = kind.group(1)
        counts[name] = counts.get(name, 0) + 1
        forms.setdefault(name, set()).add(form)
        i = i + 1 + match.end()
    return counts, forms


def branches(value):
    """The branch labels of every plural in the message."""
    found = set()
    for match in re.finditer(r",\s*(plural|selectordinal)\s*,", value):
        depth, i = 1, match.end()
        start = i
        while i < len(value) and depth:
            if value[i] == "{":
                depth += 1
            elif value[i] == "}":
                depth -= 1
            i += 1
        body = value[start:i - 1]
        for branch in re.finditer(r"(?:^|\s)(=\d+|[A-Za-z]+)\s*\{", body):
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
                    print("FAILED: %s %s placeholder {%s} form %s -> %s"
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
                    missing = [needed for needed, forms_ok in ARABIC_BRANCHES.items()
                               if not present.intersection(forms_ok)]
                    if missing:
                        print("FAILED: %s %s plural {%s} is missing the branch(es) %s"
                              % (path, key, name, ", ".join(sorted(missing))))
                        return 1
            changed += 1

    if not changed:
        print("FAILED: nothing changed in the strings, so there is nothing to review")
        return 1
    print("STRING-ONLY OK: %d file(s), %d string(s) changed, placeholders and keys intact, "
          "Arabic branches present, no duplicate or empty key" % (len(files), changed))
    return 0


if __name__ == "__main__":
    sys.exit(main())
