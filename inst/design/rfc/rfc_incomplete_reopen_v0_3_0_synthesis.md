# Verified reopening and terminal test reuse in v0.3.0

Role: record
Status: accepted
Authority: Binding for the stated pending scope. Current contracts govern shipped behavior.

**Accepted 2026-12-27, implementation pending.** The maintainer accepted
the agent-drafted briefs, [independent Type 1 PASS](rfc_incomplete_reopen_v0_3_0_final_review.md)
and synthesis at 30c22624. [Product decisions](rfc_incomplete_reopen_v0_3_0_maintainer_decisions.md)
stand. The original provisional status below is historical. See the
[pipeline](README.md#incomplete-reopen). No ticket or implementation authority.

**Decision synthesis · provisional · 2026-12-27.** The maintainer accepted
the [response and seed review](rfc_incomplete_reopen_v0_3_0_response.md)
and [revised direction](rfc_incomplete_reopen_v0_3_0_seed_v2.md) for synthesis,
including the unchanged parts of the [seed](rfc_incomplete_reopen_v0_3_0_seed.md).
Agent-drafted brief. Independent Type 1 final review and maintainer acceptance
of the framing and synthesis remain pending. No cut or implementation approval.

At `6512a01c`, repeat uses the prepared clock (R/backtest-runner.R:451-467).
Open rejects bar-native stops and then assumes declared sessions
(R/run-store.R:1188-1217). A retry can turn an open error into a published
failed fold (R/walk-forward.R:745-770,1175-1194). The
[public probes](../../../dev/audit/m1/reopen/README.md) on installed
`d22beb29` lost all nine test scores even with a valid DONE run under a
different local snapshot ID. Fixing calendar derivation alone leaves that
loss possible. Atomic replacement can commit the wrong result successfully.

<a id="reopen"></a>
## 1. Read the committed prefix

Apply [run lifecycle](../contracts.md#contract-persistence-run-lifecycle)
to committed INCOMPLETE runs on both clocks. Return a `ledgr_backtest` locator
over the recorded result with status unchanged. Preserve lightweight DONE
admission, `ledgr_run_not_complete` for unfinished or FAILED runs, and
existing classed refusals. Keep `ledgr_run_open()` read-only. Retain run and snapshot ID lookup, provenance,
schedule, parameters, config identity and registered source checks.
For INCOMPLETE, bind and prove the recorded source before deriving time.
An unavailable or invalid external source cannot be replaced by local bars.

Share one stored-run calendar derivation with
[reconstruction](../contracts.md#contract-result-reconstruction), each
caller owning its source proof and lifetime (R/derived-state.R:50-68,108-110,171-182).
Use the registered universe, UTC window and optional final execution.

- On [declared sessions](../contracts.md#contract-availability-activation-and-calendar),
  retain the full sealed provider for scheduling and pre-window marks.
  Include open sessions without observations.
- On bars, take ordered distinct sealed instants with complete universe
  coverage through any continuation (R/backtest-runner.R:764-810).
  Keep the local session representation transient.
- Derive the same valued pulses and execution opportunities as preparation.
  Only the next permissible open extends execution, never valuation
  (R/availability-provider.R:458-482). Inferring time from surviving
  results would let a missing pulse erase its own check.

Keep the [completion](../contracts.md#contract-persistence-completion-evidence)
and [stop](../contracts.md#contract-persistence-fold-evidence) checks in
R/run-finalize.R:8-146. Require one matching INCOMPLETE completion,
false completeness, intended bounds equal to the first and last pulses,
and exactly the ordered gapless equity instants through the achieved end.
Achieved bounds start at pulse one and end at the last fully valued pulse,
or both bounds and last valuation are absent with zero rows.

For *n* valued pulses require decoded stopped rows, all agreeing with the
nonempty completion reason, mapped stage and exact stop pulse. Valuation
(P1) stops at *n + 1*, including the first pulse. Risk
(`risk_mark_unavailable`, P2) and affordability
(`affordability_reconciliation_failed`, P3) stop at *n*. Preserve multiple
affected IDs, accepted action effects and any later execution. No strategy
call, fold replay, fill calculation, projection write or invented timestamp.
Reconstruction retains economic and last-fill checks, repair and its own
transaction-local proof for status publication.

<a id="admission"></a>
## 2. Admit an existing test before replacing a session

Separate [test restart](../contracts.md#contract-execution-walk-forward-folds)
from [session publication](../contracts.md#contract-persistence-run-lifecycle)
at status lookup and open (R/walk-forward.R:1207-1246).

- Look up the selected test by run ID. Open existing DONE or INCOMPLETE
  as recorded. Propagate lookup or open refusal unchanged, outside execution
  failure handling, regardless of condition class. Release all acquired test
  handles, including earlier folds. Publish nothing on refusal. Preserve
  the prior header, grid, folds, evaluations and scores in full.
- Equal content under a different local ID must still raise
  `ledgr_run_not_found`. [Identity](../contracts.md#contract-execution-identity)
  permits the same session key but cannot authorize rebinding a run
  (R/run-store.R:1133-1138, R/walk-forward-inspection.R:540-571).
  Never alias IDs, change keys or rerun a refused terminal test.
- Successful reuse permits rescoring. An incomplete test with successful
  scoring retains PARTIAL and its achieved evidence. Missing or restartable
  tests follow ordinary execution with the same window, parameters and seed.
  Keep FAILED publication with training evidence on fresh execution failure,
  existing interruption and post-admission scoring rules, and atomic rollback
  on write failure.

<a id="limits"></a>
## 3. Separate proof questions

Two deliberate edits to isolated stores passed current inspection.
Neither defines supported producer output. Leave each for separate
maintainer disposition before any stronger proof is specified.

1. An invented matching reason passes because the mapping defaults to
   valuation. Agreement does not establish membership in a stop vocabulary.
2. An execution after a first-pulse stop can fall within the checked range
   from intended start through intended end or permitted continuation.
   That range alone cannot prove fill causality. A stricter rule would need
   to account for an earlier decision executing at the incoming P1 open.

<a id="verification"></a>
## 4. Verification for a future cut

Review Sections 1 and 2 separately on the integrated Cut 58 surfaces.
Reconcile the cited contracts and help there. No schema, identity, hash,
fold, diagnostic or research panel change.

- Compare prepared pulses and opportunities with stored derivation for
  intraday bars, declared gaps in observations and continuation. Compare live,
  repeat and reopened completion, ledger, equity and diagnostics for first
  and later P1 action refusals on both clocks, P2 risk and P3 rotation.
  Include copied and split stores, DONE and FAILED controls. Verify that reads
  neither write nor invoke strategy code. Retain refusals for invalid sources,
  prefixes, statuses and stops. Exercise reconstruction and recovery after
  interrupted publication without replay.
- Retry deterministic DONE and PARTIAL studies against the same source.
  Compare selection, test ID, grid, completion and scores, excluding fresh
  wall-clock times. Exercise alternate-ID refusal on both states and a later
  fold refusal. Compare every prior publication table and verify cleanup.
  Test fresh failure, interrupted restart and replacement rollback separately.
- Extend topic tests and rerun installed probes with debug off, the full
  debug suite and package checks. The original probes cover local copies
  and single-fold retries only. They provide no integrated pass claim.
