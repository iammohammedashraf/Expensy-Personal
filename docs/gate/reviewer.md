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

## The two ways a head looked reviewed on 25 December

Both were found on the gate's first day, by reading run logs rather than check colours, and both are now closed. They are written down because the shape of the mistake will come back in another form.

**A run that skipped.** Every push to an open pull request starts a PR Agent run. The action answers a push with `Skipping action: synchronize`, does nothing, and exits zero. The job's step reports success, the run reports success, and the gate published `review/pr-agent` success for head `4799857` of pull request 22 without a line of code having been read. The fix has two halves: the reviewer no longer triggers on `synchronize` at all, so a moved head simply has no run and the gate says `NOT-RUN`; and the gate reads the run log for `Skipping action:` and calls it `NOT-RUN` even if a run like that appears again.

**A run that half-read.** The reviewer publishes whatever chunks succeeded and says so in its comment: "reviewed in 3 chunks ... 2 chunk(s) failed and are not covered". Until the coverage check, the gate counted that as a completed review and went green. Head `3faa263` of pull request 22 was green on a review of half its diff. The fix is the coverage count described above, and the live proof is head `324b085` of pull request 23: `review/pr-agent` red, description `the review did not read the whole diff: 4 chunk(s) failed, 2 file(s) clipped`.

## What a disposition looks like

Good:

- "5053115404 - account_detail_screen.dart: not a defect, this head deletes both parameters from `transactionRowData`, so passing them would now be the error. Emulator tests at 3b263aa green, run 51743526038."
- "Not a defect: it is a collection-if chain in the list literal at lines 129-141; the reviewer had the tail without the `if` that opens it."

Not good, and the gate cannot tell the difference, which is why this section exists:

- "acknowledged"
- "will fix later" with no issue and no date
- a reply on the thread that agrees with the finding and changes nothing

The gate proves an answer exists. It does not prove the answer is right. That part is a person's job, and it is the part that keeps the gate from being a ritual.

## At cut time

A round that is red on `PARTIAL-REVIEW` should not be merged to make the cut. Either the round is split into pull requests that each fit one review, or the reviewer's model is one that can read the whole diff. Splitting is the cheaper of the two and it does not touch the record: one build, one work key, one changelog line per round, with the split living in the pull requests and not in the changelog.

If a head must go in without a verdict, the pull request carries a comment saying so, naming what was checked by hand and naming the next real round as the proof. One head, said out loud. That is the difference between an exception and a habit.

## GitHub Models, tried and refused

25 December, on pull request 24 (run 51753226947, head 0e0e2ba), with the workflow's own token and `models: read` granted: `litellm` reached the host and the host answered a chat completion request with the literal body `OK`, content type `text/plain`. Not a completion, not an error: `OpenAIException - Empty or invalid response from LLM endpoint. Received: 'OK\r\n'`. The `github` provider answered `GithubException - Connection error` on the same runner. A request for a model that does not exist answers `OK` as well, so the endpoint is not validating the request at all.

So there is no missing scope to ask the owner for: the permission is granted and the host still does not serve a review. Until that changes, the reviewer stays on Groq, and the fix for a round that does not fit one chunk is to split the round, not to wave it through.

## Four ways a head looked reviewed when it was not

Found on the gate's first day, each one by reading a run log rather than a check colour. They are listed together because the job of the next person is to find the fifth.

1. **A run that did nothing.** A push starts a PR Agent run, the action answers `Skipping action: synchronize`, exits zero, and the run reports success. Head `4799857` of pull request 22 went green on it (run 51749927734), with nothing read. Closed by removing the trigger and by reading the log for `Skipping action:`.
2. **A review of half the diff.** The reviewer publishes whatever chunks succeeded. Head `3faa263` of pull request 22 went green on one chunk of two (run 51750785087); head `0e0e2ba` of pull request 24 was red with six failed chunks. Closed by the coverage count.
3. **A clipped file.** A patch larger than the ceiling is clipped before it is sent, and the review covers the rest of that file without saying it did not see it all. Head `324b085` of pull request 23 was red on it: 4 chunks failed, 2 files clipped. Closed by the same count.
4. **A review that names another branch.** A `/review` comment runs the workflow from the default branch, so its run's `head_sha` is the default branch's, not the pull request's. Head `6acd21a` of pull request 24 had a completed review (run 51753658953) and the gate still published `no PR Agent run names this head`, because it looks for runs on the head. Open: the shape that avoids it is one pull request per head, opened with its final head, so the run belongs to the head by construction. Teaching the gate to accept the reviewer's own line about which commit it read would be trusting the reviewer to bind its own verdict, which is the trust this gate exists to refuse.
