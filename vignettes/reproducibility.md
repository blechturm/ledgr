# On Reproducibility: Provenance and Strategy Tiers


ledgr treats a backtest result as an experiment artifact. The question
is not only “what was the return?” The question is:

``` text
which sealed data, which strategy, which parameters, which features,
which opening state, and which execution assumptions produced this run?
```

This article shows how to inspect what ran, rebuild the strategy and
compare a fresh run against the original. Reusing the same completed ID
returns the existing result. Only a fresh execution and comparison can
show whether you reproduced it.

> [!WARNING]
>
> ### Evidence is not validation
>
> Provenance records what ran. It does not prove that a selected strategy
> will generalize. A promoted candidate, a verified strategy hash, and a
> sealed snapshot are evidence-capture tools, not statistical validation
> of the selection rule.


## Setup

``` r
library(ledgr)
library(dplyr)
data("ledgr_demo_bars", package = "ledgr")

bars <- ledgr_demo_bars |>
  filter(
    instrument_id %in% c("DEMO_01", "DEMO_02"),
    between(
      ts_utc,
      ledgr_utc("2019-01-01"),
      ledgr_utc("2019-06-30")
    )
  )
```

## The Experiment Model

A ledgr run is produced from explicit inputs. The experiment fixes:

- a sealed snapshot;
- a strategy function;
- registered feature definitions;
- an opening state;
- a universe and execution options.

`ledgr_run()` then supplies strategy parameters and an immutable
`run_id`. The run derives fills, ledger events, equity, trades, metrics,
and comparison tables from those inputs. The sealed snapshot is the
evidence base. The strategy declares desired holdings at each pulse. The
feature list declares which derived values are available to the
strategy. The opening state declares cash and any starting positions.

That shape matters because each part has a different reproducibility
role. Market data are sealed. Parameters are stored and hashed. ledgr
records the effective strategy definition. Results are derived from
ledger events rather than remembered from an in-memory session.

## Why `params` Is The Boundary

Use `params` for strategy variation. Parameters are canonicalized,
hashed, and stored with the run. Hidden globals are not.

``` r
strategy <- function(ctx, params) {
  above <- ctx$close > params$threshold
  targets <- ctx$flat()
  targets[above] <- params$qty
  targets
}
```

The same rule matters for every saved run and sweep row: explicit values
can be canonicalized and hashed; an arbitrary interactive session
cannot.

``` r
snapshot <- ledgr_snapshot_from_df(bars, snapshot_id = "research_snapshot")

features <- list(ledgr_ind_returns(5))

strategy <- function(ctx, params) {
  rising <- ledgr_signal_return(ctx, lookback = 5) > params$min_return
  ctx |>
    ledgr_selection(where = rising, missing = "exclude") |>
    ledgr_target_quantity(ctx, params$qty)
}

exp <- ledgr_experiment(
  snapshot = snapshot,
  strategy = strategy,
  features = features,
  opening = ledgr_opening(cash = 10000),
  cost_model = ledgr_cost_zero()
)

bt <- ledgr_run(
  exp,
  params = list(min_return = 0, qty = 10),
  seed = 41L,
  run_id = "qty_10"
)
```

The `final_pulse_no_execution` diagnostic means the rule changed its
target on the last bar, where no later open exists to fill it. It does
not create a fill; `vignette("execution-semantics", package = "ledgr")`
explains it.

## The Provenance Model

For completed runs, ledgr stores run provenance alongside the result
tables. The provenance record includes the effective strategy text,
source hash, typed settings and their fingerprints, dependency-version
metadata, ledgr version, R version, and reproducibility tier.

Read `ledgr_run_info(snapshot, run_id)$config$params` to see what the
strategy received. Access top-level arguments by name, such as
`params$weights`. ledgr sorts these keys before calling a strategy,
factory or indicator. The order *inside* `weights` is preserved, so
`c(A = 1, B = 2)` and `c(B = 2, A = 1)` are different settings.
Reopening a run verifies these records without running your code.

If the strategy has a declarative schedule, provenance also stores its
canonical declaration and schedule hash. The inner strategy source hash
stays the identity of the decision function itself; the schedule
contributes separately to run and candidate identity. A parameterized
schedule records both what the author declared and the fixed rule
resolved for that candidate. The compiled decision mask is temporary
execution state and is not persisted.

