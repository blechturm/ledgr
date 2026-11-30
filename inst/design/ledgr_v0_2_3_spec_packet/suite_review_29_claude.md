# Cut 29, LDG-3295: suite review, Claude reviewer

Saved by the orchestrating session from the reviewer's returned text,
verbatim; the reviewer's harness refused its own Write of this file.

Commit read: `c5472752` (release head `126e4196` plus the LDG-3294 records). Companion: `dev/test_cut/evidence/ldg3295/claude/dispositions.csv` (this file was moved into the packet from that folder), one row for each of the 1,369 blocks of `dev/test_cut/evidence/ldg3294/inventory.csv`.

## How the review was done

I split the 236 files into twelve topic groups of about 4,000 to 8,000 block lines. Twelve clean-context Claude readers worked under one conventions sheet (`work/conventions.md`), which adds addresses, layer rules and the calibration below to the brief. Each reader read every block of its files and wrote that group's rows. I then checked the parts against each other:

- every merge target resolves to a kept block;
- every `covered_by=` chain reaches a kept block;
- every fault detected in run 1 keeps a detector;
- every claim either keeps a detector or is listed for retirement.

That pass made five corrections (section 11).

Calibration used throughout:

- 403 of 429 claims have exactly one registered block, so a claim ID alone did not justify a keep.
- Faults detected by very many blocks gave no uniqueness: `targets_wrong_refusal` 444, `cost_columns_short` 286, `batch_fault` 279, `drop_hold` 233, and others.
- Error-sensitive detections were not treated as unique protection.
- A block that is the only detector of a fault (`sole_faults`) is kept, or its assertion is moved into a named survivor.

## 1. Totals

| class | keep | merge | review | delete | total |
| --- | ---: | ---: | ---: | ---: | ---: |
| fold_core | 284 | 101 | 6 | 151 | 542 |
| fold_reaching | 239 | 90 | 0 | 85 | 414 |
| other | 191 | 87 | 1 | 134 | 413 |
| total | 714 | 278 | 7 | 370 | 1,369 |

- **Block lines (75,041):** keep 47,110; review 684; merge 10,983 (these shrink into their targets); delete 16,264.
- **Files deleted outright (18).** Version- or ticket-named: `test-workstream8-exact-parity.R`, `test-project-metadata.R`, `test-setwise-scale-repairs.R`. Governance: `test-governance-report.R`, `test-scale-recorder-contract.R`. Doc pins: `test-pit-input-documentation.R`. Also: `test-availability-production-retirement.R`, `test-availability-reference-baseline.R`, `test-availability-schema.R`, `test-corporate-action-recovery.R`, `test-durable-run-preparation-memory.R`, `test-fixtures.R`, `test-hold-owner.R`, `test-integration-full.R`, `test-ledgr-package.R`, `test-scalar-accessor-warning.R`, `test-schema-validator-side-effects.R`, `test-strict-dispatch-hoist.R`.
- **Files that keep none of their own blocks (12 more):** everything merges out, as in both `test-acceptance-v0.1.x.R` files.
- **Fold-core layers (keep / merge):** reference 65 / 28, invariant 59 / 15, negative 160 / 58, plus 6 review rows. Each fold_core row names its layer. The kept row is the smallest current carrier until workstream 52 replaces it.

## 2. Pattern findings

**1. Static source censuses passed off as fold tests.**
- What: AST and deparse checks of "no per-fill list", "index by position" and "no name-keyed lookup", run against hard-coded source strings.
- Where:
  - `test-ws4a-carrier.R` lines 434, 569, 823, 1708, 2049, 2103, 2573, 2666, 2718, 2767, and the static halves of 3648 and 3769. D9 (2666) even keeps deparsed loop bodies in its allowed list.
  - The same shape in `test-pulse-seed-v2.R:169` (static part), `test-context-frame-retirement.R:273`, `test-one-execution-path.R:162`, five `deparse(body())` greps in `test-strategy-schedule.R`, `test-execution-spec.R:535` and `test-durable-run-preparation-memory.R:1`.
- Decision: deleted or trimmed.
- What stays (the structural gates the contract names):
  - the codebase-contract gate, `test-codebase-contracts.R:20/44/85`;
  - the phase checker, `test-fold-phase-contract.R:11`;
  - the no-bar-list check, `test-history-substrate.R:1140` (LTB-0293);
  - the fingerprint and connection census, `test-store-gate-contracts.R:2/329`;
  - the RNG write-site inventory, `test-rng-isolation.R:10`;
  - the mode-branch census, `test-codebase-contracts.R:114`.

