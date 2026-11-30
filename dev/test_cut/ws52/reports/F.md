# Bundle F report, review round 1 fixes

Three topic files, 22 blocks: 20 fast and two review. Risk has four blocks;
strategy outputs has nine; accounting has nine, including the seven existing
accounting blocks. Fifteen F claims: 0850-0853, 0860-0868 and 0870-0871.
The duplicate 0854 block/claim is removed. No product or legacy test changed.

The two review blocks are exactly the shared lookahead checks (0574 and 0868),
each requiring a second durable run. The ordinary fold references and shared
invariant checks stay fast. LCL-0556's promise follows its accounting owner's
lookahead block into review, as the binding integrator decision requires.

Risk adds the availability-target and event-staging anchors. Its retention
witness now refuses at the recorded entry-relative capacity boundary instead
of checking private state fields. State selection now includes all 24 recorded
R5 field values plus broadcast, reordered, subset and unknown-field patches.
Risk value calls catch conditions so the step-order fault fails an assertion.
The sizing reference no longer declares sizing_rows_after_decisions: its generic
diagnostic-corrupt error receives no block-level assertion credit.

The accounting cash-overflow literal and full class chain are captured on the
installed pin, with a self-contained public-API case and checked digests.
Other negative messages already exist in pin records or contracts.md. No pin
record differs from the clean product. Frozen tables have one owner; costed_run
checkers belong to accounting and sizing_notice checkers to strategy outputs.

- test-fold-risk.R: 96 lines.
- test-fold-strategy-outputs.R: 193 lines.
- test-fold-accounting.R: 177 lines.

Fresh serial installed-build fast-profile timings, seconds (debug 0 / 1).
Package/helper setup is outside the clock. Standalone means a fresh R process
per file; shared means accounting, risk and strategy outputs in one process.

| File | Standalone 0 / 1 | Shared cache 0 / 1 |
| --- | ---: | ---: |
| test-fold-risk.R | 1.64 / 1.75 | 0.17 / 0.17 |
| test-fold-strategy-outputs.R | 2.10 / 2.08 | 1.53 / 1.50 |
| test-fold-accounting.R | 3.67 / 3.77 | 3.41 / 3.58 |

Risk and strategy outputs exceed the 1 s standalone aim because their fold
references now run in fast. This is disclosed for the maintainer's whole-layer
budget decision; no reference was moved out to meet the aim. Risk shares the
costed_run cache when accounting runs first.

Claims-index generation passes. All fast and review blocks pass debug 0 and 1.
Four clean fault-harness runs pass all 22 blocks: d0/b65536,
d1/b65536, d0/b8 and d1/b1, before the fault runs.

Fault preview reran all 59 registered conditions (57 product conditions and two controls).
41 product conditions are detected by a reached assertion or specific registered signal; 16 remain uncredited.
All 16 owned missed faults remain detected. state_broadcast_accepted is now
detected by fast LTB-0864, and sizing_intent_dropped by fast LTB-0866.
risk_steps_reversed now receives LTB-0850 assertion credit. Controls are not
product coverage; wildcard registry signals receive no generic-error credit.
Updated per-topic previews and mapping credits name only observed detection.
Raw outputs, censuses and timing scripts are only in ws52-out/f/fix1; the new
pin refusal record is only in pin-outcomes-7f65733f-refusals.

Retirement mapping: all 85 input rows, 11 replacements and 74 retains.
F1 and F2 now retain the old binding-negative-cap and combined-axis/Inf assertions.
F4 retains live callback, axis lifecycle and view identity gaps; its recorded
broadcast/reordered/value behavior is now covered. F9 belongs to fold-core
accounting replay. All retained rows and their exact remaining gaps follow.

