# Workstream 74 close review, round 2

Date: 2026-12-18.
Mode: Type 1, focused verification of round 1's corrections and timing.
Reviewer: Codex (GPT-6), independent clean-context reviewer.
Reviewed commit: 95b8803ec0583c2681c9aad57dbd6f78650dbf53.
Brief: drafted by Claude, the implementing agent; it states that the
maintainer had not read it.

Verdict: **CHANGES_REQUIRED**.

F1, F2 and F4 are closed. Most of F3 is closed, but its fractional
diagnostic and inspection witnesses remain incomplete (R2-1). The timing
record passes; its ticket still says it is owed (R2-2). No new product
defect or Type 2 concern was established. This verdict does not close the
private replay or the subsequent final verification.

## Findings

### R2-1. F3 still lacks part of the promised diagnostic and inspection evidence

Severity: medium. Blocking: yes. Product defect: not established;
acceptance-evidence gap carried from F3.

Authority: `inst/design/contracts.md#contract-availability-targets`,
`inst/design/contracts.md#contract-context-feature-path`, and
`inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:18821` and
`inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:18861`.

Evidence:

- `tests/testthat/test-strategy-outputs.R:659` adds a durable fractional
  add witness. Its first-pulse assertions cover the underflow case well,
  and `tests/testthat/test-strategy-outputs.R:695` independently checks
  its rounded-to-zero count. It does not exercise fractional weighted
  diagnostic rows or independently check their summary coverage.
  The existing weighted durable-row and coverage expectations at
  `tests/testthat/test-strategy-outputs.R:472` use a whole-unit experiment.
  The fractional weighted context at
  `tests/testthat/test-strategy-outputs.R:628` checks only some fields;
  the unavailable/scaled context at
  `tests/testthat/test-execution-and-target-semantics.R:151` also checks
  only some fields. There is still no field-by-field fractional witness
  covering a weighted zero, a positive weight sizing to zero and an
  unavailable row, with the corresponding independent summary expectation.
- `tests/testthat/test-strategy-outputs.R:733` now compares inspection's
  instrument, requested, pre-floor, returned and reason fields with the
  committed run. It omits `price` and `position_before`.
  `tests/testthat/test-strategy-outputs.R:739` checks only the number of
  runs. That establishes no new run, but cannot detect writes to existing
  runs or to ledger, equity or diagnostic tables. The broader "writes
  nothing" comment at `tests/testthat/test-strategy-outputs.R:730` exceeds
  this observation. The existing inspection topic demonstrates how to
  observe several persistent tables at
  `tests/testthat/test-context-inspection.R:26`, but that case has no
  fractional declaration.

Correction: extend the existing fractional sizing topic with small,
independently expected weighted diagnostic rows and summary arithmetic for
the missing cases. Complete the held-add fields as well, rather than
relying on a partial row comparison. Extend the existing fractional
inspection case to compare all seven evidence fields and observe the
persistent tables before and after inspection, including their existing
contents. Reuse the existing cases and boundaries; no new observer or
execution path is needed. Record the resulting acceptance pointers in
LDG-3350's evidence. These are public synthetic checks and do not wait for
the private replay.

### R2-2. LDG-3352 still describes the completed timing record as pending

Severity: low. Blocking: no. Product defect: no; ticket-record inconsistency.

Evidence: `inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:18989` says
part (d) is owed, and
`inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:19005` says the paired
timing record waits for the maintainer's word. In contrast,
`dev/bench/v0_2_3_cut44_precision/README.md:950` and
`dev/bench/v0_2_3_cut44_precision/timing/record.csv:2` record both completed
windows, which this review independently validated.

Correction: replace the evidence's opening sentence with:

