# LDG-3333: the feature-path harness on the current build (Cut 37)

Host: Windows 11 Pro x64, R 4.6.1, the maintainer's default library
(duckdb 2.0.1). Run 2026-12-09 on the harness at 79479f87. Nothing here is
a timing record.

Arms, all installed libraries (`<rscript>` is
`C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe --vanilla`):

- pin: `C:/Users/maxth/ledgr-wt/pin-lib-d5b3a151`
- baseline: `C:/Users/maxth/ledgr-wt/cut35-shared/lib-cand-36f6db98`
  (product 36f6db98; R/ and src/ identical at 26f3f369)

Scratch outputs are under `C:/Users/maxth/ledgr-wt/cut37-shared/` (`<S>`);
the retained LDG-3264 pin record is
`C:/Users/maxth/ledgr-wt/cut24-scratch/ldg3264/pin`. The scratch scripts
named `*37.R` and `pin_diff.R` are kept in this folder; they are evidence
commands, not harness tools.

## What changed

| file | change |
| --- | --- |
| `corpus.R` | `fx_prepared()`: bar rows to the planes `ledgr_hydrate()` produces, used at the two `ledgr_history_substrate()` call sites when the arm has `ledgr_hydrate`; the pin keeps rows |
| `runner.R` | the snapshot hash in a history frame's metadata and in a precompute object is replaced by its agreement with the fixture snapshot's hash before the digest (maintainer disposition 2026-12-09) |
| `census.R` | `ledgr_projection_from_payload` (removed in 07f8e18d) dropped from the roots |
| `census.csv` | 15 unreached rows out, 29 reached helpers in, locations from a static scan of `R/` |
| `README.md` | the snapshot-hash sentence, `certification_outcomes.R` marked historical, a note on this repair |

No expected file but `census.csv` changed. `git diff --stat 26f3f369`
shows `dev/feature_parity` and the v0.2.3 packet only.

## Pin check (acceptance 1)

    <rscript> dev/feature_parity/runner.R --arm=pin --lib=<pin> --out=<S>/oracle/pin --debug=0
    <rscript> dev/feature_parity/runner.R --arm=pin_repeat --lib=<pin> --out=<S>/oracle/pin_repeat --debug=0
    <rscript> dev/feature_parity/runner.R --arm=base_26f3f369 --lib=<baseline> --out=<S>/oracle/base --debug=0
    <rscript> dev/feature_parity/check.R --pin=<S>/oracle/pin --candidate=<S>/oracle/base
    <rscript> dev/feature_parity/check.R --pin=<S>/oracle/pin --candidate=<S>/oracle/pin_repeat --declared=none
    <rscript> pin_diff.R <retained pin>/observations.csv <S>/oracle/pin/observations.csv dev/feature_parity/declared_cases.csv

| step | result | transcript |
| --- | --- | --- |
| runner, pin and pin repeat | 694 cases, 11,791 observations each | |
| runner, baseline | 694 cases, 12,051 observations | |
| check, baseline against the pin | CHECK PASS (99 cases refusing on the pin, 52 declared) | `check_base.txt` |
| check, pin repeat, `--declared=none` | CHECK PASS | `check_pin_repeat.txt` |
| new pin record against the retained one | 11,791 rows each, none added or lost, 12 differ: `history` on run, sweep, precompute_reuse, inspect and dated_run and `precompute`, on both clocks | `pin_vs_retained.txt` |

## Corpus conversion (acceptance 2)

    <rscript> conversion_check37.R <baseline> dev/feature_parity <S>/conversion [none|duplicate|fetched]

| run | result | transcript |
| --- | --- | --- |
| no fault | CONVERSION CHECK PASS: identical to `ledgr_hydrate()` on both end-to-end snapshots (bar-native 90 rows, declared sessions 58), and equal to literal expectations for duplicate rows, an off-axis bar, a foreign row, an instrument with no bar, empty input, and the same rows without the duplicate | `conversion_none.txt` |
| duplicate flag forced to FALSE | exit 1 (the literal duplicate case) | `conversion_duplicate.txt` |
| fetched counted after axis filtering | exit 1 (both literal off-axis cases) | `conversion_fetched.txt` |
| a fixture bar dropped in the conversion (scratch copy of the harness, runner on the baseline, check against the pin) | exit 1, 26 signals | `controls/drop_bar.txt` |

