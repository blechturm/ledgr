# Cut 58 closeout referrals

Lines refer to `release/v0.3.0` at `d22beb29` unless a branch is named.

## 1. Partial-run Sharpe and volatility (pre-freeze correctness referral to M1)

**Observation.** An `INCOMPLETE` sweep candidate keeps `sharpe_ratio` and `volatility` computed over
its achieved prefix. Only `annualized_return` is withheld (`R/sweep.R:1852-1855`). A committed run of
the same candidate withholds all three (`R/backtest-results.R:437-447`;
`contracts.md#contract-persistence-run-discovery`, the `summary.ledgr_backtest()` and
`ledgr_compute_metrics()` rule). Recorded on `cut58/track3`: `dev/audit/cut58/ws115/README.md:107-114`
("The training INCOMPLETE fixture keeps a finite prefix Sharpe ratio and volatility, as stored today")
and `inst/design/ledgr_v0_2_3_spec_packet/ws115_close_review.md:41` (implementer choice 1). First seen in
`dev/spikes/terminal-outcomes/probe_findings.md:43` (Sharpe 11.2 against 42.3 in one print).
`dev/audit/ws11a/round3/` does not contain it: a grep there for partial, incomplete or prefix near
Sharpe or volatility finds nothing.

**Reproduction.** `E:/ledgr-tmp/c58/closeout/repro_partial_sharpe.R` uses the public API only.
It builds a 14-session snapshot where AAA has no bar on session 9 and BBB is complete. The experiment
is buy-and-hold under `ledgr_valuation_stale(0, exhausted = "refuse")` with grid `complete` (BBB) and
`incomplete` (AAA). Output on base-lib: `repro_partial_sharpe_base.txt`. Track 1 library output is
identical in every value: `repro_partial_sharpe_t1.txt`.

| candidate | status | complete_performance | achieved_end | annualized_return | volatility | sharpe_ratio |
| --- | --- | --- | --- | --- | --- | --- |
| complete | DONE | TRUE | 2025-01-19 | 0.0598 | 0.0224 | 2.61 |
| incomplete | INCOMPLETE (`valuation_horizon_exhausted`) | FALSE | 2025-01-13 | NA | 0.0070 | 35.08 |
| same, as `ledgr_run()` | INCOMPLETE | FALSE | - | NA (withheld) | NA (withheld) | NA (withheld) |

- Expected: the sweep row withholds volatility and Sharpe, as the committed run does.
- Observed: the sweep row shows 35.08 against 2.61 for the complete candidate, in the same column.
  The value persists through save and reopen. Walk-forward training scores carry the same values
  (train Sharpe 35.08 INCOMPLETE against 0.587 DONE).

**Affected surfaces** (shown = visible to the user; ranked or used = enters an ordering or a choice):

| Surface | Where | Partial value |
| --- | --- | --- |
| Sweep candidate rows | `R/sweep.R:1852-1856,1955-1956`; metrics `R/fold-metrics.R:32-33` | shown |
| `print(sweep)` | `R/sweep.R:971-974` (Sharpe visible, volatility a hidden column) | shown beside DONE rows; footer counts the row as incomplete |
| Saved and reopened sweep | `R/sweep-persistence.R:577-578`; `sweep_candidates` `R/db-schema-current.R:216` | shown |
| `ledgr_sweep_review()` `ranked`, `top` | `R/sweep-review.R:65-66` (DONE rows only) | not shown, not ranked |
| `ledgr_sweep_review()` `issues` | `R/sweep-review.R:184-189` (no metric columns) | not shown |
| `ledgr_sweep_filter()` | `R/sweep-filter.R:33-34` (DONE only) | not used |
| `ledgr_candidate()`, `ledgr_promote()` | `R/sweep.R:556-561,833-836`; candidate print shows no metrics, `:914-938` | refused |
| Walk-forward training selection | `R/walk-forward-selection.R:158-162` (finite and DONE); previous fallback blanks the metric, `R/walk-forward.R:879-885` | not used |
| Walk-forward training fold scores (`wf$scores`, `ledgr_walk_forward_scores()`) | `R/walk-forward.R:676-683`; `walk_forward_scores` `R/db-schema-current.R:302-305` | shown, live and stored (reopen not executed here) |
| Walk-forward print, degradation | `R/walk-forward.R:352-392` (selected row only) | not shown |
| Candidate comparison (`cut58/track3`, LDG-3430) | `R/walk-forward-comparison.R:95-106,149-151`; pinned by `test-walk-forward-fold-lifecycle.R:825,929` | shown, state `incomplete` |
| Walk-forward test window | `R/walk-forward.R:958-961` via `ledgr_compute_metrics()` | withheld (correct) |
| Run summary, `ledgr_compute_metrics()` | `R/backtest-results.R:437-447,894` | withheld (reference) |
| Run list, run comparison | `R/run-store.R:900-904` (no Sharpe column); comparison is DONE only | not affected |
| Return panels, effective trials, DSR | `contracts.md#contract-result-return-panels` (completed only); spike `probe_findings.md:46` | not used (not re-executed) |

