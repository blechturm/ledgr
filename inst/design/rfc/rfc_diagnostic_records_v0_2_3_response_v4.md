**Revise before synthesis**

Type 2, Codex, 2026-12-13. Reviewed `3712e68e`; executed installed
`131f0c71`, R 4.6.1/DuckDB 2.0.1. Product citations resolve at that pin.
Provisional pending maintainer review of the brief and response together.
Worktree/private stores stayed read-only. D3 and the maintainer's trust in
stored nets remain fixed. [Runner, commands, aggregate evidence and limits](seed_v4_response_probe/README.md).
CSV names below resolve inside that probe folder; `seed_v4` names the reviewed RFC.

1. **D8 needs anchor completeness, not just consistency of anchors present.**
   Its last bullet (`seed_v4:86`) quantifies over each stored anchor. Delete
   one broad-book anchor: all other D8 checks pass, yet 499 holds become zero
   instead of one (`faults.csv`). The current owner supplies the carried net
   (`R/fold-facts.R:234`; `R/fold-loop.R:1040`). Require exactly one final
   anchor for every position-changing ledger boundary, including openings,
   and reject unexplained anchors. A full boundary-key join detects this
   without accounting replay. This concerns missing evidence under
   `contract-persistence-fold-evidence`, not distrust of a present anchor;
   no wrong economic result from trusting one was demonstrated.

What I ran and the Section 6 answers:

- **Q1, rounding and D8.** The built check uses
  `gamma(8*(h+1))*max(1,abs(previous),sum(abs(boundary deltas)),abs(anchor))`,
  where `gamma(k)=k*2^-52/(1-k*2^-52)` and `h` counts prior/current
  position-changing ledger events for that instrument. The fractional
  fixture's largest discrepancy is `2.78e-17`; its largest bound is
  `3.02e-14`. It passes; adding 0.125 to one anchor refuses
  `ledgr_diagnostic_corrupt`. Disabling consistency admits that damage.
  This conservative bound is demonstrated for these inputs, not proved for
  every settlement: lot net updates iterate over consumed lots
  (`R/lot-accounting.R:753`, `:789`). Keep unproved paths as rows.

  Whole validation, including preparation, excluding retrospective encoding:

  | Input | Seconds | Process peak MiB |
  | --- | ---: | ---: |
  | Every pulse | 0.32 | 1,291 |
  | Month starts | 0.22 | 431 |
  | Broad book | 0.08 | 192 |

  Fractional/nonmember fixtures each take 0.08 s. Peaks include prior
  encoding/old-form copies; they do not prove an integrated run's peak.
  Eight prior planted faults still refuse; rerun/diff agrees and gutting
  finite-close counting admits the bar-substitution fault (`checker.csv`).

- **Q2, D1.** All reconstructed compact fields match: 3,544,789 / 168,116 /
  49,900 holds on every-pulse/monthly/broad inputs. The corrected axes include
  the previously lost 1,704 / 80 cells; exit/reentry includes its two cells.
  Production fact helpers give net 3 after tied P1 changes 2 then 3;
  coalescing leaves one anchor, bitwise equal (`ties.csv`). This is a helper
  witness, not a full two-settlement corporate-action run. Retain holds
  dependent on unproved position-changing corporate-action/disposition
  anchors until a subsequent proved anchor, and signed-zero exceptions.
  Cash-only actions need no position anchor. Existing noncurrent-mark,
  risk-altered, sizing, stop and skip evidence remains physical
  (`R/fold-loop.R:1024`; `contract-persistence-fold-evidence`).

- **Q3, reads.** Every-pulse public full/history/point first reads take
  3.26 / 7.03 / 3.14 s; later reads 2.91 / 6.32 / 2.66 s, exactly matching
  baseline outputs. The later full table is **0.98 s, 51% slower** than the
  same-process baseline's 1.93 s, independently of validation. Generating
  holds separately costs 0.67 s; projecting their materialized table costs
  1.89 s, versus 2.86 s for the fused reconstruction. Both return 593 MiB.
  The remaining overhead is reconstruction/joins/order and materialization,
  not anchor validation (`R/diagnostic-decoder.R:11`, `:513`).
  Of the 2.66-second point read, position-history replay costs 1.90 s and
  provider construction 0.50 s (`R/availability-results.R:314`, `:445`).
  An economic-time anchor lookup reduces the point read to 0.72 s after
  validation; retaining the unchanged prepared provider reduces it to
  **0.26 s**, with exact public-row parity. First read still costs 1.36 s.
  Bind invalidation and economic-time/P1/P4 distinctions before using this
  optimization; it establishes no replacement for accounting-derived results.

