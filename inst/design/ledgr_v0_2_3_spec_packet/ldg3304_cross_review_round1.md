# LDG-3304 cross-review, round 1

Bundle: "Topics: the rest of execution, and sweep promotion" (Codex), worktree
`cut30-ldg3304`, range 501a9cac..7a8e2354 (mined lists 77b970ef, tests 7a8e2354).
Reviewer: Claude, fresh context, Type 1.

## Verdict: CHANGES_REQUIRED

Most of the bundle is sound. Two identity counterexamples pass the suite, one
contract bullet group has no owner, and a few mined entries are neither tested
nor rejected. Every patch below was applied to a scratch copy and passes on
the frozen product with debug 0 and 1 (4 files, 24 tests, 209 expectations,
0 failed). Patches 1 and 2 were also run against the planted faults, and both
faults were caught.

The known scoring_range failure (test-scoring-and-feature-start.R:24) is not
reported again. The rest of that test still asserts what it should, and I
accept it as-is: testthat keeps going after the failed expectation. The
promotion from the reopened candidate (1000, 1000, 1010) and the undated
window sweep (1010) separate "scores from the opening date" from "scores from
data start", which would give 1040.

## Findings

1. **test-execution-and-feature-identity.R:96, candidate_key binds only 4 of its inputs.**
   The test changes only seed, fold, window and cost. Probe A replaced params,
   feature params, strategy, feature set, alias, metric-context and risk hashes
   with constants inside `ledgr_walk_forward_candidate_payload` (via
   `assignInNamespace` in a helper). The file still passes: 6 tests, 41
   expectations, 0 failed. Fix, replacing line 96:
   ```r
     changes <- c(lapply(names(fields), function(field) stats::setNames(list("changed"), field)),
       list(list(master_seed = 20L), list(fold_seq = 2L), list(window = "test")))
     for (change in changes) {
   ```

2. **Same test, lines 104-109: session_id never changes the master seed or the opening-state policy.**
   The contract lists both. Probe B pinned `master_seed = NULL` and
   `opening_state_policy = "carry_test_state"` inside
   `ledgr_walk_forward_session_payload`. The identity and walk-forward files
   still pass (15 tests, 0 failed). Fix: insert after the closing `}` of the
   field loop at line 109:
   ```r
     for (change in list(list(master_seed = 20L), list(opening_state_policy = "flat_test_state"))) {
       expect_false(identical(do.call(ledgr:::ledgr_walk_forward_session_id, utils::modifyList(session, change)), id))
     }
   ```

3. **contract-execution-event-staging bullets 1-3 have no owner.**
   These bullets are the one write path, the exactly-once batched transfer and
   the fill-event limit `ledgr_event_buffer_capacity_exceeded` with the
   memory-sink room (LR-19).
   - This bundle's evidence says "LDG-3303 owns fold publication
     buffers/capacity".
   - LDG-3303's evidence (cut30-ldg3303) routes LCL-0136, LCL-0510, LTB-0025
     and the handler growth/unique-sequence blocks to LDG-3304.
   - Neither worktree has a capacity test.

   This bundle also moved the recorded capacity witness
   (`fixtures/risk/retaining-*.csv`, old test-fold-risk.R:84, LCL-0853, rule
   contract-execution-event-staging), but no test reads it and the mined list
   does not mention it.

   Fix: add the witness, below, to test-event-staging-and-parallel-sweeps.R.
   For the write-path and batch bullets, either test them or name them in the
   evidence with a reason. The coordinator should settle the owner with
   LDG-3303, so the evidence stops naming an owner that disclaims them.
   ```r
   test_that("a memory sink refuses captured rows beyond its entry-relative room", {
     entry <- fixture_table("risk", "retaining-entry.csv", integer = "events", time = "ts_utc")
     recorded <- fixture_table("risk", "retaining-refusal.csv")
     prefix <- data.frame(event_seq = entry$events, ts_utc = entry$ts_utc)
     handler <- list(events = function() prefix, init_buffers = function(...) NULL, append_event_rows = function(...) NULL)
     execution <- list(run_id = "room", pulses_posix = prefix$ts_utc + 86400 * 0:2, event_seq_start = 2L,
       availability_provider = list(identity = function() list(declared_families = "lifetime")))
     # One entry event and three pulses on one instrument leave room for three rows.
     state <- ledgr:::ledgr_facts_run_state(execution, handler, "AAA", FALSE, 3L)
     expect_no_error(ledgr:::ledgr_facts_capacity(state, 0L, 3L))
     state <- ledgr:::ledgr_facts_run_state(execution, handler, "AAA", FALSE, 3L)
     e <- expect_error(ledgr:::ledgr_facts_capacity(state, 0L, 4L), class = recorded$error_class)
     expect_identical(conditionMessage(e), recorded$error_msg)
     expect_identical(handler$events(), prefix)
   })
   ```

