# Experiment Store


Every committed run is stored with its evidence. By the end of this
article you can find your runs again, label and compare them, see what
produced each one, and reopen them in a later session. For snapshot
creation and data-input boundaries, read
`vignette("data-input-and-snapshots", package = "ledgr")`.

> [!NOTE]
>
> ### Running this yourself
>
> This article is evaluated when rendered. It writes to temporary DuckDB
> stores so package builds and local previews do not leave project
> artifacts behind. In real work, use a project-local path such as
> `artifacts/ledgr_store.duckdb`.


> [!WARNING]
>
> ### Pre-CRAN compatibility
>
> ledgr is pre-CRAN. Store schemas, config hashes, provenance formats, and
> experimental APIs may change before the first CRAN release. Treat stores
> created with pre-CRAN ledgr as research artifacts for the version that
> produced them, and expect to rerun experiments after upgrading.


The examples use `dplyr` for data preparation and compact display. It is
a suggested package used by the vignettes, not part of the
experiment-store contract.

``` r
library(ledgr)
library(dplyr)
data("ledgr_demo_bars", package = "ledgr")
```

## Temporary Snapshot Setup

This article uses a small snapshot in a temporary store from
`ledgr_temp_store()`, so the store examples are self-contained. A real
project passes a persistent path, so its runs outlive the R session. The
full snapshot lifecycle is covered in
`vignette("data-input-and-snapshots", package = "ledgr")`.

``` r
db_path <- ledgr_temp_store(file.path(tempdir(), "ledgr_store_demo.duckdb"))

bars <- ledgr_demo_bars |>
  filter(
    instrument_id %in% c("DEMO_01", "DEMO_02"),
    between(
      ts_utc,
      ledgr_utc("2019-01-01"),
      ledgr_utc("2019-06-30")
    )
  )

snapshot <- ledgr_snapshot_from_df(
  bars,
  db_path = db_path,
  snapshot_id = "store_demo_snapshot"
)
```

After snapshot creation, store operations take `snapshot`, not
`db_path`. In a new R session, recover the handle with
`ledgr_snapshot_open(db_path, snapshot_id)`.

## Record Two Variants For Comparison

``` r
features <- list(ledgr_ind_sma(20))

trend_strategy <- function(ctx, params) {
  above <- ctx$close > ctx[["sma_20"]]
  ctx |>
    ledgr_selection(where = above, missing = "exclude") |>
    ledgr_target_quantity(ctx, params$qty)
}

exp <- ledgr_experiment(
  snapshot = snapshot,
  strategy = trend_strategy,
  features = features,
  opening = ledgr_opening(cash = 10000),
  cost_model = ledgr_cost_zero()
)

bt_small <- exp |>
  ledgr_run(params = list(qty = 5), run_id = "trend_qty_5")

bt_large <- exp |>
  ledgr_run(params = list(qty = 15), run_id = "trend_qty_15")
```

## Discover Runs

`ledgr_run_list()` is the store discovery view.

``` r
ledgr_run_list(snapshot)
```

    # ledgr run list
    # A tibble: 2 x 10
      run_id       label tags  status final_equity total_return complete_performance
      <chr>        <chr> <chr> <chr>         <dbl> <chr>        <lgl>
    1 trend_qty_5  <NA>  <NA>  DONE         10042. +0.4%        TRUE
    2 trend_qty_15 <NA>  <NA>  DONE         10125. +1.3%        TRUE
      achieved_end_utc    valuation_state reproducibility_level
      <dttm>              <chr>           <chr>
    1 2019-06-28 00:00:00 current         tier_1
    2 2019-06-28 00:00:00 current         tier_1

    # i 2 runs attempted: 2 done, 0 incomplete, 0 failed.
    # i Full identity and telemetry columns remain available on this tibble.
    # i Inspect one run with ledgr_run_info(snapshot, run_id).

