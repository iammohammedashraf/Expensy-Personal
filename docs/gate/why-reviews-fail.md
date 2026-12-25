# Why a review comes back partial, and the ways a head looked reviewed

Two things learned on the gate's first day, 25 December 2026. Both are about a head that looks reviewed when it is not.

## Why the reviewer cannot read a large diff

Groq's free plan allows 8,000 tokens a minute per model, and PR Agent's chunk runner dispatches every chunk at once. The review prompt costs about 2,500 tokens, so one chunk carries about 2,500 tokens of diff, roughly 150 to 200 changed lines.

- At a 7,500 ceiling, three chunks asked for about 22,500 tokens in one minute. One chunk was served and two died: pull request 21 was reviewed on one of its three chunks.
- At a 2,400 ceiling nothing runs at all. The prompt alone is larger, and every model answers `The required prompt leaves no input capacity`.
- At 5,000, one chunk per model's minute fits, so the three-model chain covers a three-chunk review. A two-chunk review still loses a chunk when the minute is already warm.

The consequence: a round whose diff is 6,000 to 7,000 tokens is red on `PARTIAL-REVIEW`. Rounds that fit one chunk pass. That is the honest state of this reviewer until its model changes, and it is better read as red than as a green pass on half a diff. A 91-line document that is 11 KB is already too big, which is why this file and `reviewer.md` are two files and not one.

## Four ways a head looked reviewed when it was not

Found on the first day, each by reading a run log rather than a check colour. They are listed together because the job of the next person is to find the fifth.

1. **A run that did nothing.** A push starts a PR Agent run, the action answers `Skipping action: synchronize`, exits zero, and the run reports success. Head `4799857` of pull request 22 went green on it (run 51749927734), with nothing read. Closed by removing the trigger and by reading the log for `Skipping action:`.
2. **A review of half the diff.** The reviewer publishes whatever chunks succeeded. Head `3faa263` of pull request 22 went green on one chunk of two (run 51750785087); head `0e0e2ba` of pull request 24 was red with six failed chunks. Closed by the coverage count.
3. **A clipped file.** A patch larger than the ceiling is clipped before it is sent, and the review covers the rest of that file without saying it did not see it all. Head `324b085` of pull request 23 was red on it: 4 chunks failed, 2 files clipped. Closed by the same count.
4. **A review that names another branch.** A `/review` comment runs the workflow from the default branch, so its run's `head_sha` is the default branch's, not the pull request's. Head `6acd21a` of pull request 24 had a completed review (run 51753658953) and the gate still published `no PR Agent run names this head`. Open by design: the shape that avoids it is one pull request per head, opened with its final head, so the run belongs to the head by construction. Teaching the gate to accept the reviewer's own line about which commit it read would be trusting the reviewer to bind its own verdict, which is the trust this gate exists to refuse.

## The first day, for the record

Between 24 and 25 December, pull requests 15, 16, 17, 20 and 21 were merged with `review/pr-agent` red: eight findings went in with no written answer and one head went in with no review at all. Pull requests 18 and 19 were the only green verdicts, and they were green because the reviewer raised nothing. The gate was in place and had never held a merge. It was not lying: nobody was reading it, and the two check names on the page made it easy not to.

## GitHub Models, tried and refused

25 December, on pull request 24 (run 51753226947, head `0e0e2ba`), with the workflow's own token and `models: read` granted: litellm reached the host and the host answered a chat completion request with the literal body `OK`, content type `text/plain`. Not a completion, not an error: `OpenAIException - Empty or invalid response from LLM endpoint. Received: 'OK\r\n'`. The `github` provider answered `GithubException - Connection error` on the same runner (run 51752328608). A request naming a model that does not exist answers `OK` as well, so the endpoint is not validating the request at all.

So there is no missing scope to ask the owner for: the permission is granted and the host still does not serve a review. Someone will try this again in six months; that line is here to save them a morning.
