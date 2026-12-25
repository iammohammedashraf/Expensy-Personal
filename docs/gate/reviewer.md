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

## What this gate cannot do

- It cannot tell whether a disposition is a good one, only that one exists.
- It cannot tell whether the reviewer read the diff well, only that it did not report dropping any of it.
- It cannot stop an administrator merging past a red check. Only turning on `enforce_admins` does that, and that decision belongs to the owner: it also means nothing merges while the gate itself is broken.
