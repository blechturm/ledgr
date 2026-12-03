# N4 response to review round 1 (R3)

Findings addressed to N4, and the integrator's decisions that touch N4.

- R3-1 fixed. The concrete-ID shadowing refusal (`ledgr_feature_map(px =
  close_feature)`) is restored in `test-context-feature-resolution.R`,
  LTB-0185 (rule contract-context-feature-resolution: no alias or concrete ID
  may shadow a reserved context field), with the class chain and message the
  pin recorded (`map_concrete_close`). LCL-0185's scope names it. Ledger row
  read-surface:180 is now `merged` into LTB-0185.
- R3-2 fixed for LCL-1720 (LCL-1929 is N6's). LTB-1720 keeps its required
  `skip_if_not_installed("TTR")`; a new fast block, LTB-1743, declares the
  same claim and checks, unconditionally, the four built-in catalogue rows and
  the four edited built-in claims (wrong width, edited ID, copied and forged
  functions) against the same recorded fixture. The claim is therefore never
  guarded only by skipped blocks. Open for the maintainer: the TTR catalogue
  rows and TTR hostile witnesses are certified only where TTR is installed
  (see "For the integrator").
- R3-3 fixed for LCL-0474 (LCL-0065 is N6's). Under decision 4 the grouping
  checks leave the heavy precompute block and are their own fast block again,
  LTB-0484, declaring LCL-0474 with its scope unchanged; the end state is
  `declared`, not `absorbed`. LCL-1726's scope no longer mentions grouping.
- R3-5 fixed for N4. 69 cases in `dev/test_cut/pin_refusals/features.R` were
  recorded on the installed pin and extracted to
  `tests/testthat/fixtures/features/refusals.csv` (`tools/pin-reference/features.R`,
  PROVENANCE.md there); the negative blocks now assert class chain and
  literal message with `ledgr_test_expect_refusal()`, including LTB-1703 (the
  cited `test-strategy-feature-maps.R:308`) and the precompute, sweep and run
  look-ahead refusals of LTB-0315. Every recorded refusal equals the
  current product. Exceptions, kept as class assertions: four refusals the pin
  accepted (class `none`: the direct look-ahead and pair-parity probes on a
  substrate, newer than the pin; their blocks keep the refusal fields), a
  missing registry name (its message lists the session's registry, which
  other tests change), and LTB-0191's refusals caught inside a running
  strategy (the same context-field messages are recorded in
  `test-fold-context.R`, "unknown and retired context names retain the pin's
  refusal classes and messages").
- R3-6 fixed for N4. `test-context-feature-path.R` now points to
  `test-scoring-boundary.R` (warmup feasibility of a payload, its scoring
  block) and `test-fold-preparation.R` ("precomputed features refuse after a
  direct capture changes"). Every file named in the seven headers exists; the
  generic "json topic files", "grid and promotion topic files" and "history
  topic files" pointers now name `test-context-inspection.R` (LTB-0186),
  `test-promotion-candidate-evidence.R`, `test-fold-preparation.R` and
  `test-history-api-cleanup.R`.
- Decision 2 applied. LTB-0549, LTB-0186, LTB-1701, LTB-1718, LTB-0093 and
  LTB-1717 are review blocks with the maintainer's comment. Under decision 4
  each keeps only its durable part; the cheap fast assertions moved out to a
  fast block under the claim they fit: LTB-1736 (LCL-0538), LTB-1737
  (LCL-0186), LTB-1738 (LCL-1701), LTB-1739 (LCL-1717), LTB-1740 (LCL-1718).
  The review blocks declare new claims for their durable part: LCL-1736
  (views in a run's strategy), LCL-1737 (a run resolves the same aliases),
  LCL-1738 (TTR bundle in precompute and sweep), LCL-1739 (R adapter in a
  run), LCL-1740 (CSV adapter in a run). LTB-0093 has no cheap part; LCL-0093
  is now review. The prescribed comment says the durable run came in by a
  merge; for LTB-0186 and LTB-0093 the run was the block's own.
- Decision 4 applied to every other fast check that had merged into a review
  or heavy target: LTB-0003 (the leaking series_fn, LCL-0003, unchanged claim
  restored), LTB-0484 (LCL-0474), LTB-1741 (a sweep validates a payload
  against the factory, on its original three-bar input) and LTB-1742 (TTR
  input mappings).
- Decision 5: the only `absorbed` ends left are LCL-0310 and LCL-0311 into
  LCL-0304, whose scope covers both and whose block LTB-0311 holds the cited
  assertions. LCL-0003 and LCL-0474 are `declared` again. No merged row has an
  empty assertion.
- Decision 7: LTB-0484 now declares contract-promotion-candidate-evidence
  (the stored sweep's candidate feature rows); the other anchors stand.
- Preview: rerun on all seven files for the faults of the changed blocks;
  clean at all three conditions, all nine faults detected
  (`dev/test_cut/ldg3298/preview/N4.csv`). Fast seconds 9.66 debug off and
  9.62 debug on on the shared host; every block passes both ways.
- Decision 8: run IDs and fact sources renamed (`lookahead-refusal`,
  `feature-parity`, `parity-refusal`, `source = "fixture"`); every review and
  heavy marker carries a one-line reason true for its block; no dead helper.

## For the integrator

- Helper and fixture names outside N4's files carry history words that N4's
  files call: `cut24_certification_witnesses()`, `cut24_certification_outcomes()`
  and `fixtures/cut24-certification-outcomes.csv` (helper-cut24-certification.R,
  dev/feature_parity/certification_outcomes.R), the `ws43_*` substrate helpers
  and their `snapshot_hash = "ws43"` (helper-indicator-history.R), and the
  `ws42_*` history fixture helpers (helper-history-fixtures.R).
- The retired-surface census in `test-context-frame-retirement.R` still
  expects 3 hits in `tests/testthat/test-indicator-tools.R`; those
  assertions are in `test-context-inspection.R` (LTB-1709).
- Maintainer disposition needed: LCL-1720's TTR catalogue rows and TTR
  hostile witnesses run only where TTR is installed (LTB-1720 skips); the
  isolated-CRAN lane covers the claim through LTB-1743 alone.

## Narrowing table

| Claim | Clause lost | Block | Reason |
| --- | --- | --- | --- |
| LCL-0112 | A concrete map is validated exactly once | LTB-0112 | The disposition drops the validation-call counter (no contract rule). |
| LCL-0538 | Each requested feature vector is read once; the prepared cutoff is reused; wide output avoids the long helper and a generic pivot | LTB-1736 | The disposition drops the counter, mocked parser and source bans (the contract makes no callback-cost promise for inspection). The in-run clause moved to LCL-1736, not lost. |
