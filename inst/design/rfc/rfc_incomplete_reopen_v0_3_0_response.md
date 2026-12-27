# Incomplete reopening · response and seed author review

Role: record
Status: accepted
Authority: Non-binding review evidence. The accepted synthesis governs pending work.

Agent-drafted Type 2 brief, provisional pending joint maintainer acceptance.
How well does the proposal resolve the supported problem? Challenge
assumptions, alternatives and evidence boundaries against the implementation.

## Independent response · calendar_response on b4f814c5

Revise. Bound-source derivation fits the prepared clock (R/history-prepare.R:25-38,121-138,
R/history-substrate.R:13-43,94-114 and R/backtest-runner.R:451-466,764-810).
Retain full declared sessions for pre-window marks and schedule resolution
(R/derived-state.R:108,171-182 and R/strategy-schedule.R:591-606). Compare
intraday, declared open without bars and continuation opportunities.

**Ordinary alternate-ID retry loses prior publication.** On Windows R
4.6.1, installed d22beb29 debug off, the reviewer sealed identical bars
as studyA then studyB in one store and retried the same walk-forward study.
Both DONE and PARTIAL became FAILED with no test scores on ledgr_run_not_found.
[Identity](../contracts.md#contract-execution-identity) excludes the local ID.
R/walk-forward.R:1197-1219 locates a terminal test by run ID, but
R/run-store.R:1133-1138 and R/walk-forward-inspection.R:540-571 require
the matching snapshot ID. Allowing an alternate ID at open alone leaves
session inspection inconsistent. Refuse admission without replacement and
retain original binding. Preserve fresh execution failures as in
tests/testthat/test-walk-forward-fold-lifecycle.R:258-289.

**Proof limits.** On a declared first-pulse dividend refusal, reopening
accepted an execution three days after stopping, and separately an invented
stop reason shared by completion and stopped diagnostics. These required
direct database changes. R/run-finalize.R:78-90,133-140 bounds execution to
the intended horizon and maps otherwise unknown reasons to valuation.
A stronger rule would require an explicit stop vocabulary and a possible
opportunity from an earlier decision including an incoming open on P1.
Leave ledger reconciliation with recovery.

## Seed author review

Confirmed all three findings with the expanded [probes](../../../dev/audit/m1/reopen/README.md).
Accept preserving full provider sessions and qualifying proof claims.
The current replacement transaction can commit successfully after a
reader failure. Atomicity alone cannot protect previously published scores.
Recommend a separate admission rule within this RFC and its own witness,
with no aliasing or run-identity change. Defer stronger semantic corruption
checks for explicit disposition. They change read-side proof, and neither
was necessary to reproduce the supported workflow failures. See revised seed.