> Parts (a), (b), (c), (d) and (e) are installed or recorded; the final
> verification after LDG-3351 is owed. Part (d):
> dev/bench/v0_2_3_cut44_precision/README.md, "LDG-3352: the timing record
> (decision (15))", and timing/record.csv record the valid A/A and gate
> windows; all four whole-unit cells pass their frozen 1.03 bounds and the
> fractional cell is reported apart without a verdict.

Replace its final status sentence with:

> Status stays open: the private replay (LDG-3351) and the subsequent final
> verification remain owed.

## What is clean

1. **F1: closed.** All named recorded-policy routes now use exact member
   access and the shared present-null refusal: config validation
   (`R/config-validate.R:97`), run summary (`R/backtest-results.R:931`),
   runner (`R/backtest-runner.R:714`), candidate provenance and sweep
   metadata (`R/sweep.R:1036`), saved-sweep open
   (`R/sweep-persistence.R:740`), linked walk-forward reconstruction
   (`R/walk-forward-inspection.R:267`) and sweep print (`R/sweep.R:940`).
   No missing recorded-policy reader was found. The policy's own `$`
   accesses follow an exact three-member name check at
   `R/quantity-step.R:83`; they cannot partially match malformed member
   names. `R/quantity-step.R:109` distinguishes omitted from present null.
   The config/candidate witnesses and null-in-either/both saved JSON
   columns pass. Valid omission remains whole units without a new field.

2. **F2: closed.** `R/strategy-helpers.R:743` retains the original
   whole-unit predicate; its extension is restricted to fractional
   entries with a positive original add budget, zero holding and zero
   target. Held adds and zero budgets retain their reasons.
   `tests/testthat/test-strategy-outputs.R:683` checks the durable
   underflow reason and its evidence; line 695 checks the summary count.
   The held-add and zero-budget assertions pass. The replacement at
   `inst/design/contracts.md:1605` is round 1's requested wording, with
   Markdown code formatting, and the README agrees at
   `dev/bench/v0_2_3_cut44_precision/README.md:830`. No contrary help
   sentence was found.

3. **F3: substantial corrections verified, subject to R2-1.**
   `tests/testthat/test-execution-and-target-semantics.R:110` supplies
   hand-arithmetic witnesses for kept/reserved holdings, a leaver,
   off-grid held additions, weighted liquidation, unavailable exposure
   and scaling. Its terminal case at line 158 checks a 2.5-unit purchase,
   disposition of -2.5 and realized loss of 25.
   `tests/testthat/test-compiled-accounting.R:158` compares complete
   retained returns and closed trades with canonical R across fractional
   buys, adds, reductions, sales and re-entry. The lifecycle probe also
   compares retained worker evidence at
   `dev/bench/v0_2_3_cut44_precision/lifecycle_probe.R:107`, actually
   promotes an extracted walk-forward candidate at line 169, interrupts
   and recovers a same-format attempt at line 196, and follows a
   one-effective-step identity change through execution, saved reopen
   and promotion at lines 217 and 237. These checks pass and use
   hand arithmetic, canonical R, or an uninterrupted execution as the
   appropriate independent reference.

4. **F4: closed.** `R/strategy-helpers.R:697` computes `scaled_value`
   once, uses it for pre-floor evidence and indexes it for the fractional
   budget at line 704. Multiply-then-divide order is preserved. No new
   growing-collection loop or execution-mode branch was introduced.
   A fresh omitted-policy control is byte-equal to all three supplied
   corrected-build controls: 72,522 cells, including hashes and complete
   diagnostics, fills, ledger and equity. Its SHA256 is
   `603ac2e265c5fd502c84d065933e4d0241060afe4a43ec9c38ef71497354e4b4`,
   matching the frozen workstream 73 digest in
   `dev/bench/v0_2_3_cut44_precision/records/digests.csv:328`.

## Timing audit

