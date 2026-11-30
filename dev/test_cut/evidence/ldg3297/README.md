# LDG-3297: the fold-core rebuild and the retirement mapping

Cut 29, workstream 52. The rest of the fold core in the accepted form
(decisions 4, 5 and 8), and the mapping that run 2 and the claim proof check.
No old fold-core block is deleted here; LDG-3298 prunes, runs run 2 and
retires.

## What exists

- Fifteen topic files, `tests/testthat/test-fold-*.R` (fold-accounting from
  LDG-3296, extended; fourteen new), 4,357 lines, 133 blocks: 60 in the fast
  profile, 73 in review. Claims LCL-0553 to 0899 (131) in `tests/claims.yml`.
- Pin reference values: 140 CSVs, 612,313 bytes, under
  `tests/testthat/fixtures/<topic>/`, each with `PROVENANCE.md`, extracted by
  `tools/extract-pin-reference.R` and `tools/pin-reference/<topic>.R` (791
  lines). Every CSV regenerates identical from the pin records.
- Recorded refusals (maintainer decision, 2026-11-30): case files
  `dev/test_cut/pin_refusals/<topic>.R` (12 topics, 573 lines), recorded on
  the installed pin engine by `capture.R`, checked by the extractor's
  `pin_refusals()` against `<topic>.digest.csv` (record file digest; case
  text digest with line endings normalised), asserted by
  `ledgr_test_expect_refusal()`. Every recorded refusal equals the current
  product's class chain and message; refusals newer than the pin assert their
  class and keep the old block for the message; a database engine's own
  message (duckdb constraints) is asserted by class only.
- Helper (`helper-shared-fixtures.R`, 603 lines): three fixtures
  (three_daily, witness_daily, tight_cash), scenarios with their own bars,
  facts and snapshot arguments, `execute()` scenarios for runs that are not
  one `ledgr_run()` (restart reruns, carried walk-forward test runs), lot
  rules that count opening positions and dispositions, the recorded-refusal
  assertion and `ledgr_test_frozen_rows()` for one extraction per table.
  `dev/test_cut/checker_validation.R`: 22 of 22.
- The retirement mapping, `dev/test_cut/ws52/mapping/<topic>.csv` (one row per
  old fold-core block), and the fault previews,
  `dev/test_cut/ws52/preview/<topic>.csv`. Retained rows name their specific
  gap; LDG-3298 converts them in place.

## How it was built

Six author bundles (`dev/test_cut/ws52/BRIEF.md`): Claude A, C, E; Codex B,
D, F. Codex's B and F retains were given block-specific reasons in a
follow-up. Cross-review round 1 (Codex on A, C, E; clean-context Claude on
B, D, F) returned CHANGES_REQUIRED for all six; the fix brief
(`dev/test_cut/ws52/FIX_BRIEF_1.md`) carried the integrator's decisions.
Re-review 1: B, D, F PASS; C one minor (integrator); A and E second
correction rounds (A9 lookahead on restarts and walk-forward; E13 the
lifetime capture witness); re-review 2 PASS for both; C and D confirmed the
integrator's one-extraction dedupe. Every review and response is in
`dev/test_cut/ws52/reviews/`.

## Fast-lane budget (decision 11 disposition)

The brief aimed the rebuilt fold layer at about 10 s of fast-lane time. After
review it measured 19.94 s. The maintainer chose option 1a (2026-12-01): the
fast lane keeps one pin run per area (the costed run, the seeded surface
run, the tight-cash run); six further durable pin runs move to review
(nightly and release), each with every fast block reading it. Measured on
the full fast profile (708 blocks, all pass): 13.23 s debug off, 13.08 s
debug on. The recorded exception is about 13 s against the 10 s aim; going
below it would move refusal checks off the push lane for about 3 s.
`moved_to_review.csv` lists the moved blocks' fault conditions; the 18 faults
without a same-topic fast detector are for run 2 to check suite-wide.

## Verification

On the final head, with the real runner (`tools/run-test-profile.R`),
Windows, R 4.6.1, Balanced plan: fast profile 708 of 708 blocks pass with
debug off and on; the review profile run is recorded in the close commit.
