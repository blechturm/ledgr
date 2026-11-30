# WS52 bundle E: fold finalisation and fold corporate actions

State after the review round 1 fix pass (`reviews/E-review-1.md`,
`reviews/E-response-1.md`).

## Files

| File | Blocks | Claims | Lines |
| --- | --- | --- | --- |
| `tests/testthat/test-fold-finalisation.R` | 16 (`LTB-0800` to `LTB-0814`, `LTB-0824`; 3 fast, 13 review) | `LCL-0800` to `LCL-0814`, `LCL-0824` | 627 |
| `tests/testthat/test-fold-corporate-actions.R` | 12 (`LTB-0815` to `LTB-0823`, `LTB-0825`, `LTB-0826`; 2 fast, 10 review) | `LCL-0815` to `LCL-0823`, `LCL-0825`, `LCL-0826` | 429 |
| `tools/pin-reference/finalisation.R`, `corporate-actions.R` | | | 55, 41 |
| `dev/test_cut/pin_refusals/finalisation.R`, `corporate-actions.R` (+ `.digest.csv`) | 8 and 7 refusal cases | | 86, 20 |
| `tests/testthat/fixtures/finalisation/` | 9 CSV files, 148,998 bytes, `PROVENANCE.md` | | |
| `tests/testthat/fixtures/corporate-actions/` | 8 CSV files in use, `PROVENANCE.md` (`compiled-refusal.csv` is stale, see Decisions) | | |
| `tests/testthat/helper-shared-fixtures.R` | one fixture appended (`witness_daily`) | | +10 |
| `tests/claims.yml` | 27 claims below "Converted claims" | | |
| `dev/test_cut/ws52/mapping/finalisation.csv`, `corporate-actions.csv` | 32 and 23 rows | | |
| `dev/test_cut/ws52/preview/finalisation.csv`, `corporate-actions.csv` | | | |

`tools/generate-claims-index.R` accepts the declarations (the regenerated
index was not kept; the integrator regenerates it).

Reference: every compared value is a pin record (`7f65733f`): the gate
records through the verified readers, and the refusals with no literal in
contracts.md or a gate record through the pin's recorded refusals
(`refusals.csv`, recorded by `dev/test_cut/pin_refusals/capture.R` on the
installed pin). No selected cell has an accepted difference. Each block
rebuilds its pin workload from the workload definition and compares ledger,
equity, completion, diagnostics (routine rows dropped on both sides), run
status and counters exactly.

Invariant: the shared checker (all rules) once on every pin-compared run
that returns a backtest, and the shared lookahead checker on each of those
runs (LTB-0824: 19 runs; LTB-0825: 17 runs), each scenario carrying its own
bars, facts and snapshot arguments. FAILED negative runs are exempt.

## Fast-lane time (installed build, fast blocks only)

| File | debug 0 | debug 1 |
| --- | --- | --- |
| finalisation | 2.20 s cold, 1.22 s warm | 2.22 s cold, 1.21 s warm |
| corporate-actions | 2.19 s cold, 1.16 s warm | 2.14 s cold, 1.20 s warm |

Block seconds; cold is a fresh process (package and DuckDB warm-up), warm a
second pass in the same process. Each fast lane is one pin run
(`s4_terminal_choices`, `s4_dividend_mixed`) plus module negatives: near
but above the 1 s aim, unchanged by this pass. Review profile (whole file,
measured while other bundles ran): finalisation 81 s (debug 0) and 89 s
(debug 1), of which the lookahead block 48-58 s; corporate actions 73 s and
82 s, lookahead 46-53 s. Every block passes in both debug modes.

## Fault preview (run-1 harness, these files alone, rerun after the fixes)

Clean runs pass in every condition used (d0/b8, d0/b65536, d1/b1, d1/b65536).

- Finalisation: 25 of 27 detected, as before. Owned missed faults
  `blocked_group_partial_disposal` (LTB-0801), `transition_groups_interleaved`
  (LTB-0805) and `zero_pulse_completion` (LTB-0811) detected;
  `lifetime_capture_population_dropped` not detected (Decisions 1). Not
  detected: `raw_notice_with_evidence` (still detected by the retained
  LTB-0205). The lookahead block LTB-0824 detects 13 faults.
- Corporate actions: 19 of 21, as before, including the owned
  `capture_lost_at_growth` (LTB-0815). Not detected:
  `clean_rule_ignores_marks` (old detectors LTB-0482, 0451, 0452, 0473
  retained) and `feat_value_perturbed` (LTB-0056 retained). LTB-0826 takes
  `post_omitted` and `targets_wrong_refusal` with LTB-0821.

## Retained blocks (old block stays)

Finalisation (25): LTB-0568 (no pin record of an empty-valued-prefix
INCOMPLETE run); LTB-0481, 0208, 0205, 0201 (walk-forward orchestration);
LTB-0199 (its weight-cap case); LTB-0163, 0164, 0168 (cases in no pin
workload); LTB-0169, 0175 (memory, reopen and restart agreement); LTB-0158,
0159 (policy construction and identity); LTB-0172, 0173, 0174, 0438, 0553
(result-reader output). From the review: LTB-0198 (pre-fold error and
interrupt), LTB-0207 (empty CREATED and RUNNING rows), LTB-0162 (expired
lifetime last_mark, stored policy identity), LTB-0170 (two lifetime terminals
on one pulse, default haircut), LTB-0166 (interrupt and restart during
overlapping freezes), LTB-0206 (sealed-date clamping), LTB-0167 (frozen
holding in the fold-supplied context). Each row names the new blocks that
carry the rest.

Corporate actions (22 of 23): the result-reader, module and lot-dust blocks
listed before, and LTB-0356 (corporate-action known-when-effective, from the
review). LTB-0472 is replaced by LTB-0823.

## Decisions I could not make within the brief

1. `lifetime_capture_population_dropped` has no witness on the current
   product: the pin's case `s4_life_capacity_p1` lowered both the handler's
   room and the loop's own fill limit; the current fold's limit is a local
   (`max_events`, R/fold-loop.R:86-88) with no seam, and a real run cannot
   reach it with lifetime events alone. Probe and detail in
   `reviews/E-response-1.md` (E13). A witness needs a product seam or a
   module-level test of `ledgr_facts_run_state()` with no pin oracle.
2. `tests/testthat/fixtures/corporate-actions/compiled-refusal.csv` is no
   longer selected (LTB-0822 reads fold-entry's one extraction); I did not
   delete it. LTB-0822 checks a subset of what fold-entry's block checks on
   the same record; the integrator may drop it.
3. Other bundles extract tables of my workloads again: fold-carrier selects
   ledger projections of `s3_stop_refuse`, `s4_terminal_refuse`,
   `s4_dividend_mixed` and `s4_cash_overflow`; availability selects
   `s3_stop_refuse` (bundle D drops its copy). Under decision 4 one of each
   pair reads the other's file.
4. The pin refusal digests are of the working files, which this checkout
   writes with CRLF (`core.autocrlf=true`). A checkout with other line
   endings fails the extractor's case-file digest check for every topic.
