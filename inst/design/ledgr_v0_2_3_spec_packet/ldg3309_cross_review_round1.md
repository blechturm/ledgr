# LDG-3309 cross-review, round 1

Bundle: persistence, documentation, verification (Codex). Commits b78b7aac (mined
lists) and 95d6a792 (tests), on 501a9cac. Reviewer: Claude, Type 1, fresh context.
Work was read-only on the worktree. Probes ran on scratch copies of `tests/` (plus
`man/`, `vignettes/`, README and NEWS), against the frozen library in `cut30-shared/lib`.

## Verdict: CHANGES_REQUIRED

Findings 1 to 6 need changes. Findings 7 to 10 are minor, and the patch is given
where it is one line. The two failures already with the maintainer
(test-documentation-indicators.R and test-persistence-run-discovery.R:68) are not
reported again.

### 1. The example-style test errors under R CMD check

`tests/testthat/test-documentation-example-style.R:6` reads
`file.path(root, "README.Rmd")`. `.Rbuildignore` excludes `^README\.Rmd$`, so the
`00_pkg_src/ledgr` tree that `documentation_root()` finds under R CMD check has no
README.Rmd. `readLines` then errors. Probe: delete README.Rmd from a scratch root and
run the file. The test errors with "narrative examples use base pipes ..." (err=1).
The evidence says the package check is still pending, so this was never exercised.
The published README.md has no `%>%` (checked).

