# Bundle A report (WS52 / LDG-3297): entry, execution-timing, pulse-seeds, sweeps-and-walk-forward

Updated for review round 1 (reviews/A-review-1.md; the response is reviews/A-response-1.md).

## Files, blocks and claims

| File | Blocks (LTB) | Claims (LCL) | Lines |
| --- | --- | --- | --- |
| tests/testthat/test-fold-entry.R | 10 fast (0606-0615), 1 review (0627) | 0606-0615, 0627 | 349 |
| tests/testthat/test-fold-execution-timing.R | 4 fast (0616-0619), 1 review (0630) | 0616-0619, 0630 | 131 |
| tests/testthat/test-fold-pulse-seeds.R | 6 fast (0600-0605), 3 review (0626, 0628, 0629) | 0600-0605, 0626, 0628, 0629 | 244 |
| tests/testthat/test-fold-sweeps-and-walk-forward.R | 6 fast (0620-0624, 0631), 4 review (0625, 0632, 0633, 0634) | 0620-0625, 0631-0634 | 315 |

35 claims, all new (tests/claims.yml, below "Converted claims"); tools/generate-claims-index.R
accepts them. Invariant claims use contract-execution-accounting-events, lookahead claims
contract-execution-decision-and-fill-contexts, the empty fold contract-execution-fold-core.

Other deliverables: the bundle-A helper section (fixture witness_daily; scenario surface_seeded,
whose invariant and lookahead blocks this bundle owns); scenarios with their own input in the files
(opening_def, sessions_def, restart_def, walk_forward_def; the last two replay a failed attempt and rerun, and a carried session, through `execute`), run uncached; tools/pin-reference/fold-{entry,
execution-timing,pulse-seeds,sweeps-and-walk-forward}.R; tests/testthat/fixtures/fold-*/ (39
reference CSVs, four refusals.csv, four PROVENANCE.md); dev/test_cut/pin_refusals/fold-*.R with
their digests; mapping/ and preview/ CSVs for the four topics.

Every run compared with the pin has the shared invariant checker (opening, declared sessions, seeded
and unseeded surface, restart, promoted candidate, each walk-forward test run) and the shared
lookahead checker (the restart and the walk-forward session replayed whole through their `execute`). Refusals
assert the pin's recorded class chain and message, except the retired controls, which the pin
accepted or refused otherwise.

## Fast-lane time (local, block sums; host shared with other bundles; not timing records)

| File | Fast d0 | Fast d1 | Review d0 | Review d1 |
| --- | ---: | ---: | ---: | ---: |
| test-fold-entry.R | 5.46 | 5.53 | 2.08 | 2.11 |
| test-fold-execution-timing.R | 2.33 | 2.29 | 2.38 | 2.36 |
| test-fold-pulse-seeds.R | 2.89 | 3.00 | 7.69 | 7.81 |
| test-fold-sweeps-and-walk-forward.R | 3.19 | 3.20 | 4.40 | 4.46 |
| Bundle A | 13.87 | 14.02 | 16.55 | 16.74 |

Over the brief's aim; the remaining cost is named for the maintainer (decision 3).

## Fault preview (dev/test_cut/ws52/preview/*.csv)

Rerun on the final files. Clean passes all 35 blocks in d0/b65536, d1/b65536, d0/b8 and d1/b1.
Owned missed faults: compiled_dispatch_skipped detected by LTB-0606, zero_pulse_align by LTB-0610
(assertion, reached). Detected by bundle-A assertions: fill_price_ulp (both bounds), drop_hold,
reused_lookup, cost_columns_short, targets_wrong_refusal, sizing_skip_recorded,
worker_capacity_lowered, write_in_loop (both bounds), batch_fault, fault_before_append,
zv_valued_prefix_reported, control_unrelated. Not detected: lost_parent, state_nan_accepted,
simple_admits_over, simple_close_sign, clean_rule_ignores_marks, context_lost_at_growth,
skip_calls_strategy, control_simple_unrelated_error, risk_not_applied, sizing_rows_after_decisions,
raw_notice_with_evidence, marks_from_close, captured_row_dropped, captured_row_duplicated,
corporate_rows_after_fills, fill_seq_contiguous, no_dust_snap; each keeps its old detector as a
retain row (or a stated target).