Both hydrate comparisons pass under either fault, as the cut review found:
no fixture holds a duplicate or an off-axis bar. The literal cases are what
detects them.

## Snapshot-hash treatment (acceptance 3)

Each control is a scratch copy of the harness with one line changed, run
on the baseline and checked against the pin's record.

| control | check.R | transcript |
| --- | --- | --- |
| a history frame carries a hash other than its fixture's | exit 1, `SIGNAL history 10`, nothing else | `controls/wrong_frame_hash.txt` |
| a precompute object carries a hash other than its fixture's | exit 1, `SIGNAL precompute 2`, nothing else | `controls/wrong_precompute_hash.txt` |
| treatment reverted (runner.R of 26f3f369 with the repaired corpus), against the retained pin record | exit 1, `SIGNAL history 10` and `SIGNAL precompute 2` | `controls/reverted.txt` |

    <rscript> dev/feature_parity/faults.R --lib=<baseline> --pin=<S>/oracle/pin --declared=<tree>/dev/feature_parity/declared_expected.csv --scratch=<S>/faults-scratch --evidence=<S>/faults-evidence

FAULTS PASS (`faults.txt`, `faults/`): the eight product faults each exit 1
with their own signal, the signal sets pairwise distinct; the five stage-3
faults are not run (the library has no direct path, checked before
running); a missing arm, case or component exits 2; a cleared
treated-fields observation, a dropped causality phase and the shared
observer loss exit 1; the pin against itself passes.

## Census (acceptance 4)

    <rscript> dev/feature_parity/census.R --lib=<baseline> --out=<S>/census_walk
    <rscript> census_reconcile37.R <census.csv of 26f3f369> <S>/census_walk/census_walk.csv <tree> dev/feature_parity/census.csv <S>/census_report
    <rscript> dev/feature_parity/census.R --lib=<baseline> --out=<S>/census_check --census=dev/feature_parity/census.csv
    <rscript> census_controls37.R dev/feature_parity/census.csv <S>/census_controls

| step | result | transcript |
| --- | --- | --- |
| walk | 323 reachable, 162 bound, none bound and unreached | `census/census_walk.txt` |
| reconcile | 309 rows to 323: 15 removed, 29 added, 294 surviving; surviving rows with a changed category or binding 0, with a changed location 87, with a changed first_root 0 | `census/census_reconcile.txt`, `census_removed.csv`, `census_added.csv`, `census_relocated.csv` |
| check | CENSUS CHECK PASS: 162 engine rows, 161 excluded, replacement proof agrees with every row | `census/census_check.txt` |
| control: `ledgr_hydrate` relabelled excluded | exit 1 | `census/engine_as_excluded.txt` |
| control: `ledgr_history_membership_mixed_count` relabelled engine version | exit 1 | `census/excluded_as_engine.txt` |

The 29 added helpers, each classified by reading it
(`census_reconcile37.R` holds the list and the reasons):