**2. Call counts and probe snapshots of internal state no behaviour can see.**
- Where (mostly 5 to 20 s review blocks):
  - `test-ws4a-carrier.R` 3400 (P4 install order), 3829, 2968, 1537, 1640 and 1334;
  - `test-proof-baseline-trims.R:151/208`, `test-hold-owner.R:10`;
  - `test-fact-family-scaling.R:230/273/440`, `test-strict-dispatch-hoist.R:65`;
  - `test-availability-state.R:213`.
- Decision: deleted.
- Kept only where the contract states the count:
  - verify once: `test-snapshot-verification-reuse.R:419`;
  - prepare once per run: `test-position-facts-context.R:405` and `test-precompute-features.R:379`;
  - schedule compiled once: `test-strategy-schedule.R:634`;
  - one grouped query: `test-selection-visibility.R:270`;
  - four sampled positions: `test-indicator-causality.R:198`;
  - TTR once per segment: `test-strict-ttr-cleanup.R:12`;
  - prepare once per boundary: `test-availability-provider-production.R:126`.

**3. Oracles that are copies of retired code.**
- Where:
  - all of `test-workstream8-exact-parity.R`;
  - `test-setwise-scale-repairs.R:55/107/146`;
  - `test-snapshot-timestamp-branches.R:25/48` and `helper-snapshot-timestamp-reference.R`;
  - the 610-line `helper-history-segment-reference.R`, which `test-history-foundation.R:337` shows undercounts same-clock families;
  - the 374-line `helper-availability-v0-2-0-1-references.R`, mainly through `test-availability-validator-sweeps.R:98` (26.5 s, 2,000 random sets).
- Literal-value blocks carry the protection.

**4. Test-harness self-tests.**
- Where:
  - `test-availability-fold-witnesses.R:291`;
  - `test-availability-provider-witnesses.R:241`;
  - `test-availability-reference-baseline.R:17/98`;
  - `test-fixtures.R:1`;
  - the "perturbed expected must fail" tails of fold-witnesses :27 and :84;
  - the six peer-harness blocks.

**5. Documentation-text pins.**
- Where: most of `test-documentation-contracts.R` (26 blocks, 2,057 lines), `test-pit-input-documentation.R` and `test-history-teaching.R`.
- What they pin: exact sentences, chunk text, and numbers copied from committed rendered `.md` files ("136 fills", "-33.87%").
- Why they protect little: they never re-execute the articles, so those numbers only detect a prose edit. Retired API strings already fail when the articles execute.
- Decision: deleted.
- Kept, because the contract asks for them:
  - the Sharadar sentence, `test-release-claim-boundary.R:66`;
  - the installed-discovery Rd cross-check, `test-documentation-contracts.R:471` (takes :1289 and :399);
  - the context reference table, `test-strategy-context-surface.R:174`.
- The class-wide lints merge into one block, `test-documentation-contracts.R:1965`: no `eval: false` or `error: true`, no stray output, no shorthand, no broken images or local paths.

**6. Retired-name tombstones.**
- Where:
  - `test-availability-production-retirement.R:2`, `test-availability-state.R:255`;
  - `test-history-api-bridge.R:242`, `test-history-integrated-proof.R:509`;
  - `test-param-grid.R:66`, `test-feature-retention-removal.R:3`;
  - `test-run-continuity.R:394`, `test-indicator-dispatch.R:337`, `test-risk-fold.R:1061`;
  - `test-ws4a-carrier.R:782/1729`.
- Decision: deleted (governance: retire). Before CRAN they guard history, not behaviour; `test-api-exports.R:1` locks the exports.

**7. Tests that pin forbidden legacy fallbacks.**
- `test-metric-context-storage.R:92`: runs without a stored metric context.
- `test-sweep-retention.R:156`: a missing retained status is filled with "DONE".
- `test-runner.R:322`, its NA arm: a config without `risk_chain`.
- `test-sweep-persistence-roundtrip.R:179/214`: older sweep stores are refused with an unclassed "Missing table/columns" message, not `ledgr_sweep_schema_incompatible`.
- These are also product findings (section 10).