Patch, line 6:

    paths <- c(file.path(root, "README.md"), list.files(file.path(root, "vignettes"),

### 2. Run-discovery prints, summary and prefix metrics: nothing fails when they break

The mined list keeps "Incomplete metrics expose prefix return/drawdown and withhold
annualized metrics; completion prints before identity". `contract-persistence-run-discovery`
binds `summary.ledgr_backtest()`, `ledgr_compute_metrics()` and `print.ledgr_run_info()`.
Each probe below planted a fault in the scratch test process. The whole bundle still
passed, apart from the two known failures:

- `registerS3method("summary", "ledgr_backtest", function(object, ...) cat("Closed Trades\n"))`:
  summary prints no metrics, no withholding and no achieved-window heading. It passes.
  The only summary assertion is `expect_output(summary(again), "Closed Trades")`.
- `registerS3method("print", "ledgr_run_info", function(x, ...) print(unclass(x)[rev(names(x))]))`:
  identity is printed before completion. It passes, because no test prints run info.
- Wrapping `ledgr_compute_metrics` so that a withheld result also sets
  `total_return` and `max_drawdown` to NA: it passes. The first-pulse case checks
  only the withheld attribute and the three annualized NAs.

Fix: add one INCOMPLETE case to test-persistence-run-discovery.R whose prefix has a
real drawdown. For example, closes 10, 8, then missing, with two shares and cash
100: equity 120, 116, so total return -1/30 and drawdown -4/120. Then:

- Assert `ledgr_compute_metrics()` total_return and max_drawdown against those hand
  values.
- Assert the annualized fields are NA.
- Assert the `summary()` output withholds the annualized lines (match "withheld")
  and still shows total return.
- Assert that in `capture.output(print(info))` the first completion line comes
  before the first identity line. Compare positions of lines; do not pin prose.

The run-list print's achieved-prefix label and "no execution mode in
`ledgr_run_compare()`" are also untested. Either add them here or name them in the
evidence with their owner (LDG-3308 if results owns the compare surface).

### 3. Corruption of the same store after a cached validation is not exercised

The mined list keeps "Same-path corruption after validation is retained as its
consequential safety behaviour." The test at test-persistence-current-format.R:111
calls only the exported `ledgr_validate_schema()`, which has no cache. The store
openers use `ledgr_validate_schema_once()`, cached by
`ledgr_schema_validation_signature()`.

Probe: `assignInNamespace("ledgr_schema_validation_signature", function(con) "constant", "ledgr")`.
With that, every later open skips validation. The whole bundle passes (known
failures only). I confirmed the product behaviour directly: `ledgr_db_init()` twice,
drop `idx_snapshot_sessions_close`, then `ledgr_db_init()` again refuses with
"Schema catalogue mismatch: missing index ...".

Patch: add this block at the end of the `validation detects a changed catalogue ...`
test.

    # A public open after a successful one must notice a later change to the same file.
    path <- tempfile(fileext = ".duckdb")
    DBI::dbDisconnect(ledgr::ledgr_db_init(path), shutdown = TRUE)
    opened <- ledgr::ledgr_db_init(path)
    DBI::dbExecute(opened, "DROP INDEX idx_snapshot_sessions_close")
    DBI::dbDisconnect(opened, shutdown = TRUE)
    expect_error(ledgr::ledgr_db_init(path), "missing index snapshot_sessions.idx_snapshot_sessions_close", fixed = TRUE)

### 4. The required executed documentation examples are not tied to the documentation

The ticket scope says "retain ... required executed examples".
`contract-documentation-strategy-context` requires the strategy-authoring
documentation to carry executed examples for these five patterns:

- equal-member allocation
- a predicate with a held nonmember
- a momentum hold on missing input
- deliberate zero weights
- stateful entry and exit

It also requires the causal-history article to teach "with executed output".

- `test-documentation-strategy-context.R:69` ("allocation, missing-input hold, zero
  weights and stateful exits produce hand targets") writes its own strategies and
  calls the helpers directly. It never reads `strategy-development.qmd` (or wherever
  those examples live). Deleting the examples from the article passes. This is a
  test of the strategy helpers, which is LDG-3307's topic, and it overlaps that topic.
- Probe: insert `#| eval: false` under `#| label: portfolio` in causal-history.qmd
  and under `#| label: strategy` in minimum-variance.qmd. The file still passes
  (4/4), because the test parses and evaluates the chunk itself.

The archived check, "Checked article sources execute every chunk", refused
`eval: false` and `error: true` in the contracted articles. The mined list rejects
it as "exact chunk syntax", but the contract requires executed examples.

Fix:

- Restore a narrow check that the contracted articles (causal-history,
  strategy-development, minimum-variance) have no `eval: false` or `error: true`
  chunk option.
- Evaluate the strategy-development examples from their labelled chunks with hand
  targets, as the minimum-variance case already does.
- Drop the hand-written helper test, or move it to LDG-3307.

### 5. Schema-validation refusals accept any error, and the kept nullability case is missing

At test-persistence-current-format.R:120, `expect_error(ledgr:::ledgr_validate_schema(con))`
has no class and no message. An unrelated error would pass, for example the store
gate firing, or a mock error. The mined list keeps "nullable columns, changed checks"
but no case covers them. The product gives specific messages (checked):

- "Missing table: run_diagnostics"
- "Missing columns in runs: label"
- "Schema catalogue mismatch: missing index snapshot_sessions.idx_snapshot_sessions_close."
- "Expected NOT NULL constraints missing for runs: status" (after `ALTER TABLE runs ALTER COLUMN status DROP NOT NULL`)

These conditions are unclassed, so match the message. Patch, lines 112-120 of the
file (the `for (sql in ...)` loop):

    for (case in list(c("DROP TABLE run_diagnostics", "Missing table: run_diagnostics"),
      c("ALTER TABLE runs DROP COLUMN label", "Missing columns in runs: label"),
      c("ALTER TABLE runs ALTER COLUMN status DROP NOT NULL", "Expected NOT NULL constraints missing for runs: status"),
      c("DROP INDEX idx_snapshot_sessions_close", "missing index snapshot_sessions.idx_snapshot_sessions_close"))) {
      local({
        con <- disposable_connection()
        ledgr:::ledgr_create_schema(con)
        expect_true(ledgr:::ledgr_validate_schema(con))
        DBI::dbExecute(con, "INSERT INTO runs(run_id, created_at_utc, status) VALUES ('kept', CURRENT_TIMESTAMP, 'CREATED')")
        DBI::dbExecute(con, case[[1L]])
        expect_error(ledgr:::ledgr_validate_schema(con), case[[2L]], fixed = TRUE)

The rest of the block is unchanged.

### 6. The store-gate route list is narrower than the census it replaces

`contract-verification-store-and-codebase-gates` says every package entry that
opens, accepts, borrows or attaches a store checks version and fingerprint first.
The source census is correctly retired. Its runtime replacement
(test-verification-store-and-codebase-gates.R:36) covers run_list, run_info,
run_open, results, run_label, snapshot_open and run.

It does not cover these entries, which the archived block (LTB-0262) named:

- `ledgr_snapshot_info`
- `ledgr_valuation_summary`
- `ledgr_corporate_action_summary`
- `ledgr_state_reconstruct`
- the tag and archive writers
- `ledgr_sweep`
- the held-store path (`ledgr_store_hold`)

A route that bypassed the gate on any of these would pass. Fix: add those calls to
the same test. It costs no new run: the store and `bt` already exist, and a held
store needs one `ledgr:::ledgr_store_hold(path)` before the marker is deleted.

### 7. The evidence overclaims the checkpoint boundary

Probe: `assignInNamespace("ledgr_checkpoint_duckdb", function(con, strict = FALSE) invisible(TRUE), "ledgr")`.
All persistence files pass. The "fresh connection" reads happen in the same
process, so they see committed rows with or without `CHECKPOINT`. The mined bullet
says the test "protects the checkpoint boundary". Reword it as an unobserved review
gap, like the extension-directory gap already recorded. The test should stay as a
visibility test.

### 8. A print text pin that no contract requires

test-verification-terminal-and-snapshot-gates.R:222 pins
`"3 candidates attempted: 1 done, 1 incomplete, 1 failed"`. The contract requires
the counts to be reported, not this phrase, and the selection surface belongs to
LDG-3304. Assert the counts as values, or drop the line. The `status` assertion on
line 221 already shows the mix.

### 9. Fixture location

The two schema CSVs and `PROVENANCE.md` sit at the `tests/testthat/fixtures/` root.
`tests/README.md` puts fixtures under `fixtures/<topic>/`, each folder with its own
PROVENANCE.md. Move them to `fixtures/persistence-current-format/` (the Git blobs
are unchanged) and update the two `test_path()` calls.

### 10. Mined-list and evidence accuracy (minor)

- "Seven named regressions ... belong respectively to" names six owners for seven
  items.
- These archived behaviours are not triaged: the heavy block
  test-backtest-lifecycle.R:97 (the durable safety net checkpoints and messages),
  and the two archived test-persistence-durability.R warmup-summary cases
  (lines 161 and 241; probably another topic's, but they need a named owner).
- The restart clause of contract-persistence-fold-evidence on corporate-action
  entitlement (Cut 12 LDG-2993) is neither tested nor named with an owner.
- The terminal-disclosure bullet in the mined list says "kept" for "frozen equity
  is described as estimated, never exact". The later counts bullet moves it to
  review. Fix the first bullet so the two agree.
- The indicators test checks only indicators.qmd for retired links. The contract
  says "installed documentation", so it should also cover `man/*.Rd` and the other
  vignettes. The test already fails for the maintainer; this is about the scope
  of the check once it is fixed.
- The terminal-disclosure test searches all of NEWS.md, not the current release
  section.

## Accept as-is

- The file split: sixteen files, one per contract rule group, each named after
  its anchor. Decision 6 allows a single group per topic, so this is not finer
  than it permits. Release Gates has no file, with a stated reason.
- Helpers: the `helper-data.R` additions only build data, locate fixtures or
  manage a connection. There is no engine, cache, record format or observer.
- Mocks either provoke failures at DBI or ledgr boundaries or act as tripwires
  (`ledgr_fold_envelope` stopping). None supplies an asserted value. The tripwire
  targets have a single call site (R/fold-engine.R:224).
- No source parsing, function bodies or namespace census. The retired census
  claims are rejected with reasons.
- The eight terminal scenarios are present as runtime cases with hand values. Case
  seven checks clean, restarted and reopened runs against each other.
- Fingerprint membership, types and versions come from an independent literal
  list. Radix bytes are compared across locales.
- Staged-worker refusals: missing, stale, and altered snapshot, policy, axis,
  owner and version.
- The authored context table is compared in both directions inside real
  bar-native and declared-session callbacks. Probe: making the callback stop on
  the empty-axis pulses fails the test, so those pulses are really exercised.
- The early-exit, rollback, restart and recovery cases: hand arithmetic and the
  restore-between-corruptions pattern are sound.
- Counts verified: 1,406 lines and 51 tests in sixteen files; `helper-data.R`
  grows from 29 to 68 lines. The fixture blobs match the stated hashes. The mined
  list (b78b7aac) was committed before the tests (95d6a792).

## Elapsed time per file (Windows, shared host, other bundles running)

| File | Tests | debug 0 | debug 1 |
| --- | --- | --- | --- |
| documentation-discovery | 1 | 0.4 s | 0.2 s |
| documentation-example-style | 2 | 1.3 s | 1.4 s |
| documentation-indicators | 1 (known failure) | 0.1 s | 0.3 s |
| documentation-strategy-context | 4 | 7.8 s | 8.2 s |
| documentation-terminal-disclosure | 1 | 0.1 s | 0.1 s |
| persistence-completion-evidence | 3 | 5.4 s | 5.8 s |
| persistence-connections | 5 | 9.2 s | 9.6 s |
| persistence-current-format | 6 | 2.0 s | 2.2 s |
| persistence-durability | 2 | 1.9 s | 2.1 s |
| persistence-fold-evidence | 4 | 4.4 s | 4.7 s |
| persistence-run-discovery | 3 (known failure) | 3.2 s | 3.8 s |
| persistence-run-lifecycle | 2 | 3.5 s | 3.3 s |
| persistence-snapshot-workflows | 2 | 1.3 s | 1.6 s |
| persistence-telemetry-and-recovery | 3 | 4.6 s | 5.1 s |
| verification-store-and-codebase-gates | 4 | 1.2 s | 1.1 s |
| verification-terminal-and-snapshot-gates | 8 | 18.1 s | 18.6 s |

There were no errors and no skips in either mode. The only failures are the two
known ones.

## What I checked

- The ticket scope, the LDG-3303 acceptance list, Cut 30 decisions 1/4/5/6,
  tests/README.md, and the bundle's seventeen rule groups in contracts.md.
- The mined list against the archived files and the claims and heavy blocks in
  mining_sources.md.
- Every new test file and helper line by line.
- Fault probes with exact plants, listed in findings 2, 3, 4 and 7, plus the
  empty-axis callback probe and the README.Rmd-absent probe.
- Direct product checks of validation messages and of reopening the same file.
- Per-file runs with debug 0 and 1.
- Count, line and fixture-blob verification, and commit order.
