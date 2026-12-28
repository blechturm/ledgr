# Verified reopening of an incomplete run · v0.3.0 seed

Role: record
Status: superseded
Authority: Non-binding historical proposal.
Replacement: 2026-12-27 [Accepted synthesis](rfc_incomplete_reopen_v0_3_0_synthesis.md).

Type 2 RFC initiated with maintainer authorization. Seed for challenge,
not binding. No cut or shared reader edit. The maintainer approved the
direction of covering both clocks with current proof and recovery boundaries.

## Why this matters

[Fold evidence](../contracts.md#contract-persistence-fold-evidence) recognizes
normal reconciliation and action stops. [Run lifecycle](../contracts.md#contract-persistence-run-lifecycle)
and [completion](../contracts.md#contract-persistence-completion-evidence) still
qualify some INCOMPLETE behavior as availability-aware. Execution uses one
fold with two clock inputs. The public reader promises terminal prefixes.
[Walk-forward restart](../contracts.md#contract-execution-walk-forward-folds)
requires recorded tests to be reused. A blanket rejection strands valid
results and can replace a PARTIAL session's test scores with failure.

[Direct evidence](../../../dev/audit/m1/reopen/probe.R) and
[retry](../../../dev/audit/m1/reopen/retry.R), installed d22beb29, reproduce
this on disposable stores. The [audit](https://github.com/blechturm/ledgr/blob/00c8afd0/dev/audit/m1/residual.md)
also demonstrates a bar-native P3 stop. No private mutation is needed to
trigger either failure.

## Proposed rule

Every committed INCOMPLETE run is eligible for read-only reopen after
validation, independent of clock. It remains incomplete. Return a locator
over the recorded prefix only. Preserve existing status and condition
classes for nonterminal, FAILED and malformed records. Do not change
lightweight DONE admission, fold semantics or finalization. Apply the same
verified rule when reusing an existing test run. A legitimate stopped test
must remain PARTIAL on retry with its achieved scores and completion intact.

1. Reconcile identity, provenance, parameters, schedule, config binding,
   recorded snapshot and registered source as today. Bind and prove the
   actual source before deriving a calendar, including on an attached store.
   Never fall back to local bars for a missing external source.
2. Use one stored-run calendar derivation shared with reconstruction.
   R/derived-state.R:50-68 already uses the bound source, registered universe,
   UTC requested window and optional final execution. Declared clocks take
   sealed session facts, including open days without observations. Bar-native
   clocks take the exact ordered distinct instrument bar instants with
   completeness checks (R/backtest-runner.R:764-810), represented by the
   existing local clock shell, never persisted as venue facts. Pass through
   R/availability-provider.R:458 onward. A carry continuation can supply
   the next executable open only. Never count that opportunity as another
   valuation. No inference from observed equity, last fill or surviving rows.
   Verify agreement with the actual prepared clock before accepting reuse.
3. Retain R/run-finalize.R:8-146. Require one completion, intended bounds
   matching the proven calendar, INCOMPLETE status, false completeness,
   paired achieved bounds, exact last valuation and the ordered gapless
   equity timestamp prefix. Validate decoded stop rows including reason,
   stage and exact pulse. A P1 stop comes immediately after that prefix,
   including a first-pulse stop with zero equity rows and absent achieved
   bounds. Risk and affordability stops count their final valued pulse.
   Preserve multiple affected IDs, previously accepted action consequences
   and distinct execution times, including an execution after last valuation.
4. Keep opening read-only. No strategy, simulation, synthetic dates, fill
   recomputation, projection replacement or new stored evidence. Existing
   [reconstruction](../contracts.md#contract-result-reconstruction) owns
   full economic consistency and repair, including ledger cash, positions,
   equity values and last fill. Current reopen checks time bounds for
   last execution and exact equity instants. It does not certify every
   numeric projection. Do not imply that it does. Keep recovery's extra
   transaction-local proof and status publication intact.

## Challenge and limits

A P3 exception misses P1. Removing the guard alone still reads declared
sessions. Deriving time from retained results makes missing rows invisible.
Strategy replay, a new calendar table, an eligibility flag or relaxed
tolerance would change the wrong authority. No hashing or format change.

Test normal DONE and FAILED, first and later action refusals on both clocks,
P2 risk, P3 rotation, continuation, copied and split stores. Confirm no
read-side writes or callbacks, identical live/repeat/open evidence and
rejection of contradictory stop, status, prefix and snapshot proofs.
Verify a real walk-forward retry against retained scores and grid.
Corrupt-source retry is separate from valid terminal reuse. Decide whether
failed admission of an existing terminal test should leave prior publication
untouched, distinguishing failed session execution from failure of an
atomic replacement. Do not silently change failure publication semantics.

Open questions for review include whether current reconstruction always
provides the right calendar, whether the stated proof suffices and whether
a separate guarantee is needed for failed reuse. Keep any widening of
read-side proof or evidence authority explicit. No acceptance or production
cut inferred from the seed.