**8. Tests of code nothing in `R/` calls.**
- Four projection and bundle feature accessors, tested by `test-feature-accessor-scaling.R:11/240` and `test-feature-map-read-surface.R:15`.
- The fixture constructor `ledgr_pulse_context()`, used by `test-strategy-contracts.R:1/28`, most of `test-pulse-context-accessors.R`, `test-flat-lazy-context.R`, `test-hold-owner.R` and `test-signal-strategy.R`. Refusals of the fixture's own inputs protect nothing.
- `ledgr_run_compiled_spot_fifo_batch` and `ledgr_carrier_compiled_pack/unpack`, reached only from `test-ws4a-carrier.R:1005/3238` and `test-execution-spec.R:584/772/798`.

**9. Vacuous selector comparisons under the inert selector (LR-25).**
- Both arms run the R FIFO, so each check compares the R kernel with itself.
- Where:
  - `test-sweep.R:363`;
  - `test-sweep-persistence-parity.R:195/224`;
  - the compiled tail of `test-sweep-retention.R:156`;
  - `test-execution-spec.R:742` and the fold arm of :584 (their own comments say vacuous);
  - `test-peer-benchmark-boundary.R:38`.
- Decision: deleted. `test-sweep.R:295` keeps the selector record and the admission refusal. LCL-0014 has no live detector until WS14.

**10. A literal that pins a mock.**
- `test-strict-ttr-cleanup.R:12` asserts `ledgr_feature_engine_version() == "834831c..."`. `test-strict-feature-acceleration.R:173` and `test-fingerprint-stability.R:14` assert `"09e7379..."`, and the suite passes both.
- I checked: on the installed release head the value is `09e7379`, with or without TTR loaded.
- The `834831c` value is computed while the block's `local_mocked_bindings()` replaces `ledgr_ttr_raw_call`, so it is the hash of the counting mock. Drop it.

**11. One fixture rebuilt per assertion.**
- `test-indicator-dispatch.R`: the Cut 23 a-d blocks, two durable runs each.
- `test-run-compare.R`, `test-run-metadata.R`, `test-run-tags.R` and `test-run-store.R`: one 100-line legacy store built four times.
- `test-walk-forward-orchestrator.R`: the print, seed and degradation checks.
- Six restart-equals-straight-run copies; the carrier is `test-terminal-outcomes.R:539`.
- Per-diagnostic panel parity, merged into `test-validation-dsr.R:172`.
- Seal and CSV refusal cases, merged into `test-snapshots-seal.R:258` and `test-csv-reader-compatibility.R:292`.

**12. The version-named acceptance files are near-total duplicates.**
- 17 of 18 blocks are deleted and 2 merged.
- Examples: v0.1.1:160 matches `test-snapshots-seal.R:220`; v0.1.1:217 matches `test-runner-snapshots.R:254`.
- v0.1.0:60 carries about 70 lines of CI-flake diagnostics.

**13. Misclassed fold_core.**
- 74 fold_core blocks (6,245 lines) are not fold core. Examples:
  - the 14 `test-strategy-context-entrances.R` blocks and `test-strategy-reference.R`: helper unit tests on hand-built contexts;
  - `test-api-exports.R:1`, `test-config-object.R:1` and `test-result-output.R:111/200`.
- 55 are kept as ordinary topic tests, not rebuilt.
- They inflate the old fold-layer baseline (section 6).

**14. Stale titles and comments.**
- `test-feature-inspection.R:586`, `test-precompute-features.R:153` and `test-indicator-ttr.R:258`.
- LTB-0217 and LTB-0054 say "resume".
- `test-experiment-run.R:522` does not resume, despite its claim's scope.

## 3. Build-process and governance dispositions

Each row of `dispositions.csv` carries its tag in the reason.

**Retain**
- The control plane, which decision 4's claims view runs through: `test-test-control-plane.R` :2, :21 (takes :489), :88, :165, :245, :433, and :285 (moved to review).
- Coverage-tool isolation: `test-release-coverage-branches.R:79` (takes :26 and :67).
- Design memory stays source-only: `test-build-boundary.R:2`, minus its CI-yaml string pin.
- The one-fold-core mode-branch census: `test-codebase-contracts.R:114`.
- The `.rda` regeneration check: `test-sim-pit-inputs.R:334`, minus its Rd text.