Both runs finished with status `DONE`. Each shows `TRUE` for
`complete_performance` and June 28, 2019 UTC for `achieved_end_utc`. The
list has no achieved-prefix footer because neither run has status
`INCOMPLETE`. The footer considers all listed rows, even those hidden by
the print limit.

Use labels and tags for mutable human-facing organization.

``` r
snapshot <- snapshot |>
  ledgr_run_label("trend_qty_5", "Baseline quantity") |>
  ledgr_run_tag("trend_qty_5", c("baseline", "trend")) |>
  ledgr_run_tag("trend_qty_15", c("trend", "larger-size"))

ledgr_run_list(snapshot)
```

    # ledgr run list
    # A tibble: 2 x 10
      run_id       label             tags               status final_equity total_return
      <chr>        <chr>             <chr>              <chr>         <dbl> <chr>
    1 trend_qty_5  Baseline quantity baseline, trend    DONE         10042. +0.4%
    2 trend_qty_15 <NA>              larger-size, trend DONE         10125. +1.3%
      complete_performance achieved_end_utc    valuation_state reproducibility_level
      <lgl>                <dttm>              <chr>           <chr>
    1 TRUE                 2019-06-28 00:00:00 current         tier_1
    2 TRUE                 2019-06-28 00:00:00 current         tier_1

    # i 2 runs attempted: 2 done, 0 incomplete, 0 failed.
    # i Full identity and telemetry columns remain available on this tibble.
    # i Inspect one run with ledgr_run_info(snapshot, run_id).

Tags and labels do not alter snapshot hashes, strategy hashes, parameter
hashes, config hashes, or result artifacts.

The returned objects are still tibbles. When you need a custom view,
convert to a tibble and select the columns you want.

``` r
ledgr_run_list(snapshot) |>
  as_tibble() |>
  select(run_id, label, tags, status, final_equity, pulse_count)
```

    # A tibble: 2 x 6
      run_id       label             tags               status final_equity pulse_count
      <chr>        <chr>             <chr>              <chr>         <dbl>       <int>
    1 trend_qty_5  Baseline quantity baseline, trend    DONE         10042.         129
    2 trend_qty_15 <NA>              larger-size, trend DONE         10125.         129

## Inspect And Compare

``` r
info <- ledgr_run_info(snapshot, "trend_qty_5")
info
```

    ledgr Run Info
    ==============

    Run ID:           trend_qty_5
    Label:            Baseline quantity
    Status:           DONE
    Archived:         FALSE
    Tags:             baseline, trend

    Completion Evidence:
      Status:           DONE
      Requested Window: 2019-01-01T00:00:00Z to 2019-06-28T00:00:00Z
      Achieved Window:  2019-01-01T00:00:00Z to 2019-06-28T00:00:00Z
      Stop Reason:      none
      Last Fully Valued: 2019-06-28T00:00:00Z
      Last Executed:    2019-06-05T00:00:00Z
      Performance:       complete
      Affected IDs:      none recorded

    Snapshot:         store_demo_snapshot
    Snapshot Hash:    1fcf398bd5a3cee997cdf0d00037b4e55bb29997c5b14b5e5d91fc8175ccd99b
    Snapshot source:  embedded
    Snapshot evidence:local match
    Feature Set Hash: 1b93b8cc633cc3b37e3bf1950dc1712a9069c8e3b73e3802a9a3e15bb6bd4002
    Risk Chain Hash:  ce0aa2d6f312a942e4a35c4c5f3244333b5ea9a0723893acaf444cc005cd4675
    Config Hash:      76d8539a427281d117e974ea17235546ffb2db97ce5e94a1745b0c8159e1a5fe
    Source Hash:      9a45781308ca40a59b51ee10b4a4039f520322cc511b5dfa3e11ba34b5fb5b87
    Params Hash:      1b54b8566d56264f55000da0922cc5eb4d1692b873ec1e272e7a29d1b2b1a4a1
    Preflight tier:   tier_1
    Fill Timing:      dense_bar_timestamp
    Timing Version:   N/A
    Elapsed Sec:      2.630

