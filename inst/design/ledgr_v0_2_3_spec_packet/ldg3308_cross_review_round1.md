# LDG-3308 "Topics: results and public names" — cross-review round 1

Reviewer: Claude (fresh context), Type 1. Bundle by Codex. Worktree
`C:/Users/maxth/ledgr-wt/cut30-ldg3308`, range 501a9cac..f14e8aee (mined lists
0b8c1f71 and 5f4e4eb1, tests f14e8aee). Frozen product at `cut30-shared/lib`.
Nothing in the worktree was edited. Probes ran in scratch copies made with
`git archive f14e8aee tests` (the same as the worktree apart from line
endings). Each copy had one product fault planted by `assignInNamespace` in a
scratch helper. After the coordinator's note about the shared `probe/` folder,
every probe was run again from a new `ldg3308_` scratch directory. The results
below come from that second run.

## Verdict: CHANGES_REQUIRED

The bundle is mostly sound. The tests are plain, inputs are small, the
arithmetic is done by hand, nothing touches the product, and the helpers only
build data. But seven planted product faults pass all 60 tests. Each one breaks
a contract clause, or a behaviour the mined list calls "kept", that no test
checks. The patches below close all seven. I applied them to a scratch copy:
the four changed files pass with debug 0 and debug 1 (26 tests and 248
expectations each, 30.1 s and 28.3 s), and each of the seven probes now fails a
test.

### Counterexamples (each passes all 12 bundle files)

| Probe | Planted fault | Clause broken |
| --- | --- | --- |
| kratio | `ledgr_k_ratio_candidate_row`: `k_ratio <- raw_k_ratio` (adjustment dropped) | Validation Diagnostics: K-Ratio "applies the published observation-count and periodicity adjustment" |
| dsrdefault | `ledgr_dsr` with `effective_trials = NULL` uses the candidate count, not clustering | Validation Diagnostics: "When `effective_trials` is omitted, the count comes from `ledgr_effective_trials()`" |
| headline | The headline shows NONE for a MODELED run and MODELED for a NONE run | Corporate Actions: output labels `MODELED` / `NONE` |
| terminalchoice | `terminal_outcomes$assumption` is set to "declared", `source` to "scheduled_evidence" and `terminal_event` to "acquired" | Corporate Actions: the `terminal_outcomes` table lists source, terminal event, matched label, choice, and declared or default |
| runinfo | `ledgr_run_completion_info_from_rows`: `last_executed` set equal to `last_fully_valued`, requested end set equal to achieved end, affected IDs empty | Completion: "Every run exposes requested and achieved windows ... last fully valued and executed times ... affected instrument IDs" |
| valfields | `ledgr_valuation_summary`: longest stale age 0, longest freeze 1, max frozen gross value and weight 0 | Corporate Actions: the valuation summary reports "longest stale age and longest freeze, maximum frozen gross value and equity weight" |
| refusalprint | `print()` and `summary()` drop both refusal-count tables | Corporate Actions: "`print()` and `summary()` show both counts" (the archived named regression at test-fold-corporate-actions.R:1535 checked this) |

Probes that the tests catch: `time_in_market` changed from `>` to `>=`
(trade-statistics), and the assumption warning removed from print and summary
(two corporate-action tests).

## Findings

1. **test-validation-diagnostics.R:77-84.** With `periods_per_year = 16` and
   n = 4 the adjustment factor sqrt(16)/4 is exactly 1, so `k_ratio` equals
   `raw_k_ratio` and probe kratio passes. The archived test used 252. Patch:
   replace `periods_per_year = 16` with `periods_per_year = 4`, and replace the
   `row$k_ratio` line with:
   ```r
   # Kestner 2013 adjustment: raw * sqrt(periods_per_year) / n = raw * 2 / 4.
   expect_equal(row$k_ratio, 0.029 / sqrt(0.000007) / 2, tolerance = 1e-12)
   ```
