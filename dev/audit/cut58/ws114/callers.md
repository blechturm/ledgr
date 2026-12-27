# WS114 frozen caller list (LDG-3427)

Frozen from [the Round 3 inventory](../../ws11a/round3/evidence/agents/callers.md)
(taken at `f7ec41ef`) and re-checked by pattern search on `cut58/track1` at
`d22beb29` before any change. Test, vignette, README and `R/` lines are
unchanged since the inventory; `contracts.md` lines and `dev/` scripts added
since are restated here. LDG-3429 converts every site below. A site found
later is added here before it is migrated.

Pattern for the retired exports: `ledgr_(run_completion|valuation_summary|corporate_action_summary)\b`.
Value classes, print methods and help topics of the same names stay.

## Retired exports

### Production `R/` and generated files

- Definitions and exports: `R/availability-results.R:129-157`
  (`ledgr_run_completion()`), `R/valuation-summary.R:48-68`
  (`ledgr_valuation_summary()`, `con`), `R/corporate-action-results.R:427-584`
  (`ledgr_corporate_action_summary()`, `con`); `NAMESPACE:117,212,282`.
  Print registrations kept: `NAMESPACE:78,97`.
- Internal callers: `R/backtest-results.R:661-662` (`print.ledgr_backtest`),
  `:861-862,866` (`summary.ledgr_backtest`).
- Roxygen guidance: `R/backtest-results.R:619,782,796`,
  `R/condition-reference.R:550`, `R/run-store.R:802`.
- Printed pointer: `R/corporate-action-results.R:716`
  (`Full policy record: ledgr_corporate_action_summary(bt)`).
- `man/`: `ledgr_run_completion.Rd`, `ledgr_valuation_summary.Rd`,
  `ledgr_corporate_action_summary.Rd` (topics kept as value-class topics),
  `summary.ledgr_backtest.Rd`, `print.ledgr_backtest.Rd`,
  `ledgr_condition_classes.Rd`, `ledgr_run_list.Rd` (regenerated).
- `_pkgdown.yml:165,167,168`.

### Tests: 70 lines in 18 files

Expected-error class (10): `test-result-reads-and-explanations.R:271,275,290,447,449,484,485,486`,
`test-verification-store-and-codebase-gates.R:85,86`. Line 486 passes `con`:
the supplied-connection assertion stays on the internal producer and the same
refusal is asserted through the public call.

Printed output (2): `test-completion-and-valuation-disclosure.R:205` feeds
`check_display(print(co), co)` at `:220`; `test-result-reads-and-explanations.R:86`
prints the completion value in a no-write check.

Value or field use (58): `helper-workloads.R:452`;
`test-activation-and-session-calendar.R:29,144`;
`test-completion-and-valuation-disclosure.R:42`;
`test-corporate-actions-and-valuation.R:70,77,110,122,133,151,182,190,223,246,273,277,292,293,330,331,365,367`;
`test-execution-and-target-semantics.R:178,258`; `test-fold-core.R:665`;
`test-persistence-completion-evidence.R:80,117`;
`test-persistence-fold-evidence.R:42,588`; `test-persistence-run-lifecycle.R:157`;
`test-plan-and-result-disclosure.R:50,68,79`;
`test-result-reads-and-explanations.R:455`; `test-state-reconstruction.R:114`;
`test-strategy-outputs.R:933,937`; `test-units-price-basis-and-universe.R:17,21,50`;
`test-valuation-and-terminal-outcomes.R:43,87,98,122,169,245,257,304,329,340,359,394,432`;
`test-verification-terminal-and-snapshot-gates.R:52,53`;
`test-walk-forward-fold-lifecycle.R:122,197,732`.

### Vignettes, README, contracts

- `.qmd` (15 lines): `execution-semantics.qmd:232`; `missing-data-and-sessions.qmd:454,498`
  (top-level autoprint); `point-in-time-inputs.qmd:353,361`;
  `survivorship-bias.qmd:773,954,959,999,1071,1072,1172,1197`;
  `corporate-action-adapter-authoring.qmd:218`; `corporate-action-cash.qmd:202`.
  The committed `.md` renderings repeat these, plus the printed pointer in
  `experiment-store.md`, `metric-contexts-and-conventions.md`,
  `strategy-authoring-tools.md`, `strategy-development.md` and `sweeps.md`.
- README: none.
- `inst/design/contracts.md:1439,1477,1540,2044,3654,3721,3723,3745,3759,3777`.

### Maintained `dev/` scripts

- `dev/bench/timing/protocols/cut46-carried-opening-1/workloads.R:52`.
- Gallery runners `dev/audit/ws11a/capture.R` and `dev/audit/ws11a/round3/capture.R`
  (WS119 replays the gallery on base and candidate).
