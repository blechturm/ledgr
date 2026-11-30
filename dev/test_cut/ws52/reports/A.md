# Bundle A report (WS52 / LDG-3297): entry, execution-timing, pulse-seeds, sweeps-and-walk-forward

## Files, blocks and claims

| File | Blocks (LTB) | Claims (LCL) | Lines |
| --- | --- | --- | --- |
| tests/testthat/test-fold-entry.R | 10 fast (0606-0615) | 0606-0615 | ~320 |
| tests/testthat/test-fold-execution-timing.R | 4 fast (0616-0619) | 0616-0619 | ~112 |
| tests/testthat/test-fold-pulse-seeds.R | 6 fast (0600-0605), 1 review (0626) | 0600-0605, 0626 | ~185 |
| tests/testthat/test-fold-sweeps-and-walk-forward.R | 5 fast (0620-0624), 1 review (0625) | 0620-0625 | ~225 |

All 27 claims are new (tests/claims.yml, below "Converted claims"); no existing claim is declared, since none matched both profile and scope. The claims view accepts them (tools/generate-claims-index.R ran; tests/claims-index.md is regenerated in the worktree, the integrator regenerates it after merging).

Other deliverables: helper-shared-fixtures.R bundle-A section (fixture `witness_daily`, the pin's 14-bar lw_witness snapshot; reference scenario `surface_seeded`, the pin's surface witness, used by the pulse-seed and sweep files); tools/pin-reference/fold-{entry,execution-timing,pulse-seeds,sweeps-and-walk-forward}.R (152+ lines); tests/testthat/fixtures/fold-*/ (39 CSV files, about 65 KB, and four PROVENANCE.md; no accepted difference touches a selected cell, so no transformation); mapping/ and preview/ CSVs for the four topics.

## Fast-lane time (local, shared busy host; not timing records)

Block sums, one process, debug 0 / debug 1 (review blocks excluded): entry about 5.0 / 7.2 s; execution-timing about 1.1 / 2.1 s; pulse-seeds about 2.1 / 3.0 s; sweeps about 2.0 / 3.1 s. Review blocks: restart 1.4 s, walk-forward 2.1-3.1 s. Bundle A is about 10-15 s of fast time against a whole-layer budget of about 10 s: over budget (see open decisions).

## Fault preview (dev/test_cut/ws52/preview/*.csv)

Clean passes in all four conditions (d0/b65536, d1/b65536, d0/b8, d1/b1). Owned missed faults: compiled_dispatch_skipped detected by its declared block LTB-0606 (assertion, reached); zero_pulse_align detected by LTB-0610 (assertion, reached). Detected by bundle-A assertions: fill_price_ulp (both bounds), drop_hold, reused_lookup, cost_columns_short, targets_wrong_refusal, sizing_skip_recorded, worker_capacity_lowered, write_in_loop (both bounds), batch_fault, fault_before_append, zv_valued_prefix_reported, control_unrelated. Not detected: lost_parent, state_nan_accepted, simple_admits_over, simple_close_sign, clean_rule_ignores_marks, context_lost_at_growth, skip_calls_strategy, control_simple_unrelated_error, risk_not_applied, sizing_rows_after_decisions, raw_notice_with_evidence, marks_from_close, captured_row_dropped, captured_row_duplicated, corporate_rows_after_fills, fill_seq_contiguous, no_dust_snap. Every one of these has its old detector kept as a `retain` row (or a stated target), see below.

The preview CSVs come from the third complete run, on the final files (after the LTB-0621 change and the simple_close_sign retain row); its detections equal the second run.

