# Workstream 78 close review (Cut 48, LDG-3360)

Role: record. Independent workstream close review.
Status: under review
Authority: provisional under inst/design/rfc_cycle.md, Briefs.
Mode: Type 1. Codex drafted the brief for the maintainer. The brief and
response await maintainer acceptance together.
Reviewer: Claude CLI (Opus 5.5), fresh read-only session, 2026-12-20.
Range: 072fef90..b425098d on release/v0.3.0 with verification 7cebab70.
Evidence: %TEMP%/ledgr-cut48-fb7b36fc/review on the verification host.
Verdict: PASS. One minor and one optional finding, neither blocking.
No NEEDS_TYPE_2.

## Review brief

Does the implementation and evidence satisfy accepted Cut 48 revision 2 for
LDG-3360? Are the inputs right, and how do you know independently? Review
only this workstream and its interactions. Apply AGENTS.md,
inst/design/rfc_cycle.md and the packet's review obligations, including the
seven shapes verbatim and the Type 2 referral rule.

Review 072fef90..b425098d on release/v0.3.0 at the repository root.
Verification recorded in 7cebab70. Read
inst/design/ledgr_v0_2_3_spec_packet/tickets.yml (Cut 48 near 9842,
workstreams near 11000, tickets at end) and the related sources, contracts
and tests. The evidence folder %TEMP%/ledgr-cut48-fb7b36fc/review has
candidate.diff, base files, probe scripts and logs. Inspect the evidence
directly. Ignore unrelated untracked work.

Read-only inspection only. No shell, edits, delegation, commit or push. Use
absolute paths. Return a single verdict with concise file:line evidence and
verification limits. For findings return the complete Markdown review with
severity and actionable reasons for me to record.

## Reviewer response

### Claim checked
Cut 48 decisions (1)-(2), revision 2: append a scalar integer
`insufficient_cash_count` to `ledgr_run_completion(bt)`. It counts logical
rows with stage execution, outcome no_fill and primary reason_code
insufficient_cash. It is 0L when nothing matches and NA_integer_ without
completion evidence. It appears in print(bt), summary(bt) and printed
completion, and stays out of run info, metrics and inventory.

### Implementation against the decision
- Primary-reason rule: R/availability-results.R:193-195 passes
  `reason_code = "insufficient_cash"` to `ledgr_diagnostic_decode`. The decoder
  filters the primary `reason_code` column of the logical relation
  (R/diagnostic-decoder.R:707-711, 747-749), so `trading_halted|insufficient_cash`
  in `reasons` cannot match. Clean holds are not generated because
  stage = execution makes `holds` FALSE (R/diagnostic-decoder.R:696-698, 754-755).
  The count is `nrow()`, an integer that gives 0L on no match.
- Missing evidence: NA_integer_ at R/availability-results.R:179-183. Validation
  failures still come from the unchanged decoder path. The corrupt-trace refusal
  is witnessed at test-result-reads-and-explanations.R:241-242.
- Field order: the 14 earlier fields come from the unchanged
  `ledgr_run_completion_info` plus the moved exposure code, and the count is
  appended last (R/availability-results.R:175-198).
- Isolation: run info, metrics (`ledgr_backtest_completion_info`,
  R/availability-results.R:137-141) and inventory (`_many`, :98-135) do not
  call `ledgr_completion_details`. The shared `ledgr_print_completion_info` is
  unchanged, and the count prints from a separate helper (:200-204).
- One count per public read: print(bt) at R/backtest-results.R:665/694;
  summary(bt) at :866/914, reused for the completion block at :954; printed
  completion at R/availability-results.R:219. All three run inside a
  validation scope (backtest-handle.R:251-269), so on file stores the second
  decode hits the validation cache (diagnostic-decoder.R:540-572).

### Are the inputs right? (independent check)
I derived the expected counts from the fixtures myself rather than from the
record:
- fee: 5x10+1 = 51 > 50, so 1 refusal; the final-bar decision is a
  final_pulse_no_execution, not cash.
- repeated: 60 > 50 for AAA, then BBB, at two executions = 4.
- mixed: AAA 40 fills, leaving 10; BBB 40 is refused twice = 2.
- stop: BBB 60 > 50 at bars 2 and 3, with AAA's horizon exhausting at bar 3 = 2.
- gap: 4x100 = 400 > 50 at the next open; day 2 rounds to 0 units = 1.
- hold: 0.
- halt: the primary reason is trading_halted, so 0.

The tests compare hand-written instrument-ID vectors with the public
diagnostics and the count, live and reopened. They do not use the decoder as
their own oracle (test-completion-and-valuation-disclosure.R:176-245,
test-strategy-outputs.R:924-929, test-execution-and-target-semantics.R:258-259).
The vignette's 884 = 10 x 88.4 and the refusals on January 9 and 10 match the
rendered fills (vignettes/execution-semantics.md:160-166, 194-196).

Base library identity: version 0.3.0 first appears at fb7752d1 (LDG-3359
evidence, tickets.yml:20971-20999), and R/ is unchanged through 072fef90.
That fits the base-arm failures (field NULL).

### Evidence inspected
- Base detection: base-topics.log:100-115 shows 108+3+1+2 = 114 cash
  assertions failing with zero errors (the other 7 failures belong to WS79).
