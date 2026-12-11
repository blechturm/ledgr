# Reading pass of the fold core: Claude half

Product read at fb4b2113 (the closed Cut 40 head). Measurement only.

Files read: `R/fold-loop.R` lines 1-770, `R/fold-plan.R`, `R/pulse-context.R`,
`R/strategy-contracts.R`, `R/fold-carrier.R` lines 520-821, the per-pulse
parts of `R/strategy-provenance.R`, `R/strategy-state.R` and
`R/history-substrate.R`. Added during the pass, because the profiles put the
largest per-pulse cost there and neither brief listed it: the availability
provider's per-pulse path (`R/availability-provider-prepared.R` lines
113-345 and 456-598, `R/availability-provider.R` lines 9-13 and 238-266), the
valuation state (`R/availability-economics.R` lines 3-165) and
`ledgr_marks_pulse()` (`R/fold-marks.R` lines 103-121).

## Sizes

Profiles (Rprof, debug off, one sample is about 15.5 ms of wall time on this
host whatever interval is asked for):

- S: scheduled full-history run, 12.55 s, 7,213 pulses, about 340 decide
  (`WS14-cut40-removals/fine/long-cand40-5811b926`, 3 runs, 2,437 samples).
- U: unscheduled full-history run, 41.23 s, 7,213 pulses, all decide, 74,640
  fills (`WS14-reading-pass/run-long-unscheduled`, 1 run, 2,655 samples).
- W: scheduled full-history sweep of three candidates, 25.68 s
  (`WS14-reading-pass/sweep-long-scheduled`, 1,658 samples).

Where a profile cannot see an item, the size is the per-call time of the
expression at the measured sizes (run axis 1,166, decision axis 503, 10
holdings; `read_micro.R`, `read_micro.log`, unpinned, so an order of
magnitude) times its calls per run. "p" marks a profile figure, "m" a
per-call estimate. No item here is measured as an end-to-end saving.

## Items

