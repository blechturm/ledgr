# Execution evidence for the three drafts

**2026-12-29 · Windows 11 x64 build 26300 · R 4.6.1 UCRT.**
Drafts at [e9a8e6d9](https://github.com/blechturm/ledgr/tree/e9a8e6d9964d9759f2172052a2cdd68db9beb75c/dev/audit/ws12).
Installed ledgr 0.3.0 from integration
`65ac3a8d818545390a63aa1dbe10083ac2883111`, schema 136. This is the
integration product through WS122 and WS124. It excludes the separate
q1 changes. Versions were duckdb 2.0.1, DBI 1.3.0, collapse 2.1.9,
digest 0.6.39, tibble 3.3.1 and dplyr 1.2.1.

## How to repeat the checks

1. Extract the package inputs from that commit with `git archive`
   (`DESCRIPTION NAMESPACE R src inst/testdata inst/DISCLAIMER.md data man LICENSE`).
   Use `R CMD INSTALL --no-multiarch --no-test-load --library=<private-lib> <source>`
   with the private library first and the existing dependencies behind it.
   This was a targeted source install without rendered guides. GCC 14.2.0,
   `MAKEFLAGS=-j1`, `OMP_NUM_THREADS=1`. The Windows installer warned about
   the inherited C.UTF-8 locale. Probes used `LC_ALL=C`, Europe/Vienna,
   UTC data and an E: scratch directory for stores and R temporaries.
2. Run each article separately, serially, under `Rscript --vanilla` from
   outside the checkout. I extracted the bodies of all fenced R chunks
   verbatim in source order, including the repeated print. There are no
   hidden setup chunks, skipped examples or inline R expressions. Each
   script used a fresh session temporary directory as its working directory.
   I checked `find.package("ledgr")` against the private installation before
   attachment, matched the loaded namespace path afterwards and confirmed
   pkgload was absent. Only the visible code created example inputs.
3. Check returned rows and values after execution. For a live/reopened
   comparison, use the same instrument, run and UTC decision keys below.
   Dates in the table are midnight UTC. The fill lookup uses instrument
   and attempt time within one run. Each positive lookup gave one row.

| Decision | Attempt | Holding, target before and after risk | Observed result |
| --- | --- | --- | --- |
| DEMO_02, 2018-01-26 | 2018-01-29 | 0, 10, 10 | `filled`, BUY 10 at 65.5253658521718, position 10 |
| DEMO_01, 2021-12-14 | 2021-12-15 | 0, 10, 10 | `no_fill`, `insufficient_cash`, no matching fill, position 0 |

## Observations

- **[Quickstart](quickstart.qmd), 4/4.** Seal, visible vector rule, run
  and display, then both explanations, fill lookup and close. `first_run`
  completed the requested window, 2018-01-01 through 2022-10-28.
  1,463 fills and 16 cash refusals. The first refusal concerns DEMO_08.
  The two selected rows reproduce the
  [R2 observations](../../spikes/documentation_roles/synthesis/evidence.csv)
  with the current attempt-time field.
- **[Reading a Run](metrics-and-accounting.qmd), 13/13.** Fresh setup,
  interactive reads, silent capture and reprint, focused completion,
  diagnostics, explanation, cash join, exposure, guarded reverse lookup,
  ledger, equity, recomputation and cleanup. Two failed buys joined to
  one decision balance on 14 December. DEMO_01 needed 1,106.86 against
  754.56 before and after. Gross exposure was 19,298.86 intended and
  after risk, 16,978.65 actual at decision marks. The guarded January
  lookup found one decision and the missing-time sample had
  `no_action` / `no_target_change`. The ledger posted +10 and −655.25
  rounded. Equity went from 17,733.21 to 17,702.89 on 14–15 December
  while cash held steady. Recomputed return, drawdown and closed trades
  matched the summary within 1e-10 (87.65%, −7.08%, 728 rounded).
- **[Experiment Store](experiment-store.qmd), 8/8.** Libraries, sender
  rule, inventory and transfer, discovery, purchases, source and
  preparation, changed open, isolation. One sealed snapshot with 12,600
  bars, ten instruments, one embedded run, no saved sweeps or sessions.
  All handles closed before copying. The writable renamed file reopened
  with verification after successful removal of only the disposable
  original. Both rows above matched. Source hash verified, trust false,
  no recovered function, quantity 10, native `sma_20` requiring 20 bars.
  On a second copy, the revised open and low gave a BUY of 10 at 70 in
  `lower_open`. Only the working copy listed `revised_prices`. Reopening
  `prices` in the received file returned the identical refusal.

## Separate receipt control

In a fresh process I loaded the namespace, traced the exported
`ledgr_passed_warmup()` before attaching ledgr and ran the same sender
chunks. Every invocation of this rule reaches that check. The positive
control counted 1,260 calls. I removed `above_trend`, reset the counter
and ran the recipient chunks through `read-code`. **Zero calls**, and
`readBin()` returned identical bytes before and after inspection. The
instrument/price check rejected DEMO_01 or a price of 66 in place of
the January fill. The refusal reason differed from `no_target_change`.
An initial instrumentation attempt traced after attachment and preflight
refused the masked helper. No article needs tracing.

On that reopened run, each of `completion`, `valuation`, `actions` and
`sizing` returned by `summary(bt, what = k)` was identical to
`summary(bt)[[k]]`. Raw sizing intent was unavailable. The first period
return was missing. `ledgr_compute_metrics(bt)` matched the overview's
metrics. The saved overview printed after closing both handles.
[WS119](../cut58/ws119/README.md) supplies the broader read-boundary checks.

These are installed example checks on one host. The fixture doesn't test
external-source failure, incomplete reopening, archived entries, helper
recovery, nonempty candidate inventories or declared sessions. Those
instructions use current help and the [source contract](../../../inst/design/contracts.md#contract-snapshot-open-and-trust).
Recheck after the format and reader changes on fresh stores. No forthcoming
API was needed for these results. Rendering, links, both install routes,
clean-site output, the maintainer cold read and WS13 independent receipt
remain outstanding.