`ledgr_run_info()` is the detailed metadata view. It includes compact
telemetry, status, identity hashes, and reproducibility tier. The hashes
identify every input and are the same whenever the same inputs run;
`Elapsed Sec` describes how this execution went on this machine and can
differ between otherwise identical runs.

Useful fields include:

| Field | Meaning |
|----|----|
| `run_id`, `status`, `label`, `tags`, `archived` | mutable and immutable run organization fields |
| `snapshot_id`, `snapshot_hash` | snapshot identity registered with the run |
| `snapshot_source`, `snapshot_evidence_invalid` | embedded or external source and local evidence check. TRUE flags disagreement, FALSE means a local match, and NA means unchecked external data |
| `strategy_source_hash`, `strategy_params_hash`, `config_hash` | strategy, parameter, and run-configuration identity |
| `strategy_schedule`, `schedule_hash` | canonical decision schedule and its identity |
| `reproducibility_level` | strategy preflight tier recorded with the run |
| `elapsed_sec`, `pulse_count` | execution telemetry |
| `decision_pulse_count`, `scheduled_skip_count` | invoked decisions and schedule-controlled skips |
| `error_msg` | failure diagnostic for non-completed runs |

A scheduled skip means ledgr deliberately did not construct a decision
context or invoke the callback on that pulse. It is not an explicit
`ctx$hold()` from the strategy. Economic events, reconciliation and
in-memory strategy-state updates still run, so the two counts describe
callback cadence rather than missing market time.

``` r
comparison <- ledgr_run_compare(snapshot, run_ids = c("trend_qty_5", "trend_qty_15"))
comparison
```

    # ledgr comparison
    # A tibble: 2 x 11
      run_id       label final_equity total_return sharpe_ratio max_drawdown n_trades win_rate
      <chr>        <chr>        <dbl> <chr>               <dbl> <chr>           <int> <chr>
    1 trend_qty_5  Ba...       10042. +0.4%               0.838 -0.5%              12 25.0%
    2 trend_qty_15 <NA>        10125. +1.3%               0.851 -1.5%              12 25.0%
    # i 3 more variables: valuation_state <chr>, assumed_terminal_outcomes <int>,
    #   reproducibility_level <chr>

    # i 2 runs attempted: 2 done, 0 incomplete, 0 failed.
    # i Only DONE runs are compared; incomplete and failed runs stay listed by ledgr_run_list().
    # i Fill timing comparable: yes (same_timing_convention).
    # i Full identity and telemetry columns remain available on this tibble.
    # i Inspect one run with ledgr_run_info(snapshot, run_id).

The two runs differ only in quantity: tripling it roughly triples the
profit and the drawdown while the Sharpe ratio barely moves. Both Sharpe
ratios are annualized from half a year of two demo instruments, so they
describe this sample, not the rule. Comparison is read-only and does not
rerun strategies. `n_trades` counts closed, realised trade observations,
not every fill. A run can have fills but no closed trades yet, in which
case win rate is not defined.

`ledgr_run_compare()` starts from the durable snapshot handle because it
reads stored run artifacts. When you want the comparison to use an
experiment’s metric assumptions, pass that context explicitly:

``` r
exp_comparison <- ledgr_run_compare(
  snapshot,
  run_ids = c("trend_qty_5", "trend_qty_15"),
  metric_context = ledgr_metric_context(exp)
)
```

The printed comparison formats some columns for reading, and a
`select()` on the comparison keeps that print. The columns underneath
are raw numbers, so code can use them directly, as the ranking below
does. For a report table that prints the numbers as they are, convert
with `as_tibble()` first and format percentages yourself:

