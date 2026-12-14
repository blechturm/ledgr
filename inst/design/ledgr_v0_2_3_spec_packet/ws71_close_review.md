**Verdict: CHANGES_REQUIRED**

Type 1, against the brief's candidate `6a8df5ab`. No product defect or Type 2 concern found. Three entry-record/protocol findings remain. The review remains provisional for the maintainer to read with its brief.

1. **High — a required signed-zero residual family is missing.** `dev/bench/v0_2_3_cut43_diagnostic_records/README.md:380` searches for a negative-zero *hold*, then says the synthesis's signed-zero family has no member. Decision (10) and synthesis Section 5 require signed-zero **residuals**. These are reachable. On both supplied base and candidate libraries, `ws71_zero.R` uses declared-session prices `AAA = c(10, NA, 10)`, `CLOCK = c(1,1,1)`, stale valuation of three sessions, and a strategy that sets `AAA` to `-0`. The day-two physical decision has `mark_source = stale_close`, target bits `8000000000000000` and position bits `0000000000000000`. Both current-close decisions show positive zero. The existing opening-zero family does not witness this distinction; the comparison gut plants a sign change rather than producing this residual.

   Replace finding 5 with:

   > 5. **Signed-zero residual coverage is incomplete.** No negative-zero clean hold was reached. That does not discharge the signed-zero residual family: a raw target of negative zero on a stale-mark decision is retained as negative zero while its position is positive zero. Add and freeze this family from the pinned base build, compare its full and filtered reads and explanations on the candidate and after reopen, and record the late extraction for the maintainer's disposition. LDG-3340 acceptance item 1 remains open until this is done.

   Insert this family in `run.R`'s `families` list, then extract its records with the retained base library; preserve the existing records:

   ```r
   signed_zero_residual = function() run(ledgr::ledgr_experiment(
     env$availability_snapshot(list(AAA = c(10, NA, 10), CLOCK = c(1, 1, 1))),
     function(ctx, params) {
       x <- ctx$hold()
       x[["AAA"]] <- -0
       x
     }, opening = ledgr::ledgr_opening(100), cost_model = zero,
     valuation_policy = ledgr::ledgr_valuation_stale(3)), "signed-zero-residual"),
   ```

   Correct the README's opening completeness claim and LDG-3340's item-1 evidence accordingly. This is a missing witness, not a request to change zero handling.

2. **Medium — malformed sidecars can pass the gates.** `timing/gates.R:44,192-208` checks gate measures for finiteness but not positivity; it loads `validation_calls` without checking it. The shared checker does not inspect these sidecar measures. `ws71_probe.R` makes otherwise passing gate inputs report `CUT43_GATES_PASS` after setting candidate `validation_s`, `later_s` or validation peak to `-1`, separately. Zero validation calls with zero validation time also pass. Negative bytes/time and absent validation cannot establish decision (9).

   At line 44 replace the condition with:

   ```r
   if (length(v) != pairs_n || any(!is.finite(v)) || any(v <= 0))
     stop(sprintf("measure %s of cell %s is incomplete or invalid", measure, cell))
   ```

   After line 204 insert:

   ```r
   durable <- rows$cell %in% c(
     setdiff(run_cells, c("sweep_sharadar_short", "sweep_dense")), read_cells)
   calls <- rows$validation_calls[durable]
   stopifnot(all(is.finite(calls)), all(calls >= 1), all(calls == floor(calls)))
   for (m in c("validation_s", "validation_peak_in_bytes", "validation_peak_out_bytes")) {
     v <- rows[[m]][durable]
     stopifnot(all(is.finite(v)), all(v > 0))
   }
   for (m in c("first", "later_s")) {
     v <- rows[[m]][rows$cell %in% read_cells]
     stopifnot(all(is.finite(v)), all(v > 0))
   }
   ```

   Extend `--probe` to exercise these ingestion checks, including zero/missing calls with a positive validation time. Sweeps may legitimately have no diagnostic validation. The reproductions exercise the decision functions; a complete shared-harness record was not fabricated because its git verification is unavailable here.

3. **Medium — the claimed separate publication clocks are not supplied.** `dev/bench/timing/protocols/cut43-diagnostic-records-1/protocol.md:71-72` says the sampler reports summary, terminal build/write and decode separately. `timing/marks.R:43-54,77-89` only instruments the supplied namespace-function list and diagnostic queries. `steps_base.txt:1-10` names the whole fold and `ledgr_diagnostic_summary_from_store`; it names no terminal expansion/transfer or decoder endpoint. The former encloses execution and publication; the latter includes validation. No subtraction or local `loop_publish()` instrumentation supplies the promised separate clocks. A successful current sampler run therefore still cannot produce decision (9)'s publication record.

   Replace protocol lines 71-72 with:

   > Summary, terminal build and write, and decode are outside the validation clock. The current phase sampler reports whole named functions and diagnostic queries; it does not yet isolate these separate clocks. LDG-3340 acceptance item 6 remains incomplete until their endpoints and probes are frozen and demonstrated on the base build before the A/A window. Report summary exclusive of its nested validation, terminal build/write exclusive of summary and validation, and requested decode exclusive of validation, retaining the inclusive intervals needed to check those subtractions.

   Carry this limitation into LDG-3340's registration evidence; implement and demonstrate the sampler endpoints before recording its entry window.

Checked clean:

