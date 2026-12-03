# LDG-3298: third correction round (integrator)

The maintainer chose on 2026-12-02 that the integrator fixes the re-review findings directly on the
integration branch, followed by a short confirmation pass by each reviewer. The re-reviews are in
`C:/Users/maxth/ledgr-wt/l98-out/review/R1-rereview.md` to `R6-rereview.md` (first reviews:
`R1-review.md` to `R6-review.md`). Every rule of `BRIEF.md`, `FIX_BRIEF_1.md` and `FIX_BRIEF_2.md`
binds; nothing below changes an oracle except where named, and no item adds a narrowing.

## Maintainer decisions (2026-12-02)

- D1. LTB-0945 and LTB-0331 return to the fast profile (they moved for time only).
- D2. The TTR-only detectors move to review: LTB-1937 with LCL-1937, and the TTR witness rows of
  LCL-1720 (LTB-1720). LCL-1720 keeps its package-free fast detector LTB-1743; where a claim's
  detectors then span two profiles, the TTR part takes its own review claim (scope split, nothing lost).
- D3. Routed to the product cleanup cut, no test change here: `ledgr_strategy_preflight()` loading
  the tools namespace on its first call (LTB-1928's fresh-process failure; it passes in suite order);
  the collapse-settings wrapper with no production caller and no contract clause (LTB-1527/LCL-1527;
  the cleanup cut deletes the wrapper with its test).

## Majors

1. R1-N1. `test-fold-accounting.R` LTB-1078 moved to review, but LCL-1078 promises all five
   projected bar fields and LTB-0572 misses a wrong volume. Put the projected-field assertions back
   in a fast block (decision 4); only the probed durable run may stay in review.
2. R2-N1. `test-fold-finalisation.R` LTB-0158 (review by maintainer decision) carries LTB-0032's
   cash-policy identity and hash assertions and LTB-0159's constructor and refusal assertions.
   Split them into fast block(s) under their claims; fix F5 ledger rows 97 and 104.
3. R6 N1-N1. `test-snapshot-identity.R` `rule4_test_snapshot` was switched to an in-memory store,
   which changes the setup of the review rule-4 corpus LTB-0249. Restore the file-backed store for
   LTB-0249; give LTB-1448 its own in-memory helper.

## Minors

R1-N2 the user-S3-method RNG witness (old `test-rng-isolation.R:726`) back as a fast block.
R2-N2 `ledger/integrator.csv` LCL-0043, 0051, 0044, 0058: record narrowed ends with the acceptance
note, and remove the post-DISPOSITION clauses the integrator added to LCL-0169 and LCL-0278 scopes.
R2-N3 F5 ledger LCL-0531 row points to LTB-1531/LCL-1531. R3-5 the missing-registry-name refusal
(`test-context-indicator-computation.R`) asserts the recorded literal with the registry state
isolated. R3-N1 N6 ledger rows 64 and 68. R4: unify `strict_history_*`/`strict_feature_values`
with `indicator_*` and `ledgr_sweep_test_bars` with `ledgr_test_sweep_bars`; F3 ledger LCL-0325
cell; rename `context_context_has_data_frame`; LTB-0305 and LTB-0288 review markers (a cheap block
returns to fast); LTB-0531/LCL-0521 anchor straddle (declare the decision-and-fill anchor where it
belongs, or record why not); `context_config` in `test-current-records.R` builds the config through
the run path instead of copying `ledgr_run`'s arguments (LTB-0287, LTB-1106). R5: F4-N1 drop
LTB-0034's restored `exists()` and source grep (retired by the disposition); F4-N2 name the metric
calendar block's IDs after its topic; F4-N3 acceptance notes on F4's narrowed rows; F4-N4 rename
the `ledgr.v201.*` option keys only if the frozen availability references still pass unchanged,
otherwise record why they stay; N5-N1 LTB-1807/1808 cheap blocks return to fast (or a true reason).
R6: the four duplicate helpers between `test-snapshot-identity.R` and
`test-snapshot-point-in-time-facts.R`; N1 ledger LCL-0234 ends `absorbed>LCL-0262`; `at8_*` IDs in
`test-snapshot-open-and-trust.R`; N3's release-coverage cheap checks (old
`test-release-coverage-branches.R:26/67/79`) back as a fast block; N3 ledger LCL-0134 and LCL-0474
end `kept`; `integrator.csv` LCL-0547 row matches N3's ledger.

New claim or block IDs for this round: LCL-2000 to 2049 and LTB-2000 to 2049.
