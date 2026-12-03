# LDG-3299 records: Cut 29's close

The final record of Cut 29: budgets (decision 11), timings (decision 10),
the maintainer's close decisions, the test changes made to get CI green, and
the verification. Commits named below are on `cut29-tests`.

## Maintainer decisions at the close (2026-12-02 and 2026-12-03)

- **No time gates.** No time bound was reset and none blocks. The measured
  times below are recorded as facts. This replaces the ticket's "reset the
  ordinary bound to the measured median plus 8.871 s" and the evaluation of
  the isolated-CRAN result under its 105 s gate: both are recorded, neither
  gates. The CRAN check time is checked before a CRAN submission.
- **The test-lanes synthesis is withdrawn**; its M1 (the local headroom,
  first set to 5 s on 2026-12-02) lapses with it. Its successor is the RFC
  seed `inst/design/rfc/rfc_test_suite_plain_v0_2_x_seed.md`.
- **The suite is still bloated; the real debloat is a later cut.** The
  maintainer closes Cut 29 knowing the suite stays above its `R/` budget
  (below) and moves the debloat to the second test cut (macro plan revision
  20).
- **TTR blocks to review** (2026-12-02): LTB-0600 and LTB-0604 (claims
  LCL-0600, LCL-0604) moved to the review profile (commit 62aa8eb9), applying
  the earlier decision that TTR-only detectors run in review. The isolated
  CRAN mode failed with "Claim LCL-0600 is guarded only by skipped blocks"
  before the move.
- **PIT regeneration block** (2026-12-03): the md5 comparison of the
  regenerated `.rda` was deleted (commit d9dab692). An `.rda` records the R
  version that wrote it, so the md5 matched only on that R version; content
  identity is asserted in the same block.

## Budgets (decision 11)

Counted by `dev/test_cut/budgets.R` (physical lines; maintained test source
wherever it lives; fixture bytes and the generated index apart).
`counts_close.csv`, `inventory_close.csv` and `helpers_close.csv` are the
output on the final tree; the baseline is
`dev/test_cut/evidence/ldg3294/counts_corrected.csv`.

| Measure | Baseline | Close |
| --- | --- | --- |
| Test files with blocks | 236 | 84 |
| Blocks | 1,369 | 821 |
| Executed expectations (complete suite) | 24,699 | 20,544 |
| Test R lines (`tests/**/*.R`) | 92,357 | 60,717 |
| Maintained test source (with metadata, runners, pin extractor, refusal cases) | 98,037 | 72,365 |
| `R/` | 66,661 | 66,290 |
| Fixture bytes | 400,307 | 1,164,929 |
| Rebuilt fold layer (blocks, helpers, checker share) | 39,004 | 27,119 |

- The complete maintained suite is smaller than its baseline (72,365 against
  98,037). It is **6,075 lines above the `R/` budget**: a recorded overrun,
  accepted by the maintainer as above, routed to the second test cut.
- The rebuilt fold layer is smaller than its scoped baseline (27,119 against
  39,004).
- Fixture bytes grew because reference values are now recorded from the pin
  instead of computed in tests.
- The formatting-lint fixes (below) added 425 lines; the counts are after
  them.

## Timings (decision 10)

### Hosted (GitHub ubuntu-latest, R 4.6.2, testthat 3.3.2)

Run 46898688244 on commit 6c0d3dae, three fresh-process records each, 368
blocks, none failed (`hosted_46898688244/`, with censuses and gate records).
The commits after 6c0d3dae change test harness code only, not membership.

| Lane | Run 1 | Run 2 | Run 3 | Median | Former bound |
| --- | --- | --- | --- | --- | --- |
| Ordinary fast | 135.41 s | 135.21 s | 136.51 s | 135.41 s | 112 s |
| Isolated CRAN | 137.96 s | 133.95 s | 141.85 s | 137.96 s | 105 s |

Before Cut 29 (run 46304015597 on `release/v0.2.3`, 647 blocks,
`hosted_before_46304015597/`): ordinary fast median 614.87 s.

### Local reference host (installed package, High performance, P-cores, debug off)

`local_times_close.csv`, censuses `local_fast{1,2,3}_census.csv`,
`local_full_blocks.csv`; before: `dev/test_cut/evidence/ldg3294/local_times.csv`.

