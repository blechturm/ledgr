# Cut 68 · WS130 · LDG-3455

Implemented on `2ff4dd1c` with Cuts 61, 62 and 67 integrated. Scope comes
from `43d4463b:dev/audit/ws11b/cuts/cut68.md`, its applied review dispositions
and the P5 maintainer acceptance. The independent Type 1 close review is
pending.

## Changes

| File | Proposal requirement |
| --- | --- |
| `R/walk-forward.R` | Record the fold sequence alongside each acquired handle. Build the public view directly from those handles and fold sequences after publication. The existing compact owner still unwinds acquired handles on errors. |
| `R/walk-forward-inspection.R` | Project the existing `DONE` and `PARTIAL` exposures with the same private list constructor. Fill slots by index with `[<-`. Check the stored prefix immediately after reading ordered fold rows, before any evaluation, score or linked run read. Open, by-ID folds, by-ID scores and extraction share that check. |
| `tests/testthat/test-walk-forward-fold-lifecycle.R` | Assert the published type, length, names, exact slots and lookup behavior against explicit expected exposures. Check verified copies, failed runs, scored and unscored stops, interruption and handle lifetime. Plant a gap in an otherwise coherent copy. |
| `tests/testthat/test-native-selection.R` | Extend the existing atomic publication witness with a last-append fault at the public entry point and check the prior publication and acquired handles. Reuse this topic's linked-evidence and promotion witnesses. |
| `tests/testthat/helper-data.R` and affected topic callers, plus `tests/testthat/helper-workloads.R` | Close owned backtest entries through a class guard. The carry-equivalence test removes slot names before row-binding two required fold series. |
| `dev/bench/timing/protocols/cut52-helpers-1/workloads.R`, `cut56-assembly/workloads.R`, `dev/bench/v0_2_3_cut51_portability/{admission,handoff}.R`, `dev/bench/v0_2_3_cut52_helpers/{composition,counts,draws}.R` | Migrate the maintained benchmark and portability readers to exposed-only iteration and counts where appropriate, and guard ownership on cleanup. |
| `dev/identity/{compare,selection-keys,store,trace}.R`, `dev/feature_parity/identity.R`, `dev/lean_core/parity/{loop_workloads,loop_workloads_slice5,o7_lookahead}.R` | Guard cleanup, and preserve the existing unnamed compact outputs of consumers whose projection is an available-test list or ID vector. |
| `man/ledgr_walk_forward.Rd`, `man/ledgr_walk_forward_open.Rd` | Regenerate the two help topics from their R sources. Document fold indexing, empty prefixes, `NULL`, failed-fold IDs, verified run reopening, iteration and ownership. |
| `vignettes/{walk-forward,causal-history}.{qmd,md}` | Teach the slot and recorded-ID distinction, read fills from exposed tests and guard handle cleanup in the authored examples. |
| `inst/design/contracts.md`, `NEWS.md` | Record the [fold-lifecycle rule](../../../inst/design/contracts.md#contract-execution-walk-forward-folds), classed refusal and public result-shape migration. |
| `inst/design/ledgr_v0_2_3_spec_packet/tickets.yml` | Mark WS130 and LDG-3455 `in_progress`. |

Runtime diff, excluding roxygen, is 7 insertions and 2 deletions in
`R/walk-forward.R`, and 14 insertions and 7 deletions in
`R/walk-forward-inspection.R`, for 21 insertions, 9 deletions and 12 net
lines. Including roxygen, the two files total 53 insertions and 15 deletions.
The accepted proposal specifies the two result constructors, a common
private constructor and one reader guard. It gives no numerical line
estimate. The only new per-fold writes are indices beside already acquired
handles. Reader validation compares one ordered sequence and list assembly
uses indexed vector operations. Stored schema, run and session identities,
exported names, public classes, execution, retry and publication paths are
preserved.

## Existing expectations changed

- The leading no-selection test formerly expected one compact entry and used
  index `1` for the second fold's economics. It now checks two recorded
  slots, verifies the explicit gap and reads the same economics at index `2`.
- The PARTIAL test formerly compared `unlist(reopened$test_runs)` with live
  IDs. It now checks each view's slot type, length, names and exact IDs
  separately against the fold records. This also covers a verified copy.

## Baseline replay

Replayed `43d4463b:dev/audit/ws11b/challenge/folds.R` on the integrated
baseline. The original replay reproduced the compact behavior, then stopped
at its pre-invocation control. That control replaced
`ledgr_walk_forward_run_or_open()`, the outer admission boundary under
WS122. A refusal there now escapes before publication. In a scratch copy
of the historical runner, moved only that fault to `ledgr_run_window()`,
the fresh-invocation boundary. The combined q4 installation matched the
`2ff4dd1c` source for walk-forward construction, inspection, run storage,
stored-clock derivation and promotion. The adapted replay completed with
debug on. It observed fold 3's run at numeric slot 2 live, reopened and
copied with the original moved. It also observed acceptance of the planted
`1, 3, 4` sequence. Its failed execution, intended-ID-only, failed scoring,
PARTIAL, interruption and rollback controls completed.

## Red and green witnesses

Used R 4.6.1 on Windows with `LEDGR_INTERNAL_DEBUG=1` before loading ledgr,
and `TMPDIR`, `TEMP` and `TMP` set to the cut's scratch directory. The
installed baseline used the combined q4 package. Candidate installation
used `R CMD INSTALL --no-multiarch --no-test-load` into the scratch library.
Test source was the working tree for both arms. Only affected topic files
ran. The targeted fault controls also used the candidate source directly.

| Witness | Installed baseline | Candidate |
| --- | --- | --- |
| All complete, previous selection and all unavailable | 12 failures. Complete results had no names. No-selection results lacked all explicit `NULL` slots. Observed live, reopened and copied. | All 46 assertions passed. |
| Terminal execution failure and restart | 6 failures. Reopened and copied results dropped the failed fold's required `NULL` slot. Existing failed-run and retry checks passed. | All 34 assertions passed. |
| One leading skip | 12 failures and the expected out-of-bounds error at the newly aligned numeric lookup. The baseline had only the compact test for fold 2 at index 1. | All 34 assertions passed. Fold 2's original opening, fills and equity matched. |
| Two leading skips and named/numeric ownership | 24 shape or lookup failures. Baseline numeric slot 2 exposed fold 4's test. Expected numeric and named ownership, names, count and explicit slot contents failed across all three views. | All 44 shape, lookup and intact-store assertions passed. |
| Gap in a copy | Four failures. Open, by-ID folds, by-ID scores and extraction accepted the planted hole. | All four entry points refused with `ledgr_walk_forward_evidence_invalid` and the contiguous-prefix message. |
| DONE plus PARTIAL, then PARTIAL with a score error | Three missing-names failures in each case across the three views. Two exposed records and the existing status/score distinction passed. | All 43 and 29 assertions passed respectively. |
| Interrupted after one completed fold, then before the first fold | Two missing-names failures in each case (reopened and copied). The empty prefix already had zero length and its names were `NULL`. | All 24 and 17 assertions passed respectively. The empty list has `character(0)` names and the completed prefix exposes only its committed fold. |
| Failed invocation and failed scoring after commit | 12 missing-slot, length and names failures on reopened and copied results. The intended ID without a run, the committed `DONE` run and the handle releases passed. | All 42 assertions passed. Both unavailable slots are explicit `NULL`s. |

The installed baseline had 80 failed expectations and one indexing error
in the fold lifecycle topic. All 841 native selection assertions passed,
including the augmented last-append rollback control.

Reverting both view constructors to compact accumulation, with the guard
in place, failed 24 two-leading-skip assertions and both empty-prefix
names assertions. Removing only the guard failed exactly four assertions,
one at each strict reader or extraction entry point. The fault runner
restored the candidate source bytes after each probe. After restoration,
the 48 two-skip and gap assertions and 17 empty-prefix assertions passed.

The final scoped result was **4,353 passed across 14 topics**, with zero
failures, errors, warnings or skips. The first worktree run used the C
locale and failed Unicode assertions in candidate evidence, native
selection and fold lifecycle. Those three topics were rerun with the
Windows UTF-8 locale on the installed candidate. The other eleven topics
passed in the worktree run.

| Topic | Passed | Topic | Passed |
| --- | ---: | --- | ---: |
| Candidate evidence | 457 | Native selection | 841 |
| Walk-forward fold lifecycle | 755 | Native sweep inputs | 408 |
| Native run parameters | 220 | Persistence connections | 29 |
| Persistence current format | 496 | Persistence completion evidence | 127 |
| Promotion commit and audit | 191 | Selection status and eligibility | 225 |
| Context pulse data | 262 | Execution and feature identity | 179 |
| Standard metrics | 90 | Scoring and feature start | 73 |

## Shared controls

- Cut 61's `retry.R --inject --require-preservation` and
  `later.R --require-preservation` passed on the installed candidate.
  Successful DONE and bar-clock PARTIAL retry reused committed tests
  without economic replay. Alternate-snapshot and late admission refusals
  preserved native session evidence. Interrupted restart reached 36 score
  rows, and rollback of the last append preserved prior rows, grid, run
  links and completion.
- Cut 67's `retry136.R` passed across the Cut 67 installation and this
  candidate. For each of the seeded and unseeded verified copies, the
  walk-forward and ordinary sweep promotions performed zero repeat fold
  executions. All three readers agreed, including compact audits, first
  timestamps, native evidence, bindings and reproduction keys. Changed
  audits and late selection evidence still refused. This repeats Cut 62's
  integrated promotion-equality control.
- The example extracted from regenerated `ledgr_walk_forward_open.Rd`
  executed on the installed candidate. The changed R sources, both Rd
  topics and both vignette scripts parsed successfully.

## Integrated revalidation

- After Cut 64, create new current-format stores and verify old-format
  refusal. Repeat all P5 shape, copy, gap, interruption and rollback
  witnesses. Recheck ordered identities, row and direct diagnostic provenance,
  and stale-rate refusals at the walk-forward and promotion boundaries.
  Exercise missing-Sharpe selection, PARTIAL rate withholding, the distinct
  DONE and INCOMPLETE scoring failures, and same-source retry and stopped-run
  reopening on both clocks. Include live, saved, reopened and copied evidence.
  Repeat the strict reader and compact promotion equality controls on
  same-format pairs. Recheck both help topics and the walk-forward vignette's
  selection, status, scoring and verified-open guidance against the new
  format and eligibility rules.
- After Cut 65, exercise return, equity and trade access by explicit run ID,
  including stopped and unavailable cases. Check wide refusals for mixed or
  empty eligible populations and ineligible IDs, ordered explicit subsets,
  named stopped trades with owner status, and zero trades versus unretained
  output. Include live, saved, reopened and copied evidence. Rerun the carry,
  recovery, failed-run and copied-store checks that read fills, equity and
  ledger through recorded test IDs. Recheck both help topics' examples and
  recorded-ID guidance, the walk-forward vignette's ID navigation, and the
  causal-history vignette's available-only fills and cleanup.
- On the final M1 pin, repeat the P5 and shared M1 witnesses. As WS11b close
  work, rerun the six task scripts (`workflows/task1.R` through
  `workflows/task6.R`) once and regenerate `inventory/exports.csv`. The
  starting inventory is `43d4463b:dev/audit/ws11b/m1_revalidation.md`.

## Deferred verification

The full suite, package build and check, and debug comparison are assigned
to the release lead's combined qualification. The development benchmark
callers and edited vignette scripts were syntax-checked. Benchmark runs and
full vignette rendering were outside this verification run. The working
tree remains uncommitted for the independent review.

## Close-review patches

- **Finding 1.** Restored `invisible(lapply(wf$test_runs, close))`. The
  entire registered Cut 56 workload matches `2ff4dd1c` byte for byte,
  including `assembly_run()` and both closes inside the warm and cold clocks.
  The frozen walk-forward fixture requires two completed tests. Fold 1
  selects from training and fold 2 carries that selection, so both slots
  contain backtest handles and the original close call works. Cut 52's
  timed region also matches `2ff4dd1c` byte for byte. Its filter runs after
  elapsed time is captured and preserves the unnamed economic digest input.
- **Finding 2.** Expanded the Cut 64 and Cut 65 revalidation checks and
  recorded the six task replays and export inventory as WS11b close work
  on the final M1 pin. Cross-checked the list against the close review,
  the M1 revalidation inventory and the Cut 65 remaining proposal.
- **Finding 3.** Release lead's combined qualification q9 on 2026-12-29,
  candidate pin `672147a9` (integration `2ff4dd1c` plus this cut).
  `R CMD build` exit 0; tarball `ledgr_0.3.0.tar.gz`, SHA-256
  `f314a45541dba28fa2855a341ca5f7df51ed8b70ae811444180cdce8b1100345`.
  Windows `R CMD check --no-manual --no-build-vignettes`, whole suite,
  debug on, R 4.6.1: **Status: OK**, no warnings or notes. WSL Ubuntu
  24.04 check on the same tarball, R 4.6.0, debug on, DuckDB 2.0.1:
  **Status: OK**. Fresh install exit 0. `tools/debug-comparison.R`:
  identical, 12 workloads and 63 compared outputs. Record:
  `dev/release/v0.3.0/qualification_q9.md` on `plan/release-v0.3.0`.
  This replaces the deferral under "Deferred verification" above.
- **Finding 4.** The lifecycle test title names numeric and named ownership
  and refusal of a fold gap. A byte comparison confirmed that only the
  title changed. Ran `test-walk-forward-fold-lifecycle.R` once with R
  4.6.1 and `LEDGR_INTERNAL_DEBUG=1` before loading the installed candidate.
  All 755 assertions passed with zero failures, errors, test warnings or skips.
  R emitted startup locale warnings and the runner selected a Windows UTF-8
  locale before loading ledgr.