``` r
comparison_report <- comparison |>
  as_tibble() |>
  select(run_id, final_equity, total_return, sharpe_ratio, max_drawdown, n_trades)

comparison_report
```

    # A tibble: 2 x 6
      run_id       final_equity total_return sharpe_ratio max_drawdown n_trades
      <chr>               <dbl>        <dbl>        <dbl>        <dbl>    <int>
    1 trend_qty_5        10042.      0.00418        0.838     -0.00499       12
    2 trend_qty_15       10125.      0.0125         0.851     -0.0148        12

After selecting a run, reopen it and inspect the underlying result
tables rather than parsing the printed comparison:

``` r
best_run_id <- comparison |>
  arrange(desc(total_return)) |>
  pull(run_id) |>
  first()

best_bt <- ledgr_run_open(snapshot, best_run_id)
tail(ledgr_results(best_bt, what = "equity"), 3)
```

    # A tibble: 3 x 7
      run_id       ts_utc     equity   cash positions_value running_max drawdown
      <chr>        <date>      <dbl>  <dbl>           <dbl>       <dbl>    <dbl>
    1 trend_qty_15 2019-06-26 10125. 10125.               0      10201. -0.00743
    2 trend_qty_15 2019-06-27 10125. 10125.               0      10201. -0.00743
    3 trend_qty_15 2019-06-28 10125. 10125.               0      10201. -0.00743

``` r
close(best_bt)
```

## Inspect Stored Strategy Source

Completed runs keep strategy provenance in the experiment store: the
source text, parameters, hashes and dependency metadata that produced
each run. `ledgr_run_strategy(snapshot, run_id, trust = FALSE)` reads
them without executing anything;
`vignette("reproducibility", package = "ledgr")` teaches that reader and
when trusted recovery is appropriate.

When a run ID is missing, store lookup helpers fail with class
`ledgr_run_not_found`, so code can tell a typo from other store errors:

``` r
tryCatch(
  ledgr_run_info(snapshot, "missing_run"),
  ledgr_run_not_found = function(error) class(error)[[1]]
)
```

    [1] "ledgr_run_not_found"

## Reopen A Completed Run In A Later Session

`ledgr_run_open()` reconstructs a completed run handle from stored
artifacts. It does not recompute the strategy. This is useful when you
want full result tables or plots after restarting R.

``` r
reopened <- ledgr_run_open(snapshot, "trend_qty_5")
summary(reopened)
```

    ledgr Backtest Summary: trend_qty_5
    Status: DONE
    Window: 2019-01-01 to 2019-06-28 UTC, as requested
    Total Return: 0.42% (requested window)
    Cash refusals (insufficient_cash): 0
    Economic events: NOT SUPPLIED - returns may omit distributions

    Performance Metrics:
      Total Return:        0.42%
      Annualized Return:   0.82%
      Max Drawdown:        -0.50%

    Risk Metrics:
      Risk-Free Rate:      0.00% annual
      Annualization:       252 periods/year (US equity daily (default))
      Volatility (annual): 0.98%
      Sharpe Ratio:        0.838

    Trade Statistics:
      Closed Trades:       12
      Win Rate:            25.00%
      Avg Trade:           $3.48

    Exposure:
      Time in Market:      66.67%

    Sizing Evidence:
      Decision clock:                    accepted decision mark
      Currency:                          USD
      Aggregation:                       exposure-weighted across priced sizing rows
      Evidenced decisions (may overlap): 0
      Decisions with unavailable intent: 129
      Decisions with no sizing instruction: 0
      Rounded-to-zero instructions:      0
      Coverage (pooled):                 N/A
      Coverage (minimum decision):       N/A
      Coverage (last decision):          N/A
      Final actual invested exposure:    0.00% (final valued pulse)
      Decision-exposure diagnostics (cross-decision sums; not portfolio exposure or P&L):
        Requested value:                 NA
        Post-guard pre-floor value:       NA
        Rounded value:                   NA
        Rounding difference:             NA

    Execution Evidence:
      Execution Clock:      bar_native
      Fill Timing:         dense_bar_timestamp
      Quantity steps: whole units (default).
      Steps govern the sizing verbs; raw and risk targets stay literal.

    Completion Evidence:
      Status:           DONE
      Requested Window: 2019-01-01T00:00:00Z to 2019-06-28T00:00:00Z
      Achieved Window:  2019-01-01T00:00:00Z to 2019-06-28T00:00:00Z
      Last Fully Valued: 2019-06-28T00:00:00Z
      Last Executed:    2019-06-05T00:00:00Z
      Performance:       complete
      Affected IDs:      none recorded

    Corporate-Action Evidence:
    Price basis: UNDECLARED - distribution double counting cannot be ruled out
      Full policy record: summary(bt, what = "actions")