4. **The moved risk fixture is mostly unused, and one old reference block was dropped silently.**
   Six of the seven moved files have no reader: risk-decisions.csv,
   refusals.csv and the three retaining-*.csv files (the last three are used
   once finding 3 lands). Twelve of the 13 risk-cases.csv rows are unread.
   Old test-fold-risk.R:76 (LCL-0852, the fold's pre-/post-risk decision rows
   against risk-decisions.csv) is neither kept nor rejected in the mined list.

   Fix:
   - Test LCL-0852 or reject it with a reason.
   - Either name the bundle that reads refusals.csv, or record why it stays
     unread.
   - Correct two stale lines in PROVENANCE.md: "Selection:
     tools/pin-reference/risk.R" and "test-fold-risk.R asserts the contracted
     class".

5. **test-walk-forward-fold-lifecycle.R:50 and :72-73, the last window's terminal rule is never checked.**
   The comment there is also wrong. On Jan 9 the strategy targets 2 while it
   already holds 2, so neither window records `final_pulse_no_execution`
   (checked by running it), and "no fill in the last window" would hold
   anyway. Fix:
   - Line 50 becomes
     `c(AAA = if (ctx$ts_utc >= "2020-01-09") 3 else if (ctx$ts_utc >= "2020-01-06") 2 else 1)`
   - Lines 72-73 become:
   ```r
     # The last window's final target change (to 3) is recorded, not filled.
     expect_true("final_pulse_no_execution" %in% ledgr::ledgr_results(second, "diagnostics")$reason_code)
     expect_identical(nrow(ledgr::ledgr_results(second, "fills")), 0L)
   ```
   All other expectations in the test are unchanged and pass.

6. **Mined entries that are neither tested nor rejected.**
   - (a) Promotion: "failed execution writes no context". Fix: append to the
     "a changed opening warns ..." test, before its closing `})`:
     ```r
       failing <- ledgr::ledgr_experiment(snapshot, function(ctx, params) stop("run failed after selection"),
         opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
       expect_error(suppressWarnings(ledgr::ledgr_promote(failing, candidate, run_id = "failed-promotion")),
         "run failed after selection")
       expect_identical(DBI::dbGetQuery(ledgr:::get_connection(snapshot),
         "SELECT run_id FROM run_promotion_context")$run_id, "changed-opening")
     ```
   - (b) Carry "touching instants": no second window starts at the first
     window's end instant. Fix, line 24:
     `for (start in c("2020-01-08", "2020-01-06T16:00:00Z", "2020-01-05", "2020-01-03")) {`
     This refuses as overlapping, as the contract's "strictly after" requires.
   - (c) Carry refusal "before ... store write": only `runs` is checked. Fix:
     after line 35, add
     `expect_equal(DBI::dbGetQuery(ledgr:::get_connection(snapshot), "SELECT COUNT(*) AS n FROM walk_forward_sessions")$n, 0, tolerance = 0)`
   - (d) "an equal execution_start_utc is accepted" (LCL-0194). Fix: in
     test-scoring-and-feature-start.R after line 70, add
     `expect_s3_class(ledgr:::ledgr_experiment_window(exp, "2020-01-01", "2020-01-03", execution_start_utc = "2020-01-01"), "ledgr_experiment_window")`
     (checked to work).
   - (e) Each of these needs a test or a rejection with a reason in the
     evidence:
     - Test-run restart with a changed configuration refuses with
       `ledgr_run_hash_mismatch`.
     - A previous-selection fold leaves the stored train score row unchanged.
     - Walk-forward locators are kept out of config_hash, candidate_key and
       session_id ("excludes store locators").

