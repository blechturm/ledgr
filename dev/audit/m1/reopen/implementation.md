# Implementation proposal · reopen and safeguard prior studies

Draft for independent cut review. [Accepted RFC](../../../../inst/design/rfc/rfc_incomplete_reopen_v0_3_0_synthesis.md)
at f1320bdb. Two workstreams, one ticket each with distinct independent
Type 1 close reviews. No numbering or implementation authority here.
Pin the integrated Cut 58 parent and check its actual reader, store schema,
config and session writer before cutting. Reproduce [the failures](README.md)
on disposable stores with the integrated completion reader. Neither ticket
depends on diagnostic threshold work.

## First · preserve published studies on refused terminal admission

Section 2 and its [verification](../../../../inst/design/rfc/rfc_incomplete_reopen_v0_3_0_synthesis.md#verification)
are independently testable before changing calendars. Protect scores first.
R/walk-forward.R:745-770,1207-1246 currently catches terminal lookup/open
and fresh execution together. Separate them at admission. Propagate original
lookup and terminal open errors without matching a list of condition names.
On refusal do not enter FAILED publication, alias an ID, execute a replacement
or publish any session change. Verify cleanup via the outer handle owner
at 207-210, including earlier folds. Preserve scoring after admission,
genuine fresh execution failure publication, interruption handling and the
transaction at 1173-1194. No extra preliminary read or second store writer.

Extend walk-forward-fold-lifecycle and existing session persistence cases.
Use retry.R on identical bars sealed under two IDs in one disposable store.
For DONE and PARTIAL require ledgr_run_not_found, original snapshot binding,
prior header, full grid, folds, evaluations and scores unchanged. Compare
stored values and reopened results. Exercise status lookup refusal and
a later-fold open refusal with handles already acquired. Verify the original
condition and closed test handles. Confirm unchanged DONE retry, interrupted
restart without duplicate test execution, train-only FAILED on fresh error
and atomic rollback on write failure. Before the calendar repair the original
bar PARTIAL retry must refuse without loss. Do not pin that temporary
refusal in permanent tests. Use a valid declared PARTIAL control here.
No original research stores.

## Second · verify committed INCOMPLETE on both clocks

Section 1 and Section 4. In R/derived-state.R:50-68 share the stored-run
calendar derivation, including the complete provider for schedule and
pre-window marks. In R/run-store.R:1189-1217 replace blanket exclusion
and declared-only selection with that derivation after proof. Preserve
each caller's config, provenance, source identity and lifetime, and the
stronger transaction-local reconstruction proof. Retain the exact
R/run-finalize.R:8-146 checks. No change to lightweight DONE, recovery,
schema, clock authority or execution. No strategy invocation, inferred
timestamps, projection writes or new stored record.

Extend persistence-completion-evidence and the retry witness. Compare
prepared and stored pulses and opportunities on intraday bars, declared
gaps and continuation (extra open only). Exercise day-one empty and later
P1 stops with holdings on both clocks, P2 risk and P3 ordinary rotation.
Compare live, repeat, reopened and copied results for completion, cash,
positions, equity, ledger and decoded diagnostics. Include split sources,
wrong or missing registered source, config disagreement, missing or off-axis
equity, contradictory achieved bounds, status and stop rows, DONE and FAILED.
Check no writes or callbacks, and interrupted recovery without replay.
Require same-source PARTIAL retry to preserve selected test, grid, completion
and scores, excluding wall clocks. Rerun first-ticket refusal controls.
Section 3 injected proof limits stay separate. Do not weaken existing checks
or expand proof implicitly.

## Shared release evidence

Consolidate the lifecycle, walk-forward restart, completion and fold evidence
contract groups and affected help on the owning tickets. No identity,
hash, API or format change. Clock construction is required for valid
incomplete reads. Preserve verified-open and resource gates and record
affected timing or memory evidence without extrapolation. Check the seven
optimization shapes on touched paths. Reconcile RFC routing when registered.
Use public and installed red/green probes, topic tests, full debug suite,
debug comparison, build and check, identity and rollback evidence, and
integrated reader checks. Review the first workstream before relying on
its admission change. Final qualification follows both reviews. Any design
contradiction returns NEEDS_TYPE_2.