## Retain rows

A row marked partial keeps its new block and retains the old block for the named gap.

### entry (35)

- test-api-exports.R:1: misclassed: a namespace check outside the fold core; the disposition keeps it outside the rebuild (LDG-3298 trims it)
- test-config-object.R:1: stated merge target test-config.R:276, outside this rebuild; LDG-3298 moves the assertion there
- test-config.R:398 (partial; new LTB-0613): ledgr_config() and ledgr_config(control = ), internal constructor entries the contract lists, are not carried; the refusal's literal message is not asserted, since the pin predates the refusal (refusals.csv rows retired_*: 31 accepted, 19 other conditions), so the old block keeps its message until the maintainer settles it
- test-execution-spec.R:379: internal spec field list (helper shape); no public input reaches it and the rebuild keeps only refusals a public input reaches (disposition of :422); the claimless block stays until its retirement is accepted
- test-execution-spec.R:422 (partial; new LTB-0610): the internal spec refusals (malformed projection, strategy_fn, risk plans) are reached by no public input; they stay in the old block until their retirement is accepted
- test-execution-spec.R:468: internal spec refusals on availability opening opportunities; no public input reaches them (disposition of :422); stays until its retirement is accepted
- test-execution-spec.R:535 (partial; new LTB-0607): the DISPOSITION and unknown kinds of the kinds table and LCL-0022's planner-literal premise (debug-only, LR-29) are not carried; the disposition drops the premise guard, but LCL-0022's retirement needs its accepted reason
- test-execution-spec.R:584 (partial; new LTB-0624): the direct ledgr_cpp_spot_fifo_batch-versus-R-kernel witnesses (LCL-0006, decision 10) are not carried
- test-execution-spec.R:742 (partial; new LTB-0624): the batch's returned lot book and next_event_seq are not observed by LTB-0624, which reads candidate rows, returns and trades; they stay with the old block, as :584's direct batch witnesses do
- test-execution-spec.R:869: no recorded run returns reordered target names; the targets module case (cut18 R3|plain_reordered) belongs to strategy outputs (bundle F); the old block stays until a reference carries it
- test-execution-spec.R:889: stated merge target test-flat-lazy-context.R:1 (context topic), outside this rebuild; LDG-3298 moves the assertion there
- test-execution-spec.R:920: structural rule (run and sweep share ledgr_execute_fold) counted on internal calls; review profile; no behaviour witness sees it (disposition)
- test-execution-spec.R:968 (partial; new LTB-0606): the DuckDB-handler arm of the guard (LCL-0507's scope) is reached by no public input, since ledgr_run() refuses spot_fifo at entry (LTB-0608); the old block keeps it
- test-experiment-run.R:2: merge target test-runner-snapshots.R:80 is retained (no subset-universe reference in this rebuild)
- test-experiment-run.R:36: heavy profile; feature functions evaluated once per run is an execution obligation of feature preparation, inside this rebuild's inventory; its later owner is the preparation topic (test-fold-preparation.R, bundle B), which has no call-count witness yet, so the old block stays until it has one
- test-experiment-run.R:132 (partial; new LTB-0600): ctx$pulse_seed is observed only on pulses 2, 3, 8, 9 and 14 (the intents that record it) and ctx$seed not at all, so a wrong seed exposed on any other pulse passes; the old block's all-pulse observation stays until a complete recorded witness exists
- test-experiment-run.R:163 (partial; new LTB-0626;LTB-0628;LTB-0600): the restarted run's pulse-seed vector and pulse-seeded sample() results are not read: LTB-0626 sees one binary draw on day 3, so a restart-only seed-index error or stream damage after day 3 passes; the old block keeps the restarted observations
- test-experiment-run.R:240 (partial; new LTB-0626): the restarted ambient stream is sampled once (a binary draw on day 3); stream damage after day 3 and restart-only seed-index errors pass, so the old block keeps its restarted draws
- test-experiment-run.R:303: stated merge target test-sweep-parity.R:203, outside this rebuild; LDG-3298 moves the assertion there
- test-experiment-run.R:351 (partial; new LTB-0611): the ledgr_state_reconstruct() positions and cash read back from the stored ledger (a reader) are not observed; LTB-0611 reads only the live result, so a reader-only defect passes
- test-experiment-run.R:385 (partial; new LTB-0611;LTB-0612;LTB-0627): simple_close_sign, which the old block detected, is not reached by the new opening run; the old block stays until a rebuilt block (accounting replay) detects it
- test-experiment-run.R:455: stated merge target test-strategy-provenance.R:69, outside this rebuild; LDG-3298 moves the assertion there
- test-experiment.R:30: misclassed: experiment construction outside the fold core; stays outside the rebuild
- test-long-window-regression-control.R:2: stated merge target test-strict-feature-acceleration.R:105 (feature preparation), outside this rebuild; LDG-3298 moves the assertion there
- test-one-execution-path.R:22: review profile; sole detector of state_nan_accepted; strategy-state refusals belong to the context and state topic (bundle B), and this rebuild has no run-versus-sweep state refusal
- test-one-execution-path.R:68: review profile; bar-native coverage starting at the executable boundary (pre-entry preparation and its refusals) is an execution obligation inside this rebuild's inventory; its later owner is the preparation topic (test-fold-preparation.R, bundle B), which does not carry it yet, so the old block stays
- test-one-execution-path.R:116: stated merge target test-sweep-parity.R:203, outside this rebuild; LDG-3298 moves the assertion there
- test-one-execution-path.R:144: literal boundary of an internal predicate; no recorded run distinguishes it; the old block stays
- test-one-execution-path.R:186: stated merge target test-current-only-records.R:3 (identity and persistence), outside this rebuild; LDG-3298 moves the assertion there
- test-runner-snapshots.R:80: no subset-universe reference scenario in this rebuild (the disposition retires it only after one exists)
- test-runner-snapshots.R:100: misclassed: diagnostic reader validation (review profile); outside this rebuild
- test-runner.R:59: stated merge target test-persistence-fresh-connection.R:2, outside this rebuild; LDG-3298 moves the assertion there
- test-runner.R:110: stated merge target test-run-continuity.R:71 [LTB-0202], outside this rebuild; LDG-3298 moves the assertion there
- test-runner.R:172: review profile; the only atomicity witness of finalisation after a post-fold failure (finalisation topic)
- test-runner.R:322: stated merge target test-run-store.R:158, outside this rebuild; LDG-3298 moves the assertion there

### execution-timing (2)

- test-availability-execution-timing.R:108 (partial; new LTB-0616;LTB-0617;LTB-0618;LTB-0630): the stored run's readers are not observed: recording_pulse_ts_utc not persisted in the stored fills, event reconstruction from the stored ledger, reopened fills read without strategy callback execution, and the timing disclosure; LTB-0616/0617 read only the live result, so a reader-only defect passes and the old block keeps these observations
- test-availability-execution-timing.R:276 (partial; new LTB-0619): the timing version's place in the walk-forward experiment hash and in a sweep's retained fills is not carried (heavy profile); the old block keeps it

### pulse-seeds (25)

- test-pulse-seed-v2.R:169: the once-per-fold, no-hashing computation is a call-count shape no recorded output distinguishes; the old run-time counts stay until the claim's narrowing is accepted
- test-pulse-seed-v2.R:275 (partial; new LTB-0600;LTB-0620;LTB-0623): the straight run's v2 vector is read only on the five pulses whose intents record it (2, 3, 8, 9, 14); the other pulses' seeds, and the sweep candidates' and promoted run's seeds (only their outputs are compared), are not read, so the old block's all-pulse observation stays
- test-pulse-seed-v2.R:293 (partial; new LTB-0626): the restarted run's pulse-seed vector is not read; LTB-0626 sees one binary draw on day 3, so a restart-only seed-index error passes; the old block's restarted vectors stay
- test-pulse-seed-v2.R:372: no recorded seeded run window in the pin selection; the old block stays
- test-pulse-seed-v2.R:401: no recorded seeded scheduled-skip run in this selection; one of four detectors of skip_calls_strategy; the old block stays
- test-pulse-seed-v2.R:436 (partial; new LTB-0620;LTB-0623): the two-worker sweep is review-lane work with workers and is not carried; the one-worker sweep's and the promotion's per-pulse seed observations are not read either (only outputs are compared), so the old block keeps them
- test-pulse-seed-v2.R:494 (partial; new LTB-0600;LTB-0626): the restarted leg's draws beyond one binary draw on day 3 (pulse-seeded sample() results) are not observed, so stream damage after day 3 passes; the windowed leg follows :372 (retained)
- test-pulse-seed-v2.R:644 (partial; new LTB-0622;LTB-0623;LTB-0631): the seeded leg's order (the refusal before any snapshot hold or ledgr_run invocation) is not established by an empty run list, and the candidate and reproduction-key markers, the promotion-context markers and the promoted configuration's markers are not checked, so wrong provenance or a hold before the refusal passes; the old seeded leg stays
- test-pulse-seed-v2.R:686: review: multi-run walk-forward marker matrix; LTB-0625 runs a recorded session but no marker refusal
- test-pulse-seed-v2.R:738: stated merge target test-store-gate-contracts.R:81 [LTB-0260], outside this rebuild; LDG-3298 moves the assertion there
- test-pulse-seed-v2.R:761: stated merge target test-snapshot-hash-rule4.R:111 [LTB-0249], outside this rebuild; LDG-3298 moves the assertion there
- test-pulse-seed-v2.R:775 (partial; new LTB-0603): the literal configuration hashes and run IDs (identity anchors) are not carried
- test-rng-isolation.R:232: caller-kind independence of seeded folds is not carried (the reference runs use the default kind); the old block stays
- test-rng-isolation.R:261: review: one- and two-worker recipe with workers; not carried
- test-rng-isolation.R:292: review: long ambient-RNG runs across store checkpoints; not carried
- test-rng-isolation.R:358: review: export RNG restoration matrix; LTB-0602 carries only ledgr_run()
- test-rng-isolation.R:437: review: restore on setup failure and interrupt; not carried
- test-rng-isolation.R:472: review: two-worker daemon start and stop; not carried
- test-rng-isolation.R:510: review: storage-facing exports; not carried
- test-rng-isolation.R:549: review profile: captured service expressions and returned helpers; not carried
- test-rng-isolation.R:627 (partial; new LTB-0602): LTB-0602 checks one caller state (a present seed under the default kinds); the old block's other caller states (an absent seed, non-default kinds) are not carried and stay
- test-rng-isolation.R:673: argument-evaluation boundary (draws in arguments advance the caller's stream); no recorded case; the old block stays
- test-rng-isolation.R:779: merge target test-rng-isolation.R:232 is retained
- test-rng-isolation.R:869: stated merge target test-rng-isolation.R:10 (source audit), outside this rebuild; LDG-3298 moves the assertion there
- test-rng.R:109 (partial; new LTB-0602;LTB-0623): not carried, so the old block stays: success with an absent caller seed; sweep RNG restoration and ambient independence; restore after strategy failure and interrupt with the FAILED status (test-rng-isolation.R:437, also retained, never asserts run status)

### sweeps-and-walk-forward (20)

- test-promotion-context.R:67: stated merge target test-promotion-context.R:15, outside this rebuild; LDG-3298 moves the assertion there
- test-research-cycle-scale.R:24: the results plane's positions timeline is a result-reader rule; no reference in this rebuild reads it; the old block stays
- test-research-cycle-scale.R:151 (partial; new LTB-0621): the witness's memory diagnostics are final_pulse_no_execution rows only: stale and frozen marks, dispositions and stops, and their pruning, are not reached, so a sink keeping only that reason passes; the old pruning-module witness (0.03 s) stays
- test-research-cycle-scale.R:225: merge target LTB-0209 (test-research-cycle-scale.R:24) is retained
- test-sweep-parallel.R:186: stated merge target test-sweep-parallel.R:135 [LTB-0025], outside this rebuild; LDG-3298 moves the assertion there
- test-sweep-parity.R:512: stated merge target test-config.R:218, outside this rebuild; LDG-3298 moves the assertion there
- test-sweep-persistence-roundtrip.R:275: misclassed: store read validation (review profile); outside this rebuild
- test-sweep-persistence-roundtrip.R:316: misclassed: result restoration (review profile); outside this rebuild
- test-sweep-persistence-roundtrip.R:444: heavy profile; beyond storage, promotion from a reopened sweep replays the candidate's risk plan into the promoted run, an execution obligation of this topic; LTB-0623 promotes without risk, so this topic owes a promoted-with-risk reference and the old block stays until it has one
- test-sweep-persistence-schema.R:139: misclassed: storage projection (review profile); outside this rebuild
- test-sweep.R:46 (partial; new LTB-0621): the observer reads events(), which erases the typed class: typed_events() shape, metadata absence and pre-flush visibility are not asserted, and neither an opening before init nor a nonzero fee is exercised; the old block stays
- test-sweep.R:90: growth past the initial 1,024-event capacity is not reached by the recorded sweep (32 events per candidate); the old block stays
- test-sweep.R:213: the inline summary with an opening and a split fill is not carried; the old block stays (one of seven detectors of simple_admits_over)
- test-sweep.R:295 (partial; new LTB-0624;LTB-0606;LTB-0607): the selector's record in the sweep attributes is not carried; the old heavy block keeps it
- test-sweep.R:363: risk under spot_fifo is not carried (s5_compiled_lots has no risk chain); merge target LTB-0006 is partly retained
- test-sweep.R:427: stated merge target test-collapse-determinism.R:2, outside this rebuild; LDG-3298 moves the assertion there
- test-walk-forward-folds.R:292 (partial; new LTB-0625;LTB-0633;LTB-0634): the routing count through the fold core follows its retained target LTB-0015
- test-walk-forward-identity.R:178: misclassed: identity hashing outside the fold core
- test-walk-forward-orchestrator.R:702: heavy profile; beyond locator extraction, the walk-forward candidate's cost model and risk chain carried into its promotion is an execution obligation of this topic; no recorded walk-forward promotion is in this rebuild, so this topic owes it and the old block stays
- test-walk-forward-schema.R:136: misclassed: walk-forward provenance outside the fold core

## Decisions I could not make within the brief

1. Retired run controls: the pin predates the refusal (31 of 50 cases accepted, 19 refused with
   other conditions), so the product's class and message differ from every record. LTB-0613 asserts
   the contracted classes and the key; test-config.R:398 keeps the message. Both texts:
   A-response-1.md, Decisions 1.
2. (Settled in round 2.) The walk-forward session and the restart sequence are now replayed by the
   shared lookahead checker through their `execute` functions (LTB-0629, LTB-0634).
3. Time: bundle A's fast blocks sum to about 14 s. The cost is the recorded runs themselves; the
   candidate blocks for the review profile and their costs are in A-response-1.md, Decisions 3.
4. Internal execution-spec refusals (test-execution-spec.R:379/422/468) and other internal-predicate
   blocks stay retained: their retirement needs an accepted reason.
5. The memory-sink check (LTB-0621) observes the sink by mocking ledgr_output_handler, as the A0
   harness did.
6. Helper observation: calling testthat::test_file() twice in one R process fails the second fixture
   master build, because the master path is per PID and the helper state is re-sourced. test_dir and
   the real runners are unaffected.
