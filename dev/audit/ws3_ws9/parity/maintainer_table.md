# Parity against the pin outcomes: where every workload and every difference stands

Role: summary for the maintainer, WS3/WS9, 2026-12-29. Every figure is
taken from the committed records named in the last column; nothing is
called equal that was not compared, and nothing is judged acceptable here.
The current build is `40343f75` (integration with Cut 69); the recorded
outcomes are those of the pin `7f65733f`. The comparison must be repeated
on the joint Cut 64 candidate.

## 1. The 235 recorded workloads

| Workloads | State | Record |
| ---: | --- | --- |
| 5 | Crossover workloads, compared through public functions: no value differs | [README.md](README.md), section 6 |
| 155 | Ported and compared through public functions. 2 show no difference; 153 show at least one, in the 118 kinds of section 2 | `pin_port_all_40343f75*.csv` |
| 63 | **Not ported.** They drive engine internals (the fold probe, the fold seat, single internals). The probe helper is gone and the fold body has moved | [pin_port_map.md](pin_port_map.md) |
| 10 | **Not ported.** Their recorded strategies keep a mutable environment across pulses, which strategy admission refuses | `pin_port_all_adapters.R` |
| 2 | **Not portable.** The control they test was retired at the switch | [pin_port_map.md](pin_port_map.md) |

Inside the 155, **not comparable**:

| What | Why | Record |
| --- | --- | --- |
| The successful second attempt of `s5_restart_opening` and `s5_restart_plain` | The port moves the option the strategy reads into `params`; the restart then refuses with `ledgr_run_hash_mismatch`, so the recorded success after restart is not reproduced. The first, failed attempt matches. This is the port's repair, not yet shown to be the product | [pin_port_attribution.md](pin_port_attribution.md), refusal table |
| Raw tables of 24 more workloads whose runs end failed or incomplete | The recorded execution condition, class and message match in every compared path (one message changed, below). The public readers refuse such runs, so the tables the pin dumped beneath them are not read | same |
| Stored tables with no public reader (completion, coverage, summary, telemetry, provenance, probe tables) | Listed, not compared | `pin_port_all_40343f75_not_compared.csv` |

## 2. The 118 kinds of difference

| Kinds | Class | What supports it | Record |
| ---: | --- | --- | --- |
| 27 | Effect of the port itself | The public equity and reader projections (26) and the restart parameter repair (1): the port reads less, or differently, than the pin dumped | [pin_port_attribution.md](pin_port_attribution.md) |
| 41 | Owned by a cut | Cut 44 exact prices (6: every price column equal once the current value is rounded to eight decimals); Cut 55 (23); Cut 57 (5); Cut 54 (3, one jointly with the port's parameter repair); Cut 58 (3); Cuts 28, 53 and 55 feature identity (1). Most are checked on values or structure. Six of these 68 kinds name a documented rule by reading only, without a complete field reconciliation; the attribution file lists them | same |
| 10 | Attributed with evidence | Reproduced row by row from a stated rule and its owner. Among them: the sizing chain (324 of 324 values by literal equality), the Cut 54 candidate-seed rule (all 15 discrete differences), the Cut 57 message, native diagnostic detail | [pin_port_reconciliation.md](pin_port_reconciliation.md), [pin_port_attention.md](pin_port_attention.md) |
| 36 | Attributed by bound | Each row lies inside a bound derived from Cut 44's price rule (recorded price = current price rounded to eight decimals, checked at both ends) carried through the arithmetic with four ULPs per operation. All 3,601 numeric sweep cells now have a bound and lie inside it; no row rests on its size alone | [pin_capture_priority.md](pin_capture_priority.md) |
| 4 | **Unexplained** | K79 to K82: structural sweep-record kinds. Their four added fields have owners (Cut 55 / LDG-3409, Cut 54 / LDG-3398 twice, Cut 52 / LDG-3377), but the changed identity values inside them are not all regenerated | same, and section 3 |

Discrete outcomes, compared separately from the numbers: 46,458 keyed
comparisons in the first pass (15 differences, all the Cut 54 seed rule),
2,362 on the pin rerun and 9,058 on the priority rerun, both with no
difference. They cover fill instrument, side and time, the instruments
decided and held at each pulse, whole-unit quantities, diagnostic stages,
outcomes and reasons, signs and risk binding, completion status and stops.
47 candidate table orders are unchanged. The affected sweeps author no
ranking, selection or promotion, so none was compared.

## 3. Changed identity values (inside the 4 unexplained kinds)

21 identity fields change between the pin and the current build.

| Fields | State |
| ---: | --- |
| 11 | Regenerated under the pin's rule and under the current rule, every occurrence matching: `cost_model_hash`, `feature_engine_version`, `identity_rule_version`, `metric_context_hash`, `resolved_schedule_hash`, `risk_chain_hash`, `schedule_hash`, `strategy_schedule_hash`, `alias_map_hash`, `candidate_label`, `feature_ids` |
| 1 | `params`: the original grids reproduce all 47 pin records and 41 of 47 current ones. The six others differ because the port adds its own captures to the parameters: a changed input from the port, not a rule |
| 9 | Replayed for the feature workloads only (each replayed occurrence matches under both rules); the other occurrences lack their original strategy, parameter, snapshot or policy inputs and stay unresolved: `candidate_features`, `execution_assumptions`, `feature_fingerprints`, `feature_set_hash`, `feature_union`, `feature_union_hash`, `snapshot_hash`, `strategy_hash`, `strategy_preflight` |

## 4. How the pin was used

The installed pin build reran ten recorded workloads without any change
to the pin. All 118 recorded tables of those reruns equal the recorded
ones by digest (56 and 62), which is the condition for using their
traces. The feature recipes were taken from this repository at `e3751521`;
no later product code was loaded into the pin.

## 5. What is still owed

1. The 4 unexplained kinds: replay the remaining identity inputs, or a
   disposition.
2. The two restart recipes: a port that does not change the run's
   identity, or a statement that restart after a changed option is refused
   by design.
3. The 75 workloads that are not ported: whether a release parity port
   owes the 63 engine-internal ones is a scope question; the 10 refused at
   admission have no public equivalent.
4. The whole comparison again on the joint Cut 64 candidate.
