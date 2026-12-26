# The review gate on Qirsh

What stands between a branch and `main`, what it proves, and how to answer it. Written 25 December 2026, after the gate's first day of real use.

## The pieces

- `.github/workflows/pr-agent.yml` runs the reviewer (PR Agent 0.51.0) on a pull request and posts its findings. It cannot approve: `enable_auto_approval` is false, because an approval nobody granted would read as a second person's.
- `.github/workflows/review-gate.yml` publishes the required status `review/pr-agent` on the exact head. It runs from `workflow_run` and `issue_comment`, so it always executes the default branch's definition and a pull request cannot weaken the thing that judges it.
- Branch protection on `main` requires `preview` and `review/pr-agent`. It does not require an approving review and it does not enforce on administrators: the owner account can merge past a red check. That is a fact about the setting, not a hole in the gate.

## What the gate proves, in order

1. **A reviewer run exists on this head and its review step actually ran.** A run's conclusion says how the run ended, not whether it read anything.
2. **The review read the whole diff.** The gate reads the reviewer's own run log and counts `Failed to review chunk N` and `Clipped large patch for file`. Either one is `PARTIAL-REVIEW`, red, with the counts in the description. A log it cannot read is `COVERAGE-UNKNOWN`, also red: unknown is not clean.
3. **Every finding on this head has a written disposition.** A finding belongs to the head it was posted on. Fixing the code and pushing buys a new review on the new head, and the old finding stops counting, which is the ordinary way a finding is answered.

The states are `NOT-RUN`, `IN-PROGRESS`, `FAILED`, `PARTIAL-REVIEW`, `COVERAGE-UNKNOWN` and `FINDINGS-OPEN`. Read the description first: it names the state and, for findings, the ids.

## Dispositions

A disposition is one conversation comment on the pull request that names the finding's id as its own token, or a reply on the finding's own thread. One comment can carry several ids. Writing one re-runs the gate, which is how a red check is cleared: by answering, not by re-running the reviewer.

Good:

- "5053115404 - account_detail_screen.dart: not a defect, this head deletes both parameters from `transactionRowData`, so passing them would now be the error. Emulator tests at 3b263aa green, run 51743526038."
- "Not a defect: it is a collection-if chain in the list literal at lines 129-141; the reviewer had the tail without the `if` that opens it."

Not good, and the gate cannot tell the difference, which is why this section exists: "acknowledged", "will fix later" with no issue and no date, or a reply that agrees with the finding and changes nothing. The gate proves an answer exists. It does not prove the answer is right; that part is a person's job.

## At cut time

A round that is red on `PARTIAL-REVIEW` is not merged to make the cut. Either the round is split into pull requests that each fit one review (roughly 150 to 200 changed lines), or the reviewer's model is one that can read the whole diff. Splitting is the cheaper of the two and it does not touch the record: one build, one work key, one changelog line per round, with the split living in the pull requests and not in the changelog.

A round arrives as a pull request opened with its final head. The reviewer does not run on a push (see `why-reviews-fail.md`), so a moved head is red as `NOT-RUN` until it is opened fresh.

If a head must go in without a verdict, the pull request carries a comment saying so, naming what was checked by hand and naming the next real round as the proof. One head, said out loud. That is the difference between an exception and a habit.

## The string-only class

Added 26 December 2026, after the Arabic copy sweep found that a head small enough to be read whole carries two or three strings and there are seventy-one of them. Twenty review cycles for a language pass is ceremony, not review.

**What qualifies.** A head whose diff touches only `lib/l10n/*.arb` and their generated `lib/l10n/app_localizations_*.dart` - no Dart, no layout, no key added or removed. Anything else is not string-only and keeps the full gate. The reviewer was never reading these: on #113 it raised nothing and clipped the ARB, so its verdict on a copy head was a coin toss dressed as a check.

**What reviews them instead.** Seven mechanical checks and a table a person reads:

1. Placeholders preserved: the same names, the same counts.
2. Placeholder **form** preserved. `{days, plural, one{...} other{...}}` rewritten as `{days}` keeps the name and the count, loses the branches, and gen-l10n generates it without complaint.
3. Every plural key carries the categories its locale needs. Arabic uses one, two, few, many and other; a translation that drops `many` throws at runtime for exactly the counts that land in it, and no other check here would see it.
4. No keys added or removed.
5. No duplicate keys, and no empty value where English has text. A duplicate silently keeps the last one; an empty string renders as nothing on a screen nobody re-read.
6. The ARB parses.
7. The generated file matches what `flutter gen-l10n` produces.

The pull request body carries a from-to table of every string changed, and the owner reads it. The verdict line says the head was reviewed this way rather than pretending the diff reader read it.

**The guard that stops this widening.** No localized value is compared in Dart anywhere in this repository (`== l10n.` finds nothing), so a string-only head cannot change a branch. The day that stops being true, the class stops being string-only.

**Why copy heads cross a ceiling that looks generous, measured.** The ceiling covers prompt, diff and a 1,500-token output reserve, and the reviewer counts the diff it renders - line numbers, three context lines either side of every hunk, a header per file - not the patch GitHub serves. Two effects compound on a copy head:

- Arabic costs about **1.6x the tokens per character** of Dart (0.39 to 0.45 against 0.25, cl100k), and about 2x per byte, because the log counts bytes and Arabic is two bytes a character.
- A copy head is many small hunks - one per changed string, in the ARB and again in its generated Dart - so it pays that context once per string where a Dart head pays it once.

Measured, prompt plus patch against the logged total: #114 2,486 characters to 3,530; #112 2,545 to 3,707; #111 4,617 to 5,257; c6b473d 5,103 to 5,729. The Dart heads in the same period show no overhead at all (#80 3,046 to 2,996, #83 3,215 to 2,976).

So a head is read whole when the **logged** total is at or under 3,500. For Dart that is about 5,000 characters of patch. For an Arabic ARB head it is about **2,400 characters**, which is four or five strings - the number the sweep found by experiment, with the mechanism behind it.

## What this gate cannot do

- It cannot tell whether a disposition is a good one, only that one exists.
- It cannot tell whether the reviewer read the diff well, only that it did not report dropping any of it.
- It cannot stop an administrator merging past a red check. Only turning on `enforce_admins` does that, and that decision belongs to the owner: it also means nothing merges while the gate itself is broken.