7. **Evidence correction.** The statement "Each file covers the corresponding
   assigned heading/rule group" is not true for event staging (finding 3), and
   the LDG-3303 ownership claim needs the same correction.

## Accepted as-is

- Probe C: a cost plan without argument values is caught, though only
  incidentally, through candidate extraction. Hash equal to digest(plan) plus
  the stored plan protects cost identity.
- Probe D: forcing a DONE test run to be re-executed changes nothing that can
  be observed. The ordinary run path also reuses DONE run IDs, and telemetry
  stays identical, so it is not a counterexample.
- Mocks:
  - The DBI dbAppendTable and dbExecute mocks are at a dependency boundary and
    only make the call fail.
  - The `ledgr_compute_metrics` and `close.ledgr_backtest` mocks are internal
    ledgr functions rather than dependency boundaries. They only provoke the
    failure and supply no asserted value, so I accept them; the evidence
    should call them internal.
  - The interrupt test uses an existing product option and injected
    submit/value functions.
- The scoring_range test body, discussed above.
- The selection-print count line (`4 candidates attempted: ...`): counts in
  prints are contracted.
- `params_json` text: durable canonical JSON.
- The risk max_weight_bits adversary is read and parsed explicitly, with an
  exact comparison.
- No copied archived bodies: I spot-checked the session-row, interrupt,
  worker-setup and risk-adversary blocks against dev/old-tests.
- Nothing runs outside `test_that()`. Helper growth (`session_snapshot()`) only
  builds data.

Minor notes, no change required:
- identity:34 reverses a NULL alias order, which has no effect; alias order is
  tested properly at :84-87.
- The parallel test claims pulse-seed execution, but its strategy never reads
  `ctx$pulse_seed`.
- The interrupt-cleanup test has only one completed handle.
- The `others` list in the identity test leaks its first snapshot if the
  second construction fails.

## Elapsed time per file

Debug 0, each file in its own `test_dir` call. The machine was shared with
other bundles, so times are inflated.

| File | Tests | Time |
| --- | --- | --- |
| walk-forward-fold-lifecycle | 9 | 24.4 s |
| execution-and-feature-identity | 6 | 9.0 s |
| scoring-and-feature-start | 4 | 8.6 s |
| promotion-commit-and-audit | 3 | 5.1 s |
| candidate-evidence | 5 | 4.8 s |
| strategy-preflight | 2 | 4.2 s |
| target-risk-transformation | 6 | 4.2 s |
| event-staging-and-parallel-sweeps | 5 | 3.1 s |
| cost-model-identity-and-arithmetic | 2 | 2.1 s |
| selection-status-and-eligibility | 1 | 1.9 s |

All ten files together:
- Debug 0: 43 tests, 392 expectations, 1 failed (the known :24), 0 errors,
  0 skips, 61.4 s.
- Debug 1: the same counts, 63.6 s.

## What I checked

- Brief inputs: tests/README.md, the LDG-3304 ticket and evidence, LDG-3303's
  acceptance list and its routing evidence, and contracts.md sections
  398-955.
- All ten test files and the helper diff.
- The mined list (77b970ef) is committed before the tests (7a8e2354).
- Line and test counts: 1098 lines and 43 tests, true; helper 29 to 45 lines,
  true.
- The fixture move is a pure rename, apart from the PROVENANCE path lines.
- Archived titles in test-execution-event-staging.R, test-promotion-*.R,
  test-execution-cost-model.R, test-execution-identity.R and
  test-fold-risk.R.
- Probes A-D by `assignInNamespace` in scratch copies.
- Every patch validated with debug 0 and 1.

Scratch directory: `scratchpad/review-ldg3304/` (probes pA-pD.R, probe.R,
patched/).