| id | file:lines | function | what is computed and why the result does not need it | fires on | kind | net lines | size | group | doubt |
|---|---|---|---|---|---|---|---|---|---|
| A-01 | strategy-contracts.R:35-38 | `ledgr_validate_strategy_targets` | The helper accept path proves `names(u)` identical to the axis, then returns `u[universe]`, a lookup of 503 names by name, only to drop the other attributes. | deciding pulse | plain deletion (reset the attributes instead) | 0 | U 0.09 s m (function self 0.20 s p); S 4 ms m | plain removal | none found |
| A-02 | fold-loop.R:556-558, 710-711 | `p3_plan`, `p5_commit` | Recorded cash is compared with the plan's expected cash exactly, then with `all.equal()`. The two sums are taken in different orders, so the exact test fails on most pulses with fills and `all.equal()` runs twice per pulse, 14.5 us each, for a scalar relative test. | pulse with fills | plain (the scalar test written out) | +2 | U 0.40 s p (26 samples, 1.0%); S 10 ms m | plain removal | Rewrites how two contracted refusals are evaluated; needs a one-off comparison with `all.equal()` on finite, zero, NA and infinite operands. |
| A-03 | fold-loop.R:588-589 | `p4_apply` | On a scheduled skip `ledgr_marks_clean()` is computed over the run axis and then discarded: `differs` is empty by the next line and there is no fill. | scheduled skip | skip when not needed | 0 | S 10 to 30 ms (function total 0.03 s p) | plain removal | none found |
| A-04 | fold-loop.R:532 | `p3_plan` | On a scheduled skip the targets are the positions (the same vector), and P3 still computes `which(abs(tq - pos_start) > act_tol)` over the context. Contracts.md says P3 planning is skipped on a scheduled skip. | scheduled skip | skip when not needed | +1 | S 0.05 s p (9 samples, 0.4%) | plain removal | none found |
| A-05 | fold-loop.R:717-722 | `p5_commit` | On a scheduled skip the strategy gross and the position gross have the same operands and are computed twice. | scheduled skip | skip when not needed | +1 | S 17 ms m | plain removal | none found |
| A-06 | fold-loop.R:728-740 | `p5_commit` | Two `inherits()` calls on a NULL state update before the NULL test. | every pulse without a state update | plain (test NULL first) | 0 | S and U 7 ms m | plain removal | none |
| A-07 | fold-loop.R:398-400 | `p2_decide` | `decision_names`, `decision_axis_ok` and `n_decision` are built before the scheduled-skip return, which reads none of them. | scheduled skip | plain (move below the return) | 0 | under 10 ms | plain removal | none |
| A-08 | fold-loop.R:247-249 | `pulse_context` | Open, high, low and volume are copied out of the planes for every decision, though the context reads each field only when the strategy asks for it. | deciding pulse | skip when not needed | +3 | U 0.05 s m (0.1%) | plain removal | Not a clear saving; the lookup would carry the planes and a column instead of vectors. |
| A-09 | fold-loop.R:215, 251; pulse-context.R:476, 532, 592-604 | `pulse_context`, `ledgr_pulse_context_id_to_idx` | `id_to_idx` is written into every lookup and read nowhere in R/, tests/ or tools/. On a marked run it is rebuilt for every decision. | deciding pulse | plain deletion | -18 | U 7 ms m | plain removal | Old scripts under dev/ mention the name. |
| A-10 | fold-loop.R:245-246; pulse-context.R:23-24, 361, 367 | `pulse_context`, `ledgr_pulse_context_build` | `readable_feature_names` and `projection_idx` are stored in the lookup and never read from it. | deciding pulse | plain deletion | -4 | nil | plain removal | none found |
| A-11 | pulse-context.R:122-126, 479-480, 554-555; fold-loop.R:103-104, 220, 257-258 | `ledgr_pulse_context_cache_set` | Every first read of a context field increments `build_counts`; nothing reads the counts. `preparation_counts` is carried and never written or read. | each context field read | plain deletion | -12 | U about 0.1 s m (2.5 us per field read) | plain removal | Old scripts under dev/ mention the names. |
| A-12 | fold-loop.R:545; fold-plan.R:138 | `p3_plan`, `ledgr_plan_pulse` | The whole next-open column is copied, then the planner reads only the actionable rows. | pulse with actionable targets | plain | 0 | U 25 ms m | plain removal | none |
| A-13 | availability-provider-prepared.R:491, 262 | `prepared_facts`, `prepared_members_at` | Membership is resolved in key positions, turned into IDs (`key[known & member]`), and `prepared_facts()` turns the IDs back into key positions with `match()`, which hashes the whole key on each call, also for ten held IDs. | every pulse (decision view); again on a pulse with actionable targets (execution view) | plain (carry the positions) | +4 | S 0.12 s m (1.0%); U 0.25 s m (0.6%) | plain removal | Inside the provider's closures; the public `facts` entry keeps taking IDs. |
| A-14 | availability-provider-prepared.R:506 | `prepared_facts` | `ifelse()` with `pmax()` to fill lifetime fact IDs; an indexed fill gives the same vector. | as A-13 | plain | 0 | U 0.34 s p (22 samples, 0.8%); S about 0.05 s m | plain removal | none found |
| A-15 | availability-provider-prepared.R:529 | `decision_view` | `unique()` over members and held nonmembers, which are distinct and disjoint by construction. | every pulse | plain deletion | 0 | S 0.04 s p (0.3%); U 0.11 s p (0.26%) | plain removal | The key is distinct by construction (`ledgr_availability_stable_ids()`, line 356). A fixed universe without membership facts takes the configured IDs as they are; their distinctness rests on config validation, which I did not read. |
| A-16 | availability-provider-prepared.R:546 | `decision_view` | `axis %in% members` rehashes the axis although the axis is the members followed by the held nonmembers. | full decision view | plain | 0 | U 0.08 s m | plain removal | none found |
| A-17 | fold-marks.R:116 | `ledgr_marks_pulse` | `view$held[axis]` looks the view's own keys up by name to get the same vector in the same order. | full decision view | plain (`unname()`) | 0 | U 0.09 s m | plain removal | In the Codex half's file; cross-check. |
| A-18 | availability-economics.R:89-94 | valuation `advance` | A production check of ledgr's own axis (no NA, no empty ID, no duplicate, every ID prepared) on every pulse. The axis is the provider's own output. | every pulse | plain (debug only) | +1 | U 0.05 s m; S 7 ms m | plain removal | Refuses with `ledgr_invalid_fold_execution`. I found no contract text for it, but the maintainer should confirm it is an internal hand-off and not a contracted refusal. |
| A-19 | availability-economics.R:49-58, 86-88, 108, 152-162; fold-marks.R:103, 109, 116, 172 | valuation state | Four counters, `stats()` and the `count_lookups` argument. No reader in R/; one test compares `stats()` between two builds (test-fold-carrier.R:322). | every pulse | plain deletion | -20 | nil | plain removal | One test line goes with it. |
| A-20 | availability-provider-prepared.R:329-337 | cursor `seek` | Each seek scans every instrument to find that none advances. | every pulse, per cursor | skip when not needed (remember the next boundary time) | +3 | S 0.10 s p (0.8%); U 0.23 s p (0.57%) | plain removal | Adds one remembered number per cursor. |
| A-21 | availability-provider-prepared.R:489-490, 523-524, 560; fold-carrier.R:686; fold-loop.R:336-339 | `decision_view`, `prepared_facts`, `execution_view` | The fold holds the pulse time as a number, passes a classed time, and the provider converts it to POSIXct twice and back to a number twice per view. | every pulse | plain | +2 | S 0.07 s p (0.6%); U 0.17 s p (0.4%) | plain removal | `provider$facts` is also called from inspection code with classed times. |
| A-22 | availability-provider.R:255-263 | `ledgr_availability_restrictions` | The lifetime branch fills reasons through `ifelse()` and `paste()` when no instrument is inactive. | every view | skip when not needed | +1 | U about 0.05 s m | plain removal | none |
| A-23 | fold-plan.R:115, 191; fold-loop.R:550-553 | plan carrier | `economic_event_kinds` and the rejection group's `emit` are built in production and read only by debug checks (and one test). | pulse with actionable targets | plain deletion | about -3 | nil | sweep-architecture RFC | Both are declared fields of the plan carrier. |
| A-24 | availability-provider-prepared.R:509-512, 546-554; availability-economics.R:116-148; fold-carrier.R:576-613, 749-762 | provider view, valuation, `ledgr_carrier_provider_view`, `ledgr_carrier_p2_input` | The provider and the valuation state key every plane by ID; the carrier strips the names from 17 planes; the P2 input names 8 of them again for the context. | full decision view | second shape for the hand-off | not sized | U at most 0.6 s p (carrier view 0.47 s, P2 input 0.12 s; 1.4%) | sweep-architecture RFC | Setting names is cheap (0.5 us); the cost is in the lookups by name, listed as A-13, A-17, A-25. |
| A-25 | availability-economics.R:85; fold-carrier.R:627 | valuation `advance`, `ledgr_carrier_held_valuation` | The same IDs are translated to positions three times per pulse in three index spaces: provider key (A-13), run axis by name (`row_by_id[axis]`), run axis by `match(axis, ids)`. | every pulse | one index space handed from the provider | not sized | S 0.33 s p (65 samples, 2.7%); U 0.25 s p | sweep-architecture RFC | Changes what the provider hands P1. |
| A-26 | fold-loop.R:380, 408, 516, 569, 760-767 | `run_loop` and the stages | Each stage returns a fresh list per pulse (`v1`, `v2`, `v3`); the skip result carries a dummy strategy result. | every pulse | shape of the stage hand-off | not sized | a few us per pulse | sweep-architecture RFC | none |
| A-27 | sweep path | fold per candidate | In W the fold runs once per candidate, and P1 is 68% of the stages (10.4 s of 25.7 s). Membership, the context axis, lifetime facts and the valuation advance do not depend on the candidate and are recomputed for each. | every pulse, per candidate | shared per-pulse work across candidates | not sized | W: P1 10.4 s p for three candidates; the candidate-independent share was not separated | sweep-architecture RFC | The held set differs by candidate, so not all of P1 is shared. |
| A-28 | availability-provider-prepared.R:524-534; fold-carrier.R:625-652; fold-loop.R:363-366, 401 | `decision_view` (held only), `ledgr_carrier_held_valuation`, `p1_value`, `p2_decide` | A scheduled skip builds the complete ordered context (members, axis, run positions of 503 instruments) to value ten holdings. Contracts.md, Fold Core: "Every valuation-state view preserves the complete ordered context". The strategy state and the corporate-action context follow that axis on every pulse. | scheduled skip | needs the rule changed | not sized | S about 0.45 s p (members_at 0.16 s, held valuation 0.27 s, `unique` 0.04 s; 3.5%) | contract change | The state alignment and the facts context read the axis on skips; removing it is not only a text change. |

