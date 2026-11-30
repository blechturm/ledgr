# Bundle F report

Three topic files; 22 declared blocks (18 fast, 4 review):
test-fold-risk.R (5), test-fold-strategy-outputs.R (8), and test-fold-accounting.R (9, including its seven existing blocks).
Fifteen new claims/blocks: LCL/LTB-0850 to 0854, 0860 to 0867, 0870 to 0871. Existing accounting claims remain unchanged.
One self-contained reference scenario appended under Bundle F; no new fixture. Four small pin selections/extractors (including the extended accounting selection), with provenance.

Lines (entire topic files, not just additions):

- test-fold-accounting.R: 177.
- test-fold-risk.R: 101.
- test-fold-strategy-outputs.R: 160.
- helper-shared-fixtures.R: 350.

Pin selectors: 131 current physical R lines across four files. Claims metadata: 105 added lines. Generated index: 105 added lines (3198 lines total), reported separately.
Frozen CSV values: 92506 bytes across these four fixture directories (including the existing accounting values). Mapping/preview/report files are this cut's one-off evidence.

Installed cut29-lib only; scratch/output files are in C:/Users/maxth/ledgr-wt/ws52-out/f. Final verification pins TMPDIR, TEMP and TMP under its tmp/ child too. No product, legacy test, control-plane or pin record changed; the existing accounting topic is extended as authorized. No commit.
The claims generator accepts all declarations and the generated index is current; the integrator regenerates it after merging bundles.

Fresh-process file timings in seconds, debug off/on (one serial record per mode/profile; package/helper setup outside the clock):

| File | Fast off/on | Review off/on |
| --- | --- | --- |
| test-fold-accounting.R | 4.46 / 4.51 | none |
| test-fold-risk.R | 0.14 / 0.14 | 2.88 / 2.75 |
| test-fold-strategy-outputs.R | 0.29 / 0.30 | 2.14 / 2.13 |

Accounting includes its existing durable reference and lookahead rerun. Risk and strategy outputs each remain under 1 s fast. These are local file timings for these three files only, not a whole-layer timing gate or a claimed speedup.
Both measured profiles pass with debug off/on: all 22 blocks, no failures/skips. Clean harness runs pass at d0/b65536, d1/b65536, d0/b8 and d1/b1.

Fault preview: 59 distinct fault/debug/bound conditions, 55 distinct product faults plus two controls. All sites installed successfully.
40 product conditions (39 distinct product faults) have an attributable assertion or a specific registered signal; 17 product conditions remain uncredited. All 16 missed faults assigned to F are caught, as are accounting's existing ordered_total_by_sum and ovf_earlier_rows_skipped witnesses.
The unavailable-sizing witness was extended with the recorded unavailable_row_with_quantities case after the first preview missed it; its affected R4 previews were rerun. Classed columns retain the pin's outcome, not a blanket refusal assumption.
write_in_loop reaches a generic aborted-transaction error here rather than its registered sequence signal, so it is uncredited. Registry wildcard '.' is never used as generic error credit. control_unrelated produces only uncredited errors; control_simple_unrelated_error trips assertions and is disclosed as a control response, not product coverage.
The three preview CSVs record each condition, reach and exact detecting block IDs. Raw per-block harness output/meta and timing censuses stay in ws52-out/f. This is a preview, not run 2.

Retirement map: all 85 input rows exactly once; 13 assertion-level replacements, 72 explicit retains. Original IDs/registrations and old files remain intact.
Retains below keep their original setup/oracle. A partial module/reference overlap is not permission to retire their broader claims:

- test-risk-config.R, lines 19, 37, 101, 145: Experiment/run config identity, config_hash, invalid identity and pre-pulse unresolved-parameter/sweep assertions are not replaced by numerical risk outcomes.
- test-risk-fold.R, lines 114, 180, 241, 317, 443, 645, 907, 934, 975, 1028, 1043: Pulse ownership, atomicity, public long-only integration, parameterized sweep setup or post-risk parent-class assertions exceed the selected R1/capped-run scope.
- test-risk-model.R, lines 1, 21, 50, 77, 92, 113, 123: Constructor validation, canonical identity/JSON, serialization and print surfaces are not selected pin outcomes; executing constructors inside R1 is not an assertion for these scopes.
- test-derived-state.R, lines 61, 148, 188: Derived reconstruction and its failed-rebuild atomicity are result-reader protections, not the selected fold boundary; preserve the original in-memory reader assertions.
- test-strategy-intent-evidence.R, lines 73, 192, 247, 300: Reopen/explanation schema, session-clock join, malformed-intent atomicity and restart/walk-forward exactly-once protections exceed the selected sizing diagnostic prefix.
- test-strategy-schedule.R, lines 57, 587, 634, 791, 940, 1208, 1329, 1753: Scheduled valuation/stage ownership, schedule identity/recovery and orchestration need their original specialized clocks, marks and durable/worker carriers; an unscheduled reference is insufficient.
- test-strategy-sizing-evidence.R, lines 35, 134, 341, 403: The complete guard/exit matrix and reporting/summary, promotion, stale-evidence and risk/cash label scopes exceed the selected R4 boundary and sizing-notice prefix.
- test-strategy-state-ws17.R, lines 22, 192, 269, 304, 344, 372, 423, 467: State replacement/reset/lifecycle, callback view class, inspection and worker/walk-forward isolation scopes are broader than the selected reset/container module cases.
- test-cost-model.R, lines 1, 28, 51, 80, 103, 116, 145, 180, 229, 247, 277: Cost constructor/chain identity, explicit rounding configuration, required-cost setup and direct/sweep/promotion identity need their original assertions; selected default resolver economics do not establish them.
- test-fifo-opening-positions.R, lines 95, 146, 185, 216, 245: Public opening import, restart after partial liquidation, reader reconstruction and unsupported short-through-opening behavior are not proved by replaying isolated kernel inputs.
- test-fifo-torture.R, lines 2: The selected complete kernel books detect simple-boundary faults but do not replace the full multi-instrument reader/fee reconciliation protection.
- test-fill-model.R, lines 249, 420, 446, 456: Projected next-bar OHLCV mapping, constructor refusal, final-bar planner kind and planner admission/refusal are not all asserted by the selected economic tables.
- test-lot-accounting.R, lines 24: Dust totals/applied rows are covered, but the old physical live-lot-count assertions on fractional long and short drains are not replaced by the selected stream projection.
- test-workstream8-exact-parity.R, lines 364: The availability mark query/prefix oracle uses stale-mark inputs outside the selected costed/sizing runs.

Unsettled: no full retirement proof is offered for those retained scopes (identity/config, structural pulse ownership/atomicity, schedule/state orchestration, opening/restart and reader/reporting integration). They need the retained owner or an additional independently recorded witness before LDG-3298 may remove them. No semantic decision or claim narrowing is made; LDG-3297 remains open for integration/review.

## Follow-up pass

Read all 72 retained blocks at their original file/line addresses. The three
mapping CSVs now give a distinct assertion-specific reason for each row;
these supersede the first-pass grouped retain explanations above. Retained
blocks stay in their old files for in-place pruning/conversion in LDG-3298.

| Topic | Converted | Merged | Not fold core | No pin record |
| --- | ---: | ---: | ---: | ---: |
| risk | 0 | 0 | 11 | 11 |
| strategy-outputs | 0 | 0 | 9 | 18 |
| accounting | 0 | 0 | 12 | 11 |
| Total | 0 | 0 | 32 | 40 |

No additional whole-block replacement was justified: the apparent overlaps
leave distinct assertions, such as live-lot counts for both signs, explicit
two-digit cost rounding, callback/stage counts, or restart/worker isolation.
Each no-pin row names the missing record/scenario; each outside-core row
names its assertion and owning file/topic. The 13 first-pass replacements
remain; all 85 input rows still appear exactly once.

Fresh serial fast-lane times (seconds, debug off/on; installed cut29-lib,
package/helper setup outside the clock): accounting **4.36 / 4.62**, risk
**0.14 / 0.14**, strategy outputs **0.29 / 0.31**. All 18 fast blocks pass
in both modes. Accounting includes the existing durable and lookahead runs.

Reran all 59 original fault/debug/bound conditions on these three topic
files alone, including every fault attached to the 13 first-pass replacement
rows, after clean d0/b65536, d1/b65536, d0/b8 and d1/b1 runs (all 22 blocks
pass in each). Refreshed all three preview CSVs. Reach, detection and block
attribution match the previous preview exactly: 40 of 57 product conditions
credited (39 distinct product faults), 17 uncredited; all 16 owned missed
faults remain detected. The two controls remain separate from product credit.

Final validation passes: row/ID/file reconciliation, 72 unique reason texts,
replacement fault credits, preview comparison, clean/fast execution censuses,
the existing claims index, permitted file scope and UTF-8. No new claims were
added, so index regeneration was unnecessary.

No tests, claims, pin selections or product code changed in this pass.
No classification is undecided; the 40 named record gaps remain retained
work for LDG-3298, alongside the 32 blocks assigned to their outside-core
owners. All follow-up scratch, console logs, raw fault outputs and timing
censuses are under C:/Users/maxth/ledgr-wt/ws52-out/f/followup. No commit.