Those fields do not make every run perfectly replayable. They make the
claim inspectable. A run should be explainable later: what source text
ledgr captured, which parameters were supplied, whether the source hash
still verifies, and what reproducibility tier ledgr assigned before
execution.

``` r
ledgr_run_info(snapshot, "qty_10")
```

    ledgr Run Info
    ==============

    Run ID:           qty_10
    Label:            NA
    Status:           DONE
    Archived:         FALSE
    Tags:             NA

    Completion Evidence:
      Status:           DONE
      Requested Window: 2019-01-01T00:00:00Z to 2019-06-28T00:00:00Z
      Achieved Window:  2019-01-01T00:00:00Z to 2019-06-28T00:00:00Z
      Stop Reason:      none
      Last Fully Valued: 2019-06-28T00:00:00Z
      Last Executed:    2019-06-27T00:00:00Z
      Performance:       complete
      Affected IDs:      none recorded

    Snapshot:         research_snapshot
    Snapshot Hash:    cdaadbfa3fbadc0110447aeca24257f96787105f9e37e1e4f3ae9c7ed0b67b98
    Snapshot source:  embedded
    Snapshot evidence:local match
    Feature Set Hash: de5d1af37415a1f7423cff4e673f917b944231a8767977d28edd092a775c9097
    Risk Chain Hash:  71863d276abfadf01e5451b8feb3ae38690b42c350db22b2740bf990358c0a11
    Config Hash:      be5ff50fb875be9b34f26965b833f3dee603de42d559ba37b0f3418f006b9462
    Source Hash:      bacaf6e70817b64d2a9221bc85f88607caed1e47d1da0e4a1bad4f61567f2989
    Params Hash:      3220f4b13aab31b2d35b6044d9d6e143ac6a8c9de9edd3353936006a683abdb9
    Preflight tier:   tier_1
    Fill Timing:      dense_bar_timestamp
    Timing Version:   N/A
    Elapsed Sec:      1.730

## Extract Stored Strategy Source

`ledgr_run_strategy()` inspects stored strategy provenance for a run.
The default is intentionally read-only:

``` r
stored <- ledgr_run_strategy(snapshot, "qty_10", trust = FALSE)
print(stored)
```

    ledgr Extracted Strategy
    ========================

    Run ID:              qty_10
    Kind:                function
    Preflight tier:      tier_1
    Source Hash:         bacaf6e70817b64d2a9221bc85f88607caed1e47d1da0e4a1bad4f61567f2989
    Strategy identity:   e442ed5426ca319ba576b27faa70f09566ffc506f75ee3767177eae62efe6e86
    Providers:           ledgr::ledgr_selection, ledgr::ledgr_signal_return, ledgr::ledgr_target_quantity
    Direct packages:     none
    Params Hash:         3220f4b13aab31b2d35b6044d9d6e143ac6a8c9de9edd3353936006a683abdb9
    Hash Verified:       TRUE
    Trust:               FALSE
    Source Available:    TRUE

    Stored source:
    function (ctx, params)
    {
        rising <- ledgr_signal_return(ctx, lookback = 5) > params$min_return
        ledgr_target_quantity(ledgr_selection(ctx, where = rising, missing = "exclude"), ctx, params$qty)
    }

``` r
names(stored[c("R_version", "ledgr_version", "dependency_versions")])
```

    [1] "R_version"           "ledgr_version"       "dependency_versions"

``` r
dependencies <- names(stored$dependency_versions)
dependencies[order(tolower(dependencies), method = "radix")]
```

    [1] "collapse" "DBI"      "digest"   "duckdb"   "ledgr"    "R"        "tibble"
    [8] "TTR"      "yyjsonr"

Printing the record escapes terminal controls. Avoid writing raw source
text from another researcher directly to your console. The field names
above show where the recorded runtime and dependency versions live
without making this article’s render depend on whichever package
versions happen to be installed today. Those versions are metadata, not
a promise that every external system library can be reconstructed.

`trust = FALSE` returns source text and metadata without parsing,
evaluating, or executing the stored source. In this mode, the source
text is just data.

Use `trust = TRUE` only when you explicitly trust the experiment store
and intentionally want ledgr to parse and evaluate the stored text into
a function object.