The registered rule is at
`dev/bench/timing/protocols/cut44-precision-1/protocol.md:45` and its
implementation at `dev/bench/v0_2_3_cut44_precision/timing/gates.R:28`.
I ran the shared `timing_check()` on both raw attempts, with A/A mode for
the first, and separately recomputed medians, ratios and bounds directly
from every raw row. Both attempts are valid: 80 measured rows, eight
alternating fresh-process pairs per cell and 82 host snapshots per
window. No foreign R process appears in either raw rows or host snapshots;
power plan, affinity, process identity, saved inputs and work checks pass.
Each label contains only `attempt-1`; both are complete and no retry is
recorded. No timing job was started.

| Cell | A/A ratio | Frozen bound | Gate ratio | Verdict |
| --- | ---: | ---: | ---: | --- |
| run_rebalance_bars | 0.992910 | 1.030000 | 0.998562 | PASS |
| run_adjust_bars | 1.008901 | 1.030000 | 1.019310 | PASS |
| run_rebalance_sessions | 0.997357 | 1.030000 | 1.007267 | PASS |
| sweep_rebalance_bars | 1.004971 | 1.030000 | 0.995039 | PASS |
| run_rebalance_fractional | 1.002256 | none | 1.047821 | reported apart |

The four bounds reproduce `1 + max(0.03, 3 * abs(r_AA - 1))` exactly at
the registered CSV precision. The fractional cell has no cut verdict;
the shared checker's sentinel-bound PASS is not a fractional performance
claim. The values agree with
`dev/bench/v0_2_3_cut44_precision/timing/record.csv:2`.

Git confirms protocol registration commit `a524b541` at
2026-12-18 19:31:09 UTC, before A/A started at 20:15:28 UTC. Bounds were
added in `ebc2276e` at 20:29:15 UTC, after A/A finished at 20:28:47 UTC
and before the gate started at 20:30:35 UTC. The gate session names that
bounds commit as its harness commit. Its candidate is `eba9e92c`;
the reviewed commit has identical `R/` and `src/` trees. The bounds in
that earlier commit equal the reviewed bounds file. `gates.R probe`
also passes its above-bound, missing-ratio and foreign-process checks.

## Execution and limits

All ledgr execution used the two installed libraries named by the brief.
Debug was enabled before loading for topic tests and both probes.

- Corrected build: the six specified affected topic files, 814
  expectations, zero failures, errors or skips; this includes the frozen
  arithmetic table. `step_policy_probe.R`: 217 checks, zero failures.
  `lifecycle_probe.R`: 28 checks, zero failures, including Windows workers.
- Round 1 build: the identity and strategy-output topic files, 451
  expectations, exactly five failures and zero errors or skips. Three
  failures are present-null refusals; two are the underflow reason and
  summary count. This reproduces the claimed defect sensitivity.
- Fresh `control_cases.R` omitted-policy record, byte comparison against
  the supplied three spellings and the committed workstream 73 digest.
- Shared timing checker, independent raw timing arithmetic, commit-time
  and tree checks, and `gates.R probe` as detailed above.

New execution records are named `reviewer-r2-topics-on.csv`,
`reviewer-r2-old-build.csv`, `reviewer-r2-step-policy.csv`,
`reviewer-r2-lifecycle.csv` and `reviewer-r2-control-omitted.csv` in the
authorized shared scratch area; topic runners also wrote their count
companions there. Startup locale warnings did not produce test failures.

I did not run the whole suite, package build/check, a timing window,
Ubuntu execution, full oracle regeneration or the planted arithmetic
campaign. I did not repeat debug-off comparison or lint; their recorded
results remain implementer evidence. No private data was accessed. Only
this report was written in the reviewed worktree; no commit, push or
branch change was made.

The private daily-book replay (LDG-3351) still owes completion and equal
reread or its first classed failure, coverage and sizing/refusal counts,
the public-capability list and the stated coverage/capacity limitations.
Decision (16)'s full-production import-round price-change count also
remains private work before freeze. Final-candidate verification after
that replay remains with LDG-3352. R2-1 is not part of those deferrals.