| Measure | Before | Close |
| --- | --- | --- |
| Ordinary fast | 278.75 s, 647 blocks | 93.45 / 91.82 / 90.69 s, median 91.82 s, 368 blocks |
| Complete suite | 1,559.42 s, 1,369 blocks | 1,391.68 s, 821 blocks |

Most of the fast lane's gain is relocation to review; the complete suite is
11 % faster.

## Detections made only by the review profile

Run 2 detected 123 of 123 product faults. Five are now detected only by
review blocks: `capture_lost_at_growth`, `entitlement_bound_after_fills`,
`post_cash_not_installed`, `mark_metadata` (LDG-3298,
`dev/test_cut/evidence/ldg3298/moved_to_review_run2.csv`) and
`zv_valued_prefix_reported` (39 detectors: 37 in review and two in heavy_protocol; its last fast detector
moved with LTB-0600). Recorded; the second test cut re-decides placement.

## Test changes made to get CI green, with their reasons

None changes the product or a recorded reference value.

| Commit | Change | Reason |
| --- | --- | --- |
| 100b2601 | workflow: drop the v0.1.x acceptance step; point the rule-4 step at `test-snapshot-identity.R` LTB-0249 | LDG-3298 retired both files; the steps failed with "No test files found" |
| 100b2601 | `test-fold-carrier.R`: both sides re-encoded at the platform's `%.17g` before comparing | glibc and Windows print the 17th digit of `2e-300` differently; the comparison stays exact double equality |
| 100b2601 | formatting of 26 test and extractor files | 1,704 findings of the blocking formatting lint; parse tokens and comments unchanged apart from braces and semicolons |
| 9fab435e | fold probe unwraps covr's statement counters; envelope readers and the registry replay read the same; two fingerprint blocks skip under covr; the claims-view block follows the coverage switch | the coverage step had never run on the rebuilt suite; covr rewrites function bodies |
| da9e9957 | fold probe reads covr 4.1's braced `if` branches as written | covr 4.1.0 (2026-12-01) braces the true branch of a traced `if` with `else` |
| d9dab692 | PIT regeneration block: md5 comparison deleted | maintainer decision above |

Coverage locally (covr 4.1.0): 89.15 % against the 80 % threshold.

## Verification

- Full suite on d9dab692, local reference host, through the real runners
  (`C:/Users/maxth/ledgr-wt/close29/verify_final/`, not committed):
  fast 368 blocks pass with debug off and on; review 387 blocks pass with
  debug off and on; the full-heavy protocol passes with debug off and on.
  The isolated CRAN mode passes (368 blocks, 101.2 s); its library
  preparation refused because the dependency library from the earlier pass
  still existed, so the run used that library (dependencies only; ledgr
  loads from the tree). CI's CRAN mode on a fresh library also passes.
  `R CMD build --no-build-vignettes` and `R CMD check --no-manual
  --no-build-vignettes` pass with 2 WARNINGs, both the expected missing
  `inst/doc` from not building vignettes; CI's R CMD check passes.
- CI on the branch: green. Full tier, run 46988652086 on d9dab692: lint,
  ubuntu R release (tests, isolated CRAN mode, rule-4 corpus, R CMD check,
  coverage 89.15 % against 80 %), ubuntu R 4.6 and Windows all pass.
- Type 1 close reviews: WS50 and WS51 closed and accepted on 2026-11-30.
  WS52: narrowed by the maintainer on 2026-12-03 ("A") to the order of
  deletion, the dispositions, unchanged oracles (including the CI-fix
  commits), the budget and timing records and the verification record; the
  per-case read of every converted file moves to the second test cut
  (now a rebuild). Round 1 (Codex CLI, clean context, at 0db32a57;
  inst/design/ledgr_v0_2_3_spec_packet/ws52_close_review_round1.md):
  CHANGES_REQUIRED, findings 1 to 4. Finding 1 (old fold-core blocks deleted
  on l98-int before run 2, not after): accepted by the maintainer on
  2026-12-03 ("A"), recorded in the LDG-3298 README and evidence. Findings 2
  to 4 corrected: the budget CSVs recounted on the final tree (72,365 lines,
  6,075 over R/, fold layer 27,119, 20,544 expectations); the
  zv_valued_prefix_reported detector count (39: 37 review, 2 heavy); the CI
  fix commit 100b2601. No unrecorded weakening of a kept test was found.
