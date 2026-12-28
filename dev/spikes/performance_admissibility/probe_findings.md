# Performance admissibility · M1 research input

2026-12-28. Historical observations, no policy authority. Maintainer accepted
classification A and the missing-status bypass as a pre-freeze correctness
defect. The future meaning of promotion is open.

From this branch's root use a separate installation of
[Cut 60](https://github.com/blechturm/ledgr/tree/37ec38dd820c6370332116c05205b09d64ce16cf)
first in R_LIBS. Set LEDGR_INTERNAL_DEBUG=0 before R starts. Run each with
`Rscript --vanilla dev/spikes/performance_admissibility/<file>`. Only synthetic
temporary stores. The probes print observations, including expected refusals
and warnings. They reproduce the vulnerable product, not acceptance tests.
No spike prototype or alternative implementation. Windows 11 x64, R 4.6.1
UCRT, ledgr 0.3.0, DuckDB 2.0.1, DBI 1.3.0. Installed e3a31fe5 with unchanged
package source through closure. Compared parsed R function bodies and formals
using the [original check](https://github.com/blechturm/ledgr/blob/00c8afd0/dev/audit/m1/common.R).
No integrated Cut 58, performance, cross-platform or certification claim.

- [probe.R](probe.R) repeats the original witness. January 1–5 closes
  1000, 1000, 1001, 1003, 1004 before January 6 delisting refusal.
  Zero costs and risk-free rate, 252 periods. Adjacent simple returns give
  28.59495% geometric annualization, 1.294855% annual volatility and
  19.43737 Sharpe. All surfaces keep 0.4% total return, zero drawdown,
  zero closed trades, undefined win rate and average trade, and 4/5 invested
  closes. Committed and test withhold all three rates. Sweep and train keep
  volatility and Sharpe. Test uses preceding December training, same achieved
  January dates. Requested lengths differ. Training equity is not publicly
  retained. A's full Sharpe is 0.552786, training 1.026789. B wins raw
  max Sharpe and min volatility. Intact extraction refuses. Projecting five
  columns retains sweep class and admits B. Promoted INCOMPLETE with source
  status NULL and Sharpe 19.43737. Default wide returns give 13 and 4
  observations without status. Naming B refuses. Panel contains A only.
- [controls.R](controls.R) shows both built-in rules and review choose A,
  filtering keeps A, all five diagnostics reject explicit B. A completed B
  wins both and promotes DONE. No eligible training gives none or classed
  refusal. Previous uses fold 1 despite current partial Sharpe, selection
  score NA. Saved and verified closed-copy fields and joined scores match.
  Detached saved projection also promotes. Original investigation additionally
  checked PARTIAL test and copied scores, the mixed frozen DONE control in
  [selection eligibility](../../../tests/testthat/test-selection-status-and-eligibility.R)
  and identical one/two-worker fields and selections. Optional --parallel
  repeats the small worker check. No concurrent campaign here.
- [boundaries.R](boundaries.R) separates empty, one and two valued rows,
  flat zero volatility and undefined Sharpe. On 16 returns plus a stopped
  fourth candidate, stable-region eligibility and DSR/MinTRL summaries match
  completed-only input. PBO differs only in excluded IDs.
- [investigate.R](investigate.R) holds after January 5 to isolate policy.
  Manual replay with row inputs and execution seed buys B at 100 on January 2.
  Before refusal, cash 900 and exposure 104. Changing only terminal policy
  yields DONE and 1004 cash. Both direct runs lack promotion context.
  The projected promotion with the changed policy warns and records the
  differing policy hash but omits source status, even on equal repeat.
  Corrupting the selected view alone refuses. Missing, unknown and conflicting
  status or completeness can pass extraction. The error case reproduces
  January 3 pulse seed 160217730 in a direct FAILED run with no final equity.
- [scoring.R](scoring.R) injects a computation error only in the temporary
  test process. By-ID reads preserve metric_fault and missing Sharpe both for
  INCOMPLETE over incomplete performance and FAILED over DONE performance.
  No claim of spontaneous scoring failure. The [Cut 58 classifier](https://github.com/blechturm/ledgr/blob/5fc88d0e9b4eb14fd246b790e0b4420ebb41dede/R/walk-forward-comparison.R#L91-L110)
  would call the former withheld from its inputs alone (local source inspection).