``` r
tail(ledgr_results(reopened, what = "equity"), 3)
```

    # A tibble: 3 x 7
      run_id      ts_utc     equity   cash positions_value running_max drawdown
      <chr>       <date>      <dbl>  <dbl>           <dbl>       <dbl>    <dbl>
    1 trend_qty_5 2019-06-26 10042. 10042.               0      10067. -0.00251
    2 trend_qty_5 2019-06-27 10042. 10042.               0      10067. -0.00251
    3 trend_qty_5 2019-06-28 10042. 10042.               0      10067. -0.00251

``` r
close(reopened)
```

Only completed runs can be reopened. Failed or incomplete runs remain
inspectable through `ledgr_run_info()`.

Store-level helpers such as `ledgr_run_info()`, `ledgr_run_list()`, and
`ledgr_run_compare()` use the snapshot handle and remain available after
a completed run handle is closed. Result-table helpers such as
`ledgr_results()` need a live or reopened backtest handle.

## Recovery

Most ledgr recovery workflows should start with the high-level store
helpers above:

- use `ledgr_snapshot_open()` to reopen the sealed snapshot store;
- use `ledgr_run_open()` to reopen a completed run handle;
- use `ledgr_run_info()` and `ledgr_run_strategy()` to inspect stored
  metadata and strategy provenance.

The lower-level recovery pair is public for restart inspection and for
tools that need to work directly against the store connection.

`ledgr_db_init(db_path)` opens a DBI connection to a ledgr DuckDB store
and ensures the ledgr schema exists. In normal workflows, ordinary users
usually do not need it because snapshot and run helpers open, verify,
and close the required connections for their own operations.

Use `ledgr_results(bt, "equity")` for ordinary inspection. **Explicit
recovery can write to the file.** Give
`ledgr_state_reconstruct(run_id, con)` a writable connection outside a
transaction. It recomputes the full sealed snapshot hash every time,
replays the recorded ledger, and returns positions, cash, profit and
loss and the equity curve through the last fully valued pulse.

- **Repair a terminal run.** For `DONE` or `INCOMPLETE`, recovery
  replaces a missing, partial or incorrect equity curve. It leaves equal
  rows alone.
- **Finish interrupted publication.** If the fold committed before a
  crash left the run `FAILED` or `RUNNING`, recovery verifies the stored
  identity, calendar and completion. It publishes equity, status and
  status telemetry together without loading your research packages or
  calling your strategy. It cannot supply a missing promotion audit. If
  the fold never committed, restart from the beginning with
  `ledgr_run()` and the original experiment and run ID.

A stop before the first valuation returns the opening positions and
empty cash, P&L and equity tables. Later fills remain in the ledger and
fills. A failed check leaves the store unchanged. A valid snapshot
cannot establish that nobody edited the ledger. A consistent edit can
change the rebuilt result.

``` r
con <- ledgr_db_init(db_path)
state <- ledgr_state_reconstruct("trend_qty_5", con)
DBI::dbDisconnect(con, shutdown = TRUE)

names(state)
```

    [1] "positions"    "cash"         "pnl"          "equity_curve"

Recovery cannot repair a sealed snapshot, migrate an old store, recover
missing strategy dependencies or reconcile a broker account.

## Archive Without Deleting

