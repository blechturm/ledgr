# WS11a caller inventory and routed-repair status

Tree: `<repo>` at `f7ec41ef` (read-only). R checks used
`<scratch>/lib` (ledgr 0.3.0, built 2026-12-26 16:32 UTC, after the
commit). The exact-name match is `ledgr_(run_completion|valuation_summary|corporate_action_summary)`
not followed by `_`, so it leaves out internal helpers such as `ledgr_run_completion_read`.
Scratch scripts were kept in a local session scratch directory
(`tim.R`, `warm.R`, `warm_wf.R`, `promo.R`).

## Task A: callers of the three retiring exports

### A1. Production R (28 lines)

Definitions, exports and print methods
- `ledgr_run_completion`: `R/availability-results.R:148` (def), `:136` (@return), `:184` (class), `:193-199` (`print.ledgr_run_completion` and its own error message); `NAMESPACE:78,212`.
- `ledgr_valuation_summary`: `R/valuation-summary.R:53` (def, `con = NULL`), `:51`, `:262` (class), `:359-363` (`print.ledgr_valuation_summary`); `NAMESPACE:97,282`.
- `ledgr_corporate_action_summary`: `R/corporate-action-results.R:432` (def, `con = NULL`), `:430`, `:582` (class); `NAMESPACE:117`. **It has no print method** (there is no `S3method(print,ledgr_corporate_action_summary)`), so it prints as a plain list. The internal printers are `ledgr_print_corporate_action_summary` at `:611` and `_compact` at `:710`.
- The `con` parameter is documented at `R/valuation-summary.R:49` and `R/corporate-action-results.R:428`.

Internal callers of the public functions (all in `R/backtest-results.R`)
- `print.ledgr_backtest`: `:661` (corporate), `:662` (valuation).
- `summary.ledgr_backtest`: `:861` (corporate), `:862` (valuation), `:866` (completion).

Roxygen text
- `R/backtest-results.R:619`, `:782` (`[ledgr_run_completion()]`), `:796` (`[ledgr_valuation_summary()]`)
- `R/condition-reference.R:550`
- `R/run-store.R:802`

Printed text that names a retiring export
- `R/corporate-action-results.R:716` prints `"  Full policy record: ledgr_corporate_action_summary(bt)"` (the compact corporate-action block of `print(bt)`/`summary(bt)`). The rendered output appears in `vignettes/experiment-store.md:413`, `metric-contexts-and-conventions.md:359`, `strategy-authoring-tools.md:776`, `strategy-development.md:480` and `sweeps.md:945`.

### A2. man/ (23 lines in 7 files)
`ledgr_run_completion.Rd` 7, `ledgr_valuation_summary.Rd` 7, `ledgr_corporate_action_summary.Rd` 4, `summary.ledgr_backtest.Rd` 2, `ledgr_condition_classes.Rd` 1, `ledgr_run_list.Rd` 1, `print.ledgr_backtest.Rd` 1.

### A3. Tests (70 lines in 18 files)
By function: `ledgr_run_completion` has 34 calls in 11 files, `ledgr_valuation_summary` 17 in 9, `ledgr_corporate_action_summary` 19 in 8.
- **Printed output: 2 sites.**
  - `tests/testthat/test-completion-and-valuation-disclosure.R:220` calls `check_display(print(co), co)`. It asserts invisibility, identity and the `insufficient_cash` line (helper at `:209-217`).
  - `tests/testthat/test-result-reads-and-explanations.R:86` runs `invisible(capture.output(print(ledgr_run_completion(reopened))))`. It is a no-write check with no text assertion.
- **Expected-error class: 10 sites.**
  - `test-result-reads-and-explanations.R:271, 275, 290, 447, 449, 484, 485, 486`
  - `test-verification-store-and-codebase-gates.R:85, 86`