2. **test-validation-diagnostics.R:70-72.** With two uncorrelated candidates,
   the clustered count equals the candidate count, so probe dsrdefault passes.
   Add after line 72:
   ```r
   # A scaled twin of `a` clusters with it: three candidates, two trials.
   twins <- ledgr::ledgr_return_panel(cbind(panel$matrix, a2 = panel$matrix[, "a"] * 1.5))
   expect_identical(ledgr::ledgr_dsr(twins)$summary$effective_trials, rep(2L, 3))
   expect_identical(ledgr::ledgr_dsr(twins)$summary$raw_trials, rep(3L, 3))
   ```
3. **test-corporate-actions-and-valuation.R:84-93.** Only the NOT SUPPLIED and
   UNSUPPORTED headlines are checked, so probe headline passes. Add inside the
   loop after the `gross_cash_posted` line:
   ```r
   expect_true(any(grepl(if (qty == 0) "Economic events: NONE" else "Economic events: MODELED",
     capture.output(print(bt)), fixed = TRUE)))
   ```
4. **test-corporate-actions-and-valuation.R:161-165.** Of the terminal-outcome
   fields, only the label, price, proceeds and P&L are checked. The evidence
   says "choice source" is kept, but it is not checked, so probe
   terminalchoice passes. Add after the `assumption_label` line:
   ```r
   expect_identical(unlist(report$terminal_outcomes[1L, c("source", "terminal_event", "matched_label", "choice",
     "assumption")]), c(source = "lifetime_terminal", terminal_event = "bankruptcy", matched_label = "default",
     choice = "write_off", assumption = "default"))
   ```
5. **Completion clause not tested.** No test reads the windows, the last
   valued or executed times, or the affected IDs from `ledgr_run_info()`, so
   probe runinfo passes. Add to test-completion-and-valuation-disclosure.R
   test 1, after the `stop_reason` line (the values are from the frozen
   product: the refused run on B):
   ```r
   info <- ledgr::ledgr_run_info(fixture$snapshot, "refuse")
   at <- function(x) as.POSIXct(x, tz = "UTC")
   expect_identical(info[c("requested_start_utc", "requested_end_utc", "achieved_start_utc", "achieved_end_utc",
     "last_fully_valued_ts_utc", "last_executed_ts_utc")], list(requested_start_utc = at("2020-01-01 16:00:00"),
     requested_end_utc = at("2020-01-10 16:00:00"), achieved_start_utc = at("2020-01-01 16:00:00"),
     achieved_end_utc = at("2020-01-03 16:00:00"), last_fully_valued_ts_utc = at("2020-01-03 16:00:00"),
     last_executed_ts_utc = at("2020-01-02 09:30:00")))
   expect_identical(info$affected_instrument_ids, "B")
   expect_identical(info$complete_performance, FALSE)
   ```
6. **test-corporate-actions-and-valuation.R:104-110.** Four valuation-summary
   fields are not checked, so probe valfields passes. Add after the
   `frozen_instrument_sessions` line:
   ```r
   expect_identical(report$longest_stale_age, 1L)
   expect_identical(report$longest_freeze_sessions, 2L)
   expect_identical(report$max_frozen_gross_value, 20)
   # 20 / 120 is not exact in binary floating point.
   expect_equal(report$max_frozen_equity_weight, 1 / 6, tolerance = 1e-14)
   ```
7. **test-corporate-actions-and-valuation.R:51.** The named regression's
   printed counts are not checked, so probe refusalprint passes. Replace the
   line with:
   ```r
   printed <- capture.output(summary(bt))
   expect_true(any(grepl("Economic events: UNSUPPORTED", printed, fixed = TRUE)))
   # Both counts are shown: held at entitlement (1) and every sealed refusal (2).
   expect_true(any(grepl("basis_unverified: 1", printed, fixed = TRUE)))
   expect_true(any(grepl("basis_unverified: 2", printed, fixed = TRUE)))
   ```
