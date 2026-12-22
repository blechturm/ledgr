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

## WS85 pre-activation verification at 8677f34a

Installed the product files from git archive with R CMD INSTALL
--no-multiarch --no-html --no-docs -l <arm-lib> <archive-root>.
The five installed topics in tickets.yml cover original public behaviour
and the added internal tests. Rscript --vanilla, fresh processes as above.

- Run `providers.R nnet` and `providers.R mgcv`. Both orders passed.
  The two recorded multinom exports survived reconstruction and
  re-admission. Missing, changed, omitted and wrong exports refused.
- Run `boundaries.R internal`. All 37 cases passed. In particular
  dplyr's lag and setdiff refused while the qualified functions ran through
  analysis. Preflight read neither user binding. No fingerprint or registry
  invocation is reachable from this internal check.
- Run `locale.R write <dir> utf8`, then write ascii, read utf8 and
  read ascii using the same directory per OS, LC_ALL set before launch.
  All eight passed on Windows R 4.6.1 (English_United States.utf8, C)
  and Ubuntu-24.04 WSL R 4.6.0 (C.UTF-8, C), DuckDB 2.0.1.
  In the first Windows probe readRDS itself converted symbol names to
  ASCII lookalikes under C. The corrected probe keeps text as raw bytes
  and constructs the original symbols before switching the probe back to C.
  The package changes no locale. RDS is only test transport.
- Run `corpus.R <same-archive> <after.csv> internal` then
  `classify.R <before.csv> <after.csv> corpus-85.csv`. No historical
  refusal became admissible. Tests 406/15/98, vignettes 51/4/7, research
  7/0/0. Of 41 new refusals, 38 test closures write to outside observers,
  one uses a string callback and two examples rely on captured_threshold
  or a masked setdiff. Keep the fixtures and expected observations intact
  at activation. Replace external observers with explicit local checks,
  outcomes or ordinary R conditions caught by the test. Use a function
  value in sapply, params for the threshold, and base::setdiff. Retain
  separate negative controls. Conditional locals used later on the same
  branch and values defined in both arms now pass. The plain numeric
  fallback forwarded through a second function was caught in author review
  and now refuses even if the first callable formal is declared earlier.

### Cost offsets to verify on activation

Run `components.R components-85.csv` with debug off. Three wall batches
per case, medians per call, separate from the timing windows. The old
public preflight and new internal preparation were both present on the
same installed build. Inclusive times overlap. No speed claim follows.

- Ordinary preflight 2,575 microseconds, internal preparation 1,117.
  Replace separate tree scans and repeated symbol searches. Signal
  inner preparation 1,082. For construction, reuse snapshot admission
  proof within the held operation and eliminate redundant connection
  and store checks (six marker reads and four connection lookups).
  Never reuse a previous operation's admission.
- For run, repeat, signal execution and promotion, carry prepared code
  and identity in place of re-analysis, fingerprint and capture. The
  baseline counts for ordinary runs are 2/1/3 preflights for fresh,
  repeat and promotion and one registration apiece. For signals also
  eliminate the fingerprint of the outer wrapper and repeated settings
  discovery. Recheck providers and versions on entry. Plain binding check
  13 microseconds, one median binding 67, one yyjsonr requirement 42.
- Worker setup and sweep share one admitted definition and verified
  requirement set instead of discovering and attaching dependencies and
  running two parent preflights. Keep fresh verification on each worker.
  Replace per-candidate signature and schedule extraction (10 and 11
  calls at eight rows) with prepared values and compact comparisons.
  For walk-forward remove five preflights and repeated invariant
  construction across training and test. Preserve seed and row checks.
- For save, group identical provenance and risk evidence (63 storage
  JSON calls, 18 risk validations on eight rows). Reopen by decoding
  identical bytes once (45 nested JSON reads). For selection reuse
  validated parent evidence within extraction and avoid repeated row
  slicing and scalar conversions. Detached rows need independent checks.
- For inspection remove duplicate current-store reads within one open
  and decode only required fields once. Trusted recovery also replaces
  global search and rebuild (1,125 microseconds) with recorded providers,
  one parse (14) and one build (4). Re-admitting the resulting function
  separately cost 1,296. For repair reuse the same fresh proof within
  one transaction and avoid nested opens. No cache across operations.
- These are candidate offsets. Each activation must still measure calls
  and costs on both arms and pass every applicable M1 gate. The profile
  and new-operation obligations remain with the corresponding close.

### Seven shapes and macro rule 17, amended

1. **One-row frame per element, bound at the end.** No row construction.
2. **Full-table subset inside a loop over ids.** No table or ID scans.
3. **Per-element parsing or formatting where a vectorised call exists.**
   One parse per admitted definition. The source walk includes defaults.
4. **Per-row JSON on repetitive strings.** No JSON added here.
5. **Work computed and discarded, or recomputed on every call.** One
   static analysis and one isolated closure per prepared definition.
   Recheck the live lexical chain on admission, never cache user bindings.
6. **Quadratic validators.** One queue entry per callable formal. Scope
   walk and provider checks depend on code, independent of market size.
7. **Scalar writes into an environment-held vector.** No pulse buffers.
   The short-lived scope frames record local names and calls only.

No changes on the fold, per-pulse, per-fill or result-reader paths.
The existing public checker accepts either qualified-call representation
through a length check. Activation is deliberately deferred to WS86.
