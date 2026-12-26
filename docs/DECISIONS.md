# Decisions

Append-only. Each entry states what was decided, by whom, when, and what it
supersedes. Nothing here is edited after it is written; a later entry that
changes a decision says so and names the one it replaces.

## D-001 - Arabic-Indic digits with the ordinary comma and dot

**Decided** by Mohamed, Dec 22, 2026, after seeing the 1.22.1.2.131 frames:
"Leave it. Your reasoning holds: the field and the keypad have to be one
numeral system, and a separator the keypad cannot produce is worse than a
separator that is typographically off."

**What it means.** Arabic writes Arabic-Indic digits (٠١٢٣٤٥٦٧٨٩) with an
ordinary comma between thousands and an ordinary dot before the decimals:
٤٢,٩٨٩.٥٠. Every other language writes Latin digits with the same two
separators. The numeral set is chosen once, from the app's language, in
lib/utils/numerals.dart (`arabicGroup`, `arabicDecimal`), and every figure in
the app goes through it. The amount field and the parser that reads it use the
same pair, so a field and the keypad under it are one numeral system.

**Supersedes** the Dec 20, 2026 plan recorded in the design notes ("one
number-format layer giving Arabic-Indic digits and ٫"), which the first version
of the layer implemented in commit f5a4c1d and commit 66bca91 changed hours
later. That note is out of date on this point; this entry is the current word.

**Not to be reopened** by the amount sweep. The sweep carries this formatter as
it is. If it is ever revisited, it moves before such a sweep, never after.

## D-002 - The language picks the numeral set, and a display setting overrides it

**Decided** by Mohamed, Dec 22, 2026, 11:43pm, as an addition to D-001, after a
complaint from someone reading the app in Arabic who did not want Arabic-Indic
digits: a display setting that unifies digits to Western 123 regardless of the
interface language.

**What it means.** Two layers, not one. The interface language still chooses
the numeral set by default, exactly as D-001 says: Arabic writes Arabic-Indic
digits, every other language writes Latin digits, with the ordinary comma and
dot in both. Above that, a display setting lets the reader unify every figure
to Western 123 whatever the language is. lib/utils/numerals.dart stays the one
place that carries the choice, so every figure still comes through a single
layer: it gains a second input, not a second formatter.

**Built.** Round "additions and decimals", on a branch off 12f32f8. The field
is `AppSettings.numeralStyle` ('auto' | 'latin'), carried in a backup; the
layer is `Numerals.setStyle`, applied where the app already picks the language.
The twenty-two Arabic strings that carried Arabic-Indic digits as literals are
placeholders now, so the setting reaches a count in a sentence and not only a
figure; the four that no screen calls were left as they are. The Android budget
widget is handed the two figures already written, so it follows the setting
instead of the phone's locale.

**Does not supersede** D-001. That ruling, its reasoning and the separator pair
stand. This adds an override above the language; it does not reopen what D-001
settled.

## D-003 - The faded decimals belong to the hero figures only

**Asked** by Mohamed, Dec 22, 2026, 11:54pm, relayed by main: the small faded
decimals read badly on small cards, and their appearance should be confined to
particular cards and particular screens rather than every card.

**The rule.** The faded, smaller fraction is only for a figure that is the one
big number in its card or screen: the entry amount, safe to spend, net worth,
and the Home hero metric, which is the day headline spend and the month
projected balance. Everything else prints its fraction at the figure's own size
and colour, like the rest of the number.

**What it does not change.** The fraction is printed even when it is zero, in
his words at 11:55pm: "الرقم العشري موجود حتي لو ٠". So formatAmount stays
exactly as it is, no row, list, tile or total changes, and nothing that pins a
trailing .00 moves. The Arabic hero exception in ember.dart also stays: a
shrunken ".00" still has to be avoided there, because a zero fraction is still
printed.

**What it changes.** Three cards lose the treatment and go back to one figure,
one size, one colour:

- the Home accounts total, lib/widgets/home/accounts_overview.dart
- the goals screen's total saved, lib/screens/goals_screen.dart
- an account's own balance on its page, lib/screens/account_detail_screen.dart

The treatment is chosen per call site, by `EmberMoneyVariant.hero` in
lib/theme/ember.dart, so this is three call sites and no formatter.

**Built.** Round "additions and decimals", on a branch off 12f32f8: the
three call sites named above drop `EmberMoneyVariant.hero` and nothing else
moves - the formatter, the zero fraction and the Arabic hero exception are
untouched.

## D-004 - The deeper sheet, with a dark wash under it

**Chosen** by Mohamed, Dec 23, 2026, 12:33am, on the pair of frames drawn over
a bright page: the deeper sheet at 0.72, with one condition, in his words: "انا
بحب الحاجات الغامقة ف مش عايز حاجة ملهاش لازمة اضطر اعدلها بعد كدا" - he likes
dark things, and does not want something unnecessary he has to fix later.

**What it means.** Every sheet draws on the deeper draft: blur 32, dim 0.18,
radius 30, no hairline, fill 0.72, and a black wash at 0.66 between the blur and
the fill, inside the pop-up's own corners. The wash is the answer to the
condition. At 0.72 with nothing under it a bright page behind the sheet lifts
the surface to a grey slab, measured 60-80 of 255 over a card reading 202; with
the wash the same scene reads about 30, which is what the opaque sheet it
replaces read, while a card behind it still lifts it by a few units and the page
above the edge keeps the lighter dim that lets the blur be seen.

**What it replaces.** The frosted draft, fill 0.94, blur 18, dim 0.34, radius
22, which every sheet drew on since the glass round began. That one measured
opaque: a bright card behind it moved the surface by one unit out of 255, which
is why the frame over a bright page was drawn in the first place.

**Not changed.** No sheet's content, no card's corner, no other surface in the
app.

## D-005 - The activity log: 24 hours, append-only, in the app's own table

**Asked** by Mohamed, Dec 22, 2026, 11:43pm: a log of what happens in the app
covering the last 24 hours only, recording every activity including delete,
restore and edit, where tapping a row opens the thing if it still exists.

**What it is.** A new table, `activity_log`, schema 47 to 48, additive. One row
per change: when, which action (added, edited, deleted, restored, imported,
backup_restored, trash_emptied), which kind of record, its id, and the label it
carried at the time. The label is a picture of the object, so a row still reads
after the object is gone.

**The window.** Rolling from now, not the calendar day. Pruned on every write
and on open; no background job. Never in a backup: it describes this install's
last day, and a restore clears it and writes the one row saying a backup came
back.

**Deletes.** The app's deletes are hard, so a deleted row opens the Trash only
for the kinds the Trash keeps; everything else reads Deleted and does not open.

**Where it lives.** Settings, beside the changelog, because that is where the
app already keeps its record of itself. It moves with the Settings revamp when
that lands.

## D-006 - A release is cut only from its tag, and a published asset is never replaced

**Decided** by Mohamed, Dec 24, 2026, after v1.22.8.0's assets were replaced: the
damaged release stays exactly as it is, and a build on main is never again able
to publish under a version it is not.

**The event.** Build APK published on every push to main, under whatever version
the record named. Run 51588974569 built main at 1b59f32, a merge that cut no
version, and wrote its APK over v1.22.8.0's two assets at 13:09Z: 34,568,879
bytes, sha256 `c556510193e271c5868d106f7703751e97103f154a46b487f3ad53672b70fd5c`,
in place of the file that shipped at 11:17Z, 34,503,343 bytes, sha256
`0ec46593fc158679ab56ac696b80387af070155e5562b96a2729e26876e212de`, versionCode
150 either way. The original bytes survived as run 51573746263's `qirsh-apk`
artifact, and the release was restored from it the same day: both names carry
34,503,343 bytes and `0ec46593` again. The `qirsh` pointer still carries
`c5565101` and is left alone until the next release moves it.

**The rule.** A tag is the only thing that can publish. `build.yml` runs on a
push to main and on a tag, but the publish step and the pointer step exist only
for a tag ref, so a build on main ends at its artifact. The tag names the build
(`v1.22.9.0.151`): its last group is the version code and the whole of it is the
version name, and the record must already say the same or the run stops before
it compiles. Publishing also stops when the tag does not resolve to the run's
own commit, and when the release already carries the version's asset, because a
re-cut takes a new number rather than moving a file someone may already have
installed from.

**Why the tag carries the build number.** A four-part tag cannot say which build
it is, so the build number could only come from the record, which is the drift
this is meant to end. The release number is still the first four groups and the
numbering rule is unchanged; the tag is just the one place that names the build.
The updater reads the version from the asset name, not the tag, so nothing
downstream depends on the extra group.

**Supersedes** the comment the workflow carried until this date ("later builds of
the same version land on the same release as new assets"), which described the
behaviour that replaced 150's file.

## D-007 - A round reaches main as reviewed pieces, and the record commit is exactly five files

**Decided** by Mohamed, Dec 25, 2026, relayed the same morning, after the gate
repair: the reviewer behind the pull-request gate cannot read a diff beyond
roughly 150 to 200 changed lines. It split the diff, the chunks were
rate-limited, and the gate counted a half-read review as a pass. It no longer
does; a partial review is red, and it stays red on a round of six or seven
thousand tokens.

**The rule for a round.** A round reaches main as one or more pull requests of
about 150 to 200 changed lines each, each reviewed whole on its own head, merged
when green. A round corrected after review takes a fresh pull request rather
than another push to the same one, because the gate cannot see a review of a
head that has moved and is not taught to trust the reviewer's own account of
what it read. A split follows surfaces, one screen's change with its own tests,
never directories: a test rewrite reviewed without the change it tests is a
weaker read than the two together, and the point of the split is a better read,
not a smaller number.

**What the split may not touch.** One build at the end of the day, one work key,
one changelog line per round. The split lives in the pull requests, never in the
record: a reader of the changelog sees one line for the round, as before.

**The record commit.** A record-only commit goes straight to main immediately
before the tag, and it is exactly these five files: `CHANGELOG.md`,
`pubspec.yaml`, `android/app/build.gradle`, `lib/utils/app_version.dart`,
`lib/generated/changelog.g.dart`. Nothing else, and no new file: a new file is a
change nobody has seen before, which is what the exception must not cover.
Anything else under `lib/` or `test/` goes through a pull request however small.
If a future round needs a sixth file in the record commit, that is a question to
Mohamed, not an addition to this list.

**Why the two lib files count as record.** `app_version.dart` holds three
constants and no logic, and `changelog.g.dart` is generated from `CHANGELOG.md`
by `tool/changelog.dart`; neither carries behaviour, and the gate already fails
when the generated file disagrees with the record.

**Why the tag keeps the exception.** The record commit has to sit immediately
before the tag so the tag cuts on the head that was built; a pull request round
trip in between is one more chance for something else to merge and for the tag
to cut on the wrong tree.

## D-008 - The category chip stays on a row that has no title of its own

**Decided** by Mohamed, Dec 25, 2026, at 12:23, asked at 08:22 with the row and
the card drawn both ways: "اوافق علي قرارك. تفضل ظاهرة." - the chip stays
visible.

**The question.** After the correction that put the row's title back to the
entry's own words, an untitled entry reads its category name twice: as its
title, and as the chip under it. The alternative was to hide the chip on exactly
those rows. It went to him rather than being settled by a default, because his
correction that morning was that the chips had been taken away at all.

**The rule.** The chip stays where it always was, on every row, including a row
whose title is the category name. Nothing hides it, and no later round hides it
on his behalf. The question was asked and answered; a default did not decide it.

**What this does not cover.** The card's category row is a different thing. For
an untitled entry the card printed the category as its title and again as a row,
because 444d1bb9 removed the guard that suppressed that case. The guard returns
in the next build. That is not a reversal of this decision: the row keeps its
chip, and the card stops printing the same name twice.

**Two defects found after the fact.** The read of the head that shipped this
evening also found a blank title in an untitled entry's delete confirm. Both
defects are carried in the next build rather than dropped.

## D-009 - Reviews run one at a time, and a head's size is measured against main as it is

**Decided** by Mohamed, Dec 26, 2026, at 02:30, after four heads went red in fifteen minutes for reasons that had nothing to do with their code. Relayed the same night.

**The reviewer has one minute's worth of tokens, shared.** Groq's free plan allows 8,000 tokens a minute per model, and every review on this repository draws from the same bucket. A review of a 5,000-token diff is two chunks of about 2,500 and fits. Two reviews in the same minute are 10,000 and do not: the second one's chunks are refused before they run, and the gate reads that as a partial review, which is red.

**What that looked like.** Pull request 54's review, 00:22Z: `Limit 8000, Used 7326, Requested 3769` - the bucket already held 7,326 tokens when its first chunk asked for 3,769, because pull request 53 had been reviewed three minutes earlier. It raised nothing; the chunk never ran. Pull request 60, 00:31Z, the same content reopened: `Limit 8000, Used 4593, Requested 3765`, three chunks of 3,765 against 8,000.

**A head's size is not a property of the branch.** Pull request 54's diff was 7,243 tokens at 00:22Z. The same branch, opened again as pull request 60 at 00:31Z, was 10,256 tokens, because pull request 51 had merged into main in between. The diff is the branch against whatever main is at that minute, so every merge grows every open head. Nobody can predict a review's size from the branch alone; it has to be measured against the main of the moment, before the review runs, and re-measured after any merge.

**The rule.** A review runs alone. The lane opens one head, waits for its review to finish, and only then opens the next; a review in flight is a queue of one. A head whose measured diff is over about 5,000 tokens, or which has any single file over about 2,500 tokens of patch, is cut again rather than opened: the first is three chunks that cannot fit one minute, the second is a clipped file.

**What this does not cover.** Previews run in parallel - they build the app and never touch the reviewer's bucket. Merges are not affected. And this is about ordering and size, not about the ceiling: D-007 still governs how a round is split, and the ceiling stays where it is.

**Why it is written down.** Two heads reviewed in the same minute is a defect in how we queue, not in the diff, and it should be read as one rather than as a gate failure. The next session should not rediscover this at 2am.

**A third lesson, and the one that made the other two possible.** The lane read the reviewer's check run (`reviewer (PR Agent)`, which concludes success whenever the action exits zero) while the verdict itself is the separate commit status `review/pr-agent`, which was failure. Two heads it believed were green were red: the check run said success on both. A lane that cannot read the verdict will bypass it every time, and it did - twice in one night.

- Pull request 51, head 04cfc5f, merged 00:25:46Z: `review/pr-agent` failure, "the review did not read the whole diff: 0 chunk(s) failed, 2 file(s) clipped".
- Pull request 52, head 32fc5ae, merged 00:26:54Z: `review/pr-agent` failure, same description, 2 files clipped.

**The rule that follows.** The lane does not land on its own read of a check. The gate's verdict is the commit status `review/pr-agent` and nothing else, and where the two disagree the status is right. Better still, the lane does not land at all until the gate's verdict has been read back to it by the reviewer's agent: the person who can see both numbers says green or red in words, with the head, and the lane acts on that sentence rather than on a colour in a list.

**A fourth lesson: a verdict is only as good as the findings it is willing to raise.** Pull request 62, head ad2fa7e6, changed `account_detail_screen.dart` with no test behind it. The reviewer read the whole diff, wrote "No relevant tests" in its own guide table, raised nothing, and the gate published green. That is not the reviewer being generous; it is a hole. A code change with no test is the kind of thing this gate exists to catch, and tonight it looked straight at it and shrugged.

The rule, which takes effect after the build rather than during a stack: `No relevant tests` on a change under `lib/` is a finding, not a note, and it carries an id and a disposition like any other. It is a change to the reviewer's instructions and it goes in its own pull request, in the stricter direction, which is the direction the owner has already ruled for.

**A fifth lesson: the frame is a gate, and the verdict is not.** On the night of 25-26 December a green verdict on `account_detail_screen.dart` missed three things in a row, each of which a rendered frame caught in seconds:

- a heading printed twice, after a merge moved a section label;
- four borrowed localization keys that read as headings and, in Arabic, as commands ("ساهم · الخميس ٢٥ ديسمبر" - "contribute!" where a past event belongs);
- a period total that dropped the transfer leg, so the three figures beside it did not add up to the number above them.

The reviewer read every one of those diffs whole. Not badly - it is that a green check answers "did anything in this diff look wrong to a model", and none of these three looks wrong line by line. They look wrong on the screen.

The rule: a change to what a screen shows is not finished on a green verdict. It carries a frame of the rendered screen, taken from the head that will merge, and the numbers on that frame are read by eye against the numbers the change claims to move. The verdict is a filter, not a proof; the frame is the proof.

**A sixth lesson: a diff-shaped review cannot see the files the diff never touches.** Pull request 72, head 95da384, changed the account page's figure line so every label and its figure are joined by no-break spaces. The reviewer read the whole diff - 4,033 tokens, two chunks, both merged - saw the new test file, wrote "PR contains tests" and "No major issues detected", and the gate published green. The preview then failed Tests: `1412 tests passed, 3 failed`, and all three failed because they found the label by an ordinary space - `indexOf('Money in / out')`, `find.textContaining('Balance changes')` - and the line no longer contains that string.

Nothing in the diff looked wrong, because nothing in the diff was wrong. The break was in three other files the diff does not open: a suite-wide contract about the rendered string, changed silently by a change that is correct on its own terms.

The rule: a green verdict answers "does this diff look wrong to a model", and a diff is a small window. Where a change alters what is rendered, what is exported or what is stored, the run is the only thing that can see who else depended on the old shape, and the run has to be green before the head lands. A reviewer that says "contains tests" has seen that tests exist, not that the suite still passes.

The corollary for whoever fixes such a break: change what the test looks through, not what it asserts. Both tap tests swap the no-break spaces back to ordinary ones, one character for one, so the index still points at the characters on screen; the section test accepts either space in a pattern. A test that passes because it stopped looking at the real string would be worse than the red.

**A seventh lesson: the reviewer only ever sees a head that arrives on a pull request event.** `pr-agent.yml` triggers on `opened`, `reopened` and `ready_for_review`, and deliberately not on `synchronize`. That is the right choice - a review per push would spend the one minute of tokens the reviewer has on heads nobody asked about - but it has a consequence that cost a round: a fix pushed to an open head produces no review run at all, so the gate stays `NOT-RUN` on that head forever, and the head can never be measured no matter how long it waits.

Pull request 76 is the case. Its head d2e446b was reviewed, the gate raised a finding in a test file the diff did not touch (`fee_windows_frames_test` staged a frame on a key the change deleted), the fix was pushed to the same branch, and the head that carried the fix could not be reviewed. The lane closed it and opened 77 on the same branch with the head plus one commit.

**The rule.** A head opens on the head you want measured. The clean shape is a draft pull request opened on the first head, fixes pushed while it is a draft, then marked ready: `ready_for_review` is a trigger, so it fires once, on the final head, on the same pull request, and the number stays. Closing and reopening also works and leaves a dead number behind - it is a fallback, not the habit.

**Why it is written down.** The gate's silence looked like slowness and was a missing event. Anyone reading a `NOT-RUN` status should check how the head arrived before assuming the reviewer is behind.

**The margin, which is the part worth keeping.** Pull request 77 was pushed at 07:26:56, its preview started at 07:27:24 - preview runs on a push, the reviewer does not - the pull request opened at 07:36:03, the reviewer finished at 07:36:50 and its verdict was published at 07:37:04, the preview completed green at 07:43:13, and the merge landed at 07:43:42. Twenty-nine seconds behind the preview.

It was green, so nothing came of it. But twenty-nine seconds is not a margin: a preview a minute slower would have carried a suite the reviewer cannot see into main and into a release. On this class of defect the preview is not a formality to run alongside the merge - it is the whole gate, and the reviewer's green says nothing about it.

**An eighth lesson: a clip is a fact about one file's patch, not about the review's honesty.** When a single file's patch is over the reviewer's ceiling, PR-Agent drops that file from the diff and says so: `pr_agent.algo.pr_processing:clip_single_patch:517 - Clipped large patch for file: <path>`. It logs that line twice per review, once in each phase, in the same millisecond.

Pull request 78, head 5a7c058, run 51922422947: two identical lines, both at 08:34:23.000, both naming `test/instalment_plan_readback_test.dart`. Pull request 79, head 76d6b59, run 51922901622: two identical lines, both at 08:38:55.795, both naming `test/instalment_sheet_widget_test.dart`. One file each.

The gate counts lines - `re.findall(r"Clipped large patch for file:", text)` - so it published "2 file(s) clipped" for a single file, twice in one morning. The verdict was right and the number was not: a reader of that description would take it for two files dropped, and would go looking for the second.

**The rule.** A clip means that file's patch was over the ceiling and that file's review cannot be trusted. The remedy is a smaller patch for that file - less commentary, fewer lines - not a different head, and never a test split to satisfy a token budget. Pull request 80 is the proof of the remedy: the same test at 66 added lines, 2,830 characters of patch, `Tokens: 2996, total tokens under limit: 5000, returning full diff`, and `review/pr-agent` green saying the reviewer read the whole diff.

**And the instrument.** A gate that reports a count instead of a name hides exactly the fact the reader needs. The description should name the clipped files, once each. That is a change to `review-gate.yml`, small and in the stricter direction, and it goes in its own pull request proven against that pull request's own head, like every other change to the gate.

**A ninth lesson: the ceiling covers the prompt, and the batch is what refuses.** `MAX_MODEL_TOKENS` becomes the reviewer's context window, and the diff budget is that window minus a 1,500-token output reserve minus the prompt (`OUTPUT_BUFFER_TOKENS_SOFT_THRESHOLD = 1500` in `pr_processing.py`; `AttemptTokenBudget.available_tokens` in `token_budget.py`). So a review is read whole only when **prompt + diff + reserve <= ceiling**, and at today's 5,000 the boundary is **3,500 tokens of prompt + diff**.

Eight runs, no exception: 2,685 (#71), 2,996 (#80), 2,976 (#83), 3,105 (#62) read whole; 3,560 (#79), 4,033 (#72), 4,100 (#78), 4,916 (#76), 5,754 (#77), 5,926 (mask #86), 7,528 (#74), 9,131 (#38), 10,049 (#82), 11,703 (#75), 18,067 (#21) pruned. The clip follows the same line, because the packer's per-chunk budget is that same soft budget.

The prompt measures about 2,200 tokens, not 2,500, by differencing each run's logged total against the same diff counted with tiktoken; the config's 2,500 is a safe upper bound. It does not matter much, because **the prompt is inside the ceiling**: a ceiling of 6,500 means a request of about 6,500 tokens including the prompt, not 2,500 plus 6,500.

What binds is the batch. Groq's own error text, 25 December: `Limit 8000, Used 6095, Requested 5938` on `openai/gpt-oss-120b`; 8,000 TPM on `openai/gpt-oss-20b`; 7,000 input tokens per minute on `qwen/qwen3.8-27b` - per model, per organization, free tier. The reviewer sends one request per chunk, dispatched together, and each request is about ceiling minus 1,500. At the 7,500 ceiling that meant two ~5,938-token requests in one minute, one served and two refused. **7,500 is the measured failure; the number nobody should propose again.** At 5,000 each request is about 3,500, which the three models' buckets can carry.

For a head to be read whole its prompt + diff must fit the ceiling minus 1,500: the mask head at 5,926 needs 7,426, and at 7,426 it splits into two requests of ~5,926 that reproduce the 25 December refusal. There is no ceiling between 5,000 and 8,000 at which that head is both read whole and reliably served. **The remedy for an oversized diff is a smaller diff, never a bigger window.**

**A tenth lesson: a pruned review is not a review of the change, and a clip can take the source.** The reviewer reports success whether or not it read everything; coverage lives only in its log. On the mask head the clipped file was `lib/screens/account_detail_screen.dart` - the source - so the review that came back was of the test alone, and its green verdict said nothing about the code.

Audited across every merged pull request that has a PR Agent run (31 of 52 merged heads; older runs are outside the API's window), the clips were:

| pull request | prompt + diff | clipped file | source or test |
| --- | --- | --- | --- |
| 21 | 18,067 | test/row_title_is_category_test.dart | test |
| 38 | 9,131 | test/cards_available_credit_test.dart | test |
| 44 | 3,771 | test/paylater_figures_frames_test.dart | test |
| 46 | 4,627 | **lib/utils/account_ledger.dart** | **source** |
| 47 | 4,185 | test/account_ledger_test.dart | test |
| 49 | 5,255 | test/account_card_taps_test.dart, **lib/screens/account_detail_screen.dart** | test and **source** |
| 51 | 5,760 | **lib/screens/account_detail_screen.dart** | **source** |
| 52 | 3,996 | test/account_list_merged_rows_test.dart | test |

Three merged heads went in with their source unread: 46, 49 and 51. 51 and 52 are already recorded as the two bypasses; 46 and 49 are not, and they merged on a green check that was a green check on part of the diff.

**The doctrine, corrected.** The first half stands: a green check-run is not the verdict, because the check says the action exited zero and the verdict is the commit status. The second half is new: **a green verdict on a pruned or clipped run is not a verdict on the code at all**, because the file that was dropped may be the one that mattered and the action still exits zero. A reader of a green status has to ask what the review covered, and the only place that answer exists is the run log.

**And the gap is closed, read rather than re-reviewed.** Pull request 46 is moot: its unread file, `lib/utils/account_ledger.dart`, was changed again by 48 and that head was read whole, so the file as it stands has been read. 49 and 51 share one unread file, `lib/screens/account_detail_screen.dart`, and one read covers both - not the whole 1,568 lines, which is unreviewable under this ceiling, but the path 49 introduced: the four figures, their labels, their arithmetic and their tap targets.

**What the read found.** The arithmetic is consistent: `net = income - expense + moved + balanceChanges`, every counted row in exactly one of the four. The recognizers are made once and disposed. `_showOnly` toggles back to `all`. `hideBalance` reaches the list rows, so a masked figure does not unmask anything. Balance changes has no tap on purpose.

**And one defect, on the seam.** "Money in / out" counts every row `isExcludedFromTotals` calls neutral - `kNeutralFlowCategories` has seven, plus investments and certificate rows - while the `dw` chip it taps into shows only transfers, `sys_deposit` and `sys_withdraw`. Five categories and every investment are in the number and invisible in the list it opens. That is the same objection the code uses to justify leaving Balance changes untappable, applied to the figure that was given a tap. The mirror holds too: the Income and Expense taps list rows that only *touch* the account while the figures count rows whose money *moved* here.

The test that catches it: seed one `sys_bill_share` row, assert the figure includes it, tap the figure, assert the visible rows sum to the number tapped.