- **Q4, memory.** Propose 1,536 MiB as a measured review ceiling, not a new
  runtime limit. On synthetic 100-ID, 100%-turnover table shapes, 1.5 million
  fills peak at 1,346 MiB; two million at 1,644 MiB. The sampled crossing is
  therefore between them. At two million, slicing row checks into 1,000-pulse
  ranges changes 0.89 s / 1,644 MiB to 2.36 s / 1,639 MiB: not worthwhile.
  Anchor checking remains global. The honest unsliced working-size bound is
  proportional to bars, facts, events, anchors, pulse headers and held-nonmember
  pulse intersections, plus backend workspace. There is no universal fill-only
  byte bound: even few anchors can produce many held-nonmember intersections
  (`R/availability-provider-prepared.R:560`). Bounded slicing must cover those
  preparations and anchor work too; a hard byte guarantee remains unproved.

- **Q5, index.** On temporary new-form tables holding each real run's events,
  neither direct nor decoder point/history plans use the optional composite
  instrument index. With/without it, decoder calls take 0.01-0.03 s; no
  benefit is established (`*-index.csv`). Drop that optional index provisionally;
  keep both integrity keys (`R/db-schema-current.R:332`, `:402`). Private
  persistent index bytes were not measured.

- **Q6, D9 remains proposed.** A first guard adds 0.31-0.37 s every-pulse,
  0.19-0.24 s monthly; unchanged-token guards cost 0.00-0.06 s. For example,
  guarded every-pulse equity takes 0.33 s first / 0.02 s later, fills 2.03 /
  1.69 s. If adopted, cover all seven result tables and direct equity/fill/trade/metric
  APIs; explain, print/summary/plot, completion, sizing/valuation/corporate-action
  summaries; comparison, run inventory and run-info metrics. Handle-only guards
  miss snapshot/store readers (`R/backtest-results.R:1218`, `R/run-store.R:709`,
  `:868`, `:997`). Recovery choices include DONE/INCOMPLETE reopen, terminal
  no-op resume, committed-fold finalization recovery, and fresh nonterminal
  replacement (`R/run-store.R:1117`; `R/backtest-runner.R:465`, `:593`;
  `R/run-resume.R:6`). Specify whether damaged replaceable attempts may be
  cleared without showing results; do not make D9 prevent their repair.
  Keep missing-token/explicit-transaction revalidation and reset proofs on
  replacement/reopen (`R/diagnostic-decoder.R:88`, `:285`). Comparison/recovery
  integration was inspected, not timed end to end. The maintainer must decide
  D9's scope under `contract-result-read-surfaces`; it is not adopted here.
  Declining it leaves the brief's fixed refusal-before-any-result promise
  unmet for post-commit damage; that conflict needs an explicit disposition.

Confirmed by execution: counts/parity above, the roughly 0.4-second D8
estimate, and today's validation scale (3.06 s / 5,281 MiB every-pulse;
0.61 s / 1,187 MiB monthly). The historical 3.9-second point figure is not a
current constant: I get 2.43-2.68 s. Historical exact-replay timings, private
store-size/index attribution, publication savings and integrated peaks remain
prior evidence or guesses. General partial/interval membership and all-path
producer parity remain unproved.

Next: add boundary-key completeness, bind rounding/fallback coverage and the
memory acceptance boundary, and obtain D9's maintainer disposition before
synthesis. Preserve the format/codec bump and older-store refusal under
`contract-persistence-current-format`. No new correction round is assumed.

Installation note (Claude, 2026-12-13): the text above is the response as
written. Its probe inventory and scripts stay in the scratch reviews folder
and are not committed, because they hold local paths and database files; the
link near the top does not resolve in the repository.