**Retire**
- Old packet metadata and Cut 16 evidence: `test-project-metadata.R` (all three blocks), `test-history-integrated-proof.R:75`, `test-history-teaching.R:167/211`.
- Documentation and control-plane checks: `test-documentation-contracts.R:1228/1971`, `test-test-control-plane.R:517/548`.
- Records frozen in earlier packets: `test-snapshot-verification-reuse.R:328`, `test-ws4a-carrier.R:589` (frozen WS4a and A0 C1 records), `test-ledger-writer.R:712`.
- `test-long-window-regression-control.R:115`: its expected.json assertions; the guard-order part merges into LTB-0154.
- The tombstones of pattern 6.
- Parts only:
  - the bench-script greps in `test-strategy-ports-ws18.R:6` (the block is kept for its fill digest);
  - the contracts.md greps in `test-typed-accounting-boundary.R:61` and `test-availability-features.R:477`.

**External owner**
- `test-governance-report.R`, all four blocks (17.4 s, 1,217 lines): `tools/governance-report.R` and `dev/governance_guard`.
- `test-peer-benchmark-boundary.R`, six blocks including LTB-0075 (23.5 s): the `dev/bench/peer_benchmark` harness; LCL-0016 and LCL-0075 move with them.
- `test-scale-recorder-contract.R:3`: `dev/bench/v0_2_2_real_data_scale`.
- `test-corporate-action-policy.R:209`: the release playbook.
- `test-metrics-performanceanalytics.R:67` and `test-validation-min-track-record.R:233`: DESCRIPTION and the dependency stance.
- The Rscript self-test part of `test-current-only-records.R:3`: the codebase-contracts tool.

**Not governance (product gates the contract requires)**
- the Sharadar pin, `test-release-claim-boundary.R:66`;
- `test-store-gate-contracts.R:2/329`;
- `test-codebase-contracts.R:20/44/85`;
- LTB-0293 and LTB-0294;
- LTB-0154;
- `test-connection-lifecycle.R:1/71/181`.

## 4. Speed

These are local seconds from `fast_population.csv`: the fast lane is 278.8 s, of which 275.4 s is spent inside blocks. They are not hosted seconds.

**Fast-lane time by decision**

| decision | local s | what happens to it |
| --- | ---: | --- |
| delete | 49.3 | eliminated |
| merge | 42.1 | mostly eliminated, since the target already builds the fixture: about 30 s goes, about 12 s stays, and 4.3 s lands in review targets |
| review | 20.5 | moved (7 blocks) |
| keep, fold_core | 85.6 | replaced by the rebuilt layers and their shared reference runs |
| keep, other | 77.8 | stays, less fixture sharing; `test-pit-consistency.R` alone is 31.3 s |

**The 45 fast blocks above 2 s (142.4 s)**

Eliminated (23.6 s):
- `test-rng-isolation.R:56/627/842`;
- `test-pulse-seed-v2.R:494`;
- `test-context-frame-retirement.R:273`;
- `test-fill-model.R:115`;
- `test-fold-probe-helper.R:266`;
- `test-execution-spec.R:535`.

Moved to review (20.5 s):
- `test-rng-isolation.R:510`;
- `test-terminal-outcomes.R:165`;
- `test-corporate-action-composition.R:281`;
- `test-corporate-action-refused-facts.R:55/118`;
- `test-strategy-authoring-ws16.R:255`;
- `test-test-control-plane.R:285`.

Shared (98.2 s):
- the eight `test-pit-consistency.R` blocks, 24.0 s (edited fixtures, so they share less than their build counts suggest);
- `test-pulse-seed-v2.R:169/436/644/686` (one walk-forward session);
- `test-position-facts-context.R:294`;
- `test-rng-isolation.R:10` and `test-codebase-contracts.R:20` (one parse of `R/`, about 6 s saved);
- `test-fold-probe-helper.R:67/118/172/201` (one probe experiment);
- `test-current-only-records.R:3`;
- the strategy-context blocks (one dense run and one declared-session run);
- `test-strategy-state-ws17.R:22`;
- `test-context-frame-retirement.R:75`;
- `test-feature-retention-removal.R:87`;
- `test-schema.R:564`;
- `test-terminal-outcomes.R:233` and `test-terminal-reporting.R:2`.