``` r
snapshot <- snapshot |>
  ledgr_run_archive("trend_qty_15", reason = "larger position kept for reference")

ledgr_run_list(snapshot)
```

    # ledgr run list
    # A tibble: 1 x 10
      run_id      label             tags            status final_equity total_return
      <chr>       <chr>             <chr>           <chr>         <dbl> <chr>
    1 trend_qty_5 Baseline quantity baseline, trend DONE         10042. +0.4%
      complete_performance achieved_end_utc    valuation_state reproducibility_level
      <lgl>                <dttm>              <chr>           <chr>
    1 TRUE                 2019-06-28 00:00:00 current         tier_1

    # i 1 runs attempted: 1 done, 0 incomplete, 0 failed.
    # i Full identity and telemetry columns remain available on this tibble.
    # i Inspect one run with ledgr_run_info(snapshot, run_id).

Archiving hides a run from default listings without deleting artifacts.

## Back Up A Closed Store

The experiment store is an ordinary DuckDB file. Back it up only after
every run and snapshot handle using it has been closed.

> [!WARNING]
>
> ### Back up closed stores
>
> Close live handles, then copy or sync the store with the rest of the
> project’s research artifacts.
>
> ``` r
> dir.create("backups", showWarnings = FALSE)
> file.copy(
>   "artifacts/ledgr_store.duckdb",
>   file.path("backups", paste0("ledgr_store_", Sys.Date(), ".duckdb")),
>   overwrite = TRUE
> )
> ```
>
> Do not copy a file while another ledgr process has it open. For a larger
> project, keep the same closed-file rule and use your normal versioned
> backup or sync system.


## Resource Cleanup

`ledgr_run()` and `ledgr_run_open()` return live handles for durable run
artifacts. The artifacts are already durable when a run completes, and
ordinary result inspection opens and closes read connections per
operation. Use `close(bt)` as explicit resource cleanup in long
sessions, tests, and explicit-open workflows. Close snapshot handles
when the workflow is finished.

## Share A Closed Experiment

Use a separate project file for work you intend to share. Copying sends
**every snapshot and experiment in the file**, including archived runs,
other studies, saved sweeps, captured code, notes and data. Inventory
all snapshots, review each study and check redistribution rights before
sending it. Archiving a run only hides it from the default list. A run
list covers one snapshot. A local match checks the recorded identity and
sealed header. An unchecked external source still needs its separate
file for some answers.

This example uses invented prices. Close all handles and connections in
every process before copying. Use a writable destination and compatible
ledgr and DuckDB builds. Only open files from a trusted source.
Verifying the sealed inputs checks their content against the recorded
hash. It cannot certify a file’s safety, authorship, results or
permission to share it.

``` r
path <- tempfile(fileext = ".duckdb")
bars <- data.frame(
  ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:3,
  instrument_id = "AAA", open = 10:13, high = 10:13, low = 10:13,
  close = 10:13, volume = 1000
)
s <- ledgr_snapshot_from_df(bars, db_path = path, snapshot_id = "prices")
strategy <- function(ctx, params) {
  if (ctx$ts_utc == "2020-01-01T00:00:00Z") return(c(AAA = 1))
  if (ctx$ts_utc == "2020-01-02T00:00:00Z") return(c(AAA = 10))
  ctx$hold()
}
study <- ledgr_experiment(s, strategy, opening = ledgr_opening(25),
                          cost_model = ledgr_cost_zero())
run <- ledgr_run(study, run_id = "cash_limit")
close(run)
ledgr_snapshot_close(s)

inventory <- ledgr_snapshot_list(path)
for (id in inventory$snapshot_id[inventory$status == "SEALED"]) {
  item <- ledgr_snapshot_open(path, id)
  print(ledgr_run_list(item, include_archived = TRUE))
  ledgr_snapshot_close(item)
}
```

    # ledgr run list
    # A tibble: 1 x 10
      run_id     label tags  status final_equity total_return complete_performance
      <chr>      <chr> <chr> <chr>         <dbl> <chr>        <lgl>
    1 cash_limit <NA>  <NA>  DONE             27 +8.0%        TRUE
      achieved_end_utc    valuation_state reproducibility_level
      <dttm>              <chr>           <chr>
    1 2020-01-04 00:00:00 current         tier_1

    # i 1 runs attempted: 1 done, 0 incomplete, 0 failed.
    # i Full identity and telemetry columns remain available on this tibble.
    # i Inspect one run with ledgr_run_info(snapshot, run_id).

