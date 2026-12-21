# Final review of portable experiments and run source integrity

Role: record, WS11 RFC stage 8, Type 1 verification by Codex, 2026-12-21.
Status: accepted 2026-12-21. The maintainer accepted both framings and synthesis revision 2.
Authority: review evidence only. No ticket, contract change or implementation.

## Disposition

**`PASS_AFTER_PATCHES`**. The [synthesis](rfc_snapshot_portability_v0_2_3_synthesis.md)
answers all three [seed v2 questions](rfc_snapshot_portability_v0_2_3_seed_v2.md#8-questions-for-synthesis)
within [P1–P4](rfc_snapshot_portability_v0_2_3_maintainer_decisions.md).
The corrections below follow from the accepted choices, the source and the
existing release sequence. None requires a new Type 2 round.

Claude Fable 5.2 wrote the synthesis in a fresh read-only CLI session.
Codex wrote seed v2 and reviewed the synthesis. Both framings were
agent-drafted. Stage 7 asked what v0.3.0 should guarantee, how to deliver
it and which alternatives to reject after weighing the disagreement.
Stage 8 asked whether that decision follows the accepted choices and the
actual inputs, including the arithmetic, caller paths and evidence limits.

## Findings on the initial draft

Line references in F1–F5 refer to the 351-line draft before correction.
The dated revision in the synthesis records the follow-through.

1. **F1. Separate admission from terminal return** (141–156, 234).
   The draft put a `DONE` return before the row and described the whole
   repeat as needing no proof. Preparation can already consume data
   (`R/backtest.R:190-197`, `R/history-prepare.R:109-125`). The unqualified
   knowledge query runs before registration on the run connection, so a
   fresh split connection reads local fact tables. Prior views could also
   shadow them (`R/availability-provider.R:307-325`,
   `R/backtest-runner.R:375-393,419-431`). Registration looks up an
   **existing** row and compares the request before returning DONE
   (`R/run-registration.R:33-54,102-145`). Keep proof before the first
   dependent read. Only the return itself needs no extra proof. Preserve
   incomplete validation and finalisation without replay
   ([completion evidence](../contracts.md#contract-persistence-completion-evidence)).
2. **F2. State the binding for both sides** (113–133, 145–151).
   The draft explicitly qualified run tables only in recovery. Seed v2
   Section 4 covers every operation. Even the run lookup and ledger can
   be shadowed (`R/public-api.R:204`, `R/derived-state.R:65-73`).
   A search for temporary names alone cannot prove catalogue selection.
   Keep the store gate on every connection, reconcile supplied identity,
   bind each linked run and refuse any unresolved relation. Only the
   binding expires at operation end. The process proof has its own rules
   (`R/snapshot-verification.R:3-15,31-47,89-105,142-197`).
3. **F3. Qualify discovery and read dependencies** (74–82, 161–195).
   The decoder can reuse a validation result and fixed baskets skip
   membership joins (`R/diagnostic-decoder.R:215-222,532-572,684-687`).
   A projection of valid stored rows equals the requested subset only
   with the same filtering and ordering. The list's stopped query has
   no order clause. The decoder orders by diagnostic sequence
   (`R/availability-results.R:115-132`, `R/diagnostic-decoder.R:743-750`).
   Preserve unknown, empty and known IDs, failed rows with real evidence,
   and frozen valuation arithmetic. Keep discovery summaries under the
   codec's ownership and distinguish them from diagnostic results.
   Metrics need completion **presence** as well as its performance flag.
   Empty fills return before calendar lookup (`R/backtest-fills.R:71-83`).
4. **F4. Separate the control from the fault** (50–68, 215–219, 269–276).
   W8's cold copy was intact. Damage was introduced only for the warm
   case (`dev/spikes/snapshot_portability/response_review_probe.R:111-138`).
   W7 shadows the bars input. A non-store at the old location can expose an attempted open,
   but success alone cannot rule out a path probe. Preserve the refusal
   for an unvalued prefix (`R/derived-state.R:280-294`) and test missing
   output for a valued prefix separately. W12's successful proof covers
   the snapshot alone, even after an edit to the ledger.
5. **F5. Separate the two handoffs** (317–327, 344–346).
   [Revision 36](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-36)
   requires the combined exercise before freeze. [WS13](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws13-portability)
   uses an installed candidate and rendered instructions later. Neither
   creates a new future design cycle. Only the two conditional prerequisites
   in Section 9 would enter the pipeline on acceptance
   ([routing rules](../rfc_cycle.md#open-questions-vs-future-obligations)).

## Independent checks

**Inputs.** I used the run row, recorded config, actual connection,
source rows, booked events and reconnected results as independent checks
on what the handles reported. The [Type 2 response](rfc_snapshot_portability_v0_2_3_response.md)
and [stage 4 review](rfc_snapshot_portability_v0_2_3_response_review.md)
disagree on F9. P3 settles it. A compare-first check has no comparator
when the destination is missing. Even a fresh proof cannot protect a
calculation that reads a different relation.

**Execution.** On Windows with R 4.6.1, DuckDB 2.0.1, debug enabled
and installed ledgr 0.3.0 at `b9fa01ad` (package sources unchanged
at `7b9393cc`), I reran both commands in the
[reproduction record](rfc_snapshot_portability_v0_2_3_response_review.md#evidence-checked-after-the-seed).
The outputs supplied to Claude match W1–W13 with F4's distinction.
One share bought at 11 from 1,000 and marked at 12 gives 1,001.
A mark of 42 gives 1,031. Changing only the booked purchase to 10
and marking at 12 gives 1,002. The cold volume edit still returned
eight diagnostics but explanation refused. The calendar edit moved
16:00 to 17:00. Two of six decoded parameter shapes failed rehashing.

**Discovery cross-check.** In a separate disposable run, source
`tests/testthat/helper-data.R:20-57` in R with ledgr loaded. Use
`availability_snapshot()` with three sessions, AAA at 10 and BBB at 20
on day one only, CLOCK at 1 and IDLE at 2 throughout. Open with cash
100, two AAA and one BBB at those costs. Use zero costs and hold all
positions except for a constant one-share CLOCK target. Run
`ledgr_valuation_stale(0, exhausted = ...)` with `freeze` and `refuse`.
For each, compare sequence, ID, outcome and mark source in the stopped
or frozen subset of `ledgr_results(bt, "diagnostics")` with
`run_diagnostics` ordered by sequence. All four columns matched exactly.
Both runs had one compact pair and respectively seven and three omitted
holds. Freeze yielded six rows with frozen marks, including two notices.
Only four counted. The end value was 40 and peak weight was exactly
40/140. Refusal yielded AAA then BBB, in agreement with run info.
This checks valid data only. The cut still owes the invalid-evidence
and missing-source cases.

**Source trace.** The schema permits a nullable ID today and the guard
writes it again (`R/db-schema-current.R:39-51`, `R/run-snapshot.R:99-103`).
Removing both config paths leaves the economic payload unchanged
(`R/config-hash.R:12-19,28-40`, `tests/testthat/test-execution-and-feature-identity.R:57-64`).
Source selection still consults saved paths, including on borrowed
connections (`R/backtest-handle.R:186-205,220-245`). The split regression
uses a private handle with no local snapshot
(`tests/testthat/test-result-reads-and-explanations.R:205-247`).
The public list and info require a snapshot handle and filter by ID
(`R/run-store.R:22-56,875-879,1006-1018`).

The metric context, equity and fill inputs are local
(`R/metric-context.R:637-668`, `R/backtest-results.R:198-244,439,738-741`).
Completion detail also counts cash refusals via the decoder
(`R/availability-results.R:175-196`). The session calendar has its own
unguarded query (`R/execution-timing.R:157-177`). Linked reopen resets
one path (`R/walk-forward-inspection.R:492-513`). Normal carry passes a
prepared substrate, so the public recovery call in the null branch
cannot justify a routine per-fold hash
(`R/walk-forward.R:156-160,203-216,805-815,1194-1203`).

## Handoff

The maintainer accepted the read boundaries and both conditional RFC
triggers in [revision 2](rfc_snapshot_portability_v0_2_3_synthesis.md#10-choices-made-here-acceptance-routing-and-review-boundary).
The checks establish today's failures and support the proposed boundaries.
They do not certify a repaired build, cross-machine portability or helper
reproducibility. The separate helper cycle remains due.