- **Value/field use: the other 58 sites.**
  - `helper-workloads.R:452`
  - `test-activation-and-session-calendar.R:29,144`
  - `test-completion-and-valuation-disclosure.R:42,205`
  - `test-corporate-actions-and-valuation.R:70,77,110,122,133,151,182,190,223,246,273,277,292,293,330,331,365,367`
  - `test-execution-and-target-semantics.R:178,258`
  - `test-fold-core.R:665`
  - `test-persistence-completion-evidence.R:80,117`
  - `test-persistence-fold-evidence.R:42,588`
  - `test-persistence-run-lifecycle.R:157`
  - `test-plan-and-result-disclosure.R:50,68,79`
  - `test-result-reads-and-explanations.R:455`
  - `test-state-reconstruction.R:114`
  - `test-strategy-outputs.R:933,937`
  - `test-units-price-basis-and-universe.R:17,21,50`
  - `test-valuation-and-terminal-outcomes.R:43,87,98,122,169,245,257,304,329,340,359,394,432`
  - `test-verification-terminal-and-snapshot-gates.R:52,53`
  - `test-walk-forward-fold-lifecycle.R:122,197,732`
- **Public `con` argument: exactly one test.** `tests/testthat/test-result-reads-and-explanations.R:486` has `expect_error(ledgr::ledgr_corporate_action_summary(bt, con), class = "LEDGR_SNAPSHOT_CORRUPTED")` (the corrupted-session block, `:470-490`). No test passes `con` to `ledgr_valuation_summary()`. No call in tests, dev/ or vignettes passes `con` by name.