``` r
folder <- tempfile()
dir.create(folder)
copy <- file.path(folder, "shared.duckdb")
stopifnot(file.copy(path, copy))

received <- ledgr_snapshot_open(copy, "prices", verify = TRUE)
record <- ledgr_run_open(received, "cash_limit")
fills <- ledgr_run_fills(record)
why <- ledgr_run_explain(record, "AAA")
print(why[c("ts_utc", "target_after_risk", "execution_outcome", "execution_reason")])
```

    Decision explanation | 4 decisions | 4 columns
      decision time target outcome   reason
      2020-01-01         1 filled    -
      2020-01-02        10 no_fill   insufficient_cash
      2020-01-03         1 no_action no_target_change
      2020-01-04         1 no_action no_target_change
    All rows and columns: tibble::as_tibble(x).

``` r
stopifnot(nrow(fills) == 1L, fills$price == 11,
          "insufficient_cash" %in% why$execution_reason)
close(record)
ledgr_snapshot_close(received)
```

The first order bought one share at 11, leaving 14 in cash. Reaching ten
shares would have cost another 108 at the next open. The explanation
shows the cash refusal on the decision that requested the purchase.

The recipient needs only the new file and compatible software to inspect
these recorded answers. A new experiment needs its own strategy and
dependencies. Review any supplied code before choosing to execute it.

### Check the copy on another computer

Start a fresh R session with compatible ledgr, R and DuckDB versions.
Use a writable copy of the closed file and keep the original untouched.
For the example above, put the received file in your project under
`shared.duckdb`. Check the recorded fill before deciding whether to
recover any code.

``` r
library(ledgr)
s <- ledgr_snapshot_open("shared.duckdb", "prices", verify = TRUE)
original <- ledgr_run_open(s, "cash_limit")
ledgr_run_fills(original)
evidence <- ledgr_run_strategy(s, "cash_limit")
print(evidence)
close(original)
ledgr_snapshot_close(s)
```

Expect one share at 11. For a sweep-only file, use `ledgr_sweep_list(s)`
and `ledgr_sweep_strategy(s, sweep_id)` while the snapshot is open.
Print the result to inspect escaped text without evaluating the
strategy. A hash checks consistency. It cannot establish who wrote the
file. Never source unfamiliar text. Only request `trust = TRUE` after
reviewing the code and dependencies. Loading a package can execute its
startup hooks.

Promotion uses the experiment you supply. If you select a row from
strategy A and promote it with strategy B, ledgr warns about the change
and records both identities. Inspect `ledgr_promotion_context()` on the
new run. This answers how B trades with the chosen settings. To
reproduce A, recover A, restore its schedule, features, parameters,
opening book, execution settings and seed, run under a fresh ID and
compare results. See the worked comparison in
`vignette("reproducibility", package = "ledgr")`.

Before sharing, check the literal values in reachable helpers,
parameters and notes for secrets or confidential research. Removing a
script from your computer leaves the stored definitions intact. Use a
separate project store from the start if only part of your research can
be shared.

## Where Next

- `vignette("reproducibility", package = "ledgr")` explains what a
  stored run can and cannot reproduce, and the strategy tiers.
- `vignette("metrics-and-accounting", package = "ledgr")` covers fills,
  trades, equity rows, and metric definitions.
- `vignette("data-input-and-snapshots", package = "ledgr")` covers
  snapshot creation and sealed-data boundaries.