Five surfaces show the partial value: sweep rows, sweep print, the saved sweep, walk-forward training
scores and the track 3 candidate comparison. None ranks it or uses it to select.

**Exclusion from selection: confirmed by execution.** In the run, review ranks only `complete`, with
`incomplete` under issues. `ledgr_candidate(sweep, "incomplete")` refuses with
`ledgr_incomplete_sweep_candidate`, with or without `allow_failed = TRUE`. Walk-forward with
`ledgr_rule_argmax("sharpe_ratio")` selects BBB from training, although the INCOMPLETE prefix Sharpe
is higher (35.08 against 0.587). Rule: `contracts.md#contract-promotion-selection-status`;
`contracts.md#contract-result-return-panels` covers extraction and promotion. Pinned by
`tests/testthat/test-selection-status-and-eligibility.R`:
- `:56,61`: review ranks DONE only.
- `:69`: the filter keeps completed rows only.
- `:70`: extraction refusal.
- `:78`: promotion refusal.
- `:124,129-130`: walk-forward selects the DONE candidate over a higher INCOMPLETE score.

That last witness uses `avg_trade` (20 against 10), not Sharpe. No test pins that sweep rows carry
finite prefix Sharpe or volatility. The track 3 comparison test pins the `incomplete` state.

**Fix direction (M1 owns it).** Withhold volatility and Sharpe on INCOMPLETE sweep and training rows
the way `ledgr_compute_metrics()` does. Alternatively, M1 states why prefix values may remain beside
complete ones.

## 2. Provider-attestation duplication (route to v0.3.1)

On `cut58/track2` the copy is in product code (WS116 second close review F2,
`inst/design/ledgr_v0_2_3_spec_packet/ws116_close_review_2.md:55-66`), and the tests copy the version
mock:
- `ledgr_ttr_attests_provider()` (`R/indicator-ttr.R:344-353`) duplicates the parameter guard and the
  adapter-closure comparison in `ledgr_feature_adapter_ttr_candidates()` (`R/indicator-ttr.R:1168-1179`).
- `ledgr_dependency_versions()` (`R/strategy-provenance.R:45`) uses the TTR predicate only.
- The simulated-TTR `packageVersion` mock is copied in
  `tests/testthat/test-context-feature-path.R:528-535` and
  `tests/testthat/test-persistence-completion-evidence.R:181-190`.

What is duplicated: the closure test that decides whether a definition is a certified TTR adapter.
Why it routes: the copy exists to keep the certification body byte-identical. It agrees token for
token today, and TTR is the only adapter. A second adapter or a change to certification would split
recording from certification. A shared predicate belongs to the v0.3.1 indicator catalogue and
certification consolidation, not to Cut 58.

## 3. README divergence (existing M1 and WS12 follow-up)

`cut58/track3` does not change either README file (`git diff d22beb29 cut58/track3` is empty for both).
The WS-era README change is on `cut58/track1` (`9fc0127f` LDG-3436, `7f979fb7` WS114). It edits
`README.md` only and leaves `README.Rmd` unchanged.

| Passage | `README.Rmd` (both branches) | `README.md` release | `README.md` track1 | Divergence |
| --- | --- | --- | --- | --- |
| Parallel-sweep memory paragraph | absent (would follow 85) | 59-65 | 59-65 | only in `.md` |
| `ctx$flat()` / flat columns sentence | 129-131 ("flat named columns such as `ctx$close` hold") | 101-103 ("flat columns holds") | 101-103 | wording differs; `.md` is ungrammatical |
| Installed-articles sentence in Learn More | absent (would follow 221) | 217-219 | 222-224 | only in `.md` |
| First-run print output | chunk at 166, rendered on knit | 137-152 (older print) | 137-157 (hand-updated: Status, Execution Clock, sizing lines) | `.md` output not from a knit of `.Rmd` |
| Reopened equity output | chunk at 197 | 185-189 (6 columns) | 190-194 (`run_id` first) | same |

All other differences are line reflow and fence spacing (`text` against ` text`). The divergence stays
with the existing M1 and WS12 follow-up: re-knit `README.Rmd` after any prose is moved into it. The
render-freshness refresh is already routed to WS12 (`tickets.yml` workstream 84,
documentation_checks, cited in `ws116_close_review_2.md` F3).