- `check.R` against the candidate, debug enabled before loading: **927 tables / 47 families equal**, both first read and `--reopen`. `gut.R`: all four changes detected with files and digests; unaltered controls equal. The canonical representation preserves double bits and row order. Existing scenarios cover the seven original families subject to the private-data limit below; the signed-zero addition is the missing case found here.
- The field map assigns unchanged row kinds to retained rows and derives all 22 clean-hold fields. Instrument decisions occupy a contiguous block; empty-ID disclosures remain outside it. Searches of `R/` and stored-table test users found no missing consumer/test file in the inventories.
- The boundary argument holds for current producers: configured opening nets; installed P1 disposition nets; post-fill book nets in P4; same-pulse P1 and strictly earlier P4 decision cutoffs. `terminal-outcomes.R:158` refuses duplicate disposition IDs; a successful disposition leaves no live lots, so the subsequent lifetime-held scan cannot dispose that instrument again. Fills have unique actionable instrument IDs. Opening postings share a timestamp; the explanation's timestamp-prefix lookup cannot split that coalesced boundary. README finding 7 is sound for these producers. Its unreachable demonstration is already referred to the maintainer; obtain a disposition before LDG-3343.
- The installed base reduction has the same sizing arithmetic/order as the candidate reducer. A separate SQL comparison, including NA/NaN quantities and missing/empty instrument IDs, was identical. Writer probes passed for a failed drain and retry, repeated drain, release, and a five-row block split across three chunks, with and without a codec. A failure during append unwinds the product fold transaction; product code does not resume a partly appended block.
- `ldg3341_witness.R` on base, candidate and supplied gutted candidate reproduced the advertised normal/no-pulse/stopped/exception results. The gutted version commits the planted losses; the candidate refuses before commit. Original strategy errors retain precedence after rollback and exception validation. Registration inserts a new run transactionally; restart clears derived evidence before initialization. Public execution reaches the fold only after that initialization, while terminal recovery bypasses it: no product route found to the handler-only accumulated exception-summary state.
- Installed namespace function/language differences were confined to the expected functions in the four named product files. The touched lines preserve existing writes. Seven shapes: (1) block-level column lists, one terminal bind; (2) no repeated full-table per-ID subset; (3) no per-element parsing; (4) no new JSON work; (5) trace read-back and empty validations removed, collector guarded by sink capability; (6) no pairwise validator; (7) scalar counters and block-list appends, existing typed chunk writes retained. No new execution path.
- The longest-validation-call clock is suitable provided all preparation stays inside that entry and it includes an uncached call; the first-read clock correctly includes run opening after snapshot verification. Half-margin A/A screening is a declared mechanical noise rule, not evidence that the host is quiet. These choices do not weaken the accepted limits or require a design change. Registered gate probes passed; finding 2 supplies missing validity probes.

The three persistence topic files passed with debug on and off: 453 expectations per mode, no failures, errors or skips. `tools/debug-comparison.R` returned `DEBUG_COMPARISON_IDENTICAL`: 12 workloads, 57 outputs. Scratch reproduction scripts are beside this report (`ws71_probe.R`, `ws71_zero.R`, `ws71_writer.R`, `ws71_functions.R`, `ws71_tests.R`); they use the supplied libraries and scratch storage under `reviews/ws71_tmp`.

Limits: git refused ownership, so no git configuration was changed and no commit-range diff or extraction chronology was independently verified; files and supplied installed builds were inspected directly. No E: store or file under `E:/ledgr-data` was opened. Private equality/boundary claims are limited to the README's aggregate counts, not independently verified. The all-family stored-table comparison was not rerun; public trace/summary equality was rerun. No timing window, package check, whole suite, full-history run or network access occurred.

LDG-3340's base A/A and entry measurements remain open, despite the accepted sequencing requiring them before this review. Their absence does not alter the functional observations above. Closure still depends on the corrected protocol/sampler, the reserved-host A/A screen and entry records, and maintainer acceptance of the sequencing deviation. Review those records and the remedies before WS72 starts; repeat the functional review only if they change product code or reveal an unequal/missing path. No performance gate has passed in this review.

---

**Installation note (Claude, 2026-12-14).** The report above is Codex's text,
unchanged. The brief was drafted by Claude at the maintainer's instruction
("tackle workstream 71 in one go after finishing spin up a clean context
codex session for code review. iterate until green."). The scratch scripts
it names (`ws71_probe.R`, `ws71_zero.R`, `ws71_writer.R`, `ws71_functions.R`,
`ws71_tests.R`) are on the maintainer's machine and not in the repository.
What was done with the findings:

1. Applied. The family `signed_zero_residual` is added to `run.R` as the
   report writes it and frozen from the pinned base build with
   `add_family.R`, which leaves the 47 earlier records untouched; README
   finding 5 is replaced with the report's text and its result. The
   extraction is late: it follows LDG-3341's product commit, from the base
   library installed before that commit. That is for the maintainer's
   disposition.
2. Applied. `timing/gates.R` refuses a non-positive gate measure and, before
   any gate is read, a slot that keeps a trace without a validation call or
   with a missing, zero or negative validation time or peak, and a read
   slot with a non-positive read clock. The check is a function so the
   probes reach it; nine probes are added.
3. Fixed instead of recorded as a limit. `timing/marks.R` now takes roles
   from its steps file and prints the summary exclusive of its nested
   validation, the terminal build and write exclusive of summary and
   validation, and (new read mode) the decode exclusive of validation, each
   beside its inclusive interval; `marks.R --probe` checks the arithmetic.
   Both modes were run on the base build and on the candidate on the small
   made-up store. The protocol text states the endpoints. The run on the
   registered input belongs to the entry measurements, which stay open.