- engine version (4, on the engine's bound list): `ledgr_prepare_bars`,
  `ledgr_hydrate`, `ledgr_chunk_width`, `ledgr_bar_axis`.
- infrastructure (23): the 19 `ledgr_r5_*` helpers and
  `ledgr_snapshot_hash_instrument_field` compute or verify the snapshot
  hash itself; `ledgr_close_duckdb` closes a connection;
  `ledgr_snapshot_read_header` reads the snapshot header row and
  `ledgr_feature_snapshot_header` refuses an unsealed snapshot over it.
- fold facts (2): `ledgr_history_membership_header_count` and
  `ledgr_history_membership_mixed_count` are the callees of
  `ledgr_history_membership_segment_counts()`, already a fold-facts row;
  they count membership segments for the substrate's segment guard.

No reached, unbound helper was found to be a rule of reusable prepared
state; nothing is returned to the maintainer under decision (4).

## Other standing tools (acceptance 5)

    <rscript> dev/feature_parity/counts.R --lib=<baseline> --out=<S>/tools/counts
    <rscript> dev/feature_parity/rebuild_coverage.R --lib=<baseline> --out=<S>/tools/rebuild
    <rscript> rebuild_assert37.R <S>/tools/rebuild_coverage.txt
    <rscript> dev/feature_parity/identity.R --lib=<baseline> --out=<S>/tools/identity_a --save-store=1
    <rscript> dev/feature_parity/identity.R --lib=<baseline> --out=<S>/tools/identity_b --old=<S>/tools/identity_a
    <rscript> dev/feature_parity/identity_check.R --base=<S>/tools/identity_a --candidate=<S>/tools/identity_b --mode=unchanged-engine --engine-prefix=9eb0d600
    <rscript> dev/feature_parity/identity_controls.R --base=<S>/tools/identity_a --candidate=<S>/tools/identity_b --scratch=<S>/tools/identity_controls --engine-prefix=9eb0d600
    <rscript> dev/feature_parity/emitted_pin.R --record=<S>/tools/identity_a
    <rscript> dev/feature_parity/emitted_pin_controls.R --record=<S>/tools/identity_a --scratch=<S>/tools/emitted_controls
    <rscript> dev/feature_parity/declared_controls.R --pin=<S>/oracle/pin --candidate=<S>/oracle/base --scratch=<S>/tools/declared_scratch --evidence=<S>/tools/declared_controls

| tool | result | transcript |
| --- | --- | --- |
| `counts.R` | COUNTS CHECK PASS (385 cells) | `tools/counts.txt` |
| `rebuild_coverage.R` with the assertion | REBUILD ASSERT PASS: on each clock one rebuild on run and dated_run (return_1, sma_3), zero on sweep, precompute, reuse and inspection; the assertion exits 1 on a transcript with one count edited | `tools/rebuild_coverage.txt`, `tools/rebuild_assert.txt`, `tools/rebuild_assert_edited.txt` |
| `identity.R`, `identity_check.R`, unchanged-engine | IDENTITY CHECK PASS: 156 identities equal, engine 9eb0d600 on both records, the old precompute reused with the same result as fresh preparation, the old store readable | `tools/identity_check.txt` |
| `identity_controls.R` | CONTROLS PASS (five edits fail; changed-engine mode fails on an unchanged engine) | `tools/identity_controls.txt` |
| `emitted_pin.R` | EMITTED PIN PASS (134 identities) | `tools/emitted_pin.txt` |
| `emitted_pin_controls.R` | CONTROLS PASS (five edits fail) | `tools/emitted_pin_controls.txt` |
| `declared_controls.R` | DECLARED CONTROLS PASS; `declared_expected.csv` unchanged by the controls | `tools/declared_controls.txt` |

Changed-engine identity mode needs two builds with different engines; the
cut's probe ran it between the baseline and Cut 36's probe build
(IDENTITY CHECK PASS, 155 identities) and LDG-3332 runs it on its candidate.

## Scope, lint and time (acceptance 6)

- `git diff --stat 26f3f369`: `dev/feature_parity/{README.md, census.R,
  census.csv, corpus.R, runner.R}`, this folder, and the packet
  (`tickets.yml`, `cut_review_36.md`, `cut_review_37.md`).
- The formatting lint does not apply: `tools/run-advisory-lint.R` covers
  `R`, `tests` and `tools`, and `.lintr` excludes `dev`. As written, that
  acceptance clause could not fail. Instead `lint_changed37.R` runs the
  repository's nine formatting linters directly on the three changed R
  files, at 26f3f369 and now: the findings are the same (corpus.R 0,
  runner.R 46, census.R 3), so the repair adds none (`lint_base.txt`,
  `lint_changed.txt`). One of runner.R's 46 sits on a line this ticket
  edited: the inspection observation's multi-line lambda, which had the
  same finding before the edit.
- Time: the committed repair and every run above took about 25 minutes
  after acceptance (12:25 to 12:50), on top of the probes that sized the
  cut the same morning. The two-hour stop was not reached.

## Not done

- No suite, package check or debug comparison: nothing under `R/`, `src/`
  or `tests/` changed.
- The one-off ticket tools (`memory.R`, `lines.R`, `census_reconcile.R`,
  `lean_gate.R`, `timing_launch.R`, `declared_semantics.R`,
  `certification_outcomes.R`) were neither run nor changed.
- Nothing runs the harness on a schedule; it can go stale again the same
  way. Its README states the standing obligation (compare before a
  feature-path change lands).
