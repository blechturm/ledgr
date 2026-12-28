# Cut 58 WS119 (LDG-3439) qualification harnesses

Preparation on the provisional integration tree (`cut58/integration` at
`5fc88d0e`: track 1 with WS114, WS117 part 1 and track 2's WS116 and WS118,
track 3's WS115, and `origin/release/v0.3.0` with revisions 61 and 62).
**LDG-3437 (stable short labels) is not merged yet.** Each harness below is
built so the final qualification reruns it unchanged after LDG-3437 lands;
what changes then is listed per harness. Nothing here is a ticket record;
`tickets.yml` is not edited.

The final qualification on the integrated tree, with LDG-3437 merged, is in
[Final round](#final-round); the text from here to that section and the
sections after it record the dry run. Correction round 1 (review F1 and
F2, value-derived first-screen gate in `gallery_replay.R`) is in
[round1/](round1/README.md).

Installs used for the dry run: base `E:/ledgr-tmp/c58/base-lib` (release at
`d22beb29`, the cut's opening commit, the LDG-3427 oracle) and candidate
`E:/ledgr-tmp/c58/integration/lib` (this tree, installed with
`E:/ledgr-tmp/c58/tools/install_tree.R`). Windows, R 4.6.1. Every harness
runs each library in its own child process with TMPDIR on E: and the debug
switch off, and writes its evidence to the given out dir; the dry-run
outputs are in [dryrun/](dryrun/). Timings are single observations on a
shared host while other agents ran suites; nothing times a gate.

Run every harness as
`"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/cut58/ws119/<script> <args>`.
`<base>` is the base library, `<cand>` the candidate library, `<out>` the
evidence folder (here `dev/audit/cut58/ws119/dryrun`) and `<work>` a scratch
folder on E:.

| Harness | Acceptance | Command | Dry run on the provisional tree | After LDG-3437 is merged |
| --- | --- | --- | --- | --- |
| [compare_installs.R](compare_installs.R) | 1 unchanged economics | `compare_installs.R <base> <cand> <out> <work> [--ldg3437]` | 521 checks, 0 FAIL, 6 PENDING ([compare-installs.csv](dryrun/compare-installs.csv)) | rerun with `--ldg3437`; the slot below turns into gates and S6 needs its expected-target computation |
| [read_boundary.R](read_boundary.R) | 2 read boundary, 3 recorded costs | `read_boundary.R <base> <cand> <out> <work> --cost` | 16 gates, 0 FAIL; 3 of 3 planted reads caught ([gates](dryrun/read-boundary-gates.csv), [base](dryrun/reads-base.csv) and [candidate](dryrun/reads-candidate.csv) rows, [controls](dryrun/controls.csv)) | rerun unchanged; label changes add no read |
| [copy_without_ttr.R](copy_without_ttr.R) | 4 copied file without TTR | `copy_without_ttr.R <cand> <out> <work>` | 9 checks, 0 FAIL ([copy-without-ttr.csv](dryrun/copy-without-ttr.csv), [prints](dryrun/copy-without-ttr.txt)) | rerun unchanged |
| [revision60.R](revision60.R), [checklist](revision60_checklist.md) | 5 revision 60 checks | `revision60.R <cand> <out> <work>` | 46 checks: 42 PASS, 2 INFO, **2 FAIL** (N2, N4 pointers; see Findings) ([revision60.csv](dryrun/revision60.csv), [prints](dryrun/revision60-prints.txt)) | rerun unchanged; generated labels in the walk-forward fold lines and grid become short labels (F2 compares them by value) |
| [gallery_replay.R](gallery_replay.R) | 6 gallery replay, 20-line first screen | `gallery_replay.R <base> <cand> <out> <work>` | 182 cases x 2 widths: 130 changed displays (65 cases), each with a proposed owner, 0 unexplained; first screen 29 of 29 PASS on the candidate (5 of 26 on the base). Ran with `--shim-ldg3436` (Finding 3) ([dispositions](dryrun/gallery-dispositions.csv), [changed text](dryrun/gallery-changed.txt), [first screen](dryrun/gallery-first-screen.csv), [shim](dryrun/gallery-capture-shim.txt)) | rerun; every display showing a generated label changes again and its disposition row names LDG-3437 |
| [score_states.R](score_states.R) | M1 follow-up (coordinator, 2026-12-28) | `score_states.R <base> <cand> <out> <work>` | 50 checks: 0 NEW, 0 PRE-EXISTING failures, 6 recorded ([score-states.csv](dryrun/score-states.csv), [prints](dryrun/score-states-prints.txt)) | rerun unchanged |
| `E:/ledgr-tmp/c58/closeout/repro_partial_sharpe.R` (called, not copied) | M1 partial-performance fixture | `repro_partial_sharpe.R <lib> <out file>` | identical values on both ([base](dryrun/m1-partial-base.txt), [candidate](dryrun/m1-partial-candidate.txt)) | rerun |
| [revision62_rows.md](revision62_rows.md) | revision 62 review rows | classification, no command | 30 rows: 17 retain (16 Cut 58 integration, 1 WS11a), 13 repair (8, 5), 0 refer | unchanged |

## Final round

Rerun on the final integrated tree: `cut58/integration` at `ce98be23`
(LDG-3437 stable short labels merged at `9088bbf4`, the three WS119
maintainer fixes at `9ab383c0`, `origin/release/v0.3.0` merged), candidate
library `E:/ledgr-tmp/c58/integration/lib` freshly installed from it, base
`E:/ledgr-tmp/c58/base-lib` as before. Evidence in [final/](final/); the
dry-run outputs in [dryrun/](dryrun/) are kept unchanged. Scratch under
`E:/ledgr-tmp/c58/integration/final-work/`. The harnesses ran in parallel
on a host also running the orchestrator's suite; timings are single
observations under load and gate nothing.

| Harness | Command (final) | Final result | Evidence |
| --- | --- | --- | --- |
| compare_installs.R | `<base> <cand> final <work> --ldg3437` | 481 checks: 480 PASS, 1 INFO, **0 FAIL, 0 PENDING**. Identity 257, economics 157, selections 6, intended 43, self-test 1, M1 parity 2 + 1 INFO, LDG-3437 slot 14 (S1-S5 and S6a-S6h) all PASS | [compare-installs.csv](final/compare-installs.csv) |
| read_boundary.R | `<base> <cand> final <work> --cost` | 16 gates, **0 FAIL**; 3 of 3 planted reads caught. The base reproduces the 240 committed LDG-3427 counts; 455 focused-read, table, metric and `print(bt)` rows and 34 overview rows equal the base (counters and DBI); 0 of 497 reads held the file; the comparison builder issues no query; `ledgr_walk_forward_open()` issues the base's queries (1,000-candidate workload: 129, as before). Costs recorded, not gated | [gates](final/read-boundary-gates.csv), [base](final/reads-base.csv) and [candidate](final/reads-candidate.csv) rows, [controls](final/controls.csv), [costs](final/read-boundary-costs.csv), [comparison cost](final/read-boundary-comparison-cost.csv) |
| copy_without_ttr.R | `<cand> final <work>` | 9 checks, 0 FAIL (TTR 0.24.4 recorded on the present run; copy md5 unchanged) | [copy-without-ttr.csv](final/copy-without-ttr.csv), [prints](final/copy-without-ttr.txt) |
| revision60.R | `<cand> final <work>` | 48 checks: 46 PASS, 2 INFO (AL1-evidence, U7, as in the dry run), **0 FAIL**; N2 and N4 now pass, with the new N2-route and N4-route checks | [revision60.csv](final/revision60.csv), [prints](final/revision60-prints.txt) |
| gallery_replay.R | `<base> <cand> final <work> --previous=E:/ledgr-tmp/c58/integration/gallery/candidate/capture` (no `--shim-ldg3436`) | capture.R ran unchanged on both builds, including its `ledgr_run_fills()` / `ledgr_results(bt, "fills")` column assertion; 143 of 364 case-widths changed against the base (72 of 182 cases), 0 unexplained; first screen 29 of 29 PASS on the candidate; 25 case-widths (14 cases) changed since the dry run, each with an owner | [dispositions](final/gallery-dispositions.csv), [changed text](final/gallery-changed.txt), [changed since the dry run](final/gallery-changed-since-dryrun.txt), [previous capture md5](final/gallery-previous-capture.csv), [first screen](final/gallery-first-screen.csv), Round 3 first screen ([base](final/round3-first-screen-base.csv), [candidate](final/round3-first-screen-candidate.csv)) |
| score_states.R | `<base> <cand> final <work>` | 50 checks: 0 NEW, 0 PRE-EXISTING failures, 6 recorded (44 ok), as in the dry run | [score-states.csv](final/score-states.csv), [prints](final/score-states-prints.txt) |
| `repro_partial_sharpe.R` (called) | `<lib> final/m1-partial-<role>.txt` | identical values on both; the outputs differ only in display (Cut 58 prints) and the generated sweep ID; against the dry-run candidate only the sweep ID and the new comparison route in the walk-forward footer differ | [base](final/m1-partial-base.txt), [candidate](final/m1-partial-candidate.txt) |
| revision62_rows.md | none | unchanged (classification of the review rows; nothing in it depends on the tree) | [revision62_rows.md](revision62_rows.md) |

### LDG-3437 slot (final)

S6 is filled in. The capture computes each crossed-grid pair's expected label
independently of ledgr's label code: `c` plus the first seven hex digits of
SHA-256 over the XDR v2 body of
`list("ledgr.candidate_label", 1L, strategy, feature)` on the grid's own
records, the hash the witness "generated labels are c and seven pair-hash
digits" (`tests/testthat/test-native-sweep-inputs.R`) uses. It then commits
each sweep candidate once more through `ledgr_promote()` with that expected
label as its run ID, so `ctx$run_id` carries the label written in. Expected
labels: `cd52a19a`, `c2bdd344`, `c24c4482`, `c2be5195` (grid rows 1-4).

- S1 also checks the crossed grid's labels equal the independently computed
  ones (no seven-digit collision in this grid).
- S6a: the sweep's candidates carry exactly those labels in grid order.
- S6b: every sweep row's ten economic values (final equity, returns,
  volatility, Sharpe ratio, drawdown, trades, win rate, average trade, time
  in market) are identical to the committed run with its label written in,
  and its promotion context names that label.
- S6c: against the base, the position size `qty * k` (k the last label
  character's code point mod 3) predicts each row: rows 1 and 3 (qty 0) keep
  the base economics; row 2 goes from size 20 (`...b`) to 10 (`c2bdd344`)
  and differs; row 4 keeps size 20 (`...b` to `c2be5195`) and keeps the
  base economics.
- S6d: the promoted run sees `label_promoted`; fills (column by column, with
  `run_id` first on the candidate only) and metrics equal the base.
- S6e-S6h: walk-forward training rows carry the computed labels; the
  selection recomputed from the recorded training Sharpe ratios (argmax over
  DONE rows with a finite value) equals the recorded selection on all 8
  folds; each test run carries the selected pair's settings and is labelled
  by its own run ID, and `wf$selected` names the new label; 216 of 216
  training rows whose size is unchanged equal the base, 56 of the 72 whose
  size changed differ, size-zero pairs never trade, and all 8 folds keep the
  base's selected key, test run ID and test values. Limit, recorded: in this
  fixture the label change rescales a position but does not flip any fold's
  winner (Sharpe ratio is close to scale-free), so the walk-forward does not
  exercise a label-driven change of selection; the LDG-3437 witness in
  `test-candidate-evidence.R` covers a winner decided by the labels.

The `--ldg3437` comparison was rerun once from the same captures after a
harness fix in S6d (a data-frame subset drops `ledgr_result_type`, so the
first comparison reported a false FAIL; the values were equal); nothing was
recaptured.

### Revision 60 navigation (final)

Both dry-run FAILs pass. N2-route: `print(bt)` of the INCOMPLETE run prints
`Completion Evidence:               summary(bt, what = "completion")` on the
line under `Status:                            INCOMPLETE (valuation_horizon_exhausted)`;
the call parsed from the printed text and evaluated with `bt` bound returns
a value identical to `summary(bt, what = "completion")` (INCOMPLETE,
`valuation_horizon_exhausted`), and the DONE Quickstart print names no such
route. N4-route: the walk-forward footer of the reused-selection session
reads `All folds and full labels: x$degradation; fold records: x$folds;
every candidate per fold, including reused selections:
x$candidate_comparison.`; each of the three routes, evaluated with `x` bound
to the printed session, is identical to the field, and
`x$candidate_comparison` holds the reused fold's selected row with
`source_fold_seq` 1.

### Gallery dispositions since the dry run

`gallery_replay.R --previous` compares the final candidate with the dry-run
candidate capture (md5 of its files in `gallery-previous-capture.csv`) and
gives each display that changed again an owner of its own (rule in
`ws119_again_owner()`: equal once generated labels are masked, equal once
the printed routes are removed, or the `run_id` column on a fills case; a
column moving out of the tibble footer when shorter labels free width counts
as the labels'). Elapsed seconds in run information are masked for this
comparison only. In the dispositions file the owner column of a display the
dry run left equal to the base names the post-dry-run owner alone.

| Owner | Case-widths | Cases |
| --- | --- | --- |
| LDG-3437 (generated labels) | 13 | `large-grid`, `strategy-grid`, `crossed-grid`, `many-candidates` (at 120 columns `execution_seed` moves from the footer into the table), `many-folds-grid`, `many-folds-selected` (80, 120 each), `many-folds-degradation` (120) |
| LDG-3437 and WS119 maintainer fix 2026-12-28 (comparison route) | 2 | `many-folds` (80, 120) |
| WS119 maintainer fix 2026-12-28 (completion route under the status line) | 2 | `incomplete` (80, 120) |
| WS119 maintainer fix 2026-12-28 (comparison route in the walk-forward footer) | 4 | `walk`, `copied-session` (80, 120 each) |
| WS119 maintainer fix 2026-12-28 (`run_id` on `ledgr_run_fills()`) | 4 | `fills`, `reopened-fills` (80, 120 each) |

The comparison step (`gallery_replay.R compare`) was rerun twice on the same
captures while the owner rule was completed: the first pass left 6
case-widths unexplained (`run-info` and `metadata`, whose only change since
the dry run is the elapsed seconds, and `many-candidates`, whose old labels
are truncated as `strateg...<hex>` and whose 120-column print reflows); nothing
was recaptured.

25 case-widths, 0 unexplained. Findings 1-3 of the dry run are disposed by
the maintainer fixes (`9ab383c0`); the gallery no longer needs the shim.

### Orchestrator results (placeholders; not run by this harness round)

- **Whole suite (debug on):** `E:/ledgr-tmp/c58/tools/run_suite.R` on the
  integration tree at `ce98be23` (High performance plan): `SUITE files=85
  tests=16701 failed=2 errors=2 skipped=1` (log
  `E:/ledgr-tmp/c58/int/logs/suite-20261228-123416.log`). The four
  failures are the two fresh-process tests
  (`test-fact-inspection-and-calendar-adapters.R:243`,
  `test-fold-core.R:485`): the suite's track library
  `E:/ledgr-tmp/c58/int/lib` had not been installed, so the child processes
  loaded no current ledgr. After installing the tree there, the two files
  rerun `SUITE files=2 tests=389 failed=0 errors=0` (log
  `E:/ledgr-tmp/c58/int/logs/suite-20261228-130926-*.log`). The skip is the
  existing R CMD check-only installed-parent test.
- **R CMD build and check:** `E:/ledgr-tmp/c58/tools/check_tree.R` on a
  staged copy of `ce98be23`: `R CMD build` with every Quarto vignette built
  (Quarto from RStudio's bundle, as `dev/build-site.R` sets it), then
  `R CMD check --no-manual --no-build-vignettes`: **Status: OK** (logs
  `E:/ledgr-tmp/c58/integration/check2/build.log` and `check.log`). The
  first attempt failed in `R CMD build` because the runner had not set
  `QUARTO_PATH`; it was a runner gap, not a package defect.
- **pkgdown build:** `dev/build-site.R` on a staged copy of `ce98be23`
  (`E:/ledgr-tmp/c58/tools/site_tree.R`) stops in the home page:
  `incorrect number of dimensions` in downlit's highlighting of the README
  install block `pak::pak("blechturm/ledgr")` (captured text; downlit 0.4.5,
  pkgdown 2.2.1 and pak 0.11.2, all current on CRAN). The base tree
  (`d22beb29`) fails identically, so the blocker predates the cut; outside
  the full build the same block highlights and `pkgdown::build_home()`
  succeeds. The remaining site was built part by part on the same staged
  copy (`E:/ledgr-tmp/c58/tools/site_parts.R`, launched by
  `site_parts_launch.R` with temp on E: because Quarto joins the vignette
  and temp paths): `init_site`, `build_reference` (every reference page and
  its examples), `build_articles` (all 28 articles rendered by Quarto) and
  `build_news` all **ok**. Output under
  `E:/ledgr-tmp/c58/integration/site/ledgr/docs/`. Disposition: the home
  page blocker is a local toolchain issue outside Cut 58; the live site
  builds on the GitHub workflow.
- **Linux:** not run here. The Linux check stays due before push, as the
  release checklist requires; it is a gate on the maintainer's push, not on
  this record.
- **`tools/debug-comparison.R`:** `--lib=E:/ledgr-tmp/c58/integration/lib`
  on the installed integration tree: `DEBUG_COMPARISON_IDENTICAL: 12
  workloads, 63 compared outputs, debug off and on`.
- **Governance report:** `tools/governance-report.R
  --root=C:/Users/maxth/ledgr-wt/c58-int` (report only). Cut 58 sources add
  findings of one existing kind only: the 15 Cut 58 review records
  (`cut_review_58*.md`, `ws114`-`ws117a` close reviews) have no Role,
  Status or Authority header, as 217 review records in the packets already
  do (the existing convention for review records). No other finding names
  a Cut 58 review record (search of the report output for the Cut 58 file
  names; the full output is not kept in the tree).

[helpers.R](helpers.R) holds the shared pieces: library setup, the child
process launcher, the TTR-free dependency library, the DBI boundary tracer
(self-tested on a scratch database) and the store-rename release check. The
Round 3 hooks and fixtures are sourced from
`dev/audit/ws11a/round3/probes/common.R`, the LDG-3427 fixtures from
`dev/audit/cut58/ws114/fixtures.R`, the gallery from
`dev/audit/ws11a/round3/capture.R` and the 1,000-candidate workload from
`dev/bench/timing/protocols/cut56-assembly/workloads.R`; none is copied.

## 1 · Two-install comparison

Fixed inputs, public calls, one process per library: the eight LDG-3427
fixtures live and reopened; a TTR-attested run; a generated-label sweep with
returns and trades retained (live, saved and reopened, and a saved subset);
an author-named sweep; a seeded eight-fold walk-forward (live and reopened)
with every linked test run; promotions from the sweep and the walk-forward
(live and by ID); the partial-performance fixture; and the label-dependent
strategies. Identities are compared one by one (snapshot hashes, run IDs,
config, strategy, params, feature-set, risk-chain and schedule hashes,
session and fold IDs, `param_grid_hash` and the other session hashes,
candidate keys, both fingerprints, execution and master seeds). Economic
tables (fills, equity, trades, returns, metrics with attributes, sweep rows,
retained sweep returns and trades, walk-forward scores) are compared in
order on the shared columns other than `candidate_id`, `candidate_label`,
`label`, `selected_candidate`, `run_id`, `sweep_id` and the three timing
columns. Selections are matched by fold, candidate key, both fingerprints,
test run ID and source. A self-test plants one changed fill quantity and
must be caught. Sweep IDs are generated per process and are excluded.

Intended differences, asserted on their own: `run_id` first on equity,
fills, trades, availability and returns from `ledgr_results()` and
`as_tibble()`, equal to the run's ID, including zero-row tables (28 runs,
24 zero-row tables of 140), absent on the base; the versions record (LDG-3433)
has groups R, ledgr, engine (collapse, duckdb, DBI, digest, tibble at the
base's versions) and providers (empty without an attested adapter; TTR with
its version, its `Imports` from the installed DESCRIPTION and the attesting
definition IDs for the TTR run); schema 135 to 136. The candidate
comparison is new on the candidate and is reported as INFO.

### LDG-3437 slot

Before LDG-3437, the slot asserts every label view, every stored label
field (grid members, evaluation labels, sweep candidate IDs, parameter-map
labels, membership digests, grid binding) and the label-dependent
strategies equal the base; all pass. With `--ldg3437` it must assert, from
the cut's identity note and the LDG-3437 acceptance:

- S1: every generated label is `c` plus 7 hex characters of its pair hash,
  longer only where two pairs, or a pair and an authored name, collide in
  one grid; the same pair has the same label in every grid.
- S2: author-named grids keep their names (`grid_named`, `sweep_named`).
- S3: one mapping old label to new label, keyed by both fingerprints, holds
  in every public view: sweep `candidate_id` (live, reopened, saved subset),
  retained sweep returns and trades, training labels in the joined
  `wf$scores`, live and reopened `wf$selected$candidate_id`, degradation,
  comparison `candidate_label`, promotion context `candidate_id` (live and by
  ID) and the walk-forward grid.
- S4: the same mapping in every stored field: `walk_forward_grid` members,
  `walk_forward_evaluations.candidate_label`, `sweep_candidates.candidate_id`,
  `sweep_parameter_map.label`, the saved sweep membership digests and the
  grid binding (both changed and verified by reopening), while
  `walk_forward_sessions.param_grid_hash` is unchanged.
- S5: test-role rows keep the unchanged test run ID.
- S6: the label-dependent strategies differ only as expected: in the sweep
  each candidate's targets follow the last character of its new label (its
  economics equal a run with that label written in), the promoted run sees
  its own run ID (economics equal to the base), and in the walk-forward the
  selection and test run follow the new labels as computed independently
  from the training scores. S6 is a PENDING stub until the label hash is
  fixed by LDG-3437.

The `--ldg3437` branch was exercised on the dry-run captures (output kept
in scratch, not evidence): S1 and S4 fail because the labels and digests
are still the base's, S2, S3 and S5 pass, S6 is PENDING. So the slot detects
a tree without LDG-3437.

Every identity, economic and selection check above stays a gate after the
merge: execution keys, seeds, selections, run IDs, session IDs and economics
of the strategies that do not read `ctx$run_id` must still equal the base.

## 2 · Read boundary

Counters: the Round 3 hooks (connection opens, backtest reads, binds,
proofs, rehashes, decoder entries and decoded rows, full validations,
strategy calls) plus the query boundary itself: every `DBI::dbConnect` and
every DBI call that sends SQL or touches a table, with its statement and the
tables it names (helpers.R). After every read the store is renamed away and
back. Fixtures: the eight LDG-3427 ones, live (each call twice on the handle
`ledgr_run()` returned) and reopened (fresh handle per call, cold then warm,
with the verified-snapshot cache reset first as in ws114/controls.R); a
copy of `ordinary` with its `run_completion` row deleted, live and
reopened; the LDG-3427 valuation-damaged copy of `ordinary` (a stored
zero-refusal row); a two-candidate walk-forward session.

Positive controls (mode `control`, candidate): a planted connection and
`SELECT` in the valuation producer, a planted `walk_forward_scores` read in
the session list and a planted query in the comparison builder are each
caught by the gate meant to catch them.

All 16 gates pass ([read-boundary-gates.csv](dryrun/read-boundary-gates.csv)):
the base run reproduces the 240 committed LDG-3427 reopened counts
(`ws114/base/reads.csv`); an offline reprint of a saved overview makes no
open, read, proof, decode, connection or query on all eight fixtures; 455
focused-read, result-table, metric and `print(bt)` calls equal the base on
every counter and on DBI connections, queries and table calls, live and
reopened; the overview's counters equal the base `summary(bt)` on 34 rows;
strategy calls are zero on both builds; all 497 candidate reads release the
file; without a `run_completion` row completion makes no proof and decodes
nothing, live and reopened; the stored zero-refusal row is proven, decoded
and reports 0, and its damaged copy still refuses with
`ledgr_diagnostic_corrupt`; inapplicable valuation opens no connection;
the comparison builder issues no query inside the live and both reopened
constructors; `ledgr_walk_forward_open()` issues the base's 73 queries; the
session list touches only `walk_forward_sessions`, `walk_forward_folds`,
`snapshots`, `ledgr_schema_metadata` and DuckDB catalogue views.

Recorded, not gated ([read-boundary-costs.csv](dryrun/read-boundary-costs.csv),
[comparison cost](dryrun/read-boundary-comparison-cost.csv); single
observations under load):

- The overview proves once on every fixture. It decodes the refusal rows it
  counts (16 of 16 on the Quickstart, 4 of 4 on `refused_several`), but on
  `stopped` it decodes one row and uses none, and declared-session runs make
  three decoder entries. Those unused decodes route to WS3 and WS9 as the
  acceptance line says.
- Quickstart reopened cold, candidate against base: `summary(bt)` 0.30 s
  against 0.32 s; `print(bt)` 0.42 s against 0.28 s on one observation;
  focused completion 0.16 s against 0.14 s; peak R heap within 1 MB on every
  read. Full diagnostics decode 15,340 rows (3.2 MB).
- Cut 55 1,000-candidate workload (two folds, 2,000 comparison rows): the
  comparison builds in 0.02 s live and under the timer's resolution on
  reopen, and is 1.08 MB inside a 7.7 MB result (base result 6.6 MB).
  `ledgr_walk_forward_open()` 0.40 to 0.47 s against the base's 0.39 to
  0.42 s, with the same 129 queries; the session list 0.06 s, 25 queries.

## 3 · Copied file without TTR

`make` (TTR installed) writes runs `empty` (no features), `present` (TTR
BBands), `unavailable` (feature preparation fails, run FAILED) and a
walk-forward session, then copies the file. `read` runs in a fresh process
whose library holds ledgr and its imports only. All 9 checks pass: the
empty, unavailable and present preparation answers (present attested, with
the recorded TTR version), the session list, `summary(bt)` and every
component on both runs (each equal to the overview's), TTR neither installed
nor loaded, every handle released and the copy's md5 unchanged.

## 4 · Revision 60

See the [checklist](revision60_checklist.md). Units, alignment, precision,
terms, first screens and navigation N1 and N3 pass against the returned
values; every value printer makes no store entry. Recorded: the summary's
evidence sections (sizing, execution, completion) do not align their values
in one column, as on the base; no changed print displays a return
difference (`x$degradation` keeps the plain tibble print with
`metric_diff_abs` as a fraction). Two navigation checks fail; see Findings.

## 5 · Gallery replay

`dev/audit/ws11a/round3/capture.R` runs unchanged with `--vanilla`: `make`
with each library and TTR installed (live and reopened cases), `read` on
the copied store with a library of ledgr and its imports only (copied
cases); a supplement adds `wf$candidate_comparison` live, reopened and
copied, which capture.R predates. Displays are compared after masking
generated sweep IDs, times and paths.

- 130 of 364 case-widths changed (65 of 182 cases). Each changed display
  has a proposed owner from its case: LDG-3428 (`print(bt)` status line and
  headline order, summary lead block), LDG-3429 (focused calls), LDG-3430
  (new comparison), LDG-3433 (versions groups in run information),
  LDG-3434 (explanation, promotion, walk-forward, sweep and review, grid),
  LDG-3435 (parameter columns, renderer, quantity-step wording) and LDG-3436
  (`run_id` on result tables). The disposition column says "intended
  (proposed owner; confirm)": the side-by-side text in
  `gallery-changed.txt` is what a reviewer confirms each against. No
  changed display lacks an owner.
- 20-line first screen at 80 columns (status, outcome and any material
  warning by line 20) for `print(bt)`, `summary(bt)`, explanation, sweep,
  review, walk-forward and comparison: 29 of 29 cases pass on the
  candidate. On the base 5 of 26 pass (no status line in `print(bt)` for
  DONE, no status in the summary's first 20 lines, explanations without the
  decision-count header the gate reads, sweep counts at line 25 or later, many-fold
  walk-forward status at line 21), which is the before state
  Round 3 recorded. Round 3's own `probes/first_screen.R` output is kept
  for both ([base](dryrun/round3-first-screen-base.csv),
  [candidate](dryrun/round3-first-screen-candidate.csv)).
- The candidate's `make` needed `--shim-ldg3436`: capture.R stops at its
  check that `ledgr_run_fills()` and `ledgr_results(bt, "fills")` hold the
  same columns (Finding 3). The shim records that one assertion instead of
  enforcing it (it is `FALSE` on the candidate) and leaves every other
  check of capture.R in force.

## 6 · Revision 62 rows

[revision62_rows.md](revision62_rows.md) classifies the 30 rows of
`dev/governance_guard/v0_3_0_review.csv` assigned to Cut 58 integration
(24, native synthesis) and WS11a (6, inspection synthesis). Both syntheses
name `90fd1b91` as their baseline; every cited contract range reads the same
there and at the citing commit `c5914141`. Retain 17 (16 and 1): historical
"today's behaviour", rejection rationale, workflow evidence and landed
amendments, each with its current address or removal and the correcting
commit. Repair 13 (8 and 5): binding or living rules whose line link now
lands on unrelated text; the repair changes only the link target to the
stable `contracts.md#contract-...` group or `macro_plan.md#1-planning-rules`.
Refer 0. Rows 24 and 27 cite rules Cut 58 already changed (LDG-3428).
Rows 9, 12, 14 and 18 are marked for the reviewer. Classification only; no
source document was edited.

## M1 follow-up obligations

Recorded for the separate Type 2 RFC (coordinator, 2026-12-28). Cut 58
changes no metric or eligibility policy; the evidence shows all three
findings pre-existing and unchanged on the integrated tree.

1. **Incomplete sweep and training candidates keep finite Sharpe ratio and
   volatility.** Pre-existing, unchanged. The sweep fold withholds only
   annualized return for an INCOMPLETE candidate
   ([R/sweep.R:1851-1853](../../../../R/sweep.R#L1851-L1853), the same
   statement at base `R/sweep.R:1854`), while a committed run withholds all
   three ([R/backtest-results.R:445-446](../../../../R/backtest-results.R#L445-L446)).
   On the partial fixture the INCOMPLETE candidate's volatility
   0.00701132707962213 and Sharpe ratio 35.0805689620622 are identical on
   base and candidate in the sweep, the saved sweep and walk-forward
   training (compare-installs.csv, "M1 parity"; m1-partial-*.txt). Cut 58's
   displays keep it visible and labelled: the sweep print shows status
   INCOMPLETE beside the value, the review issue print reads
   `stop: valuation_horizon_exhausted`, and the comparison classifies the
   training score `incomplete`
   ([R/walk-forward-comparison.R:95-110](../../../../R/walk-forward-comparison.R#L95-L110)),
   never `observed`. Selection still never takes it (score-states W4).
2. **Dropping the status column bypasses the extraction and promotion
   refusals.** Pre-existing, unchanged:
   [R/sweep.R:555](../../../../R/sweep.R#L555) reads a missing status as
   `NA` and neither refusal fires (same line on the base). On both builds
   `ledgr_candidate()` extracts the INCOMPLETE and the FAILED rows of a
   sweep without `status`, and `ledgr_promote()` commits the INCOMPLETE one
   as an INCOMPLETE run (score-states M1-2a to M1-2c).
3. **The default wide-return projection includes incomplete histories
   without qualification.** Pre-existing, unchanged:
   [R/sweep-retention.R:291-312](../../../../R/sweep-retention.R#L291-L312)
   (line 295 is the same on the base) returns one column per candidate,
   `complete`, `incomplete` and `flat`, with no attribute or note marking
   the incomplete history (score-states M1-3).

Score-state accuracy: on every surface Cut 58 changed, the observed,
undefined, incomplete, withheld (training annualized return; test Sharpe
ratio on an INCOMPLETE test run) and failed states match the documented
definitions applied to the recorded rows, live and reopened; a FAILED
candidate is never shown as withheld, incomplete or `missing_criterion`, a
DONE one never as withheld, incomplete or failed, an INCOMPLETE one never as
failed, observed or undefined. Not built through the public API:
`unknown`, `missing_score` and `missing_criterion` (no public route writes
such sessions; the LDG-3430 topic tests cover them), a metric that errors
for a DONE candidate, and a committed FAILED run (`ledgr_run_open()`
refuses it with `ledgr_run_not_complete` on both builds).

## Findings

Each is a stop for the maintainer; no product code was changed.

1. **No printed route from an incomplete run to
   `summary(bt, what = "completion")` (LDG-3428 navigation, acceptance 5).**
   `print(bt)` of the INCOMPLETE run ends with
   `Use summary(bt) for metrics and evidence`; the summary print shows the
   Completion Evidence section but names no focused call; the only
   `what =` pointer printed is `summary(bt, what = "actions")`. No string
   `what = "completion"` exists in any print path in `R/` (only roxygen).
   revision60.csv N2-pointer. The value itself is right (N2-value).
   Question: does the acceptance require a printed pointer, or does the
   summary's own Completion Evidence section count as the route?
2. **No printed route from a reused selection to
   `wf$candidate_comparison` (LDG-3430 navigation, acceptance 5).** The
   walk-forward print of a session with a `previous` fold ends with
   `All folds and full labels: x$degradation; fold records: x$folds.`
   ([R/walk-forward.R:459-461](../../../../R/walk-forward.R#L459-L461)) and
   never names the comparison. The comparison itself is right: the reused
   fold's selected row has `selection_state` `previous` and
   `source_fold_seq` 1 (N4-state). revision60.csv N4-pointer.
3. **`ledgr_run_fills(bt)` and `ledgr_results(bt, "fills")` now differ in
   columns (LDG-3436).** The second leads with `run_id`; the first does not
   (it still returns the ten base columns). Round 3's
   `capture.R:258-262` asserts they hold the same columns, so the
   unchanged gallery capture stops on the candidate. The contract says
   `ledgr_run_fills(bt)` "eagerly returns the full fills-schema tibble"
   ([contracts.md#contract-result-fills-and-sweep-restoration](../../../../inst/design/contracts.md#contract-result-fills-and-sweep-restoration)).
   Either `ledgr_run_fills()` gains `run_id` under LDG-3436, or the
   maintained script's assertion is updated as LDG-3429 did for its focused
   calls; the dry run used `--shim-ldg3436` and the final qualification
   should run without it.

Not findings, recorded: return differences are not shown in any changed
print (degradation keeps the plain tibble); the summary's sizing, execution
and completion sections do not align their values, as on the base; the
overview decodes rows it does not use on stopped and declared-session runs
(WS3 and WS9 route); M1 findings (1)-(3) are pre-existing and unchanged.

## Deviations

- No R CMD build or check, pkgdown, whole suite or debug comparison ran
  (per the preparation brief; they belong to the final qualification).
- The gallery replay on the candidate used `--shim-ldg3436` (Finding 3).
- The read boundary resets the verified-snapshot cache before its reopened
  counts so the first `print(bt)` per store rehashes, as in the LDG-3427
  run; without the reset the five first `print(bt)` rows differ from the
  committed counts by one rehash.
- `revision62_rows.md` was drafted by a delegated agent from the CSV, both
  syntheses and the contract history, and spot-checked (rows 6 and 24
  against `contracts.md`).
- `total_return` is not an eligible walk-forward selection metric
  (LDG-3438), so the percentage checks on walk-forward prints use
  `annualized_return`.
