# Verified incomplete reopening and terminal test reuse · revised seed

Role: record
Status: superseded
Authority: Non-binding historical proposal.
Replacement: 2026-12-27 [Accepted synthesis](rfc_incomplete_reopen_v0_3_0_synthesis.md).

Proposed decisions only. This revision retains the [seed](rfc_incomplete_reopen_v0_3_0_seed.md)
except where clarified below, following the [response](rfc_incomplete_reopen_v0_3_0_response.md).
Scope is verified INCOMPLETE inspection and admission of an already
registered terminal walk-forward test. No new proof authority or identity.

## Read-only inspection

Use one stored-run derivation for both callers after their own binding
and proof. Keep full provider sessions available to reconstruction for
schedule resolution and pre-window marks. Match prepared pulses and
execution opportunities for intraday bars, open sessions without bars,
and a next open beyond the final valued window. A continued open is never
an extra valuation. Keep reader validation distinct from transactional
reconstruction. See [completion](../contracts.md#contract-persistence-completion-evidence)
and [fold evidence](../contracts.md#contract-persistence-fold-evidence).

For a committed INCOMPLETE, require existing time and stop checks before
returning the locator. "Validate reason" means decoded stop rows agree
with completion and the corresponding stage and pulse under today's
mapping. Last execution is range checked against the intended horizon,
including permitted continuation. These checks do not prove reason
membership or fill causality. Retain all current refusals. An explicit
vocabulary check and a stricter possible-execution bound need separate
review. Keep full numeric and last-fill proof with reconstruction.

## Refused reuse

Under [walk-forward restart](../contracts.md#contract-execution-walk-forward-folds)
and [publication](../contracts.md#contract-persistence-run-lifecycle), first
distinguish admission of an existing DONE or INCOMPLETE test from execution
of a fresh or restartable test. If the existing terminal test cannot be
opened, propagate the original refusal before publishing a replacement.
Release handles already acquired. Leave the prior header, grid, folds,
evaluations and scores unchanged. Never silently rerun, bind a different
snapshot, alter the session ID or promote an incomplete result. A successful
reuse can rescore. Require equal scores on the deterministic witnesses,
without requiring identical wall-clock timestamps. Ordinary execution
failures retain the current FAILED result with training evidence.
Do not redefine errors after admission or ordinary scoring.

The different-local-ID case must still raise ledgr_run_not_found. A
matching content root cannot authorize a different registered snapshot.
Keep the lookup and original condition together at the admission boundary
instead of catching selected condition strings. Compare the prior
publication after a refused retry on both terminal states and after
a later-fold refusal. Also prove a same-source PARTIAL retry succeeds
and keeps the achieved scores. Test fresh failures, interrupted restarts,
handle release and atomic write rollback separately.

The second rule protects existing research even if the calendar rule
is implemented first. Treat these as distinct reviewed obligations in a
future cut coordinated with Cut 58. Nothing here changes the research
panel or diagnostic decisions.