8. **test-result-reads-and-explanations.R:28-31: the writer check cannot
   fail.** The writer opens after `close(bt)`, in the same process. I showed
   in standalone scripts that an in-process writer opens even while a leaked
   DuckDB connection is held. A writer in another process fails against a
   leaked connection and succeeds against the real product before
   `close(bt)`. (My in-test leak probe was too invasive: it errored unrelated
   tests, so it is not used as evidence.) Replace lines 26-31 (from
   `close(bt)` to `expect_true(DBI::dbIsValid(con))`) with the following.
   It uses the pilot's own `system2` child pattern, since callr is not in
   Suggests:
   ```r
   # Another process can write to the store after result inspection, before
   # close(bt); a connection left open would lock the file against it.
   script <- tempfile(fileext = ".R")
   on.exit(unlink(script), add = TRUE)
   writeLines(c(sprintf(".libPaths(%s)", paste(deparse(.libPaths()), collapse = "")),
     sprintf("con <- DBI::dbConnect(duckdb::duckdb(), dbdir = %s)", deparse(bt$db_path)),
     "DBI::dbExecute(con, 'CREATE TABLE later_writer(x INTEGER)')",
     "DBI::dbDisconnect(con, shutdown = TRUE)", "cat('WRITER_OK\\n')"), script)
   rscript <- file.path(R.home("bin"), if (.Platform$OS.type == "windows") "Rscript.exe" else "Rscript")
   expect_true("WRITER_OK" %in% suppressWarnings(system2(rscript, c("--vanilla", shQuote(script)),
     stdout = TRUE, stderr = TRUE)))
   close(bt)
   expect_identical(tibble::as_tibble(bt, what = "diagnostics"), original[[6L]])
   ```
9. **test-result-reads-and-explanations.R:98-101: the order check is weak.**
   `min(metrics) < max(evidence)` passes unless every metric line follows
   every evidence line, and it is skipped when no evidence line exists. In the
   real summary, metric lines are 4, 5 and 9 and "Evidence" headers are at 23,
   41, 45 and 55. Replace the four lines with:
   ```r
   metrics <- grep("Metrics|Total Return", output)
   evidence <- grep("Evidence", output)
   expect_true(length(metrics) > 0L && length(evidence) > 0L)
   expect_lt(max(metrics), min(evidence))
   ```
10. **LCL-0111 is claimed but not tested.** The evidence keeps "numeric
    elapsed data with bounded display precision". Test 3 only checks that
    printing leaves `elapsed_sec` unchanged. Add after line 93:
    ```r
    info$elapsed_sec <- 0.430000000000001
    shown <- capture.output(print(info))
    expect_true(any(grepl("0.430", shown, fixed = TRUE)))
    expect_false(any(grepl("0.430000000000001", shown, fixed = TRUE)))
    ```
11. **Tolerances without a stated reason** (tests/README.md: justify each one
    beside its assertion): validation-diagnostics.R:15, 35-38, 81-85, 120, 133;
    business-objectives.R:38; trade-statistics.R:39;
    corporate-actions-and-valuation.R:109-110; standard-metrics.R:13 and 102.
    Fix: one comment line each (floating division, normal quantiles, or an
    external package), or `tolerance = 0` where the value is exact.
12. **Mined list: three archived blocks silently dropped.** LTB-0557
    "registered nonterminal runs publish empty evidence", LTB-0558 "in-pulse
    implicit sequence order is exact" and LTB-0560 "dynamic context order has
    an independent anchor" are blocks in test-result-read-surfaces.R, the
    bundle's main source. None is tested or named. They are decoder corruption
    refusals (`ledgr_diagnostic_corrupt`) and CREATED/RUNNING listing, which
    belong to contract-persistence-fold-evidence and run lifecycle. Fix: add
    one evidence bullet routing them to LDG-3309. LTB-0560 was one of the
    blocks that detected `mark_metadata` and `decision_order_run_axis`.
    Run-2 records show other blocks also detect both faults, so the campaign
    risk is low.
13. **Recording order is overstated.** The bullet "Cross-topic
    follow-through, kept" (LCL-0209, 0216, 0210, 0477, 0472, 0174 and the
    diagnostic resource failure) first appears in the test commit f14e8aee,
    not before it. The evidence says "Commits before tests: 0b8c1f71,
    5f4e4eb1". Fix: say plainly that this bullet was recorded with the tests,
    as the pilot's "Recording order" bullet did.
