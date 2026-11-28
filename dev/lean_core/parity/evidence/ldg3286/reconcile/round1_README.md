# LDG-3286 correction round 1

The supplement's Type 1 review raised findings F1 to F12
(`C:/Users/maxth/ledgr-wt/supp-review-out/supplement_review.md`). This round
answers F1 to F3 and F5 to F12. The coordinator handles F4 (R081 and the
LR-18 refusal census).

Nothing in R/, tests/, `supplement.R` or `inventory.csv` changed. The
coordinator merges the two new files.

## Files

- `round1.csv` holds the changes to 25 existing rows. Its columns are
  reconcile.csv's, plus the new-row fields `asserts`, `before_block`,
  `after_block`, `replacement_detector`, `registered_witness` and
  `demonstration`. Those fields are filled only where a row changes them;
  an empty field means unchanged.
- `../new/new_rows_round1.csv` holds R229 and R230, with the columns of
  new_rows.csv.
- `probes/` holds this round's probes. Each ran on the installed pin library
  `C:/Users/maxth/ledgr-wt/pin-lib-7f65733f`, with the candidate lean core
  sourced by `lean_core_load()` where needed. No source tree was loaded.
  Each probe asserts its outcomes and exits non-zero on failure.

## By finding

| Finding | Rows | What changed |
| --- | --- | --- |
| F1 | new R229, R230 | Two CW-10 replacement witnesses, read_fast_path and state_view_fast, with expected outcomes written literally and their faults. `probes/R229_R230/cw10_probe.csv` shows the outcomes hold on the pin and the candidate, and that both faults are rejected. |
| F2 | R009, R018, R036, R077, R107, R108, R109, R140 | The context builder is `ledgr_pulse_context_build`. R009 and R140 use an S1 mock with an S2 `p2_decide` window (seed v3). The anchors of R018, R036 and R077 sit at the builder or at its call in P2. R107 to R109 have their witnesses at the builder. R109 is added for consistency. |
| F3 | R180 | `ledgr_cost_resolver_from_model(ledgr_cost_zero(), price_round_digits = 16L)`. `probes/R180/identity_probe.csv`: all five calls identical to the pin's. The default 8-digit resolver differs only on the 5e-9 call (negative control). |
| F5 | R132 | Seed v3 Section 6: entry, return kind and marks are recorded separately. Each declining invocation takes zero steps and each result-returning one exactly one. The discarded-step mutant has two instrumented anchors. The book and its capacities are unchanged. |
| F6 | R020, R025, R040, R087, R113, R162, R198; also R089 | Seed v3 text. R089 (seed v3 T6, the buffer window) is carried too, though F6 does not list it. |
| F7 | R199 | The `ledgr_plan_result` debug guard, with its malformed input. `probes/R199/guard_probe.csv` (candidate): debug on refuses with `ledgr_invalid_pulse_plan`, debug off returns the plan. The pass-through count is kept as extra evidence. CW-11 maps to this guard's debug branch. |
| F8 | R172 | One disposition, a,c: exact counts (2,2,2), the mutant (2,2,4), and a separate duplicate-row control (four handed rows). The caller-scan half is replaced by the R044/R196 ownership check. |
| F9 | R226 | Four CW-8 cases: `checkpoint_every` 10000 and NULL, at `ledgr_run` and at `ledgr_sweep`. Each checks the class and key, and a zero-call `ledgr_execute_fold` mock proves the fold was not entered. The key-presence mutation is registered. |
| F10 | R004, R005, R006 | A literal builder (`probes/R004/after_1.R`). `probes/R004/identity_probe.csv`: identical() to the pin on all four calls, and a negative control is caught. R006 keeps its release/drain gate. |
| F11 | R205 (probe) | `new/remaps/R205/identity_probe.R` now asserts every outcome, gives the risk fixture its strategy and resolver, and loads the installed pin. The rerun passes with the same `identity_probe.csv`; `identity_probe_fixtures.csv` now shows risk_fold ok. The negative control (`probes/R205_negative`, observed planes corrupted) exits 1. |
| F12 | R217 | `skip_if_not()` in production mode, as R218 does. The `asserts` field names the accepting control correctly. |

## Needs the maintainer

- R040's companion run and R087 b's companion fold, each with its stated
  reason.
- R162's added fl/nf premature-write control. It sits beside the
  publication-first control, not in its place.
- R172: retiring the caller-scan half and replacing it by the rebuilt
  ownership check.
- R229's oracle. Three of the four expected outcomes are base-R errors whose
  messages depend on the R version. The NA and "" inputs do not
  discriminate the narrowed guard; only the length-2 and numeric names do.
  The choice is to approve these literal oracles, or have the merged method
  refuse invalid names with a classed condition (a product change that
  needs its own authority).
- All seam rows bind only once seed v3 is accepted.