**Where the reduction comes from, largest first**
1. The fold-core rebuild replaces 164 s of fold_core fast time: 85.6 s kept, 32.1 s merged, 28.0 s deleted, 18.1 s moved. How much this saves depends on the rebuild's own cost.
2. Deletes: 49 s.
3. Merges: about 30 s.
4. Moves to review: 20.5 s.
5. Sharing among the non-fold keeps: about 25 s.

**What that leaves**
- Without the fold layer, the fast lane would take about 68 s local. With a rebuilt fold layer costing F seconds, it is 68 + F.
- The local-to-hosted ratio is not stable: about 1.30 at the registered calibration (79.5 s local against 103 s hosted), about 1.50 now (417.3 s against 278.8 s).
- At 1.50, the 112 s hosted bound needs about 75 s local, so F would have to be about 7 s.
- With F at 20 to 30 s, I expect about 130 to 150 s hosted.

**Conclusion.** These decisions alone probably do not reach 112 s. The remaining levers:
- a cost budget of about 10 s local for the fold layer;
- moving the eight `test-pit-consistency.R` blocks over 2 s to review if sharing leaves that file above about 12 s;
- retiring the fold probe.

Decision 10's three hosted records settle it; the R 4.6.2 against 4.6.1 difference and the runner itself also contribute.

**Complete suite (local)**
- By decision: delete 376.7 s, merge 205.4 s, keep 1,041.7 s, review 22.0 s.
- Largest eliminations:
  - `test-availability-validator-sweeps.R:98`, 26.5 s;
  - LTB-0022's timing slope, 11.9 s;
  - most of the `test-ws4a-carrier.R` probes and censuses, about 143 s of that group's 192.7 s;
  - the governance report, 17.4 s;
  - the peer harness blocks, 23.5 s;
  - `test-rng-isolation.R:320/869`, 13.5 s.
- Large keeps to share or shrink:
  - `test-indicator-history.R:243`, 41 s;
  - LTB-0303, 31.4 s;
  - `test-rng-isolation.R:358`, 18 s;
  - LTB-0205, 15.3 s;
  - `test-indicator-evidence.R:318`, 14.5 s;
  - `test-fact-family-scaling.R:200`, 11.6 s.

## 5. Anchors

**Pin 7f65733f outcomes**
- No suite block compares any output exactly with them. The only mention is the comment in `test-indicator-history.R:472`; its literal config hash at :293 is kept.
- Today they are protected by the parity harness: `dev/lean_core/parity`, the LDG-3282 evidence, and the records in `C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f`. That harness is their owner until LDG-3296's frozen reference fixtures take over.
- This is why the section 7 faults were missed: O6 caught them by exact pin comparison on shapes no suite block runs.
- Two blocks should become pin-backed references in the rebuild:
  - `test-availability-fold-witnesses.R:84`, the only recorded-row availability reference, which carries about 150 lines of v0.2.0.1 drift code;
  - `test-strategy-ports-ws18.R:6`, the only realistic `asset_state` fill digest.

**v0.2.2 private real-data reference**
- No suite block. It stays with the maintainer's private gate, and this cut charters no run.
- `test-scale-recorder-contract.R:3` goes to its tool.

**Dense oracle**
- No suite block depends on it. Its repair stays with WS3.
- The dense-mode branches in LTB-0451, 0452, 0473, 0280, 0497 and 0481 go away with dense mode.

**A0**
- Only `test-ws4a-carrier.R:589` read an A0 record, and it is retired.
- Its unrelated negative proof, that a config change changes `config_hash`, survives in `test-current-only-records.R:3` and in the literal pins at `test-config.R:218` and `test-pulse-seed-v2.R:775`.
- No other block depended on A0.

**Surviving literal anchors (independent of the old engine)**
- the rule-4 corpus, `test-snapshot-hash-rule4.R:111`;
- the `test_bars` root, `test-snapshot-timestamp-branches.R:221`;
- the fact roots, `test-fact-integrity-oracles.R:1`, `test-fact-integrity-persistence.R:3` and `test-fact-family-scaling.R:200`;
- the golden seed table, `test-pulse-seed-v2.R:98`;
- the fingerprint pins, `test-fingerprint-stability.R:14/87/116`;
- the hand-arithmetic rebuild, `test-derived-state.R:61`.