## Retain rows
## entry 
- test-api-exports.R:1: misclassed: a namespace check outside the fold core; the disposition keeps it outside the rebuild (LDG-3298 trims it)
- test-config-object.R:1: stated merge target test-config.R:276, outside this rebuild; LDG-3298 moves the assertion there
- test-config.R:398: ledgr_config() and ledgr_config(control = ), internal constructor entries the contract lists, are not carried; the old block keeps them until settled
- test-execution-spec.R:379: internal spec field list (helper shape); no public input reaches it and the rebuild keeps only refusals a public input reaches (disposition of :422); the claimless block stays until its retirement is accepted
- test-execution-spec.R:422: the internal spec refusals (malformed projection, strategy_fn, risk plans) are reached by no public input; they stay in the old block until their retirement is accepted
- test-execution-spec.R:468: internal spec refusals on availability opening opportunities; no public input reaches them (disposition of :422); stays until its retirement is accepted
- test-execution-spec.R:535: the DISPOSITION and unknown kinds of the kinds table and LCL-0022's planner-literal premise (debug-only, LR-29) are not carried; the disposition drops the premise guard, but LCL-0022's retirement needs its accepted reason
- test-execution-spec.R:584: the direct ledgr_cpp_spot_fifo_batch-versus-R-kernel witnesses (LCL-0006, decision 10) are not carried
- test-execution-spec.R:869: no recorded run returns reordered target names; the targets module case (cut18 R3|plain_reordered) belongs to strategy outputs (bundle F); the old block stays until a reference carries it
- test-execution-spec.R:889: stated merge target test-flat-lazy-context.R:1 (context topic), outside this rebuild; LDG-3298 moves the assertion there
- test-execution-spec.R:920: structural rule (run and sweep share ledgr_execute_fold) counted on internal calls; review profile; no behaviour witness sees it (disposition)
- test-execution-spec.R:968: the DuckDB-handler arm of the guard (LCL-0507's scope) is reached by no public input, since ledgr_run() refuses spot_fifo at entry (LTB-0608); the old block keeps it
- test-experiment-run.R:2: merge target test-runner-snapshots.R:80 is retained (no subset-universe reference in this rebuild)
- test-experiment-run.R:36: heavy profile; feature-callback call counts are a preparation rule outside the fold rebuild
- test-experiment-run.R:303: stated merge target test-sweep-parity.R:203, outside this rebuild; LDG-3298 moves the assertion there
- test-experiment-run.R:385: simple_close_sign, which the old block detected, is not reached by the new opening run; the old block stays until a rebuilt block (accounting replay) detects it
- test-experiment-run.R:455: stated merge target test-strategy-provenance.R:69, outside this rebuild; LDG-3298 moves the assertion there
- test-experiment.R:30: misclassed: experiment construction outside the fold core; stays outside the rebuild
- test-long-window-regression-control.R:2: stated merge target test-strict-feature-acceleration.R:105 (feature preparation), outside this rebuild; LDG-3298 moves the assertion there
- test-one-execution-path.R:22: review profile; sole detector of state_nan_accepted; strategy-state refusals belong to the context and state topic (bundle B), and this rebuild has no run-versus-sweep state refusal
- test-one-execution-path.R:68: misclassed: preparation coverage boundary (review profile); outside this rebuild
- test-one-execution-path.R:116: stated merge target test-sweep-parity.R:203, outside this rebuild; LDG-3298 moves the assertion there
- test-one-execution-path.R:144: literal boundary of an internal predicate; no recorded run distinguishes it; the old block stays
- test-one-execution-path.R:186: stated merge target test-current-only-records.R:3 (identity and persistence), outside this rebuild; LDG-3298 moves the assertion there
- test-runner-snapshots.R:80: no subset-universe reference scenario in this rebuild (the disposition retires it only after one exists)
- test-runner-snapshots.R:100: misclassed: diagnostic reader validation (review profile); outside this rebuild
- test-runner.R:59: stated merge target test-persistence-fresh-connection.R:2, outside this rebuild; LDG-3298 moves the assertion there
- test-runner.R:110: stated merge target test-run-continuity.R:71 [LTB-0202], outside this rebuild; LDG-3298 moves the assertion there
- test-runner.R:172: review profile; the only atomicity witness of finalisation after a post-fold failure (finalisation topic)
- test-runner.R:322: stated merge target test-run-store.R:158, outside this rebuild; LDG-3298 moves the assertion there
## execution-timing 
- test-availability-execution-timing.R:276: the timing version's place in the walk-forward experiment hash and in a sweep's retained fills is not carried (heavy profile); the old block keeps it
## pulse-seeds 
- test-pulse-seed-v2.R:169: the once-per-fold, no-hashing computation is a call-count shape no recorded output distinguishes; the old run-time counts stay until the claim's narrowing is accepted
- test-pulse-seed-v2.R:372: no recorded seeded run window in the pin selection; the old block stays
- test-pulse-seed-v2.R:401: no recorded seeded scheduled-skip run in this selection; one of four detectors of skip_calls_strategy; the old block stays
- test-pulse-seed-v2.R:436: the two-worker sweep is review-lane work with workers; not carried
- test-pulse-seed-v2.R:686: review: multi-run walk-forward marker matrix; LTB-0625 runs a recorded session but no marker refusal
- test-pulse-seed-v2.R:738: stated merge target test-store-gate-contracts.R:81 [LTB-0260], outside this rebuild; LDG-3298 moves the assertion there
- test-pulse-seed-v2.R:761: stated merge target test-snapshot-hash-rule4.R:111 [LTB-0249], outside this rebuild; LDG-3298 moves the assertion there
- test-pulse-seed-v2.R:775: the literal configuration hashes and run IDs (identity anchors) are not carried
- test-rng-isolation.R:232: caller-kind independence of seeded folds is not carried (the reference runs use the default kind); the old block stays
- test-rng-isolation.R:261: review: one- and two-worker recipe with workers; not carried
- test-rng-isolation.R:292: review: long ambient-RNG runs across store checkpoints; not carried
- test-rng-isolation.R:358: review: export RNG restoration matrix; LTB-0602 carries only ledgr_run()
- test-rng-isolation.R:437: review: restore on setup failure and interrupt; not carried
- test-rng-isolation.R:472: review: two-worker daemon start and stop; not carried
- test-rng-isolation.R:510: review: storage-facing exports; not carried
- test-rng-isolation.R:549: review profile: captured service expressions and returned helpers; not carried
- test-rng-isolation.R:673: argument-evaluation boundary (draws in arguments advance the caller's stream); no recorded case; the old block stays
- test-rng-isolation.R:779: merge target test-rng-isolation.R:232 is retained
- test-rng-isolation.R:869: stated merge target test-rng-isolation.R:10 (source audit), outside this rebuild; LDG-3298 moves the assertion there
- test-rng.R:109: restore after strategy failure and interrupt, and the FAILED status, follow the retained target test-rng-isolation.R:437
## sweeps-and-walk-forward 
- test-promotion-context.R:67: stated merge target test-promotion-context.R:15, outside this rebuild; LDG-3298 moves the assertion there
- test-research-cycle-scale.R:24: the results plane's positions timeline is a result-reader rule; no reference in this rebuild reads it; the old block stays
- test-research-cycle-scale.R:225: merge target LTB-0209 (test-research-cycle-scale.R:24) is retained
- test-sweep-parallel.R:186: stated merge target test-sweep-parallel.R:135 [LTB-0025], outside this rebuild; LDG-3298 moves the assertion there
- test-sweep-parity.R:512: stated merge target test-config.R:218, outside this rebuild; LDG-3298 moves the assertion there
- test-sweep-persistence-roundtrip.R:275: misclassed: store read validation (review profile); outside this rebuild
- test-sweep-persistence-roundtrip.R:316: misclassed: result restoration (review profile); outside this rebuild
- test-sweep-persistence-roundtrip.R:444: misclassed: promotion with a risk plan from a reopened sweep (heavy profile); LTB-0623 carries promotion without risk
- test-sweep-persistence-schema.R:139: misclassed: storage projection (review profile); outside this rebuild
- test-sweep.R:90: growth past the initial 1,024-event capacity is not reached by the recorded sweep (32 events per candidate); the old block stays
- test-sweep.R:213: the inline summary with an opening and a split fill is not carried; the old block stays (one of seven detectors of simple_admits_over)
- test-sweep.R:295: the selector's record in the sweep attributes is not carried; the old heavy block keeps it
- test-sweep.R:363: risk under spot_fifo is not carried (s5_compiled_lots has no risk chain); merge target LTB-0006 is partly retained
- test-sweep.R:427: stated merge target test-collapse-determinism.R:2, outside this rebuild; LDG-3298 moves the assertion there
- test-walk-forward-folds.R:292: the routing count through the fold core follows its retained target LTB-0015
- test-walk-forward-identity.R:178: misclassed: identity hashing outside the fold core
- test-walk-forward-orchestrator.R:702: misclassed: candidate extraction outside the fold core (heavy profile)
- test-walk-forward-schema.R:136: misclassed: walk-forward provenance outside the fold core

## Decisions I could not make within the brief

1. Time: bundle A's fast blocks exceed the ~1 s per file aim (entry ~5 s). Candidates for the review profile: the opening reference (LTB-0611/0612), the event-kinds refusal (LTB-0607), one of the two surface runs. Needs the maintainer.
2. Literal messages: for several refusals neither contracts.md nor the pin records a literal message (seed-rule mismatch, retired controls, unsupported model, invalid run_id/params, snapshot tamper, timing version). The blocks assert classes only (retired controls also assert the key named in backticks).
3. The shared invariant checker models fill legs only; a run with an opening book breaks its lot rules spuriously, so the opening and declared-session runs use only the cash and fee rules. Extending the checker is a helper change outside my remit.
4. Internal execution-spec refusals (test-execution-spec.R:379/422/468) and other internal-predicate blocks are retained: their retirement needs an accepted reason.
5. The memory-sink check (LTB-0621) observes the sink by mocking ledgr_output_handler, as the A0 harness did.
6. Helper observation: calling testthat::test_file() twice in one R process fails the second fixture master build ("could not be published closed"), because the master path is per PID and the helper state is re-sourced. test_dir and the real runners are unaffected.