### A4. User-facing docs
- README.Rmd / README.md: none. There is no `inst/doc/` directory.
- `_pkgdown.yml:167` (`ledgr_run_completion`), `:169` (`ledgr_corporate_action_summary`), `:170` (`ledgr_valuation_summary`).
- vignettes/*.qmd (15 lines; the `.md` twins add 19 lines, 5 of them printed output from A1):

  | Site | Function | Use |
  | --- | --- | --- |
  | `execution-semantics.qmd:232` | completion | value (`completion <-`) |
  | `missing-data-and-sessions.qmd:454` | completion | top-level autoprint |
  | `missing-data-and-sessions.qmd:498` | valuation | top-level autoprint |
  | `point-in-time-inputs.qmd:353` | completion | value (`unlist(...[fields])`) |
  | `point-in-time-inputs.qmd:361` | completion | prose |
  | `survivorship-bias.qmd:773, 959, 1172` | valuation | value (assigned) |
  | `survivorship-bias.qmd:1197` | valuation | value (`identical(...)`) |
  | `survivorship-bias.qmd:954, 999` | valuation | prose |
  | `survivorship-bias.qmd:1071, 1072` | corporate | value (`$terminal_outcomes`) |
  | `corporate-action-adapter-authoring.qmd:208` | corporate | prose |
  | `corporate-action-cash.qmd:202` | corporate | prose |

  The `.md` twin of survivorship-bias has one fewer call. `survivorship-bias.md:971` matches `.qmd:959`, but `.qmd:773` has no counterpart in the `.md`, so that `.md` looks stale.
- `vignettes/articles/`: none.

### A5. dev/ and tools/
- `tools/` and `dev/identity/`: no references.
- In dev/, 64 lines in 36 `.R` files. Non-R files under dev/ (csv/log/md evidence) add 229 lines in 58 files.
- **Maintained or likely to be rerun:**
  - `dev/bench/timing/protocols/cut46-carried-opening-1/workloads.R:52` (shared timing harness)
  - `dev/audit/ws11a/capture.R:64,97,157,158,237,238` (this audit's gallery runner)
  - `dev/audit/ws11a/json/probe.R:126-128`
  - `dev/spikes/inspection_reporting/probe.R:26-27` (this RFC's spike)
  - `dev/spikes/inspection_cost/measure.R:48-49`
- **Historical (dated cut/spike evidence runners):**
  - `dev/audit/pit_universe/probes/*.R`: 15 lines in 10 files
  - `dev/bench/v0_2_2_*`: `fact_pipeline_followups/compare_runner.R:282`, `long_window_regression/terminal_release.R:140-141`, `real_data_scale/run_record.R:148-149`, `sharadar_run/review_probes/reader.R:16`
  - `dev/bench/v0_2_3_*`: `cut43_diagnostic_records/run.R:121-123`, `cut46_carried_opening/run_cases.R:30,130`, `cut51_portability/handoff.R:160`, `readers.R:72`, `cut52_helpers/composition.R:26`, `economics.R:33`
  - `dev/spikes/`: `crypto-readiness/probe.R:129,159`, `survivorship_probe.R:541,543,547`, `diagnostic_records/rounding_bound/carried_run.R:33`, `documentation_roles/final_review/receipt_one_session.R:45`, `documentation_roles/synthesis/probe.R:29`, `one_execution_mode/probe.R:199`, `segmented-feature-views/probe.R:75-76`, `snapshot_portability/probe.R:51`, `response_review_probe.R:99`, `terminal-outcomes/probe.R:133`

### A6. Design docs
- `inst/design/contracts.md`, 10 lines: 1414, 1452, 1515, 2019, 3649, 3716, 3718, 3740, 3754, 3772.
- Other `inst/design/**`: 108 lines in 40 files (historical evidence).

### A7. `summary(` on backtests (S3 `summary.ledgr_backtest`, `R/backtest-results.R:829-955`, ends `invisible(object)` at `:954`; `@return` "input ... invisibly" at `:754`)

**How each wrapper behaves once summary() returns a visible value (checked in R 4.6.1 with testthat 3.3.2):**
- `capture.output(summary(bt))` still captures the text, because `capture.output` prints visible values.
- `testthat::expect_output(summary(bt), ...)` fails with "Expected ... to produce output". Its `capture_output()` defaults to `print = FALSE`, so it does not print the returned value.
- `invisible(...)`, `x <- summary(bt)`, a function body and `capture.output(x <- ...)` all print nothing.

| Area | (a) top-level autoprint | (b) goes silent | (c) uses return value | (d) asserts output | Other |
| --- | ---: | ---: | ---: | ---: | --- |
| R/ | 2 (roxygen examples) | 0 | 0 | - | text only |
| tests/ | 0 | 0 | 1 (also d) | 19 | 3 expect_error, 2 no-write capture |
| vignettes/ (.qmd) | 6 | 0 | 0 | - | 1 capture.output (keeps working) |
| README | 0 | 0 | 0 | - | 1 printed-output line |
| dev/ (.R) | 1 | 7 | 6 (overlaps b) | - | 18 capture.output (keep working), 2 gallery, 3 other |
| tools/ | 0 | 0 | 0 | - | - |

R/
- (a) `R/backtest-results.R:827` and `R/run-store.R:1107` (roxygen `@examples`).
- Text mentions, no calls:
  - `R/backtest-results.R:377`
  - `R/backtest-results.R:494` (metrics print footer)
  - `R/backtest-results.R:707` (`print(bt)` footer "Use summary(bt) for metrics and evidence")
  - `R/backtest-results.R:1160`, `:1304`
  - `R/backtest-results.R:1375` (condition message: "Use `summary(bt)` for printed interpretation")
  - `R/strategy-helpers.R:294`
  - `R/valuation-summary.R:34, 44`

tests/ (24 sites)
- **(d) `expect_output`, which breaks: 6 sites.**
  - `test-persistence-durability.R:33`
  - `test-plan-and-result-disclosure.R:58, 59, 136, 137`
  - `test-result-reads-and-explanations.R:422`
- **(c)+(d) breaks: 1 site.** `test-completion-and-valuation-disclosure.R:219` calls `check_display(summary(bt), bt)`. It asserts `visible == FALSE` and `value identical to bt`, and it captures `result <- withVisible(display)`, which prints nothing.
- **(d) `capture.output` plus a content assertion, which keeps working if the text is unchanged: 12 sites.**
  - `test-completion-and-valuation-disclosure.R:95`
  - `test-corporate-actions-and-valuation.R:89, 370`
  - `test-persistence-run-discovery.R:206`
  - `test-plan-and-result-disclosure.R:81, 110`
  - `test-result-reads-and-explanations.R:323, 360`
  - `test-snapshot-off-session-bars.R:60, 76`
  - `test-standard-metrics.R:98`
  - `test-strategy-outputs.R:194`
- **No-write checks with no assertion: 2 sites.** `test-result-reads-and-explanations.R:25, 87`.
- **`expect_error(summary(bt))`: 3 sites.** `test-result-reads-and-explanations.R:273, 330, 489`. These keep passing only if `summary()` itself performs the reads.
- **Excluded (snapshot summaries):** `test-snapshot-identity-and-verification.R:358, 501`.

vignettes/
- (a) top level:
  - `corporate-action-cash.qmd:124`
  - `experiment-store.qmd:304`
  - `metric-contexts-and-conventions.qmd:305`
  - `strategy-authoring-tools.qmd:654`
  - `strategy-development.qmd:464`
  - `sweeps.qmd:723`
- `capture.output` (keeps working): `missing-data-and-sessions.qmd:470`.
- **Prose that becomes false:**
  - `metric-contexts-and-conventions.qmd:313-315` ("returns the backtest handle invisibly, not a metrics object")
  - `metrics-and-accounting.qmd:108` ("returns `bt` invisibly")
- Other prose mentions (neutral):
  - `execution-semantics.qmd:243`
  - `indicators.qmd:474, 512, 514, 585`
  - `metric-contexts-and-conventions.qmd:184`
  - `metrics-and-accounting.qmd:325, 335`
  - `missing-data-and-sessions.qmd:463`
- The `.md` twins repeat these sites.

README
- `README.md:152` is printed output from `R/backtest-results.R:707`. README.Rmd has no `summary(` call.

dev/ (34 sites on backtests)
- (a) `dev/ledgr_v0.1.2_new_api_demo.R:224` (historical demo).
- **(b) goes silent: 7 sites.**
  - `dev/bench/v0_2_3_cut51_portability/admission.R:65` (`invisible(summary(bt))`)
  - `dev/bench/v0_2_3_diagnostic_reader_reuse/measure_sequence.R:45` (same)
  - `dev/bench/v0_2_3_diagnostic_reader_reuse/measure_surface.R:31` (`value <- switch(..., summary = summary(bt))`)
  - `dev/bench/v0_2_2_residual_performance/profile_h1_current.R:126` (function body)
  - `dev/bench/v0_2_2_sharadar_run/review_probes/reader.R:14` (`sm <- summary(bt)`)
  - `dev/spikes/documentation_roles/response/probe.R:31` (`capture.output(saved <- summary(bt))`)
  - `dev/spikes/inspection_reporting/probe.R:17`
  - Note: the timing scripts would measure the read but not the formatting.
- **(c) uses the value: 6 sites.**
  - `profile_h1_current.R:127` and `crypto-readiness/probe.R:165, 277` call `print(summary(...))`. Today this prints the summary and then `print(bt)`. Under the new design it prints once.
  - `reader.R:14`, `documentation_roles/response/probe.R:31` and `inspection_reporting/probe.R:17` also use the value.
- **`capture.output`, which keeps working: 18 sites.**
  - `dev/audit/pit_universe/probes/I_paths.R:167, 254`, `S2_calendar_short.R:43`, `S2_stops.R:72`
  - `dev/bench/v0_2_0_2_workstream31/connection_clocks.R:62`, `connection_census.R:70`
  - `dev/bench/v0_2_3_cut11_milestone/quiet_probe.R:45`
  - `dev/bench/v0_2_3_cut44_precision/lifecycle_probe.R:84`, `step_policy_probe.R:383`
  - `dev/bench/v0_2_3_cut51_portability/admission.R:145`, `readers.R:73`
  - `dev/spikes/crypto-readiness/probe.R:130`
  - `dev/spikes/inspection_cost/measure.R:50`
  - `dev/spikes/json-hot-path-audit/json_count*.R:94` (3 files)
  - `dev/spikes/shape-audit/base_count2.R:116`, `fn_count.R:87`
- **Gallery: 2 sites.** `dev/audit/ws11a/capture.R:95, 156`. `show_case` prints visible values (`:31-33`), but the recorded `class` and `visible` fields will change.
- **Other: 3 sites.**
  - `dev/spikes/api-representation-hardening/probe.R:255` (closed-handle error path)
  - `dev/spikes/inspection_reporting/probe.R:18, 22` already call the proposed `summary(bt, what = "actions")`.

## Task B: the four routed direct repairs

### B1. `time_in_market` in walk-forward selection: **still present**
- `R/walk-forward-selection.R:102-113` (the registry) has no `time_in_market` entry. `ledgr_metric_class()` (`:115-125`) does `registry[[metric]]`. On a named atomic vector, `[[` with a missing name throws `subscript out of bounds`; it never returns NULL, so the classed abort at `:118-123` is dead code.
- `ledgr_rule_argmax("time_in_market")` itself succeeds, because construction (`:37-53`) checks only the type. The failure comes later, at `ledgr_selection_rule_select()` (`:148`), called from `R/walk-forward.R:685`, after the presence check at `:142-147` has passed. `time_in_market` is a score column (`R/sweep.R:1961`).
- Reproduced (`scratchpad/tim.R`): `ledgr_walk_forward(exp, data.frame(row.names = 1), ledgr_folds_rolling("2020-01-01","2020-01-09", train_window="3 days", test_window="3 days"), ledgr_rule_argmax("time_in_market"))` raises class `subscriptOutOfBoundsError`, message "subscript out of bounds", call `registry[[metric]]`. An unknown metric gets the classed `ledgr_walk_forward_metric_missing` instead.
- Smallest repair, at `:117`: replace `registry[[metric]]` with `if (!metric %in% names(registry)) abort(...); registry[[metric]]`, or use `unname(registry[metric])` with an `is.na` test. Separately, decide whether `time_in_market` should be registered (for example as `rate`), which would make it selectable. That is a semantic choice, not part of the repair.

### B2. Warm-up and scoring documentation vs the contract (`inst/design/contracts.md:443-449`: one history start for every run and window; the scoring start bounds decisions, fills, equity and metric input only)

I tested both behaviours. A dense run with `ledgr_opening(date = "2020-01-06")` and SMA(3) had a finite SMA at its first pulse, with the fill on 2020-01-07 (`warm.R`). A dense walk-forward test window starting 2020-01-05 filled on 2020-01-06 (`warm_wf.R`). So history warms from the data start in dense mode too, and the contract holds.

| Site | Current text | Still conflicts? |
| --- | --- | --- |
| `R/experiment.R:9-13` | "It is also the scoring start: runs, sweeps, promotion and feature precompute evaluate the strategy and start feature state from the first pulse at or after it, so indicators warm up again from this date and earlier bars are not read." | **Yes.** Contradicted by the contract and by the dense test. |
| `R/walk-forward.R:76-88` | Availability-aware windows "read feature, mark and entitlement history from the data start ...; windows only bound decisions" ... "Dense sessions keep their per-window feature start." | **Partly.** The availability-aware part agrees. The dense sentence (`:86-87`) conflicts: the contract has no dense exemption and the dense walk-forward window warmed from earlier bars. |
| `vignettes/walk-forward.qmd:131-145` (`.md:110-111`) | "Each window also starts its features fresh. A train or test window never reads bars from before its own start, so every indicator warms up again inside every window: the 20-session slow moving average used below is missing for the first 19 sessions of each train and test window ... Hydrating features from earlier history is planned ..." | **Yes.** The article uses a dense, fact-free experiment (`:82-109`), so the dense test applies. |
| `R/history-frame.R:873-878` | "History is available in availability-aware contexts only ... The time axis is the declared venue's expected sessions from the data start ... through the cutoff." | No conflict with the history-start rule found in the text. I could not identify the specific defect the audit meant. |
| `R/pulse-snapshot.R:7-17` | With an experiment it "derives ... data start and opening state" and returns the context a run "starting at `ts_utc` passes ... on that first pulse"; the snapshot form "has no causal history". | No conflict found in the text. |
| `R/experiment.R:184-188` | "Supplying a policy on a snapshot without availability facts activates availability-aware execution." | **Yes, by omission.** It does not mention the calendar prerequisite (`contracts.md:1393-1400`). Tested: `valuation_policy = ledgr_valuation_stale()` on a fact-free snapshot refuses with `ledgr_availability_sessions_required`: "Availability-aware experiments require a complete declared session calendar." |

### B3. Fallback prints: **still present for every class listed**
- No `print`/`format` method exists in NAMESPACE or R/ for any of the fallback classes in `dev/audit/ws11a/inventory.md:81-93`:
  - `ledgr_history_matrix`
  - `ledgr_cost_zero`/`ledgr_cost_model`
  - `ledgr_timing_next_open`/`ledgr_timing_model`
  - `ledgr_corporate_action_policy`
  - `ledgr_sweep_retention`
  - `ledgr_strategy_schedule_rule`
  - `ledgr_corporate_action_summary`
  - `ledgr_return_panel`/`ledgr_sweep_returns_panel`
  - `ledgr_promotion_context`

  The only `format` method is `S3method(format,ledgr_metrics)` (`NAMESPACE:25`).
- Promotion context, measured with `promo.R` (2-candidate sweep, width 80): **947 lines**, no print method. By field:

  | Field | Lines |
  | --- | ---: |
  | `candidate_summary` (2 records) | 386 |
  | `source_sweep` | 219 |
  | `selected_candidate` | 191 |
  | `identity_check` | 123 |
  | 6 scalar fields | 6 |

  Inside one record, `provenance` takes 113 lines, `risk_plan` 9 and `params` 3.
- Why it grew since `54fc8c27`: three commits touched `R/promotion-context.R` (`b41c7aee`, `2b5a36fd`, `11352356`; the format version went from `ledgr_promotion_v4` to `v6`).
  - Old records stored `params_json`, `feature_params_json`, `provenance_json` and `risk_plan_json` as single JSON strings (`git show 54fc8c27:R/promotion-context.R` lines 242-262), one line each when printed.
  - Current records (`R/promotion-context.R:226-248`, read back in `R/promotion-members.R:89-130`) carry structured `provenance` and `risk_plan`, and add `params` and `feature_params` (`promotion-members.R:127-128`). The reader re-inserts the walk-forward fields into `provenance$walk_forward` (`:123`).
  - So each of the 3 records (selected plus 2 in the summary) now prints its provenance as a nested list, about 112 extra lines per record.
  - `risk_plan` is duplicated: it appears at the record level and again inside `provenance`, and the two are identical.
  - `selected_position` is new (`:374`).
  - `identity_check` prints twice, at the top level and inside `source_sweep` (`:376,379`). The old reader (`54fc8c27` lines 433-443) already had that duplication.

### B4. Bounded previews (reading the 64 `print.ledgr_*` methods)

Unbounded single-line joins that grow with the number of instruments or runs:
- `print.ledgr_config`: `R/backtest-config.R:433` (all universe IDs)
- `print.ledgr_precomputed_features`: `R/precompute-features.R:154`
- `print.ledgr_pulse_context`: `R/pulse-snapshot.R:280`
- `print.ledgr_adjust_basis`: `R/strategy-helpers.R:624`
- `print.ledgr_history_info`: `R/history-frame.R:1712` (all excluded IDs with reasons)
- `print.ledgr_run_completion`: `R/availability-results.R:245` (all affected instrument IDs)
- `print.ledgr_run_list`: `R/run-store.R:888, 891, 895` (all flagged run IDs)

Unbounded per-row output:
- `ledgr_print_corporate_action_summary` prints one line per terminal outcome (`R/corporate-action-results.R:630-644`) and one per omitted-value fact (`:687-698`). It is reached from `print(bt)`/`summary(bt)` whenever fidelity is not `not_supplied` (`:710-712`).

Long footers that do not grow with candidates:
- `print.ledgr_sweep_results`: `R/sweep.R:1006` puts every hidden column on one line. Measured: 37 columns in 697 characters. The column count is fixed by the schema.
- `print.ledgr_walk_forward_degradation`: `R/walk-forward-inspection.R:787-791` does the same.

Already bounded:
- `print.ledgr_opening` (`experiment.R:151`, head 5)
- `print.ledgr_feature_map` (`feature-map.R:304`, head 6)
- `print.ledgr_indicator_bundle` (`indicator-bundle.R:14`, head 6)
- `print.ledgr_walk_forward_grid` (`walk-forward-grid.R:135`, 6 rows)
- `print.ledgr_run_explanation` (`availability-results.R:863`, 8 rows)
- warm-up diagnostics (`backtest-results.R:1094`, `max_rows = 5`)
- `print.ledgr_fold_list` (`walk-forward-folds.R:285-292`): builds a row per fold, then the tibble print truncates the display

## Not verified
- I did not confirm the old 567-line promotion print on a `54fc8c27` build; the growth attribution comes from the code diff plus the field counts above.
- I did not run the test suite or the vignettes. The (b)/(d) classes come from reading the code plus the R checks of `capture.output` and `expect_output` described above.
- B2: I could not identify a concrete conflict at `R/history-frame.R:873` or `R/pulse-snapshot.R:7` beyond what is quoted.
