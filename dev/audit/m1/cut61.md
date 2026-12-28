# Cut 61 proposal · preserve published tests and reopen verified prefixes

Status: draft
Role: record
Authority: Proposal for maintainer approval. [Reservations](ws11b-handoff.md)
only. No registration or production change.

Use [integration](integration.md) `346216d7`, Cut 58 with Cuts 59–60,
schema 136. Retain the [accepted proposal and staged evidence](reopen/implementation_review.md)
and [recovery RFC](../../../inst/design/rfc/rfc_incomplete_reopen_v0_3_0_synthesis.md).
One cut, two independently closed workstreams. No dependency on Cut 62.
All fault and retry cases use disposable synthetic stores or isolated copies.

## WS122 · LDG-3443 · safe retry

Own [Section 2](../../../inst/design/rfc/rfc_incomplete_reopen_v0_3_0_synthesis.md#admission)
and its Section 4 checks. A later test refusal replaced a published DONE
study with FAILED, losing 9 of 18 held-out scores. A single refused reuse
lost all nine. A successful transaction can publish the wrong outcome.

- At [fold evaluation](../../../R/walk-forward.R#L814-L843) distinguish
  [status lookup and terminal admission](../../../R/walk-forward.R#L1276-L1308)
  from fresh execution. On lookup failure or refused DONE or INCOMPLETE
  open, escape with the original condition regardless of class. No test
  replacement, ID alias, FAILED translation or session write. Retain outer
  cleanup of acquired handles including earlier folds. Keep one lookup,
  one execution route and the existing [atomic writer](../../../R/walk-forward.R#L1242-L1264).
- Missing or restartable tests use the original settings, bounds and seed.
  Preserve genuine fresh failure publication with training evidence,
  interruption and restart, successful reuse and rescoring, PARTIAL stops,
  carry rules, existing scoring-error precedence and rollback.
- Prove all five publication tables unchanged in full on refusal, including
  header, grid, folds, evaluations and scores. Compare sorted native rows and
  verify the reopened public evidence, original condition, snapshot and run
  binding, no refused execution and cleanup without closing borrowed stores.
  Exercise status lookup refusal, injected open refusal, equal bars under
  alternate snapshot IDs on DONE and PARTIAL (ledgr_run_not_found), and
  second-fold refusal after an earlier test opened.
- Run [retry.R](reopen/retry.R) with `--inject --require-admission` and
  [later.R](reopen/later.R) with `--require-preservation`. Both failed at
  the integration baseline. Add declared PARTIAL success beside DONE.
  Compare selection, test ID, grid, completion and scores on same-source
  success apart from wall clocks. A bar PARTIAL may still refuse before
  WS123 but must retain the publication. Never require that defect in a
  permanent test. Prove interruption resumes without duplicate test execution,
  a fresh failure publishes and final-append failure rolls back separately.
- Extend walk-forward-fold-lifecycle and session persistence coverage.
  Reconcile restart and publication in [folds](../../../inst/design/contracts.md#contract-execution-walk-forward-folds),
  [lifecycle](../../../inst/design/contracts.md#contract-persistence-run-lifecycle)
  and affected help. Independent Type 1 close and maintainer acceptance
  **before WS123 starts**. Fixing calendar admission first could hide score
  loss while leaving the other refusal paths vulnerable.

## WS123 · LDG-3444 · verified incomplete reopening

Own [Section 1](../../../inst/design/rfc/rfc_incomplete_reopen_v0_3_0_synthesis.md#reopen)
and remaining Section 4 checks. Depends on WS122 only. Valid copied bar
stops before valuation and after two valuations refused at schema 136.

- In [run opening](../../../R/run-store.R#L1130-L1234), preserve registered
  source, snapshot ID, config hash, schedule, parameters and provenance
  checks. Bind and prove the recorded source before deriving time. Share
  [calendar derivation](../../../R/derived-state.R#L50-L68) with reconstruction.
  Each caller retains its proof, transaction and source lifetime. Keep full
  declared providers including gaps and pre-window marks, and complete
  sealed bar coverage for the registered universe. A permitted continuation
  extends only execution. Never infer timestamps from surviving projections.
- Keep the [terminal checks](../../../R/run-finalize.R#L8-L146) for one
  matching completion, false performance completeness, intended bounds,
  gapless achieved equity and exact decoded stop, stage, pulse and reason.
  With n valuations, P1 stops at n+1 and P2/P3 at n. Preserve empty prefixes,
  multiple affected IDs, economic consequences and last execution.
  Read-only opening never repairs, runs a strategy, calculates fills or
  replays the fold. Retain lightweight DONE and unfinished/FAILED refusal
  and stronger transaction-local recovery and publication checks.
- Extend persistence-completion-evidence and lifecycle controls. Compare
  prepared pulses and opportunities on intraday bars, declared gaps and
  continuation. Check first and later P1 stops on both clocks, P2 risk and
  ordinary P3 rotation, holdings, live/repeat/open/copy completion, cash,
  positions, equity, ledger and diagnostics. Include split sources, wrong
  or missing source, config disagreement, missing/off-axis equity, conflicting
  status, bounds and stop evidence. Prove no writes or callbacks, and
  interrupted recovery without replay.
- Run [probe.R](reopen/probe.R) with `--require-reopen` (red on integration)
  and [reopen.R](reopen.R) with `--ordinary --require-reopen`, using the
  [Cut 58 completion reader](integration.md) in temporary copies. Repeat
  WS122 checks with `retry.R --inject --require-preservation`, now requiring
  same-source bar PARTIAL success, and the later-fold preservation control.
  Retain linked session and by-ID evidence. Update lifecycle, completion,
  fold and reconstruction contract groups and help. Independent Type 1
  close before cut closure. The two artificial [Section 3 questions](../../../inst/design/rfc/rfc_incomplete_reopen_v0_3_0_synthesis.md#limits)
  remain separate.

## Release evidence and ownership

Preserve identities, economic outputs, panel semantics, format and schema.
Expected changes are refusal preservation and access to valid recorded
prefixes. Verify keys and records explicitly. No fold or inspection redesign.
WS122 owns the session writer boundary in R/walk-forward.R. WS123 owns
R/run-store.R and R/derived-state.R. Coordinate shared lifecycle tests,
help and contract hunks with WS124 through the M1 planning owner.
Use the [original verification requirements](reopen/implementation.md#shared-release-evidence)
and [suite rules](../../../tests/README.md#running-the-suite). Each workstream
requires installed red/green evidence and targeted debug tests. Before
production push and final qualification retain full debug suite, debug
comparison, installed production probes, build, package checks and applicable
resource and verified-open gates. Escalate new design questions to Type 2.
