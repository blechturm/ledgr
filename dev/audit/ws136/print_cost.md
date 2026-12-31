# Cost of print(bt) and summary(bt)

Descriptive, 2026-12-31, shared machine. No gate and no target. "Before" is
the qualified build `bc6e57f19`, "after" is the first complete amendment,
`f47ae4923`; the later follow-up changed printed text only.
Script: `print_cost.R`. Two workloads: the Quickstart run, and 5,000 pulses
with 20 instruments and 9,997 fills.

## Before

| Call, ms | Quickstart | 5,000 pulses |
| --- | ---: | ---: |
| `print(bt)`, first call in the process / repeated | 282 / 142 | 662 / 482 |
| `summary(bt)`, first call in the process / repeated | 256 / 164 | 660 / 480 |
| `print(bt)` repeated, called after `summary(bt)` | 132 | 390 |
| `summary(bt)` repeated, called after `print(bt)` | 160 | 428 |
| Reprinting a finished summary | 1 to 3 | 1 to 3 |

| Part of a repeated `print(bt)`, ms | Quickstart | 5,000 pulses |
| --- | ---: | ---: |
| Total | 128 | 389 |
| Accounting replay for the closed-trade count | 1.6 | 252 |
| Opening the store, checking the run | 48 | 44 |
| Metric settings of the run | 25 | 23 |
| Headline equity query and ledger-event read | 7 | 26 |
| Diagnostics, incl. cash refusals and completion | 17 | 16 |
| Corporate actions | 11 | 9 |
| Sizing | 8 | 7 |
| Snapshot proof | 4 | 5 |
| Formatting and the rest | 6 | 6 |

- One equity read costs about 2 ms and both added metrics below 0.1 ms. The
  earlier estimate of 70 ms counted a second store opening and settings
  read that the print already does.
- The print already shares one connection; holding it longer saved nothing.
- Neither run has valuation evidence or an outer schedule, so those reads
  are not priced here.

## Before and after

Four fresh processes per version and workload, alternating; medians in ms,
range of the repeated calls in brackets. Other work ran on the machine.

| Repeated call | Quickstart before | Quickstart after | 5,000 pulses before | 5,000 pulses after |
| --- | ---: | ---: | ---: | ---: |
| `print(bt)` | 114 (109-126) | 109 (103-129) | 382 (369-389) | 365 (340-372) |
| `summary(bt)` | 137 (123-146) | 150 (136-160) | 387 (361-403) | 380 (365-396) |
| Reprinting a summary | 1 | 1 | 1 | 2 |

| First call in a new process | Quickstart before | Quickstart after | 5,000 pulses before | 5,000 pulses after |
| --- | ---: | ---: | ---: | ---: |
| `print(bt)` | 274 | 282 | 639 | 585 |
| `summary(bt)` | 272 | 265 | 603 | 628 |

- **No material regression.** The overview gains two metrics and is not
  slower. First calls rest on two processes per cell and vary more.
- **Equity data is reused.** One ordered read now serves the capital,
  return, drawdown, annualized return and Sharpe. The two new metrics take
  0.1 to 0.3 ms.
- **Removed lines removed their reads.** The sizing, currency, exposure and
  schedule reads are gone from the overview: 23 queries instead of 26.
- **The summary gains one small query** for initial and final equity.
  Quickstart shows about 13 ms more, with overlapping ranges. The same two
  values could come from the equity the metrics already read; that needs a
  change to the metric function's return and is left alone.
- **What remains** is opening and checking the store, the metric settings
  and, on fill-heavy runs, the accounting replay. See Horizon H148.

## Closed-trade count without replay (feasibility only)

**Cost.** On the large run: read 11 ms, prepare and validate 14 ms, replay
about 240 to 260 ms. On Quickstart the whole count takes about 1 ms.

**Can stored evidence give the exact count?** Yes, for every run ledgr
accepts today: it is the number of `SELL` fills.
- Why: new short positions, negative opening positions and openings without
  a cost basis are all refused. Every position is therefore a long position
  with lots behind it, and a sell must close part of one. Terminal events
  are separate events and are not counted today either.
- Six random runs (whole, tenth and third shares; partial closes, several
  lots, with and without opening positions): all equal, 188 to 213 trades.
- The existing tests, comparing both counts at each of 41 prints: no
  difference. Only four of those had closed trades, so terminal events and
  corporate actions together with sells rest mainly on the argument.
- **Direction against position, with the position rebuilt by summing the
  recorded position changes: fails.** Rounding leftovers look like open
  positions; it counted 205 to 260 instead of 197 to 213 on fractional
  quantities.
- **Direction against the recorded `position_before` values** (explicit and
  compact execution diagnostics), the maintainer's original hypothesis:
  **not tested.** The counterexample above says nothing about it. Those
  values are what the planner recorded, not the authoritative lot
  quantities the accounting applied.

**Integrity.** Of seven damaged ledgers, four are refused by the prepare
step and none by the replay alone. The other three (a missing buy, a
missing sell, a buy turned into a sell) pass both steps today; in two of
them the two counts then differ. The replay adds one
refusal of its own, for malformed terminal events. A shortcut that keeps
the read and the prepare step, and replays when a terminal event is
present, would keep every refusal found here.

**Gain.** About 250 of 390 ms on the large run, about 1 ms on Quickstart,
nothing for `summary(bt)` and `ledgr_compute_metrics()`: they need realized
profit per trade and replay anyway.

**Condition.** The rule holds only while short positions are refused. If
they are ever supported it becomes wrong without an error, so it would need
a guard.

**Outcome (maintainer, 2026-12-31).** Deferred to v0.3.1. v0.3.0 keeps the
canonical replay and all checks; no sell-count shortcut. Horizon H148 names
fold-derived totals as the preferred direction.

## Repeat after correction round 1

Measured at `3f523a70c`, with the integrity checks restored. Same method: four
alternating processes per version. Repeated calls, median in ms.

| Call | Quickstart before | after | 5,000 pulses before | after |
| --- | --- | --- | --- | --- |
| `print(bt)` | 114 | 111.5 | 379.5 | 344.5 |
| `summary(bt)` | 135.5 | 135 | 390 | 388 |

First print in a new process: 242.5 to 257.5 (Quickstart), 593 to 552 (5,000
pulses). First summary: 280.5 to 280.5, and 612.5 to 597.

Limits: neither fixture has an outer schedule or missing completion evidence, so
neither restored check runs here. Correction round 2 came later and is not
measured; it adds one fact-header read when a snapshot holds corporate actions.