- test-risk-config.R:19: not fold core: omitted risk_chain stores the canonical no-op hash and plan JSON on both the experiment and the committed run config; belongs with test-risk-config.R (execution identity).
- test-risk-config.R:37: not fold core: config_hash refuses missing risk identity, equates NULL with no-op risk, and changes for a different cost or risk chain; belongs with test-risk-config.R (config identity).
- test-risk-config.R:101: not fold core: config validation accepts current risk identity and refuses a mismatched hash or malformed plan JSON; belongs with test-risk-config.R (config validation).
- test-risk-config.R:145: no pin record: an unresolved cap reference refuses before any fold invocation in run and sweep setup, and wins over an invalid later step; need recorded run/sweep setup conditions and a zero-fold-entry witness, not the numerical R1 cap cases.
- test-risk-fold.R:114: no pin record: one batch cost resolution precedes both same-pulse P4 fill records and the two rows publish in one ordered block; need a resolver/P4/publication trace with one resolve, cumulative fill counts 2/2/2, and one two-row write.
- test-risk-fold.R:180: no pin record: each of three hold pulses enters P1/P2/P3/P4/P5/E in order and a companion buy returns the exact batch/fill/rejection field sets; need recorded stage-entry counts/order and planner group names, which the economic tables do not retain.
- test-risk-fold.R:241: no pin record: P5 commits cumulative fill counts 2/2/2, two same-pulse fills use one write and one terminal flush, and a final processed pulse publishes its fills; need a commit/write/flush trace and a two-pulse final-fill case.
- test-risk-fold.R:317: no pin record: a second-fill exception leaves P4 publication buffers unchanged before unwind, writes no durable ledger prefix, and cannot contaminate the next sweep candidate; need before/error buffer snapshots plus failed-run rows and failed/healthy candidate outcomes.
- test-risk-fold.R:443: no pin record: first- and second-terminal-batch handler faults leave no durable ledger prefix and fail memory candidates without final equity in dense and availability runs; need injected write_fill_events/record_accounting_fact failures at both batch positions, including a successful first call before the second-call fault.
- test-risk-fold.R:645: no pin record: with zero cash and BBB before AAA on the axis, a same-pulse BBB buy and AAA sale both execute, yielding cash delta 2 and positions BBB=1/AAA=0; need that opening-position rebalance scenario and its ordered events, absent from the costed reference.
- test-risk-fold.R:824: No recorded binding-negative max-weight cap: selected R1 negative exposure is below the cap and passes unchanged; the old -50 to -10 cap assertion remains necessary.
- test-risk-fold.R:907: no pin record: ledgr_run applies long-only risk to a requested -10 AAA target and commits zero ledger rows; need a public-run long-only negative-target record, since R1 long_only_clips tests the module without proving the run wires it in.
- test-risk-fold.R:934: no pin record: sweep caps 0.1 and 0.2 both complete, the higher cap increases final equity, and both rows preserve the parameterized risk hash/plan provenance; need the two-candidate parameterized-cap sweep record rather than a fixed-cap committed run.
- test-risk-fold.R:975: no pin record: a sweep records cap=2 as FAILED beside a DONE cap=0.1 candidate with the risk error/provenance, and stop_on_error propagates the risk condition; need that mixed-candidate sweep and stop-on-error condition record.
- test-risk-fold.R:1028: no pin record: missing strategy targets raise ledgr_invalid_strategy_result while a post-risk NaN raises ledgr_invalid_post_risk_targets with a ledgr_invalid_strategy_result parent; need a recorded post-risk quantity condition including its parent and literal message, which the R1 price/short refusals do not supply.
- test-risk-fold.R:1043: not fold core: compiling a parameterized plan binds cap=0.4 into one compiled step and refuses an absent missing_cap parameter; belongs with risk-plan compilation in test-risk-model.R/test-risk-config.R.
- test-risk-model.R:1: not fold core: risk constructors store none/long_only/max_weight fields and a parameter reference, and reject zero, over-one, missing, vector and character weights; belongs with test-risk-model.R (constructor arguments).
- test-risk-model.R:21: not fold core: risk-chain construction flattens nested/no-op steps, normalizes an empty chain, and rejects callbacks and unclassed lookalikes; belongs with test-risk-model.R (chain construction).
- test-risk-model.R:50: not fold core: risk hashes are 64-digit deterministic identities sensitive to weight and step order, and canonical JSON contains the specified schema/step fields; belongs with test-risk-model.R (risk identity).
- test-risk-model.R:77: not fold core: omitted, NULL, explicit-none and empty-chain risk serialize identically and NULL/none share a hash; belongs with test-risk-model.R (no-op identity normalization).
- test-risk-model.R:92: not fold core: risk-plan JSON reconstruction preserves bytes/hash and retains the max_weight parameter-reference kind/name; belongs with test-risk-model.R (serialization).
- test-risk-model.R:113: not fold core: the risk payload is an unclassed list without top-level functions and can be serialized; belongs with test-risk-model.R (transport value shape).
- test-risk-model.R:123: not fold core: print names the risk chain and both built-in steps, and str names ledgr_risk_chain; belongs with test-risk-model.R (print/str surface).
- test-derived-state.R:61: not fold core: derived-state rebuild replays two stored fills into position 1, fee-adjusted cash and marked equity, is idempotent, and leaves the ledger unchanged; belongs with test-derived-state.R (result reconstruction).
- test-derived-state.R:148: not fold core: rebuilding an empty ledger yields no positions and three bar-clock equity rows with unchanged initial cash and zero position value; belongs with test-derived-state.R (empty-ledger reconstruction).
- test-derived-state.R:188: not fold core: invalid typed fill effects refuse as ledgr_invalid_ledger_meta without deleting the previously stored 2000-01-01 equity row; belongs with test-derived-state.R (atomic result rebuild).
- test-strategy-contracts.R:139: No selected pin outcome covers combined missing B and extra C in one refusal, or plain named axis-ordered Inf targets; retain both old assertions, beyond the separate missing/extra and NaN records.
- test-strategy-intent-evidence.R:73: not fold core: durable intent rows survive reopen and explanation joins while adding/omitting reasons preserves fills, equity, metrics and config-derived identity; belongs with test-strategy-intent-evidence.R (intent persistence, explanation schema and identity neutrality); LTB-0866 pins only the emitted reason prefix.
- test-strategy-intent-evidence.R:192: not fold core: availability explanations join portfolio intent by decision timestamp, preserve missing reasons and scalar filtering without JSON parsing, and survive reopen; belongs with test-strategy-intent-evidence.R (availability explanation reader).
- test-strategy-intent-evidence.R:247: no pin record: malformed intent_reason values refuse with the domain class/message and an empty reason commits neither ledger rows nor strategy_intent diagnostics; need a recorded invalid-intent condition and a pre-commit zero-row witness, absent from the valid sizing-notice run.
- test-strategy-intent-evidence.R:300: no pin record: an interrupted attempt retains no intent rows, restart emits pulse_1 through pulse_8 once, and committed walk-forward emits three candidate_only rows; need interrupted/restarted and committed walk-forward intent records with timestamp uniqueness.
- test-strategy-schedule.R:57: no pin record: scheduled skips preserve the manual-hold ledger/equity and stale/frozen valuation evidence, including seven skip rows and the same run/sweep disclosures; need paired manual and week-start runs/sweeps with held BBB crossing stale and frozen marks, plus their reader outputs.
- test-strategy-schedule.R:587: not fold core: scheduling preserves inner strategy ID/params/source provenance and preflight, while changing dates or the schedule parameter name changes schedule identity; belongs with test-strategy-schedule.R (strategy wrapping and schedule hashes).
- test-strategy-schedule.R:634: no pin record: run and sweep each compile the same schedule once before folding, windowed masks agree, and no-decision flat setup fails; need compiler invocation/mask records across run, sweep and windows, retaining this block for its companion config/candidate identity and source-owner assertions.
- test-strategy-schedule.R:791: no pin record: skipped pulses still value/apply/commit and reconcile, invoke neither strategy/history nor planner work, emit only the skip decision, and allow zero decisions only with carried exposure; need stage/callback counts, skip diagnostics and flat-versus-opening/carried zero-decision records.
- test-strategy-schedule.R:940: not fold core: run readers/recovery/print disclose persisted schedules and counts, refuse tampered schedule evidence, distinguish unfinished/failed counts, and avoid schedule reads on unscheduled print; belongs with test-strategy-schedule.R (schedule persistence and reader validation).
- test-strategy-schedule.R:1208: no pin record: scheduling leaves dividend economics unchanged on skipped pulses and a fresh restart reproduces the reference ledger, equity and replayed lots; need paired scheduled/plain dividend records and interrupted/restarted schedule records including the resulting lot book.
- test-strategy-schedule.R:1329: no pin record: parameterized schedules preserve economics/provenance across one to three workers, save/open/promotion and walk-forward while transporting declarations without due masks; need worker-task, mixed-failure and walk-forward schedule records, retaining this block also for its tampered/old-schema and promotion-mismatch assertions.
- test-strategy-schedule.R:1753: no pin record: weekday Monday schedules agree between run and two-worker retained returns with two decisions/six skips, and month-day schedules retain day=4 in walk-forward provenance; need those calendar-schedule orchestration records, including save/open/promotion and recovered schedule identity.
- test-strategy-sizing-evidence.R:35: not fold core: rebalance/adjust helpers construct seven typed evidence columns with requested quantities 39.2/0.049/NA, rounded quantities 39/0/2, liquidation/rounded-zero/unavailable reasons and a binding guard reducing AAA from 8 to 2, and reject an unknown evidence reason; belongs with test-strategy-sizing-evidence.R (helper evidence construction); R4 validates supplied evidence rather than generating this helper matrix.
- test-strategy-sizing-evidence.R:134: no pin record: helper decisions retain exact sizing/intent rows while raw, empty and edited targets have distinct notices, stale evidence emits no per-instrument rows, and restart emits the raw notice once; need those edited-target/restart records and the block-specific summary, explanation, sweep-exclusion and promoted-coverage outputs (30/66), absent from the sizing-notice prefix.
- test-strategy-sizing-evidence.R:341: no pin record: an unavailable held BBB makes requested AAA sizing exceed post-guard sizing, with missing intent reasons and coverage computed from rounded/post-guard value; need the stale-held-asset binding-guard diagnostics and summary record, which valid R4 evidence and the unguarded sizing-notice run do not distinguish.
- test-strategy-sizing-evidence.R:403: no pin record: a binding risk cap and a next-open cash rejection leave sizing rows labelled sizing_rounded rather than sizing_unavailable while decision targets or insufficient_cash record the restriction; need both helper-sizing run records with their sizing and decision/execution rows.
- test-strategy-state-ws17.R:22: R5 now covers broadcast, reordered and invalid field values; retain the unrecorded axis lifecycle (shared IDs and defaults for new IDs), previously issued view identity/immutability, declaration/config identity and old-identity refusals.
- test-strategy-state-ws17.R:192: R5 now covers scalar broadcast and reordered/subset patches; retain the live callback sequence across raw replacement, helper patch and whole-state reset (counts 0/1/2/0 and regimes risk_on/risk_off/risk_off/risk_on), which isolated field/patch records do not assert.
- test-strategy-state-ws17.R:269: no pin record: interruption after counts 0/1/2 followed by restart starts at defaults and visits 0:4 without a persistent strategy_state table or restore helpers; need the interrupted and restarted callback count sequence, retaining the original storage/namespace assertions too.
- test-strategy-state-ws17.R:304: no pin record: when the decision axis shrinks from three IDs to two, declared visits retain values for shared IDs and default newly encountered IDs; need a membership-changing run with the per-callback universe and visits vectors, not a fixed-axis patch record.
- test-strategy-state-ws17.R:344: not fold core: ledgr_pulse_snapshot initializes declared portfolio/asset defaults in requested BBB/AAA order and refuses/removes state_prev; belongs with test-strategy-state-ws17.R (read-only pulse inspection).
- test-strategy-state-ws17.R:372: no pin record: two identical stateful candidates have equal final equity/trades in sequential and two-worker sweeps without state leaking between candidates; need candidate-isolated sequential/parallel sweep economics and retained trade records.
- test-strategy-state-ws17.R:423: no pin record: each of two committed walk-forward test runs resets count to zero and therefore produces an opening fill; need two-fold walk-forward records with a first-invocation-only buying strategy, since ordinary patch/reset module cases do not test run boundaries.
- test-strategy-state-ws17.R:467: no pin record: the state-view constructor and every live callback expose exactly c(ledgr_strategy_state_view, list); need both the direct class vector and observed ctx$state classes during a stateful run, which the R5 returned state values do not record.
- test-cost-model.R:1: not fold core: spread/fixed/notional/zero constructors store canonical type/stage/arguments and reject negative spread, missing fixed fee and infinite notional bps; belongs with test-cost-model.R (cost constructor validation).
- test-cost-model.R:28: not fold core: cost-chain construction preserves spread/fixed/notional stage order, rejects a price transform after a fee, and normalizes an empty chain; belongs with test-cost-model.R (chain ordering and construction).
- test-cost-model.R:51: not fold core: nested chains and zero-interleaved chains flatten to three steps and retain the flat chain hash; belongs with test-cost-model.R (canonical chain identity).
- test-cost-model.R:80: not fold core: cost hashes are deterministic 64-digit identities sensitive to spread bps and canonical plan JSON contains schema/type fields; belongs with test-cost-model.R (cost identity).
- test-cost-model.R:103: not fold core: ledgr_cost_describe returns one string naming both steps and describes the zero model as zero cost; belongs with test-cost-model.R (description output).
- test-cost-model.R:116: not fold core: ledgr_experiment accepts a classed next-open timing model and rejects an unclassed list with the same type_id; belongs with test-cost-model.R or timing-model constructor validation.
- test-cost-model.R:145: not fold core: experiment, committed config and sweep-provenance construction preserve the supplied cost model hash and canonical plan JSON; belongs with test-cost-model.R (cost identity propagation).
- test-cost-model.R:180: not fold core: experiment construction refuses omitted cost_model and R rejects the removed fill_model argument; belongs with test-cost-model.R (experiment arguments).
- test-cost-model.R:229: no pin record: an explicitly two-digit resolver rounds the spread-adjusted price but computes the notional fee from the unrounded price for BUY 3 at 100.123456789; need that price_round_digits=2 price/fee record, since the R2 chain and rounding-boundary cases record the default eight digits only.
- test-cost-model.R:247: no pin record: a promoted sweep candidate reproduces direct-run equity and preserves the cost hash/plan on the sweep and promoted config; need direct/candidate/promoted outputs for the same execution seed with spread=25 and fixed fee=1, including their cost identity fields.
- test-cost-model.R:277: not fold core: the public test-run helper refuses unspecified costs and experiment construction has no fill_model argument; belongs with test-cost-model.R (wrapper/experiment argument validation), since :180 does not call ledgr_test_run without costs.
- test-fifo-opening-positions.R:95: no pin record: restarting after selling 40 of 100 opening AAA units closes the remaining 60 and realizes 400+600 exactly once, with reconstructed basis and unrealized P&L drained; need partial-run/restart fill, equity and reconstructed-position records for that opening import.
- test-fifo-opening-positions.R:146: no pin record: after accumulating 50 units onto an opening 50 at basis 40, public FIFO liquidation realizes 1500 then 1000 and reconstructs total realized P&L 2500; need that opening-plus-accumulation public-run and reader record, rather than the isolated negative-basis opening stream.
- test-fifo-opening-positions.R:185: no pin record: public opening import keeps AAA 100 at basis 50 and BBB 200 at basis 30 isolated, realizing 1000 and 2000 and reconstructed total 3000; need a two-instrument opening liquidation run plus reconstructed totals for those distinct bases.
- test-fifo-opening-positions.R:216: no pin record: liquidating 100 opening units at 60 with basis 50 and fee 5 reports gross fill/average-trade P&L 1000 but net equity realized P&L 995 and zero unrealized P&L; need that fee-bearing opening-liquidation run with fill, detailed equity and metric outputs.
- test-fifo-opening-positions.R:245: no pin record: a public run starting long 100 refuses a target of -150 as ledgr_short_exposure_unsupported instead of opening a short lot; need the long-through-zero public-run refusal and literal message, since R1 short_refused_after_risk starts flat and cannot distinguish this boundary.
- test-fifo-torture.R:2: Fold-core accounting-replay scope (test-fold-accounting-replay.R): stored fills replay through the shared lot kernel, preserve nonzero fee reconciliation and independent realized P&L across SEQ_A, SEQ_B, BTC and ETH; isolated book comparisons do not carry the full stored-fill replay assertions.
- test-fill-model.R:249: no pin record: prepared next-bar OHLCV including volume 100000 maps to AAA correctly and the planner forwards matching side/quantity/price/fee/deltas/time to the fill boundary; need the projected next-bar packet and planner row for this availability run, with crossed-ID and each-field corruption witnesses.
- test-fill-model.R:420: not fold core: the one-row cost/planning helper forwards a fixed fee of 2.5 and rejects a negative fixed-fee constructor argument; belongs with test-fill-model.R/test-cost-model.R (helper and constructor validation), since :1 does not assert this negative finite fixed fee.
- test-fill-model.R:446: no pin record: a one-row planner with has_next=FALSE returns no fills, an empty integer economic_event_kinds vector and final_pulse_no_execution as its primary reason; need that complete final-bar planner outcome, since economic/diagnostic rows alone omit the closed-kind vector.
- test-fill-model.R:456: no pin record: nonfinite desired quantity/open and negative spread refuse at their input boundaries, while an absent prepared open yields execution_bar_missing as the planner primary reason; need the exact planner/input condition class/messages and the missing-open rejection record, not ordinary finite resolver outputs.
- test-lot-accounting.R:24: no pin record: fractional long and short lots opened as 0.1+0.2 and closed by 0.3 leave zero physical live lots and zero total basis; need live-lot counts for both signs after the drain, since LTB-0575 selects totals/applied rows and its dust_snaps input covers only the long drain.
- test-workstream8-exact-parity.R:364: not fold core: the availability result reader fetches marks once, bounds the historical query by cutoff, and reproduces priced/source/age against an inclusive-prefix oracle with a strict-cutoff negative control; belongs with test-availability-state.R/availability result reading.

Decisions: the maintainer owns the fast-layer budget and retirement of the
explicitly retained gaps. No product-versus-pin difference or semantic dispute
was found. No commit was made.
