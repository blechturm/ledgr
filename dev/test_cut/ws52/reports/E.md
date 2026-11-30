# WS52 bundle E: fold finalisation and fold corporate actions

## Files

| File | Blocks | Claims | Lines |
| --- | --- | --- | --- |
| `tests/testthat/test-fold-finalisation.R` | 15 (`LTB-0800` to `LTB-0814`; 3 fast, 12 review) | `LCL-0800` to `LCL-0814` | 561 |
| `tests/testthat/test-fold-corporate-actions.R` | 9 (`LTB-0815` to `LTB-0823`; 2 fast, 7 review) | `LCL-0815` to `LCL-0823` | 388 |
| `tools/pin-reference/finalisation.R`, `corporate-actions.R` | | | 50, 39 |
| `tests/testthat/fixtures/finalisation/` | 8 CSV files, 147,605 bytes, `PROVENANCE.md` | | |
| `tests/testthat/fixtures/corporate-actions/` | 8 CSV files, 59,333 bytes, `PROVENANCE.md` | | |
| `tests/testthat/helper-shared-fixtures.R` | one fixture appended (`witness_daily`, the pin's 14-day witness snapshot) | | +10 |
| `tests/claims.yml` | 24 new claims below "Converted claims" | | +168 |
| `dev/test_cut/ws52/mapping/finalisation.csv`, `corporate-actions.csv` | 32 and 23 rows | | |
| `dev/test_cut/ws52/preview/finalisation.csv`, `corporate-actions.csv` | | | |

`tests/claims-index.md` was regenerated locally to check the declarations;
the integrator regenerates it after merging.

Every reference value is a pin gate record (`7f65733f`), selected through
the verified readers; no selected cell has an accepted difference (only the
unselected `runs`/`run_telemetry` columns do). Each block rebuilds its pin
workload in the block from the workload definition and compares ledger,
equity, completion, diagnostics (routine rows dropped on both sides), run
status and counters exactly; the invariant layer is the shared checker's
fee and cash rules on every reference run that returns a backtest.

## Fast-lane time (file alone, installed build)

| File | debug 0 | debug 1 |
| --- | --- | --- |
| finalisation | 2.17 s cold, 1.20 s warm | 2.29 s cold, 1.22 s warm |
| corporate-actions | 2.17 s cold, 1.16 s warm | 2.17 s cold, 1.28 s warm |

Cold is the file alone in a fresh process (it carries package and DuckDB
warm-up); warm is a second pass in the same process. Each file's fast lane
is one pin run (`s4_terminal_choices`, `s4_dividend_mixed`) plus cheap
module negatives, so it is near but above the 1 s aim. Review profile: about
26 s (finalisation) and 20 s (corporate actions), all blocks passing in both
debug modes.

## Fault preview (run-1 harness, these files alone)

Clean runs pass in every execution condition used (d0/b8, d0/b65536,
d1/b1, d1/b65536).

- Finalisation: 25 of 27 detected. Missed faults owned:
  `blocked_group_partial_disposal` (LTB-0801), `transition_groups_interleaved`
  (LTB-0805), `zero_pulse_completion` (LTB-0811) detected;
  `lifetime_capture_population_dropped` not detected. Also detected, though
  owned by bundle C: `terminal_stop_counts_pulse`,
  `valuation_stop_counts_pulse`. Not detected: `raw_notice_with_evidence`
  (still detected by the retained `LTB-0205`).
- Corporate actions: 19 of 21 detected, including the owned missed fault
  `capture_lost_at_growth` (LTB-0815). Not detected:
  `clean_rule_ignores_marks` (its old detectors LTB-0482, 0451, 0452, 0473
  are all retained) and `feat_value_perturbed` (old detector LTB-0056,
  retained).

The full preview ran before two final edits: each block's `faults =`
declaration (inert at run time) and LTB-0811's capture of a failing fold as
the pin records one (so `zero_pulse_completion` fails by assertion, not by
error); that block's clean and fault cases were rerun after the edit.

## Retained blocks (old block stays)

Finalisation (18): LTB-0568 (no pin record of an empty-valued-prefix
INCOMPLETE run); LTB-0481, LTB-0208, LTB-0205, LTB-0201 (walk-forward
orchestration, not rebuilt); LTB-0199 (misclassed: sizing helper); LTB-0163,
LTB-0164, LTB-0168 (their remaining cases, such as a loss default on a
scheduled row, an unlabeled terminal while frozen, a never-marked holding,
exact-label choices while frozen, are in no pin workload); LTB-0169, LTB-0175
(memory, reopen and restart agreement); LTB-0158, LTB-0159 (policy
construction and identity); LTB-0172, LTB-0173, LTB-0174, LTB-0438, LTB-0553
(result-reader output with no pin record).

Corporate actions (21 of 23): every corporate-action claim whose scope
includes a summary, composition report, fidelity or print rule (LTB-0482,
0036, 0052, 0068, 0053, 0451, 0473, 0034, 0453, 0500), module rules with no
pin record (LTB-0035 duplicate source fact, 0217/0220 carry_out plan and
report binding, 0050 schema CHECK and subtype, 0051 explicit expired
last_mark, 0452 refused fact under strict, 0471 two pending rows through the
plan), the kept lookahead witness LTB-0056, and LTB-0497/0498/0499 (lot dust
and metric calendars, outside this topic). Each mapping row names which new
block carries the fold half.

Merged into owners outside this bundle: LTB-0206 (test-availability-workflow.R:235),
LTB-0167 (LTB-0097), LTB-0356 (LTB-0284).

## Decisions I could not make within the brief

1. The shared helper builds bars-only fixture snapshots, so no
   facts-bearing pin workload (all of both topics) can be a cached reference
   scenario. Each block builds its own snapshot and run, and the invariant
   checks run inside each reference block instead of in a separate invariant
   block. A helper that accepts facts would allow sharing and separate
   invariant blocks.
2. The shared checker's lot rules (`lots_close`, `lots_position`) report
   violations on any run with opening positions or dispositions (they move
   positions without fill legs), so these files apply only `fee_cash`,
   `fee_legs` and `cash`.
3. `lifetime_capture_population_dropped` changes only the retaining
   handler's capacity accounting; a public run cannot exhaust that capacity
   with lifetime events alone, and the pin case (`s4_life_capacity_p1`)
   forces capacity 2 by rebinding the fold envelope. I did not reproduce that
   rebinding in a test.
4. The corporate-action topic is mostly result-reader rules; 21 of its 23
   old blocks stay retained under the preservation rule. Whether those
   readers get their own rebuild is the maintainer's call.
5. Negative messages for the equity-prefix merge, the completion-row refusal
   and the carried-opening refusal come from the pin's own source
   (`7f65733f:R/run-finalize.R`, `R/backtest-config.R`); contracts.md names
   only their classes.
6. Re-sourcing `helper-shared-fixtures.R` in one process (running a file twice)
   fails to republish a master (`Fixture witness_daily could not be
   published closed`): the second helper state finds the first master at the
   same path. Not reached by a normal suite run; it affects any fixture.
