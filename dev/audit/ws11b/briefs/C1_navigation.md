# WS11b agent C1: walk-forward navigation, resource ownership, promotion provenance

Agent-drafted by Claude from the maintainer's brief. Read
`E:/ledgr-tmp/ws11b/briefs/common.md` (binding) and the maintainer brief.

You own maintainer-brief **C1, C2 and C4**. Area folder:
`dev/audit/ws11b/navigation/`; scratch `E:/ledgr-tmp/ws11b/navigation/`.

- **C1:** build one disposable walk-forward fixture set that exercises every
  case the brief lists (multiple folds; a fold without a test; previous-
  selection reuse; failed evaluations; a scoring failure after successful
  execution; partial test runs; live and reopened). The Cut 58 tests
  (`tests/testthat/test-walk-forward-fold-lifecycle.R`, the
  `terminal_settlement_book()` and `comparison_states_book()` fixtures) and
  `dev/audit/cut58/ws119/score_states.R` show how to produce these states
  through public calls; reuse their recipes in your own scripts (do not
  source test helpers). Establish the shortest public route from a fold to
  its selected training candidate, its held-out evaluation, the actual
  held-out backtest handle and that run's fills, performance, completion and
  decision evidence, live and after `ledgr_walk_forward_open()`. Map the
  relationship between `wf$test_runs` (structure, naming, ordering),
  `wf$candidate_comparison$test_run_id`, `fold_seq` and `ledgr_run_open()`.
  Evaluate existing recipes before judging whether a fold-to-run operation is
  justified.
- **C2:** how resources of a walk-forward result are released, live and
  reopened: `invisible(lapply(wf$test_runs, close))` and alternatives;
  borrowed vs owned handles, partial failure, repeated close, handles opened
  separately; what the help and vignettes teach. Judge whether `close(wf)`
  would solve a demonstrated problem. Do not implement it.
- **C4:** from a promoted run (from a sweep and from a walk-forward fold),
  establish what `ledgr_promotion_context(bt)` and
  `ledgr_run_promotion_context(ex, run_id)` each give for every item the
  brief lists, and what needs nested traversal. Keep the compact audit and
  the saved sweep distinct; test a recorded source sweep ID whose sweep was
  never saved or is not reopenable.

M1 owns safe walk-forward retry, verified incomplete-run reopening and
candidate admission/promotion eligibility: read their accepted decisions
from the M1 branches and tag dependent findings.

Deliver `README.md` with the findings table first, the verified shortest
public recipes (for the WS12 handoff), the C1 fold-to-run assessment, the C2
ownership assessment and the C4 comparison table, then the evidence index.