- Spike and audit probes `dev/audit/ws11a/json/probe.R`,
  `dev/spikes/inspection_reporting/probe.R`, `dev/spikes/inspection_cost/measure.R`,
  `dev/audit/ws11a/round3/probes/overview.R`, `round3/probes/task4/{cases,extra,repro}.R`.
- Closed-cut evidence runners (historical): `dev/bench/cut57/{ties,workflows}.R`,
  `dev/audit/pit_universe/probes/*`, `dev/bench/v0_2_2_*`, `dev/bench/v0_2_3_*`,
  `dev/spikes/{crypto-readiness,diagnostic_records,documentation_roles,one_execution_mode,segmented-feature-views,snapshot_portability,terminal-outcomes}`.

## `summary(` sites on backtests

Classes: (a) top-level autoprint, (b) goes silent once the value is visible
(assignment, function body, `invisible()`), (c) uses the returned value,
(d) asserts printed output. `capture.output(summary(bt))` keeps printing a
visible value; `expect_output(summary(bt))` and `withVisible()` do not.

### Tests

| Site | Class | Asserts | Contracted disclosure? | Disposition |
| --- | --- | --- | --- | --- |
| `test-completion-and-valuation-disclosure.R:219` | c + d | invisible, returns `bt`, one `insufficient_cash` line, diagnostics pointer | **Yes**, cash refusal count ([completion and valuation](../../../../inst/design/contracts.md#contract-result-completion-and-valuation)) | explicit `print(summary(bt))`; value visible, print returns it invisibly |
| `test-completion-and-valuation-disclosure.R:220` | d | as above on `print(co)` | **Yes**, printed completion count | keep `print(co)`; `co` from `summary(bt, what = "completion")` |
| `test-plan-and-result-disclosure.R:58` | d | `History Policy` | **Yes** ([plan and result disclosure](../../../../inst/design/contracts.md#contract-availability-disclosure)) | explicit `print(summary(bt))` |
| `test-plan-and-result-disclosure.R:59` | d | `Stale-mark horizon:` | **Yes** (same) | explicit `print(summary(bt))` |
| `test-plan-and-result-disclosure.R:136` | d | `Decision pulses: 2; scheduled skips: 2` | **Yes** (same, exact line) | explicit `print(summary(bt))` |
| `test-plan-and-result-disclosure.R:137` | d | `Strategy schedule: explicit dates (2)` | **Yes** (same, exact line) | explicit `print(summary(bt))` |
| `test-persistence-durability.R:33` | d | `Closed Trades` | No (reopen executes nothing) | value assertion on `summary(again)` |
| `test-result-reads-and-explanations.R:422` | d | `Currency: +USD` | No (source currency, LDG-3370 F1) | value assertion on `summary(bt, what = "sizing")$currency` |
| `test-result-reads-and-explanations.R:25,87` | no-write, no assertion | - | - | keep (capture prints the value) |
| `test-completion-and-valuation-disclosure.R:95`, `test-corporate-actions-and-valuation.R:89,370`, `test-persistence-run-discovery.R:206`, `test-plan-and-result-disclosure.R:81,110`, `test-result-reads-and-explanations.R:323,360`, `test-snapshot-off-session-bars.R:61,80`, `test-standard-metrics.R:98`, `test-strategy-outputs.R:194` | d via `capture.output` | text | as asserted | keep; text checked against the new print |
| `test-result-reads-and-explanations.R:273,330,489` | refusal | `expect_error(summary(bt))` | - | keep: the overview still reads inside `summary()` |

Snapshot summaries (`test-snapshot-identity-and-verification.R:365,508`) are
excluded.

### Vignettes, README and `R/`

- (a) top level: `corporate-action-cash.qmd:124`, `experiment-store.qmd:304`,
  `metric-contexts-and-conventions.qmd:305`, `strategy-authoring-tools.qmd:654`,
  `strategy-development.qmd:464`, `sweeps.qmd:723`; roxygen examples
  `R/backtest-results.R:827`, `R/run-store.R:1107`. Keep (they print).
- `capture.output`: `missing-data-and-sessions.qmd:470`. Keep.
- Prose that becomes false (corrected by LDG-3429):
  `metric-contexts-and-conventions.qmd:313-315` and `metrics-and-accounting.qmd:108`.
- Neutral prose: `execution-semantics.qmd:243`, `indicators.qmd:474,512,514,585`,
  `metric-contexts-and-conventions.qmd:184`, `metrics-and-accounting.qmd:325,335`,
  `missing-data-and-sessions.qmd:463`; `R/backtest-results.R:377,494,707,1160,1304,1375`,
  `R/strategy-helpers.R:294`, `R/valuation-summary.R:34,44`.
- README: `README.md:152` is `print(bt)` output, not a call.

### `dev/`

As in the inventory's A7 `dev/` table: 7 sites go silent and 6 use the value;
all are closed-cut or spike evidence except the gallery runners, which record
`class` and `visible` and are updated with the retired calls.