The recovered schedule is a separate verified declaration. Pass it back
through `schedule = trusted$strategy_schedule`; it is `NULL` for an
unscheduled run.

``` r
trusted <- ledgr_run_strategy(snapshot, "qty_10", trust = TRUE)
is.function(trusted$strategy_function)
```

    [1] TRUE

``` r
rerun_exp <- ledgr_experiment(
  snapshot = snapshot,
  strategy = trusted$strategy_function,
  features = features,
  opening = ledgr_opening(cash = 10000),
  cost_model = ledgr_cost_zero(),
  schedule = trusted$strategy_schedule
)

rerun <- ledgr_run(
  rerun_exp,
  params = trusted$strategy_params,
  seed = 41L,
  run_id = "qty_10_rerun"
)

same_results <- function(what) {
  first <- ledgr_results(bt, what)
  second <- ledgr_results(rerun, what)
  first$run_id <- second$run_id <- NULL
  identical(first, second)
}

stopifnot(same_results("fills"), same_results("equity"))
close(rerun)
```

**Recorded** means the file holds the original evidence. **Recoverable**
means this installation can reconstruct the function. **Reproduced**
means a fresh execution matched the results you compared. Here we
matched all fill and equity columns except the new run ID, using the
same seed. That comparison makes no claim about other machines or other
inputs.

A recorded strategy gives you the text, settings and direct package
requirements that ledgr saved. Check `stored$strategy_record` for the
providers and signal quantities. Matching hashes check consistency. They
cannot tell you who wrote the code or whether you should trust it.

Recovery rebuilds a callable function. It requires compatible R and
ledgr installations and the recorded versions of direct external
packages. You still manage their dependencies, system libraries and
runtime settings. Use a current-format snapshot. Older stores are
refused.

Reproduction goes one step further. Run the recovered strategy with the
same snapshot, parameters, schedule, seed and execution settings under a
fresh run ID. Compare the fills and equity against the original. Reusing
the original ID can return an existing run without executing the
strategy.

To check a decision while developing, call `ex$strategy(pulse, params)`
on a matching pulse snapshot. This is the function the experiment
admitted. A direct call does not apply the schedule, risk rules or
execution costs. For a new scheduled experiment, pass your original or
recovered function and the schedule separately. The scheduled
experiment’s `ex$strategy` already carries its schedule and cannot be
passed to the constructor.

## What preflight can tell you

A common mistake is to try a threshold in the console, use it in a
strategy, and forget to save it with the experiment. Your colleague can
see the trades but has no way to know which threshold you used. Run
`ledgr_strategy_preflight(strategy)` while you write the strategy. It
looks for mistakes like this and tells you which inputs to make
explicit.

**Only run code you trust.** Preflight checks for common mistakes. It
cannot make arbitrary R code safe. For example, ledgr can flag a direct
call to `getOption()`, but an indirect read of the same setting may go
undetected. R can choose methods at runtime, read files or change
external state. A strategy that reads tomorrow’s prices from a file can
pass a static check. Use the public pulse APIs for data available at the
decision time. Keep research settings in `params` and spell out package
calls with `pkg::fn()`.

When someone sends you a snapshot, inspect the stored text first. Review
the functions and their dependencies before you request trusted recovery
or run the code. Preflight, experiment construction and trusted recovery
can load package namespaces and run their startup hooks. They do not
call the strategy. ledgr provides no sandbox. You remain responsible for
the code, the packages and the data they access.

### Make R defaults explicit

A generic called inside a package can dispatch to a method defined in
the current workspace. Even a qualified package call can see that
method. Preflight cannot discover all run-time lookups, indirect option
reads or registered methods. A missing model column can even resolve to
a base value with the same name. Check column names in the supplied data
before fitting a model.

``` r
training <- data.frame(
  y = c(1, 1, 3, 3, NA_real_),
  group = factor(c("a", "a", "b", "b", "a"), levels = c("a", "b"))
)
stopifnot(all(c("y", "group") %in% names(training)))
training$w <- rep(1, nrow(training))
fit <- stats::lm(
  y ~ group, data = training, weights = training$w, contrasts = list(group = "contr.sum"),
  na.action = stats::na.omit
)
format(stats::coef(fit), digits = 3)
```

    (Intercept)      group1
           " 2"        "-1"

