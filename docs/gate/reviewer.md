# The review gate on Qirsh

What stands between a branch and `main`, what it proves, and what it does not. Written 25 December 2026, after the gate's first day of real use, because the first day found three ways for a head to look reviewed when it was not.

## The pieces

- `.github/workflows/pr-agent.yml` runs the reviewer (PR Agent 0.51.0) on a pull request and posts its findings. It cannot approve: `enable_auto_approval` is false, because an approval nobody granted would read as a second person's.
- `.github/workflows/review-gate.yml` publishes the required status `review/pr-agent` on the exact head. It runs from `workflow_run` and `issue_comment`, so it always executes the default branch's definition and a pull request cannot weaken the thing that judges it.
- Branch protection on `main` requires `preview` and `review/pr-agent`. It does not require an approving review, and it does not enforce on administrators: the owner account can merge past a red check. That is a fact about the setting, not a hole in the gate.

## What the gate proves, in order

A head passes only when all of these hold, and each one exists because something slipped past without it.

1. **A reviewer run exists on this head and its review step actually ran.** A run's conclusion says how the run ended, not whether it read anything. A push to an open pull request answers "Skipping action: synchronize": the run does nothing, concludes success, and on 25 December the gate published success for head `4799857` of pull request 22 without a line of code having been read. The gate now finds the review step in the run's jobs and requires it to be `success`.
2. **The review read the whole diff.** The reviewer publishes what it managed to read. On head `3faa263` of pull request 22 the diff was 6,639 tokens against a 5,000 ceiling, so it planned two chunks, the first was rate-limited, the second was served, the review was published, and the gate went green: a review of half a diff passing as a full one. The gate now counts `Failed to review chunk N` and `Clipped large patch for file` in the run's own log. Either one is `PARTIAL-REVIEW` and red, with the counts in the description. A log it cannot read is `COVERAGE-UNKNOWN` and also red: unknown is not clean.
3. **Every finding on this head has a written disposition.** A finding belongs to the head it was posted on. Fixing the code and pushing buys a new review on the new head, and the old finding stops counting, which is the ordinary way a finding is answered. What has to be answered is what the reviewer said about the head that will be merged.

## Dispositions

A disposition is one conversation comment on the pull request that names the finding's id as its own token, or a reply on the finding's own thread. One comment can carry several ids. It should say what was checked and what was found, not that the finding was noted: "not a defect, this head deletes both parameters from `transactionRowData`, tests green at 3b263aa" is a disposition; "acknowledged" is not.

Writing a disposition re-runs the gate, because a conversation comment is one of its triggers. That is how a red check is cleared: by answering, not by re-running the reviewer.

## Why the reviewer cannot read a large diff

Groq's free plan allows 8,000 tokens a minute per model, and PR Agent's chunk runner dispatches every chunk at once. The review prompt costs about 2,500 tokens, so one chunk carries about 2,500 tokens of diff, roughly 150 to 200 changed lines.

- At a 7,500 ceiling, three chunks asked for about 22,500 tokens in one minute. One chunk was served and two died. Pull request 21 was reviewed on one of its three chunks.
- At a 2,400 ceiling nothing runs at all: the prompt alone is larger, and every model answers "The required prompt leaves no input capacity".
- At 5,000, one chunk per model's minute fits, so the three-model chain covers a three-chunk review. A two-chunk review still loses a chunk when the minute is already warm.

The consequence, stated plainly: a round whose diff is 6,000 to 7,000 tokens will be red today. Rounds that fit one chunk pass. That is the honest state of this reviewer until its model changes, and it is better read as red than as a green pass on half a diff.

## The first day, for the record

Between 24 and 25 December, pull requests 15, 16, 17, 20 and 21 were merged with `review/pr-agent` red: eight findings went in with no written answer and one head went in with no review at all. Pull requests 18 and 19 were the only green verdicts, and they were green because the reviewer raised nothing. The gate was in place and had never held a merge. It was not lying: nobody was reading it, and the two check names on the page made it easy not to.

## What this gate cannot do

- It cannot tell whether a disposition is a good one, only that one exists.
- It cannot tell whether the reviewer read the diff well, only that it did not report dropping any of it.
- It cannot stop an administrator merging past a red check. Only turning on `enforce_admins` does that, and that decision belongs to the owner: it also means nothing merges while the gate itself is broken.

## When a head is red

Read the description on `review/pr-agent` first. It names the state: `NOT-RUN`, `IN-PROGRESS`, `FAILED`, `PARTIAL-REVIEW`, `COVERAGE-UNKNOWN`, or `FINDINGS-OPEN` with the ids. Answer findings in one comment. If the review was partial, the fix is a smaller pull request or a reviewer that can read it, not a re-run.
