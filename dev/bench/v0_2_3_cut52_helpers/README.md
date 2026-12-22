# Cut 52 executable checks

The reference is 19c05266c99693b8524e58fd34af0d61e86d17bb. Install from
that archive into a separate library, set R_LIBS to the library before
launch (also used by descendants), set LEDGR_INTERNAL_DEBUG=1 except for
measurement, and run from the project root on Windows R 4.6.1, DuckDB
2.0.1, LC_ALL=English_United States.utf8. Use fresh Rscript --vanilla
processes. Paths below are relative to dev/bench/v0_2_3_cut52_helpers.
Never use a user store. The historical probes must run against the
unchanged package, including the matching examples and tests.

## Independent expectations

- `economics.R base` creates economics.txt only when absent. Reruns and
  `economics.R candidate` compare it. Buy at the second open (11), keep
  the holding through 18 with no costs. Cash is 1,000 minus 11 per share,
  gain is 7 per share. All nine decisions are due. Compare fills, events,
  holdings, full equity path, returns, trades, diagnostics, availability
  and completion, removing only the run ID and its checked event prefix.
  Sweep goals 1 and 2 have actual seeds 418239842 and 268182537 and end
  at 1,007 and 1,014 for one and two workers. Check the promoted second
  row against direct execution. Alter a trade, format marker, decision
  count and selection and fire a sentinel. Each check must detect its fault.
  The independent wrong-shape sentinel in risks.R tests actual evaluation.
  The ordinary base run on the nine bars had store 130, snapshot
  2faf2c81f88e4518b4f92327b914e902b2b64bc0634d4db406e83036e3c81e27,
  config 61b88e5daddf446f7aecca7e4728fe8abd7a0261a4ac1ee32c298dde0b07b4aa
  and text 8e0e190bb38acca132d6b77b44aa782f41655a3007ba8d48646613308a566ca0.
  Its observed telemetry elapsed_sec was 0.88, outside the speed gate.
- `boundaries.R base` reuses all 16 original author definitions by name.
  Match the archived tiers and require the Stage 8 private fallback to
  trade two vs one after isolation. Two binding reads on base.
  `risks.R` reproduces the wrapper marker, source, key, trusted-call,
  promotion and repeated audit defects. In a disposable store the base
  inspector leaves a marker absent. The trusted route writes it before
  reporting wrong shape. Neither failure is a candidate expectation.
- Under dev/spikes/strategy_helpers, `check.R` reproduced the package
  cases including changed, absent and restored versions.
  `response_review_probe.R --check` matched the archive.
  `response_review_probe.R --check --gut` diverged as intended on
  author.csv, recovery.csv and workers.csv. Qualifying lag changed
  recovery from two shares to one and two-worker equity from 1,014 to
  1,007. See the cut's baseline fields for topics and Cut 51 commands.
- `corpus.R <archive> <report.csv> base` over tests/testthat, vignettes
  and dev/spikes/research_ux at the reference pin found 588 literal
  definitions. Tier 1/2/3 counts were 441/19/59 for tests, 51/6/5
  for vignettes and 7/0/0 for research. This static cross-section cannot
  reconstruct each original enclosure. Compare the same sources under
  `internal` and `public` and use live controls for actual captures.
- `counts.R <csv>` with debug off counts parent calls outside measured
  records. It uses the 252-session timing book, one and eight candidates,
  and the first walk window. Worker bodies require separate evidence.
  See counts-base.csv for the reference. Zero counts include absent work
  only for traced names. The preflight, fold and store checks are positive
  controls for the tracing mechanism.

## Consumer inventory at the reference

- R/experiment.R:260,333 validates signature. R/backtest-config.R:34-49,
  R/strategy-provenance.R:59-80 and R/strategy-fn.R:4-15 capture,
  preflight, fingerprint and register. R/backtest-runner.R:653,1039-1044
  rechecks and retrieves. R/determinism.R:48-61,137-171 also feeds
  feature and indicator identities. Keep those consumers separate.
- R/sweep.R:193,323,513-558,602-625,813-830,1732,2128,
  R/parallel-workers.R:108-115 and R/promotion-context.R:7-48,81-104
  cover worker dependencies, selection, reproduction and promotion.
  R/sweep-persistence-schema.R:25,92,313 and
  R/sweep-persistence.R:376,497-531,574-598 own saved parents and rows.
  R/strategy-extract.R:13,157,238-281 covers inspection and trust.
- R/walk-forward.R:492-529,1101, R/walk-forward-identity.R:1,35-54,
  R/walk-forward-inspection.R:223-240,304,385-423,460-469,838 and
  R/rng.R:128-135 cover candidate seeds, sessions and extraction.
  R/experiment-store-schema.R:1-4, R/store-gate.R:151-185,
  R/promotion-context.R:1 and R/walk-forward-folds.R:1 pin formats.
  Follow tests/testthat/fixtures/persistence-current-format/PROVENANCE.md
  and the literal marker checks in test-verification-store-and-codebase-gates.R.
  Refusal fixtures also live in strategy-surface and fold-pulse-seeds.
- Live captures and string function arguments in strategy-reproducibility,
  strategy-preflight and parallel sweeps, the provenance corruption
  fixtures, candidate, promotion, walk-forward and persistence topics
  need paired refusal and valid controls. Check the masked setdiff in
  strategy-authoring-tools.qmd and captured_threshold in reproducibility.qmd.
  The private H1 consumer uses a qualified monthly strategy. Rebuild scratch
  inputs per arm. Keep vendor data and local paths out of public evidence.
  Never change the archived strategy-helper studies or historical gates.