``` r
sort(c("a", "B"), method = "radix")
```

    [1] "B" "a"

In ledgr’s controls, explicit digits and contrasts kept fills equal when
the corresponding options changed. Radix sorting kept the same order and
an explicit missing-data policy kept the same residual count in separate
R checks. Those last two checks compared values only. Always build your
training set from information available by the decision date.

Keep the R build, locale, time zone and numeric libraries with your
research notes. Use a native UTF-8 session for non-ASCII strategies. R
versions and locales can change how code is printed or names are
ordered. Feature and indicator fingerprints can also change. The same
package version may have been rebuilt differently. A missing provider or
a changed direct version can stop trusted recovery or execution later. A
branch that first runs months into a backtest can still fail on a
missing column or an indirect dependency. Exercise those branches early.
Restore the recorded installation or inspect the evidence as text. For
an older store format, rebuild from the original inputs with the current
release. There is no migration.

## What the tiers mean

### Tier 1

ledgr can rebuild the strategy from its stored definition using ledgr
and packages distributed with R. The tier describes what preflight
found. It cannot certify that two computers will produce the same
result.

``` r
tier_1_strategy <- function(ctx, params) {
  targets <- ctx$flat()
  targets[] <- params$qty
  targets
}

ledgr_strategy_preflight(tier_1_strategy)
```

    ledgr Strategy Preflight
    =========================

    Tier:    tier_1
    Allowed: TRUE
    Reason:  Static preflight checked source and lexical bindings.

### Tier 2

The strategy also needs a direct package outside the R distribution,
uses a detected random draw, or both. Preserve your R environment and
use the documented seed controls. Preflight cannot find every random
draw.

#### Package Dependencies

``` r
tier_2_strategy <- function(ctx, params) {
  TTR::SMA(c(1, 2, 3), n = 2)
  ctx$flat()
}

ledgr_strategy_preflight(tier_2_strategy)
```

    ledgr Strategy Preflight
    =========================

    Tier:    tier_2
    Allowed: TRUE
    Reason:  Direct packages: TTR
    Package Dependencies: TTR 0.24.4

    Notes:
    - Direct packages: TTR

The `TTR::SMA()` call is written this way on purpose. Namespace
qualification tells ledgr which package supplies the function. That
makes the dependency visible in the preflight result and keeps the
strategy inspectable. ledgr records the direct package version and
checks it before execution. You still need to install that version and
preserve its dependencies. A package rebuilt under the same version can
behave differently. ledgr does not pin R, recommended packages or
numerical libraries. A missing recommended package can cause an error
when the strategy calls it.

#### A common refusal and its repair

Even a single number from your workspace can change a trading decision.
The first strategy below is refused. The second takes the same threshold
as a parameter, so it travels with the run.

``` r
captured_threshold <- 100

refused_capture <- function(ctx, params) {
  above <- ctx$close > captured_threshold
  targets <- ctx$flat()
  targets[above] <- params$qty
  targets
}

tier_1_parameterized <- function(ctx, params) {
  above <- ctx$close > params$threshold
  targets <- ctx$flat()
  targets[above] <- params$qty
  targets
}

list(
  captured_value = ledgr_strategy_preflight(refused_capture)$tier,
  explicit_parameter = ledgr_strategy_preflight(tier_1_parameterized)$tier
)
```

    $captured_value
    [1] "tier_3"

    $explicit_parameter
    [1] "tier_1"

Try `params = list(threshold = 100, qty = 1)` with the second function.
Changing the threshold now gives you a different recorded experiment
input.

#### What ledgr Preserves And What You Own

Tier 2 is allowed for ordinary runs and sequential sweeps. It is not
fully reproducible by ledgr alone. Users own package installation,
package version parity, system libraries, and any other runtime
environment needed by their strategy.