- Candidate: topics.log:24-25 shows 1,152 passed. suite0.log and suite1.log
  (:81-82) show 9,008 passed in each debug mode. debug.log:1 shows 57 outputs
  over 12 workloads identical. lint.log:1 shows 0 findings. check.log:103 and
  linux-check.log:103 show Status OK.
- Unchanged answers: extended.R checks the old 14 fields, seven tables,
  positions, cash, metrics and explain for six cases, live against reopened
  and base against candidate (extended-base.log and extended-lib.log :30-42,
  ALL_OK). discovery.R covers run info and its print, comparison and the saved
  sweep.

### Seven shapes (inst/design/manual/optimization_coding_style.qmd:94-143), walked by the reviewer
1. One-row frame per element, bound at the end: none. One decoded tibble, one `nrow`.
2. Full-table subset inside a loop over ids: none. One run, SQL predicates only.
3. Per-element parsing or formatting where a vectorised call exists: none. Scalar `cat` only.
4. Per-row JSON on repetitive strings: none.
5. Work computed and discarded, or recomputed on every call: the filtered
   `SELECT *` returns every matching refusal row and its columns just to
   count them. The cost is bounded by the number of refusals, the query is
   vectorised, and the scope prescribed the existing reader, so this is
   acknowledged in reader_review and accepted. On `:memory:` stores or inside
   an explicit transaction the validation cache is off (pre-existing policy),
   so each of the three displays adds one cold validation there.
6. Quadratic validators: none added.
7. Scalar writes into an environment-held vector: none.

Timing on reopened handles was 0.44 s on base and 0.62 s on the candidate
(extended-*.log:30). These are single observations with no threshold.

### Findings

#### F1 (Minor, non-blocking; record before Cut 48 closes)
The cut's identity text names the Cut 43 runner as a completion consumer
(tickets.yml:9949-9951). `run.R:121` records every leaf of
`ledgr_run_completion(bt)` (run.R:74), and `check.R:29` diffs that record
against the frozen records. On b425098d the appended field should therefore
show up as a `completion` difference in every Cut 43 family. I worked this
out by reading the code and did not run it. The evidence used six fixtures
instead (extended.R). It neither ran check.R nor recorded this expected
difference. A later consumer, such as WS13 or freeze, could read a
50-family FAIL as a regression, or could update frozen records against
"no frozen record updates".
Action: add one line to LDG-3360 evidence or the Cut 48 record. Either run
`check.R --lib=<b425098d>` and record that the only differences are the
appended completion leaf (tight_cash.tsv is the only family with
insufficient_cash rows), or record that disposition as an expected,
unfrozen difference.

#### F2 (Optional, cosmetic)
In print(bt), the cash line keeps the two-space indent from the summary
layout inside the unindented `%-34s` headline block
(R/availability-results.R:202 called from R/backtest-results.R:694; seen at
examples.log:57-62). It is still labelled, so decision (2) is met.
Action, optional: give print(bt) the `%-34s` form.

### Verification limits
- Read-only review: no shell, no reruns, no planted faults. Log results and
  the base library's identity are taken from the saved files.
- No executed witness for the carried-window boundary clause. It holds by
  construction (a per-run_id row filter), and acceptance did not require it.
- print(bt) and summary(bt) in the unavailable state ("unavailable") are not
  exercised because no public handle without completion could be opened.
  print(co) shows the whole-block "not available" message instead of a count
  line, which satisfies "keep unavailable evidence explicit".
- Reviewed workstream 78 only. I checked WS79 only for shared-file conflicts
  and found none.

## Recorder's checks and proposed dispositions

**F1 addressed in the evidence.** On 2026-12-20, after the review, Codex
ran the following twice on Windows R 4.6.1 with debug on, using the
fb7752d1 and b425098d installs recorded under Cut 48 and separate fresh
scratch directories. The runner and records were unchanged.

```text
Rscript dev/bench/v0_2_3_cut43_diagnostic_records/check.R --lib=<install> --scratch=<new-directory>
```

The historical check exited 1 on **both** builds. The pre-cut build
reported 142 differences across eight families. The candidate reported
236. Removing only the 47 new row-count messages and the 47 corresponding
field/type/value messages from the candidate log left the same 142
messages in the same order. No frozen records were updated.

Comparing the two fresh manifests by family and table gave identical
entries for 902 of 949 tables across all 50 public families. For each of
the other 47, the candidate completion block in the family TSV matched
the previous block line for line followed by one integer field,
`insufficient_cash_count`. The value was 4 in `tight_cash` and 0 in the
other 46. The checks also matched the count to the three diagnostic
predicates wherever the record retained the diagnostic rows. Three
large diagnostic tables have digests only.

The review predicted a difference for every family. Three have no
completion table on either build. `fold_raises` records a strategy error.
Both `carried_lot` and `carried_lot_disposed` refuse an opening whose lot
totals disagree with positions. The other six families already differing
from the historical records were `continued_window_1`, `continued_window_2`,
`fill_heavy`, `fractional`, `sizing_mixed` and `tight_cash`. This comparison
isolates the Cut 48 change. It does not certify the historical baseline
for later releases. Local logs and records are in `frozen47.log`,
`frozen48.log`, `frozen47/` and `frozen48/` under the Cut 48 verification
directory.

**F2 left unchanged.** The count and direction to diagnostics use one
shared line across the three displays. A special alignment for one
display would add a formatting difference without changing the answer.
The maintainer can reconsider it during the editorial pass.