14. **Cross-topic test.** test-corporate-actions-and-valuation.R:180-194
    ("assumed corporate-action knowledge ...") tests
    contract-availability-disclosure. That is the Availability Contract,
    LDG-3306, not a Result clause. LDG-3306's file covers assumed *sessions*
    knowledge only, so this is not a duplicate. It also pins the uncontracted
    print text "knowledge assumed effective". Fix: say so in the evidence
    (route it to LDG-3306, or note it at the WS55 close), and drop the
    print-text assertion or tie it to the `Point in time:` line the contract
    names. Every other test in that file checks only Result Contract clauses;
    none tests the Config "Corporate-Action And Valuation Policies" group.

## Accepted as-is

- helper-data.R grows from 29 to 85 lines. The new code is three
  constructors (`session_snapshot`, `result_backtest`,
  `mixed_result_experiment`). They build data, with `withr::defer` cleanup.
  There is no engine, cache, observer or record format.
  `mixed_result_experiment` hides its candidate modes from the two tests that
  use it, which is acceptable for two users.
- test-diagnostic-input-gates.R closely follows the archived LTB-0177 body:
  the same steps and the same compared keys. The late-field regression reuses
  the archived padding inputs. Both shapes are dictated by the contract or the
  regression, so I accept them.
- Message-substring pins next to classes (for example "ledgr_run_info",
  "run_id, con") follow the pilot's accepted practice.
- No product, tools or DESCRIPTION change (`git diff 501a9cac f14e8aee -- R
  src vignettes DESCRIPTION NAMESPACE tools` is empty). No pin fixture, so
  nothing new for tools/debug-comparison.R. No skips beyond optional packages.
  No source reading. The only mocks are storage-boundary edits in temporary
  stores.
- Cost: about 1 s per test, because almost every test builds its own snapshot
  and run. The same flat 3-bar run is built six times across four files.
  Merging result-reads tests 1, 3 and 4, and the corporate frozen, refusal and
  precede-metrics tests, would save perhaps 5-8 s. Not required.

## Evidence statements

True: 60 tests, 1,354 lines, per-file counts, helper 29 -> 85, and the
whole-suite 87 tests / 749 expectations (543 bundle + 206 pilot). Elapsed time
is consistent with my runs. Not true or unclear: the recording order (finding
13), LCL-0111 bounded precision (finding 10), "choice source" (finding 4), and
the assertion-sanity line's "56 tests/527 expectations", which does not match
the 60 tests and is unexplained.

## Elapsed per file (installed product, Windows R 4.6.1, s)

| File | debug 0 | debug 1 |
| --- | --- | --- |
| result-reads-and-explanations (includes warm-up) | 10.0 | 7.1 |
| completion-and-valuation-disclosure | 8.6 | 6.2 |
| corporate-actions-and-valuation | 16.6 | 15.8 |
| state-reconstruction | 5.1 | 4.5 |
| fills-and-sweep-restoration | 4.6 | 3.7 |
| standard-metrics | 6.8 | 6.5 |
| return-panels-and-retained-evidence | 2.2 | 2.5 |
| validation-diagnostics | 0.6 | 0.9 |
| business-objectives | 1.0 | 1.3 |
| trade-statistics | 4.9 | 4.6 |
| export-and-family-name-shapes | 0.1 | 0.1 |
| diagnostic-input-gates | 1.6 | 1.1 |
| total | 62.1 | 54.3 |

All passed with 0 failures, 0 errors and 0 skips in both modes (543
expectations).

## What I checked

The brief, tests/README.md, LDG-3308 scope and evidence, LDG-3303's acceptance
list, Cut 30 decisions 1 and 4-6, the Result (ten groups), Public Naming
(three groups) and Diagnostic Input Gates contract text, and the pilot
helpers. I read all 12 files and the helper diff against the archived result,
promotion-selection, name-shape and fold-finalisation sources and
mining_sources.md. Git order: mined lists before the tests. I ran ten fault
probes and two standalone demonstrations (writer lock, recorded values), and
applied and verified the patches with debug 0 and 1. I also checked text
pins, tolerances, product-diff emptiness, and Config-group overlap with
LDG-3305 and LDG-3306.