Common environment-management approaches in R projects include `renv`,
Docker, `{rix}` (<https://github.com/ropensci/rix>), and `{uvr}`
(<https://github.com/nbafrank/uvr>). ledgr does not require those tools
and this article does not teach them. The point is simpler: if a
strategy is Tier 2, ledgr can preserve the run evidence, but the user
must preserve the surrounding environment.

### Tier 3: Rejected External State

> [!IMPORTANT]
>
> ### Definition
>
> Preflight found a problem that prevents admission. Fix it before running
> the experiment. There is no override.


Common examples are undeclared helper functions from the interactive
session, wall-clock or process-environment calls such as `Sys.time()`,
`Sys.Date()`, and `Sys.getenv()`, and global assignment with `<<-`.

``` r
my_helper <- function(ctx) ctx$flat()

tier_3_strategy <- function(ctx, params) {
  my_helper(ctx)
}

ledgr_strategy_preflight(tier_3_strategy)
```

    ledgr Strategy Preflight
    =========================

    Tier:    tier_3
    Allowed: FALSE
    Reason:  my_helper resolves to a user function. Use an explicit helper or pkg::fn.
    Unresolved Symbols: my_helper

Declare the helper in both preflight and the experiment. See [Strategy
Authoring
Tools](strategy-authoring-tools.html#reuse-a-rule-from-your-own-script)
for a script you can reuse.

``` r
rules <- list(my_helper = my_helper)
ledgr_strategy_preflight(tier_3_strategy, helpers = rules)
```

    ledgr Strategy Preflight
    =========================

    Tier:    tier_1
    Allowed: TRUE
    Reason:  Static preflight checked source and lexical bindings.
    Included helpers: my_helper
    Unused helpers: none

``` r
repaired <- ledgr_experiment(
  snapshot, tier_3_strategy, helpers = rules,
  opening = ledgr_opening(10000), cost_model = ledgr_cost_zero()
)
```

You can also define a small helper inside the strategy. Keep scalar
configuration in `params` and qualify package calls. Parameters must be
JSON-safe values. Functions belong in the strategy or its helper list.

``` r
repaired_strategy <- function(ctx, params) {
  choose_targets <- function(context, quantity) {
    above <- context$close > params$threshold
    targets <- context$flat()
    targets[above] <- quantity
    targets
  }

  choose_targets(ctx, params$qty)
}

ledgr_strategy_preflight(repaired_strategy)
```

    ledgr Strategy Preflight
    =========================

    Tier:    tier_1
    Allowed: TRUE
    Reason:  Static preflight checked source and lexical bindings.

ledgr refuses a Tier 3 strategy before registering a run or executing a
pulse. The error inherits from `ledgr_strategy_tier3` and
`ledgr_strategy_preflight_error`.

The most common hard rejections are:

| Pattern | Example | Why it fails |
|----|----|----|
| wall-clock access | `Sys.time()` or `do.call("Sys.time", list())` | runtime date/time is not stored run input |
| process environment | `Sys.getenv("TOKEN")` | external process state is not stored run input |
| dynamic evaluation | `get("x")`, `eval(expr)`, `assign("x", 1)` | preflight cannot recover the value path as stored metadata |
| global assignment | `x <<- 1` | strategy mutates state outside the run artifact |
| context mutation | `attr(ctx, "secret") <- 1` | strategy mutates ledgr’s execution context |
| private context internals | `ctx$.history` or `environment(ctx$feature)` | the private carriers hold prepared data beyond the pulse; read history with `ledgr_history_frame()` |
| unresolved helper | `my_helper(ctx)` | declare `helpers = list(my_helper = my_helper)` or define it inside the strategy |

Recommended-R functions such as `stats::median()` remain Tier
1-compatible when called explicitly or resolved through R’s
base/recommended namespace. They are not package dependencies outside
the active R distribution.

## Random Decisions

Ambient strategy RNG calls such as `runif(1)` are a separate case. They
are allowed as Tier 2 for ordinary sequential runs because ledgr’s
execution seed contract can make a strategy run repeatable, but they are
not certified for parallel equivalence. A rerun of a nonterminal attempt
starts again at pulse one; ledgr does not continue from a stored pulse
checkpoint.

Strategies that need pulse-specific stochastic inputs in parallel-safe
paths should derive those inputs from `ctx$pulse_seed`. The field is an
integer computed from the execution seed and the 1-based pulse position
in the run’s pulse calendar, so it does not depend on worker order,
timestamps, event sequence numbers, or ambient RNG state. A straight
run, a fresh rerun, a sweep candidate and its promoted run get the same
value at the same position of the same calendar. `ctx$seed` remains the
per-execution seed; `ctx$pulse_seed` is the per-pulse derivative, and it
is `NULL` when the run has no seed.

This is different from custom-indicator RNG restrictions: feature
generation must be deterministic for a given snapshot and feature
definition. Prefer making random decisions explicit in the research
design. A seeded decision may be repeatable, but it is still part of the
decision process.

### The Recipe

Draw inside `withr::with_seed(ctx$pulse_seed, ...)`, and stop when there
is no seed. This strategy holds 10 shares of one instrument per pulse,
chosen at random:

``` r
random_pick <- function(ctx, params) {
  if (is.null(ctx$pulse_seed)) {
    stop("random_pick needs a seed: pass `seed =` to ledgr_run() or ledgr_sweep().")
  }
  pick <- withr::with_seed(ctx$pulse_seed, sample.int(length(ctx$universe), 1L))
  targets <- ctx$flat()
  targets[ctx$universe[pick]] <- params$qty
  targets
}

random_exp <- ledgr_experiment(
  snapshot = snapshot,
  strategy = random_pick,
  opening = ledgr_opening(cash = 10000),
  cost_model = ledgr_cost_zero()
)

ledgr_strategy_preflight(random_pick)[c("tier", "ambient_rng_symbols")]
```

    $tier
    [1] "tier_2"

    $ambient_rng_symbols
    character(0)

The recipe is Tier 2 because of the `withr::` call, and preflight
reports no ambient RNG symbol. Use `sample.int()` for the draw, as here.
Preflight detects direct calls to `runif()`, `rnorm()` and `sample()`,
even inside `with_seed()`, and refuses them in sweeps with several
workers. Other draws, such as `sample.int()`, `rbinom()` or draws inside
package functions, are not detected. That gap is unchanged: an
undetected draw outside `with_seed()` is still ambient RNG and still not
certified. Detection is parked as an open design question ([Ambient RNG
detection for
strategies](https://github.com/blechturm/ledgr/blob/main/inst/design/horizon.md#2026-10-29-execution-ambient-rng-detection-for-strategies)).

A seed is required. Without one, the guard stops the run on its first
pulse:

``` r
tryCatch(
  ledgr_run(random_exp, params = list(qty = 10), run_id = "random_unseeded"),
  ledgr_strategy_error = function(error) conditionMessage(error$parent)
)
```

    [1] "random_pick needs a seed: pass `seed =` to ledgr_run() or ledgr_sweep()."

With a seed, the draws move the strategy between instruments. A
different seed gives different fills. The random switches often change
the target on the last bar, so these runs retain the
`final_pulse_no_execution` diagnostic explained above.

``` r
bt_seed_1 <- ledgr_run(random_exp, params = list(qty = 10), seed = 1L, run_id = "random_seed_1")
bt_seed_2 <- ledgr_run(random_exp, params = list(qty = 10), seed = 2L, run_id = "random_seed_2")

fills_1 <- ledgr_results(bt_seed_1, "fills")
fills_2 <- ledgr_results(bt_seed_2, "fills")

head(fills_1[c("ts_utc", "instrument_id", "side", "qty")])
```

    # A tibble: 6 x 4
      ts_utc     instrument_id side    qty
      <date>     <chr>         <chr> <dbl>
    1 2019-01-02 DEMO_01       BUY      10
    2 2019-01-07 DEMO_01       SELL     10
    3 2019-01-07 DEMO_02       BUY      10
    4 2019-01-10 DEMO_01       BUY      10
    5 2019-01-10 DEMO_02       SELL     10
    6 2019-01-11 DEMO_01       SELL     10

``` r
table(fills_1$instrument_id)
```


    DEMO_01 DEMO_02
         62      61

``` r
c(seed_1 = nrow(fills_1), seed_2 = nrow(fills_2))
```

    seed_1 seed_2
       123    131

``` r
identical(
  fills_1[c("ts_utc", "instrument_id", "side", "qty")],
  fills_2[c("ts_utc", "instrument_id", "side", "qty")]
)
```

    [1] FALSE

The same seeded sweep gives the same candidates with one worker and with
two. Parallel sweeps need the `mirai` package; each worker loads ledgr
and `withr`:

``` r
grid <- data.frame(qty = c(5, 10))
sweep_1_worker <- ledgr_sweep(random_exp, grid, seed = 2026L, workers = 1L)
sweep_2_workers <- ledgr_sweep(random_exp, grid, seed = 2026L, workers = 2L)

data.frame(
  qty = grid$qty,
  execution_seed = sweep_1_worker$execution_seed,
  final_equity_1_worker = sweep_1_worker$final_equity,
  final_equity_2_workers = sweep_2_workers$final_equity,
  n_trades_1_worker = sweep_1_worker$n_trades,
  n_trades_2_workers = sweep_2_workers$n_trades
)
```

      qty execution_seed final_equity_1_worker final_equity_2_workers n_trades_1_worker
    1   5      359458135              10018.95               10018.95                56
    2  10      724846829              10001.72               10001.72                58
      n_trades_2_workers
    1                 56
    2                 58

``` r
identical(sweep_1_worker$execution_seed, sweep_2_workers$execution_seed) &&
  identical(sweep_1_worker$final_equity, sweep_2_workers$final_equity) &&
  identical(sweep_1_worker$n_trades, sweep_2_workers$n_trades)
```

    [1] TRUE

This works because ledgr seeds every seeded run with one fixed RNG kind,
Mersenne-Twister with Inversion and Rejection, and workers start with
the same kind, so `with_seed()` draws the same numbers in every process.

### Your Own Random State

ledgr restores your RNG kind and `.Random.seed` (or their absence)
around its own work (store writes, seeding, worker start and stop) and
around the user code it runs for you: strategies, indicator and feature
callbacks, ranking and selection expressions such as `rank_by`, and the
`test` and `test_dates` helpers of `ledgr_indicator_dev()`, which
restore on each call. The arguments you pass are evaluated first, before
ledgr saves your random state, so random draws in them advance your
stream as if you had made them yourself: two calls of
`ledgr_run(exp, seed = sample.int(1e6, 1))` get different seeds.
Expressions that ledgr captures and runs later, such as `rank_by` and
`.filter`, are restored. An S3 method you define is restored when a
restoring ledgr function calls it after entry, and is your own code when
another ledgr function calls it. The strategy from
`ledgr_signal_strategy()` and the indicator function from
`ledgr_adapter_r()` do not restore: inside a run they draw like any
strategy or indicator, and when you call them yourself they are your own
code. A pending Box-Muller normal variate is not preserved.

``` r
set.seed(99)
untouched <- runif(1)

set.seed(99)
invisible(ledgr_sim_bars(n_instruments = 1, n_days = 5, seed = 1L))
identical(runif(1), untouched)
```

    [1] TRUE

ledgr’s simulator seeded and drew its own numbers, yet your next draw is
the one you would have got without it.

## Hidden Mutable State

Static analysis is not proof of semantic reproducibility. Patterns such
as `<<-`, mutable captured environments, dynamic dispatch, and
dynamically constructed calls can make a strategy order-dependent or
worker-dependent even when some symbols resolve.

``` r
counter <- 0

bad_strategy <- function(ctx, params) {
  counter <<- counter + 1
  ctx$flat()
}

ledgr_strategy_preflight(bad_strategy)$tier
```

    [1] "tier_3"

The global assignment is caught here, but preflight cannot see every
form of hidden state, such as a mutable object reached through a
captured environment. Avoid this pattern. Store intentional strategy
variation in `params`, and let ledgr record decisions and state changes
through the run artifacts.

## What To Remember

Reproducibility in ledgr is a chain:

```mermaid
flowchart LR
  A[Sealed snapshot] --> B[Experiment inputs]
  B --> C[Preflight tier]
  C --> D[Run provenance]
  D --> E[Ledger events]
  E --> F[Derived results]
  D --> G[Stored source inspection]
```

Tier 1 is the cleanest path. Tier 2 is allowed but requires user-managed
environment parity. Tier 3 fails because ledgr cannot recover what the
strategy depended on.

> [!TIP]
>
> ### Try it
>
> Write a strategy that calls `Sys.time()` and run
> `ledgr_strategy_preflight()`. What tier does ledgr assign, and what
> dependency did the preflight reject?


## Where Next

- `vignette("research-workflow", package = "ledgr")` follows a research
  idea through code iterations, sweeps, and promotion.
- `vignette("strategy-authoring-tools", package = "ledgr")` covers
  helper pipelines, one-pulse testing, and strategy state.
- `vignette("experiment-store", package = "ledgr")` covers store-level
  source inspection and reopening.