## Examined and found needed

- The named `positions_snapshot`, the named context vectors and the `flat` and
  `hold` closures: public context surface.
- `all(is.finite())` and the other target checks: contracted refusals.
- P5's reconciliation record and P4's `bind_boundary()` on a scheduled skip:
  contracts.md keeps both on a skip.
- P5's cash abort after P3's stop: a second contracted refusal, on the cash
  actually posted.
- `live$cur_stage` and `live$cur_ts` writes: read by the failure diagnostic
  (fold-loop.R:1106-1107).
- `last_fully_valued`, `last_executed`: written to the completion row.
- The valuation advance over every prepared instrument on every pulse:
  contracts.md requires it; the self time is 0.23 s in S.
- `exec_view()` on a complete-planes run: dense path, frozen.
- `list2env()` for the pulse lookup (19 us per decision in U): the lookup is
  an environment by design; A-09 to A-11 shrink it by five bindings.

## Not read

- `ledgr_strategy_state_apply_values()` and the risk plan: the profiled
  workload declares no state and no risk step.
- The schedule query closure, `rng.R`, the feature name resolver.
- Sweep and walk-forward code outside the fold.
- Publication (`loop_publish` and below) and the strategy helpers, the lot
  kernel, corporate-action posting and the mark rows: the Codex half.
