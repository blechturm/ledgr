| Question and researcher task | Cut 58 observation and consequence | Classification and receiving owner | M1 status and evidence |
| --- | --- | --- | --- |
| C3 · Compare parameter settings, annotate results and plot sensitivity | The two parameter records widen with ordinary R and retain nested settings and vectors. A declared design and slice keep absent cells, observed scores and issues distinct. The same analysis works after reopening. | **Discoverability or teaching issue.** WS12 teaches namespaced widening and a checked grid join. Retain the current API. | `baseline` · [probe](sweep.R), [output](sweep.txt) |
| C3 · Select from the reviewed population | Sweep rows and review `ranked` carry selection evidence. A one-row display preview can coexist with a five-row ranking. An analyst table has its own purpose and can discard required evidence. The incomplete row still has a finite prefix Sharpe on the baseline. | **Existing accepted obligation.** M1 owns positive admission, partial-rate policy, review extraction and retained exports. WS12 uses the integrated method and teaches population and eligibility. | `pending-M1`, `revalidate-after-M1` · [probe](sweep.R), [output](sweep.txt), [M1 decision](https://github.com/blechturm/ledgr/blob/70ff12a2/inst/design/rfc/rfc_performance_admissibility_v0_3_0_synthesis.md) |
| C5 · Explain one refusal and reconcile a whole rebalance | One explanation answers the single-name question. Combining three explanations with sizing, reconciliation, fills and ledger evidence explains the portfolio. Identifying the three sizing quantities required checking the diagnostic writer for the meanings of stage-dependent columns. The attempted amount and cash bridge are calculations from public rows in this fixture. | **Discoverability or teaching issue** for the public paths and diagnostic field map, owned by WS12. **Useful convenience improvement** for a combined decision view, referred to the [existing v0.3.1 investigation](../../../../inst/design/ledgr_roadmap.md#research-read-followups). | `baseline`, `new` for the combined witness · [probe](rebalance.R), [output](rebalance.txt) |
| C6 · Find indicator forms, outputs and warm-up, then inspect a run | The session registry and TTR warm-up table answer different questions. Help and the bundle identify the constructor and generated feature IDs. Preparation recovered four certified outputs and a native definition by run ID after reopening, including output-specific policy and readiness records. | **Discoverability or teaching issue.** WS12 links registry, TTR form help and preparation, with a clear limit on strategy consultation. | `baseline` · [probe](indicators.R), [output](indicators.txt) |
| C6 · Align multi-output history against prices | A checked `(ts_utc, instrument_id)` join gives the requested table. A late fact changes bar eligibility under the later cutoff while earlier feature vintages retain their original evidence. Carry and re-warm differ by output. Keeping each long history preserves the cell evidence discarded by a value-only table. | **Discoverability or teaching issue** for the recipe, owned by WS12. **Useful convenience improvement** for evidence-preserving alignment, referred to the [existing v0.3.1 investigation](../../../../inst/design/ledgr_roadmap.md#research-read-followups). | `baseline`, `new` for the combined witness · [probe](indicators.R), [output](indicators.txt) |

## Shortest verified public examples for WS12

The probe fixtures provide the objects, identifiers and timestamps used below.

### Sweep analysis and review

```r
settings <- tibble::as_tibble(sw) |>
  dplyr::select(candidate_id, status, complete_performance, total_return,
                sharpe_ratio, error_class, stop_reason, params, feature_params) |>
  tidyr::unnest_wider(params, names_sep = "_") |>
  tidyr::unnest_wider(feature_params, names_sep = "_")
issues <- dplyr::filter(settings, status != "DONE")
annotated <- dplyr::left_join(settings, annotation, by = "candidate_id",
                              relationship = "one-to-one")
```

`params_window` and `feature_params_window` can appear in the same table.
`params_rule` and `params_tranches` stay in list columns. For the heatmap,
hold the other settings fixed and join to an explicit grid. This also supplies
the axes for the one-grid-step neighbour query.

```r
axis <- tidyr::expand_grid(params_window = 1:3, feature_params_window = c(2L, 4L, 6L))
slice <- settings |>
  dplyr::filter(vapply(params_tranches, identical, logical(1), c(5, 3, 2))) |>
  tidyr::unnest_wider(params_rule, names_sep = "_") |>
  dplyr::filter(params_rule_asset == "BBB", params_rule_buffer == 0)
cells <- dplyr::left_join(axis, slice, by = c("params_window", "feature_params_window"),
                          relationship = "one-to-one")
score <- ifelse(cells$status %in% "DONE", cells$total_return, NA_real_)
image(1:3, c(2, 4, 6), matrix(score, nrow = 3, byrow = TRUE))
focal <- dplyr::filter(slice, candidate_id == "medium4")
neighbours <- dplyr::filter(slice, abs(params_window - focal$params_window) +
  abs(match(feature_params_window, c(2, 4, 6)) - match(focal$feature_params_window, c(2, 4, 6))) == 1)
```

Use the original rows for deliberate selection. On the pinned baseline the
explicit table call is available.

```r
eligible <- dplyr::filter(sw, status == "DONE", complete_performance, is.finite(sharpe_ratio))
review <- ledgr_sweep_review(eligible, rank_by = dplyr::desc(sharpe_ratio), n = 1L)
pick <- ledgr_candidate(review$ranked, 2L)
```

```r
ledgr_sweep_save(sw, s, sweep_id = "sensitivity")
ledgr_snapshot_close(s)
s <- ledgr_snapshot_open(path, "sensitivity", verify = TRUE)
sw <- ledgr_sweep_open(s, "sensitivity")
```

Run the same analysis with reopened `sw`. `ledgr_candidate(review, 2L)` is
the accepted M1 handoff for use after integration and verification.

### A recorded buy refusal and the full rebalance

```r
one <- ledgr_run_explain(bt, "BBB", decision)
legs <- dplyr::bind_rows(lapply(c("AAA", "BBB", "CCC"),
  function(id) ledgr_run_explain(bt, id, decision)))
trace <- dplyr::filter(ledgr_results(bt, "diagnostics"), decision_ts_utc == decision)
cash <- dplyr::filter(ledgr_results(bt, "reconciliation"), ts_utc == decision)
fills <- dplyr::filter(ledgr_results(bt, "fills"), ts_utc == one$execution_ts_utc)
sizing <- summary(bt, what = "sizing")
refusals <- summary(bt, what = "completion")$insufficient_cash_count
```

Use `ledgr_results(bt, "ledger")` for posted cash and position changes and
`ledgr_results(bt, "equity")` for the decision close and the next valued
close. Match reconciliation by the decision clock. Use the linked attempt
time for fills and cash postings. Keep the one-name call for a refusal where
the reader needs only the target, attempt time and outcome.

### Indicator discovery, preparation and history

```r
ledgr_indicator_list()
help("ledgr_ind_ttr_outputs", package = "ledgr")
subset(ledgr_ind_ttr_warmup_rules(), ttr_fn == "BBands")
bb <- ledgr_ind_ttr_outputs("BBands", input = "close", n = 3L)
ledgr_feature_id(bb)
ledgr_run_preparation(s, "bands")
```

Use `ex` configured with `features <- ledgr_feature_map(bb, sma = ledgr_ind_sma(3L))`.

```r
pulse <- ledgr_pulse_snapshot(ex, ts_utc = days[7])
values <- ledgr_pulse_features(pulse, features)
wide <- ledgr_pulse_wide(pulse, features)
read <- function(...) ledgr_history_frame(pulse, ..., lookback = Inf,
  instruments = c("AAA", "DDD"), min_observations = 0L, layout = "long")
price <- read(bar = "close")
hist <- setNames(lapply(ledgr_feature_id(bb), function(id) read(feature = id)), ledgr_feature_id(bb))
key <- c("ts_utc", "instrument_id")
series <- lapply(names(hist), function(id) dplyr::select(hist[[id]], dplyr::all_of(key), !!id := value))
aligned <- Reduce(function(x, y) dplyr::left_join(x, y, by = key, relationship = "one-to-one"),
  series, init = dplyr::select(price, dplyr::all_of(key), close = value, expected, observed))
ledgr_history_info(hist$bbands_mavg)
close(pulse)
```

Keep `price` and `hist` if the analysis needs carry, readiness, missing
reasons or source cutoffs. `ledgr_history_info()` reads the original
history's structural provenance. Use `ledgr_history_matrix()` on a wide
history when a numeric matrix is the research input.

## C3 · Programmatic sweep analysis

The sweep varies a trend strategy's tranche count (`params$window`) and its
SMA lookback (`feature_params$window`). It also varies a structured `rule`
(asset and buffer) and a three-element `tranches` vector. Five candidates
complete, one loses valuation on a missing held bar and one refuses its
negative buffer. The candidate `alternative` shares the two window
coordinates of `medium4` and varies the tranche vector. A heatmap of the
unsliced settings would therefore require the analyst to choose between
slicing, faceting and explicit aggregation. In the fixed slice, `short4` is
the sole observed axial neighbour of `medium4`. The attempted-cell table
keeps the failed and incomplete rows visible even when their other settings
place them outside that slice.

Cut 58 printing gives `strategy_window` and `feature_window` distinct
headers, renders the compound fields in compact text and formats returns
for people. The internal `ledgr_param_columns()` builds this display.
The public list columns already carry exact records. Ordinary widening
requires knowledge of the strategy's own settings and the public names of
the two columns. The case for a public projection is strongest for a shared
adapter that can name arbitrary axes and handle mixed types consistently.
This example has no need for one. It requires research choices that a
projection cannot make, including the coordinate order, the slice and the
meaning of extra trials at one coordinate.

Apply [revision 65](../../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#revision-65)
to the difference between a widened analyst table and a selection view.
This probe selects from the full ranked table after deliberate eligibility
screening. A finite Sharpe of about 29.4 on `medium2` describes the observed
prefix under the baseline policy. M1 will withhold partial Sharpe, volatility
and annualized return and enforce positive admission at extraction and
promotion. Rebuild a fresh saved sweep in the integrated format and repeat
the issues, finite-score screen, explicit position and ordered alternatives.
Any analysis extended to retained return, equity or trade exports inherits
M1's ownership and qualification rules. This score-and-settings probe uses
the public sweep rows without retained exports. Related evidence is in the
[WS11a parameter probe](../../ws11a/round3/probes/param_space_fixed.R),
[Cut 58 score states](../../cut58/ws119/score_states.R) and
[fills and sweep restoration contract](../../../../inst/design/contracts.md#contract-result-fills-and-sweep-restoration).

## C5 · Decision explanations

| Quantity | Reconciliation in the fixture | Public source or inference |
| --- | --- | --- |
| Weights, existing holdings and sizing base | `AAA/BBB/CCC` weights are `0/.6/.4` with `5/0/2` shares. Decision equity is 275, made up of 20 cash and 255 marked holdings. | The weights are authored strategy settings here, read through `ledgr_run_info(s, bt$run_id)$params$weights`. `ledgr_run_explain()` gives held quantity and equity gives decision cash and book value. A dynamic strategy's weights require separate authored evidence or inference. |
| Requested, guarded and rounded quantities | `BBB` has budget 165 on a close of 24, giving 6.875 shares before flooring and 6 after flooring. `CCC` goes from 2.2 to 2 on a close of 50. `AAA` targets zero. | In diagnostics with `stage == "sizing"`, `target_before_risk` is requested quantity, `target` is pre-floor quantity and `quantity` is rounded quantity. The names need the stage to acquire their meanings. The public help promises the values, and the [diagnostic writer](../../../../R/fold-loop.R#L981) resolves the exact map. |
| Risk adjustment | `BBB` moves from 6 to `137.5 / 24` shares. `AAA` and `CCC` retain their rounded targets. | Explain's before/after fields give the adjustment. Attribution to the fixture's single 50% cap follows from the declared rule and decision equity. The probe found no separate risk-stage reason row for this cap. |
| Attempts and affordability | On the next open, `AAA` sells 5 at 31. The `BBB` buy would cost about 229.17 at 40 under the fixture's zero fees. Sale proceeds bring cash from 20 to 175. `BBB` is refused and `CCC` has no change. | Explanation links decision and attempt. Execution diagnostics supply the resolved attempt price. Quantity delta and gross cost are calculated from the recorded fields. Reconciliation gives cash before and virtual/posted final cash. It has no cash balance for each attempted leg. Diagnostic display sequence supplies no sale-funding order. |
| Actual positions and cash | The sole fill and ledger posting add 155 cash and remove five `AAA` shares. End holdings are `0/0/2`, with 175 cash and 275 equity. Decision-mark gross exposure moves from 244 intended to 237.5 after risk and 100 actual. | Fills and ledger establish the posting, explanation the resulting per-name quantities, reconciliation the three gross measures and equity the next close's valuation. The focused sizing summary reports 88.73% pooled coverage and completion reports one cash refusal on a completed run. |

The historical reconciliation and explanation tables matched after close and
verified reopening. The v0.3.1 investigation can test a stage-labelled
portfolio view with another policy and multi-leg cash adjustments before
committing to more fields. In particular, a join on `diagnostic_seq` reaches
the reconciliation marker, while a join on decision time brings the cash
context to the legs. A pulse snapshot can preview the opening-state context
for a proposed decision. It supplies the experiment's opening state. The earlier
[WS11 portfolio fixture](../../../spikes/research_ux/portfolio.R),
[WS11a refusal cases](../../ws11a/round3/probes/task4/repro.R) and
[inspection synthesis](../../../../inst/design/rfc/rfc_inspection_reporting_api_v0_2_3_synthesis.md#34-explain-a-missing-purchase)
already establish the need to identify the other leg and separate the
attempt clock. Use the [public reads contract](../../../../inst/design/contracts.md#contract-result-read-surfaces)
for any subsequent schema proposal.

## C6 · Indicator discovery and analysis

The fresh registry lists six registered names. The TTR rule table gives
inference forms, including `BBands` on close with warm-up `n`. Installed
help identifies the available constructor patterns. The actual bundle
resolves four feature IDs, including `bbands_pctb` for backend output `pctB`.
At the first full window, all four values agreed with `TTR::BBands()` on
the three observed closes. The preparation reader showed `requires_bars`
and `stable_after` of three for the four TTR outputs and native SMA,
TTR 0.24.4 with provider attestation for the four, and identical evidence
after verified reopening. The fixture's source consults only `bbands_mavg`
and preparation shows all five definitions. An analyst given only that
preparation record can establish preparation, including each output's
policy, and needs other evidence to establish consultation.

The single-pulse projections put all four output values beside close in
wide form or one row per instrument and feature in long form. At session
seven AAA's close is 17 and the centre band is 16. For multiple sessions,
keep the original long history per source. In the missing AAA session the
default policy carries close 13. Native SMA and `bbands_mavg` can use that
input, giving 12.66667. The other bands exclude carried inputs and need to
re-warm. Turning price carry off leaves a missing required input for SMA
and marks the subsequent re-warm rows. The first two sessions are ordinary
initial warm-up. The all-sessions observation rule can exclude an instrument
even when its latest output is finite. Use explicit instruments and a chosen
observation threshold before aligning histories.

At session six DDD's sessions five and six are both ordinary. At session
seven a late lifetime fact restates those two bar cells as inactive-interval
prints. Their values remain 55 and 61. The corresponding feature vintages
retain the earlier decision-time evidence and their original 50.33333 and
55.33333 centre-band values. A restated price column in an aligned table
therefore has a different information basis from the feature vintage in
the same row. The wide and long pulse values answer a single-cutoff
question. The present `ledgr_history_*` recipe answers the multi-session
question with an explicit one-to-one join. Its strongest limitation is
that the concise numerical projection discards source-specific cell
evidence. That is the case for evaluating an aligned public result in
v0.3.1 alongside the ordinary-R recipe.

This extends the [WS11a research questions](../../ws11a/round3/README.md#research-questions),
the [native gap example](../../../spikes/research_ux/indicator.R),
the [late-fact example](../../../../vignettes/causal-history.qmd#when-a-fact-arrives-late)
and the [TTR carry split](../../../../inst/design/rfc/rfc_external_indicator_contract_v0_2_3_synthesis_v3.md#9-verification-and-cost).
The existing [Cut 58 copied-file probe](../../cut58/ws119/final/copy-without-ttr.txt)
establishes preparation access without TTR installed. This replay used the
installed provider for the independent calculation and pulse histories.

## Evidence index

| Case | Executable | Recorded output |
| --- | --- | --- |
| Installed help and probe dispatch | [run.R](run.R) | `help` prints the installed references. Discovery checks are recorded in [indicators.txt](indicators.txt). |
| Colliding and compound settings, issues, heatmap and reopened selection | [sweep.R](sweep.R) | [sweep.txt](sweep.txt). The heatmap PNG is regenerated in scratch. |
| Historical portfolio decision, affordability and reopening | [rebalance.R](rebalance.R) | [rebalance.txt](rebalance.txt) |
| Indicator discovery, preparation, TTR cross-check, late facts and carry | [indicators.R](indicators.R) | [indicators.txt](indicators.txt) |

Use the [pinned install](../baseline.md) and [dependency environment](../environment.md).
Give the R process `TMPDIR` set to the analysis scratch `tmp` directory and
`WS11B_R_USER_LIBRARY` set to the local dependency library. Run
`"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" <absolute path to run.R> <case>`
with `sweep`, `rebalance`, `indicators` or `help`. R must start with the
scratch temp directory so package-level temporaries stay in the audit area.
The final runs exited successfully under the inherited Windows environment.
An earlier launcher with a stripped environment exited during shutdown
after recording output. Loading dependencies alone reproduced that exit.

No new scope-freeze repair or product escalation follows from these three
cases. Reconcile C3 with M1, teach the public workflows in WS12 and carry
the C5/C6 comparison cases into the existing v0.3.1 investigation.
