# Registration through finalization

Run Rscript --vanilla dev/audit/m1/lifecycle.R in a fresh process. Four bars,
one local store, no features, prepared experiment, debug off. trace counts
include nested calls up to public return, exclude later result reads and close.
Pre-fold injected error leaves a registered attempt. Post-fold injected
finalization error leaves committed completion. Both register FAILED. Same-ID
retries and the uninterrupted control reopened to exactly 1000,1000,1004,1002.
This models failure boundaries, not process death. The installed recovery
test also exercises failed publication and an orphan RUNNING state.

| Calls | Fresh | Repeat DONE | Restart | Recover | One-candidate memory sweep |
| --- | ---: | ---: | ---: | ---: | ---: |
| store_open | 1 | 1 | 1 | 1 | 1 |
| store_assert_current | 18 | 4 | 18 | 19 | 20 |
| run_database / actual database lookup | 101/3 | 20/1 | 111/1 | 74/1 | 40/1 |
| schema signature / normalized catalogue | 1/2 | 1/0 | 1/0 | 1/0 | 0/0 |
| snapshot_ensure_verified / snapshot_hash | 2/0 | 1/0 | 2/0 | 3/1 | 2/0 |
| run_registration / run_config_read | 1/1 | 1/1 | 1/2 | 1/2 | 0/0 |
| run_completion_read | 0 | 0 | 1 | 2 | 0 |
| restart_nonterminal / clear_attempt | 1/0 | 0/0 | 1/1 | 0/0 | 0/0 |
| diagnostic_initialize_run / summary_write | 2/3 | 0/0 | 1/2 | 0/0 | 0/0 |
| validate_execution_spec / fold_envelope | 2/1 | 0/0 | 2/1 | 0/0 | 2/1 |
| recover_run / run_finalize | 0/1 | 0/0 | 0/1 | 1/0 | 0/0 |

## Which checks buy something

* R/backtest.R:155-200 holds the snapshot. R/snapshot.R:52-78,112-122,152-166
  checks on connection and immediately again on register, even before a
  duplicate registration becomes a no-op. Five register checks on fresh,
  six on sweep. The adjacent pair has no intervening user code in ordinary
  usage. Other checks include axis, bars, header, borrowed run store and
  source binding. Do not equate 18 with 17 redundant checks. Preserve checks
  after callbacks, on new public calls, attachments and independent reads.
  R/store-gate.R:129-201 reads markers, not economic content.
* R/db-schema-validate.R:27-40,382-414 checks a catalogue signature on each
  durable invocation. First normalizations compare expected and actual
  schemas. R/snapshot-source.R:16-50 caches qualified database metadata,
  so helper counts are mostly attribute reads. R/snapshot-verification.R:100-166
  rechecks the envelope and can reuse a verified root. Forced recovery
  actually hashes. Do not cache proof across these boundaries.
* R/run-registration.R:53-152 validates identity and source, including
  existing rows. It forces preparation for non-DONE before recovery routing.
  R/backtest-runner.R:370-410,462-497 preserves DONE and validates INCOMPLETE,
  checks for completion before deciding to restart. R/derived-state.R:22-33
  rechecks source, identity and evidence **inside** recovery's transaction.
  A routing read cannot authorize publication. A second config read may
  concern stored evidence at a different boundary. Retain until separately
  attributed. Investigate prepared history cost even on recovery, not
  strategy replay. One trace did not run a second fold.
* Fresh CREATED must already be readable on interruption. Registration
  writes zero coverage and empty summary transactionally (run-registration.R:154-183).
  R/run-resume.R:23-58 writes them again unconditionally after optional
  opening and feature rows, which do not themselves add logical diagnostics.
  Each costs an upsert, summary construction and hash, delete and append
  (diagnostic-codec.R:8-35). Candidate saving is only the second fresh
  initialization. It is not a validator. Check interruption, concurrent
  access and callback windows between transactions before relying on
  registration. Preserve replacement transaction, opening anchors, restart
  clear and reinitialize, and retry preparation-failure cleanup at
  backtest-runner.R:485-497. Final summary reflects actual output.
* R/execution-spec.R:136-149 and fold-loop.R:51 both validate. Construction
  and independent fold admission can see different input, including a
  modified spec. No demonstrated material saving. Keep entry refusals.
  Even memory sweeps lay out and expand diagnostics before keep filtering
  (fold-loop.R:971-1106, output-handler.R:15-32,317-321). They owe the
  retained reasons, order and sequence gaps, but pay for some discarded
  fields. Profile separately from durable publication.

## Receiving investigations

WS3 short-run costs (macro_plan.md:600 onward) should isolate the five hold
pairs, empty summary rewrite, preparation and terminal phase in 12x90_N100.
One sweep, one grid and 100 durable books retain different evidence. WS9a
owns driver setup, module allocation and verified opens (958-984). Credit
Cut 56 README:217 onward for the candidate assembly control and Cut 57
README:685 onward plus ws113_optimization.md:161 onward for the exception.
No new calibration, latency extrapolation or gate waiver. Preserve
[recovery](../../../inst/design/contracts.md#contract-persistence-telemetry-and-recovery)
and independent verification. Counts alone do not admit an optimization.