## 6. Line budget (decision 11)

**Starting point:** 97,912 maintained lines against 66,661 in `R/`. Of those, 75,041 are block lines, 17,316 helpers and top-level code, 5,062 metadata and 493 runner tools.

**Effect of these decisions**
- Deletes remove 16,264 lines.
- Merges remove about 7,700 (at a 30% residual).
- Retiring the copied helpers and the deleted files' top-level code removes about 1,500.
- Result: about 72,000 lines, still about 5,500 above `R/`.

**What the fold rebuild must deliver**
- The fold_core keeps and merge residuals hold about 25,400 lines; 5,249 of those are misclassed keeps that stay as ordinary tests.
- To end below `R/`, the rebuilt fold layer, with its helpers and checker, must be about 60% of the protection it inherits: roughly 15,000 lines, not 25,000.
- The trims written into the kept rows ("drop the count", "drop the source grep") must also be applied.
- If the 6,245 misclassed lines leave the baseline, the old fold layer falls from 37,891 to about 31,650. Decide that before LDG-3297.

## 7. Missed and unreached faults (run 1), and where the rebuild covers them

All 132 sites are anchored, so the unreached faults are coverage gaps.

- **capture_lost_at_growth, moves_lost_at_growth, record_lost_at_growth (unreached).**
  - Layer: reference.
  - A fixture long enough, or with small forced capacities, to grow the facts, moves and marks buffers, the way `test-ledger-writer.R:614` forces sink growth.
- **capacity_check_dropped, room_without_entry.**
  - Layer: negative.
  - Memory-sink room counted with entry events under a small bound (LR-19).
- **nonfill_block_unsplit, nonfill_position_history_ignored.**
  - Layer: reference.
  - A corporate-action run at publication bound 1, compared exactly.
- **hold_in_loop.**
  - Layer: reference.
  - Multi-pulse hold reconciliation at bound 8.
- **handler_state_via_init, retains_via_append_closure, lifetime_capture_population_dropped (reached by 543 blocks).**
  - Layer: reference.
  - One memory-handler run and one lifetime-declaring provider run, compared with the pin. No block today tells the retains and captures flags apart.
- **capture_validation_deferred (debug on).**
  - Layer: negative.
  - A malformed capture refused at accept time.
- **cost_fees_presummed, cost_notional_reassociated.**
  - Bit-exact fees in contract order; `test-cost-model.R:229` uses a tolerance.
- **ordered_total_by_sum.**
  - Layer: negative.
  - Kernel input where `sum()` differs from the ordered scan (LR-04).
- **ovf_earlier_rows_skipped.**
  - Layer: negative.
  - An earlier non-finite delta before a later lot refusal (LR-26), next to `test-ws4a-carrier.R:3054`.
- **early_wrap.**
  - Layer: negative.
  - A strategy error with its class, literal message and cleanup.
- **commit_late.**
  - Reachable only through the defensive P3 stop. Maintainer decision.
- **compiled_dispatch_skipped.**
  - `test-execution-spec.R:968` fails under it with another error (2 wrong_signal), so the registered signal is too narrow.
  - Keep :968 as the admission witness and widen the signal; decide with WS14.
- **empty_domain_row_dropped.**
  - Assert the `empty_public_domain` decision row in `test-availability-state.R:2`.
- **valuation_stop_counts_pulse, terminal_stop_counts_pulse.**
  - Layer: reference.
  - The exact processed-pulse count of the accepted prefix (`test-availability-economics.R:584` and :1030; LTB-0164/0165 shapes).
- **blocked_group_partial_disposal.**
  - Layer: negative.
  - Two holdings on one pulse, one blocked and one disposable. No block has this case.
- **transition_groups_interleaved.**
  - Layer: reference.
  - Two holdings freezing on different days, with exact diagnostic order.
- **zero_pulse_completion, zero_pulse_align.**
  - Layer: reference.
  - A run with zero pulses; LTB-0568 covers zero-valued pulses only.
- **risk_steps_reversed, risk_cap_order.**
  - In the unit table at `test-risk-fold.R:888`: a negative target with no decision price, and an ulp-exact cap.
  - :848 cannot see order, because long_only and max_weight commute.
- **targets_helper_reorder_accepted, targets_helper_attributes_kept, targets_empty_helper_taken.**
  - At `test-strategy-contracts.R:139` and `test-strategy-context-entrances.R:621`: a reordered `ledgr_target`, one carrying attributes, and an empty-axis one.
- **sizing_classed_column_taken, sizing_field_before_shape, sizing_requested_unchecked, sizing_unavailable_on_plain_path.**
  - One malformed-evidence case each at `test-strategy-sizing-evidence.R:35`.
- **sizing_intent_dropped.**
  - Probably a selection artifact (section 8). `test-strategy-sizing-evidence.R:134` asserts the reasons column.
- **state_reset_skipped, patch_container.**
  - At `test-strategy-state-ws17.R:192`: a non-NA declared default, and a data.frame passed as the update.
- **The history read path.**
  - The registry has no fault anywhere in it: treatment primitives, vintage view, segment guard, staged identity.
  - So history blocks are kept on contract rules and hand oracles alone.

## 8. Findings about the run-1 records

1. **Selection gap.** Envelope-hosted faults select 99 files by traced envelope entry. `test-strategy-sizing-evidence.R`'s run blocks (LTB-0540/0545/0542) record `envelope_calls = 0`, although they enter 193 to 228 scope functions and persist runs. So that file was never selected for `sizing_intent_dropped` or `sizing_rows_after_decisions`. Run 2 should select by reach of the host function.
2. **Over-stated sole credits.**
   - LTB-0241 (`test-connection-lifecycle.R:71`) is credited as the sole detector of store_append, store_bind, store_execute and store_query.
   - But LTB-0131 failed under the same faults with the same leaked-connection message, and was filed "unrelated".
   - LTB-0241 stays, because it alone covers the composite and interactive entry points. The count of 22 single-detector faults is overstated.
3. **Signal too narrow.** `compiled_dispatch_skipped` is recorded as missed although blocks fail under it with another error.

## 9. Claims that lose every registered detector

82 claims lose every registered detector. The full list is in `work/claims_retired.txt` in this folder. Under decision 8 each needs an accepted reason or a re-registration.

**Re-registrations (the new carrier is named in the row)**
- LCL-0009 moves to `test-rng-isolation.R:510`.
- LCL-0072 moves to `test-derived-state.R:61`.
- LCL-0043, 0051 and 0058 move to `test-terminal-outcomes.R:539`.
- LCL-0065, 0092, 0095 and 0096 move to the strategy-helper carriers named in their rows.
- LCL-0171 moves to `test-risk-fold.R:317/443`.
- LCL-0204 moves to `test-run-continuity-ii.R:169`.
- LCL-0286 moves to `test-history-substrate.R:1928`.
- LCL-0401 moves to the corporate-action cash carrier.

**Retirements, by reason**
- Governance and build process:
  - LCL-0271, 0273, 0505, 0512 (governance report);
  - LCL-0016 and 0075 (peer harness);
  - LCL-0275 (scale recorder);
  - LCL-0398, 0405, 0406 (Cut 16 evidence);
  - LCL-0473, 0235 (control-plane literal splits);
  - LCL-0253 (packet census);
  - LCL-0060 (release text scan).
- Documentation pins:
  - LCL-0079, 0080;
  - LCL-0099, 0101, 0103, 0116, 0118, 0127, 0129;
  - LCL-0161, 0187, 0427, 0500, 0534;
  - LCL-0032, 0059.
- Performance, call-count or memory shape. These belong to the timing harness or the paired H1 protocol:
  - LCL-0020 (timing slope), 0188 (Rprofmem);
  - LCL-0037, 0038, 0147, 0152, 0157, 0246, 0287, 0323;
  - LCL-0155, 0382, 0383;
  - LCL-0517, 0531, 0536, 0552.
- Copied old code: LCL-0474, 0475, 0477.
- Tombstones: LCL-0402, 0408, 0487, 0544, 0197, 0237.
- Dead code: LCL-0139, 0141, 0183. Retire them together with the accessors.
- Inert selector: LCL-0014. Suspend it until WS14; do not retire it.
- Rest:
  - LCL-0066 (no-warning on retired readers);
  - LCL-0135, 0508 (sink helper shape);
  - LCL-0144 (duplicate engine-version names);
  - LCL-0148 (vector versus scalar hash);
  - LCL-0249 (chunking, carried by the rule-4 corpus);
  - LCL-0279 (stage order, a debug hand-off);
  - LCL-0281 (mis-scoped "resume");
  - LCL-0510 (hidden worker buffers).

A further 43 claims keep only merged detectors. Their registrations move to the merge targets.

## 10. Product findings to route (product frozen; decision 1)

1. Four dead feature accessors.
2. `ledgr_pulse_context()` and its fixture-only helpers sit in `R/`.
3. The compiled FIFO run, pack and unpack have no `R/` caller. This is WS14's decision.
4. Legacy fallbacks against the pre-CRAN rule:
   - the metric-context fallback;
   - the "DONE" fill-in of a missing retained status;
   - the NA `risk_chain` arm;
   - older sweep stores refused without `ledgr_sweep_schema_incompatible`.
5. LTB-0202 accepts an unclassed error where the contract names `ledgr_run_terminal_evidence_invalid`.

## 11. Corrections made while checking the parts

1. `test-runner-snapshots.R:80` and `test-acceptance-v0.1.1.R:258` named each other as cover. I kept :80, which has the stronger oracle (DONE plus the stored `snapshot_id` on a subset universe), and deleted :258 against it.
2. `test-acceptance-v0.1.1.R:89`'s merge target had been deleted. I retargeted it to `test-csv-reader-compatibility.R:163`.
3. `test-validation-min-track-record.R:233` cited a deleted block as cover. It now carries the same external-owner tag instead.
4. I fixed a malformed cover reference at `test-documentation-contracts.R:168`.
5. I recorded the mock explanation at `test-strict-ttr-cleanup.R:12`.

Results after these corrections:
- Every run-1-detected fault keeps a kept or review detector, except `state_view_fast`. Its only detector, `test-strategy-state-ws17.R:467`, merges into :22, and the row names the assertion that moves.
- Every merge target is kept.
- Every `covered_by` chain reaches a kept block or an executed vignette.

## 12. Decisions for the maintainer

1. **Claims.** Accept the 82 retirements and re-registrations of section 9. Suspend LCL-0014 until WS14; do not retire it. Recommended.
2. **Speed.** Set a cost budget of about 10 s local for the rebuilt fold layer, and pre-approve moving `test-pit-consistency.R`'s eight blocks over 2 s to review if sharing leaves that file above about 12 s. Without both, I expect the median above 112 s.
3. **Line budget.** Take the 74 misclassed fold_core blocks out of the old fold-layer baseline, and budget the rebuilt layer at about 15,000 lines. Recommended.
4. **Governance-report tests.** Give them an external owner: a self-check in `dev/governance_guard`, run by the tool's owner. Recommended. The alternative is to retire the tool.
5. **Peer-harness tests.** Move them to the harness's own check, with LCL-0016 and LCL-0075. Recommended.
6. **Copied-code helpers.** Retire:
   - the history segment reference;
   - the pairwise part of the v0.2.0.1 availability references, once the adversarial shapes have literal outcomes;
   - the timestamp reference;
   - the fold probe, once its last user goes.
7. **Old availability rows.** Re-record `test-availability-fold-witnesses.R:84` against the pin and drop its drift code. Recommended.
8. **commit_late.** Accept it as reachable only through the defensive stop and record that reason. Recommended; the alternative is one witness for the defensive stop.
9. **Article lint.** Keep one suite-wide lint in the review profile. Recommended. It replaces the bans removed with LTB-0037 and LTB-0057.
10. **Caller RNG.** Accept that the fast lane checks caller-RNG restore only at helper level (`test-rng-isolation.R:106/181`), with the export-level checks in review. Recommended.
11. **Run 2.** Fix the section 8 selection gap and the credit classification before run 2.
12. **First fold-core file (LDG-3296).** Recommended: fold accounting, `test-fold-accounting.R`, covering Execution Contract > Cost Resolution And Accounting Events and > Fill And Lot Validity.
    - It uses all three layers and validates the invariant checker on its home ground.
    - Its current carriers are small: `test-cost-model.R:229`, `test-accounting-core-consolidation.R:35`, `test-accounting-consistency.R:50`, `test-ws4a-carrier.R:503/3054/3204` and `test-ledger-writer.R:614/882`.
    - It owns four missed faults: cost_fees_presummed, cost_notional_reassociated, ordered_total_by_sum and ovf_earlier_rows_skipped.
