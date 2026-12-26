# Native result fields · Inspection and reporting, seed v2

Companion to [seed v2](rfc_inspection_reporting_api_v0_2_3_seed_v2.md#2-native-results).
Stage 5 proposal · Codex · 2026-12-22. This register is part of the proposal.
[Native Sections 3.6–3.8](rfc_native_representation_v0_2_3_synthesis.md#36-experiment-records-and-results)
bind the evidence and delivery boundaries. The names below resolve the public
handoff for review. They do not specify physical tables or authorize a cut.

**Revision 2 · 2026-12-22 · Claude Fable 5.2.** [Synthesis Section 3.3](rfc_inspection_reporting_api_v0_2_3_synthesis.md#33-native-result-fields)
takes this register as the public name map with five rulings, which govern
where they differ. That section still awaits maintainer acceptance. The
[Stage 8 review](rfc_inspection_reporting_api_v0_2_3_final_review.md) returned
REVISE, and the maintainer accepted its framing and all five findings on
2026-12-22. Codex drafted the brief for this revision. It applies F3 in place.
[Native Section 3.5](rfc_native_representation_v0_2_3_synthesis.md#35-draws-duplicates-and-replay--q4)
binds distinct candidate and pulse seed markers on both scopes in native cut 1,
promotion evidence included. The earlier text kept today's overloaded
`seed_contract`. Sections 1 and 5 changed, with the source sweep row in
Section 2 and the session row in Section 3. F5 confirmed the Section 6
completion block at 20 fields with both presence flags, and no field is
dropped. Every other row stands. The corrections await focused verification
and maintainer acceptance. Nothing here has run. Shipped names are unchanged
until the receiving cut lands.

**Accepted amendment, 2026-12-22.** [D3](rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md#d3-separate-reconciliation)
amends Sections 2 and 6 after Stage 9. The source column follows the
existing synthesis ruling. The change concerns the public projection,
with no additional stored fact. The field census remains historical.

## 1. How to read the map

The first column enumerates all **45** physical text fields from the
[executed catalogue](../../../dev/audit/ws11a/json/evidence.txt#L93-L139).
One field can reach several objects. Sections 5–7 map the additional paths
from the [nested inventory](../../../dev/spikes/inspection_reporting/fields_observed.txt),
including attributes, text inside text and records that have no public text today.
The original [audit](../../../dev/audit/ws11a/json/README.md#3--field-register)
explains current consumers. Examples use `s` for a verified snapshot, `bt` for a
committed run, `sw` for a live or reopened sweep and `wf` for a walk-forward result.

- A record is a named data-only R list. A record in a table is a list-column.
  A sequence is ordered. Identifiers and hashes are character, counts and
  versions retain their contracted types, flags are logical and instants POSIXct
  UTC. Keep unmentioned names, types, units, row order and associations.
- Required means validate on the consuming route and retain its classed refusal.
  Optional records use `NULL`, including inside list-columns, absent scalars use
  typed `NA`. Empty collections retain their typed length-zero shape. An explicit
  empty parameter record is `list()`. Preserve names and NULL elements inside
  admitted values. Never convert corruption to a plausible empty answer.
- Inventory can flag invalid evidence where contracted. Opening and extraction
  keep stricter checks. Preserve independent reads. Do not fetch a parent to
  manufacture a missing child. An internal input gets no new public field unless
  named here. Never infer historical settings from current global defaults.
- Use the existing [public parameter rule D15](rfc_native_representation_v0_2_3_maintainer_decisions.md#L102-L105)
  at the **first** repair. Move parameter-bearing subrecords then even when
  their outer record moves later. [The same repair](rfc_native_representation_v0_2_3_synthesis.md#38-release-boundaries--q5)
  moves the promotion audit's walk-forward selection source, source fold and
  selected train and test values, including missing scores. It also replaces
  the overloaded seed marker with the two markers of [Section 5](#5-nested-records-and-collisions)
  on both scopes, promotion evidence included. Other experiment evidence moves
  at the second boundary, snapshot results at the third.

## 2. Runs, promotion and diagnostics · 11

`info <- ledgr_run_info(s, id)`, `runs <- ledgr_run_list(s)`,
`p <- ledgr_promotion_context(bt)`. See the [run fields](../../../R/run-store.R#L111-L123),
[listing](../../../R/run-store.R#L891-L929), [audit](../../../R/promotion-context.R#L421-L444)
and [strategy extraction](../../../R/strategy-extract.R#L197-L215).

| Stored field | Native name, owner and shape | Missing state and use |
| --- | --- | --- |
| `runs.config_json` | `info$config`, location-free execution record. Same research fields on `bt$config`, Section 5. | Required for an executable run. Preserve existing discovery flags and refusal on invalid detail. No config on `runs`. Inspect `info$config$cost_model$cost_plan`. |
| `runs.metric_context_json` | Verified metric record behind `ledgr_metric_context(bt)` and computed metrics. Preserve context version and hash. | No raw column on run inventory or extra run-info payload. Preserve existing validation and explicit overrides. |
| `run_provenance.strategy_identity_json` | Verified source evidence through `ledgr_run_strategy(s, id)`. `strategy_identity` is the digest here, `strategy_components` and `strategy_record` are named records. | Keep `hash_verified`, tier, method, source text and warnings. Unavailable source stays unavailable. Invalid required binding refuses. |
| `run_provenance.strategy_params_json` | `info$params`, record beside `strategy_params_hash`. Document that the hash identifies `params`. Already-native `ledgr_run_strategy(s, id)$strategy_params` stays. | Empty admitted root is `list()`. No record on `runs`. Verify against config before use. |
| `run_provenance.schedule_json` | Reuse `info$strategy_schedule` and extraction's `strategy_schedule`. `runs$strategy_schedule` is a list-column of declarations. | `NULL` if unscheduled. Inventory reports damaged evidence with `schedule_evidence_invalid` and no usable declaration. Detail refuses mismatch. Preserve hash and counts. |
| `run_provenance.dependency_versions_json` | `info$dependency_versions` and extracted strategy's `dependency_versions`, named list of character scalars including R. | Unavailable package version is `NA_character_`. No inventory expansion or inference that a registered package ran. |
| `run_promotion_context.selected_candidate_json` | `p$selected_candidate`, one record using Section 5. | Required within a present audit. A missing selected metric stays a missing double. |
| `run_promotion_context.source_sweep_json` | `p$source_sweep`, record of scope, source IDs, ranges, both seed markers of Section 5, settings, metric context and identity comparison. | Preserve optional fields individually. Both markers are required from native cut 1. An unsaved source ID may have no reopenable artifact. |
| `run_promotion_context.candidate_summary_json` | `p$candidate_summary`, ordered list of compact records in the original selection view. | Required within the audit. Preserve subset, ordering and recorded alternatives, even without the parent. Never substitute the whole grid. |
| `run_diagnostics.feature_identity_json` | `feature_identity` on diagnostics and explanations. Only explanations also expose `feature_identity_source`. | Distinguish recorded, absent and configured fallback. Fallback only on explanations. |
| `run_diagnostics.detail_json` | D3 projects cash and exposure into `reconciliation`, keyed to the trace. Keep residual `detail` on diagnostics under Section 6. | Preserve explicit empty, inapplicable and missing details and refuse malformed required evidence. |

The same `p` shape applies to `info$promotion_context` and
`ledgr_run_promotion_context(exp, id)`. No stored audit gives `NULL`.
A note can be absent on a valid audit. Keep the warning on a genuine write
failure, exact-repeat equality, conflict refusal and no backfill. Missing audit
alone cannot establish whether a run was direct.

## 3. Sweeps and walk-forward · 18

`@` below denotes `attr(x, name, exact = TRUE)`, never an S4 slot.
See [parent and row writers](../../../R/sweep-persistence-schema.R#L74-L164),
[restoration](../../../R/sweep-persistence.R#L526-L625), [live attributes](../../../R/sweep.R#L377-L419)
and [score schema](../../../R/db-schema-current.R#L182-L229).

| Stored field | Native name, owner and shape | Missing state and use |
| --- | --- | --- |
| `sweeps.retention_json` | `sw@sweep_retention` policy record and `ledgr_sweep_info(sw)$retention`. Keep `retention_returns` and `retention_trades` character projections on list and info. | A disabled policy differs from a retained empty result. Missing required policy refuses. |
| `sweeps.metric_context_json` | `sw@metric_context` and `ledgr_metric_context(sw)`, verified scoring settings with version and hash. | Required for a saved sweep. Preserve absence of context on unprovenanced input. |
| `sweeps.cost_plan_json` | `sw@cost_plan` and `ledgr_sweep_info(sw)$cost_plan`, cost record. | Required where bound. A zero-cost model is a real plan. |
| `sweeps.risk_plan_json` | `sw@risk_plan` and `ledgr_sweep_info(sw)$risk_plan`, risk record. | Required where bound. No-risk is a plan with zero steps. |
| `sweeps.strategy_identity_json` | Keep `sw@strategy_identity` as the existing version, digest and components record. Add `sw@strategy_record` for the readable record and `sw@reproducibility_level` for tier. Preserve `strategy_source` and `strategy_source_capture_method` attributes. | Validate the complete parent evidence. Source stays on the parent. Use `ledgr_sweep_strategy(s, id)` for inert inspection. No copied source record on detached selections. |
| `sweeps.execution_assumptions_json` | `sw@execution_assumptions`, named record including promotion identities, declared schedule and hash where present. | Preserve omitted optional policy and schedule. Invalid required agreements refuse. |
| `sweeps.candidate_features_json` | `sw@candidate_features`, ordered tibble of labels, status, errors, inputs, feature IDs, fingerprints, aliases and hashes. | Preserve failed rows and their errors. Missing mapping differs from a resolved empty set. |
| `sweeps.grid_json` | Internal copy. Keep `sw$candidate_id`, `candidate_row`, `params`, `feature_params` and `execution_seed` on the original rows. `ledgr_sweep_info(sw)$grid` stays a summary. | Missing seed is typed NA. Prove ordering and failure parity before dropping the copy. No new grid column. |
| `sweep_candidates.completion_json` | Typed columns on `sw` and retained candidate rows, Section 6. | One nullable record per evaluation. Failed rows can have no evidence. |
| `sweep_candidates.metrics_json` | Existing double columns `total_return`, `annualized_return`, `volatility`, `sharpe_ratio`, `max_drawdown`, `win_rate`, `avg_trade`, `time_in_market` and integer `n_trades`. | Retain separate `final_equity`. Preserve undefined, withheld, failure and nonfinite semantics. Remove the copy only after parity. |
| `sweep_candidates.params_json` | `sw$params`, list-column of strategy records. `ledgr_candidate(sw)$params` is a record. | Empty is `list()`. Preserve nested shapes, types and order. |
| `sweep_candidates.feature_params_json` | `sw$feature_params`, list-column of feature records. Candidate `feature_params` is a record. | Empty is `list()`. Keep both records together under selection, fallback and reuse. |
| `sweep_candidates.warnings_json` | `sw$warnings`, list-column of ordered warning sequences. Saved elements retain `class` and `message` text. Live conditions retain their richer evidence. | No warnings gives an empty sequence. Do not fabricate live conditions on reopen. |
| `sweep_candidates.feature_fingerprints_json` | `sw$feature_fingerprints`, list-column of character vectors, also on the extracted candidate and reproduction key. | Preserve names and order. Use `character(0)` for known empty, `NULL` if unavailable. The observed empty saved list changes type. |
| `sweep_candidates.provenance_json` | `sw$provenance`, list-column of records. Same record at `candidate$provenance` and inside the audit. | Require authentic recorded lineage for dependent operations. Preserve a plain input's missing parent metadata. |
| `sweep_candidates.risk_plan_json` | Independent row binding. Validate against parent and `sw$provenance[[i]]$risk_plan`. Preserve `risk_chain_hash`. | No extra top-level plan column. Disagreement or missing required plan refuses before use. |
| `walk_forward_sessions.meta_json` | Reuse `wf$status`, `wf$cold_start_distorted`, `wf$no_selection`. Expose `selection_metric` as character on result and discovery. Keep versions, both seed markers of Section 5 and strategy hash bound internally and in existing provenance. | Preserve absent optional metric as NA. Damaged required metadata flags discovery and refuses strict open. |
| `walk_forward_scores.completion_json` | Section 6 columns on `wf$scores` and `ledgr_walk_forward_scores(s, id)`. Join by session, fold, role and candidate within role. | One nullable evaluation shared across metrics. No linked run required for training. Never coalesce train and test. |

## 4. Snapshot, facts and quarantine · 16

Use the [boundaries of the sealed manifest](../../../R/snapshot-hash-sql.R#L6-L31),
[history and resolution](../../../R/availability-inspection.R#L42-L141) and
[quarantine](../../../R/snapshot-quarantine.R#L36-L55). `family` denotes a
fact-family object, including one in `facts$families`. Only membership and sessions
currently have the two general fact readers. This mapping adds no family reader.

| Stored field | Native name, owner and shape | Missing state and use |
| --- | --- | --- |
| `snapshots.meta_json` | `metadata` record list-column on snapshot info and list. Keep the handle's native metadata. | A valid empty envelope gives `list()`. Preserve creation, seal and failure state. Never treat missing verification as success. |
| `snapshot_instruments.meta_json` | Sealed instrument metadata, internal to existing reads. Use typed instrument fields or verbatim `source_text` at admission. | Optional. Preserve source evidence where promised. No invented instrument field on snapshot info. |
| `snapshot_fact_families.metadata_json` | `metadata` record per family and scope, also on experiment `availability$headers`. Keep selected knowledge and clock settings in inspection metadata. | Required family settings validate. Omitted family differs from a declared empty family. |
| `snapshot_membership_sets.civil_time_json` | `family$headers$civil_time`, clock evidence by set, Section 7. | No civil label gives zero clock rows. Preserve headers for empty sets. |
| `snapshot_membership_sets.provenance_json` | Header source fields on `family$headers` and set-header evidence in membership reads. | Optional source text can be NA. Keep set ID and completeness independent of members. |
| `snapshot_membership.civil_time_json` | `family$rows$civil_time` by membership assertion. | Empty clock table for instant-only input. Preserve open-ended intervals. |
| `snapshot_membership.provenance_json` | Membership row source fields and assertion rows in `evidence`. | Preserve source, knowledge and link to header where present. No fabricated row for an empty set. |
| `snapshot_trading_status.civil_time_json` | `family$rows$civil_time` on status assertions. | No label gives zero clock rows. Preserve effective versus knowledge time. |
| `snapshot_trading_status.provenance_json` | Status row source fields with existing revision and supersession IDs. | Optional revision and source fields remain NA. Missing observation implies no new assertion. |
| `snapshot_lifetime.civil_time_json` | `family$rows$civil_time` on lifetime assertions. | No label gives zero clock rows. Keep effective bounds distinct. |
| `snapshot_lifetime.provenance_json` | Lifetime row source fields beside assertion and terminal event. | Optional source text remains NA. No inferred terminal event. |
| `snapshot_equity_corporate_actions.civil_time_json` | `family$rows$civil_time` by event clock. | Preserve absent payment and distinguish entitlement, knowledge, effective and payment times. |
| `snapshot_equity_corporate_actions.provenance_json` | Action row source fields beside tier, upstream build, bar vintage and validation flags. | Keep unknown inputs and refusal reason. Never infer a posting from a supplied event. |
| `snapshot_sessions.provenance_json` | Session row source fields, also on history and resolution `evidence`. | Keep venue, session date and bounds even with no source text. Preserve closed sessions. |
| `snapshot_observation_quarantine.original_row_json` | `ledgr_snapshot_quarantine(s)$original_row`, list-column of submitted named fields. | Required evidence. Preserve invalid values and original types without casting them to valid bars. Keep supplied ID, supplied time and disposition separate. |
| `snapshot_observation_quarantine.provenance_json` | Quarantine source fields by `quarantine_id`. | Missing optional source text stays NA. Preserve counted exclusions versus derived off-session rows, order and hash participation. |

## 5. Nested records and collisions

Apply these substitutions only on the indicated ledgr-owned records, including
their copies in subsets, opened objects and wrappers. Keep user strings and user
field names intact, even if they look like code, JSON or end in `_json`.

| Current path or family | Replacement and absence rule |
| --- | --- |
| [Config](../../../R/backtest-config.R#L230-L305) `strategy_params_json` and `strategy_params` | A single `config$params` record with `strategy_params_hash`. Keep separate strategy descriptor settings at `config$strategy$params`. Do not treat those settings as the call's effective inputs. |
| `config$feature_params_json` and existing `feature_params` | One `config$feature_params` record with `feature_params_hash`. Preserve `features$defs` including constructed indicator `params`, captures where admitted, output, readiness, fingerprints and feature-set identity. Disabled has empty definitions. |
| Runtime config paths | Keep locator information on the live handle or detail outside the research record. Exclude `db_path` and `data$snapshot_db_path` from the common config projection. Keep [documented hash paths](../../../vignettes/risk-and-cost.qmd#L339-L345) and [feature-set access](../../../man/ledgr_identity_fields.Rd#L109-L114). A caller supplies the store. A recorded path never selects one. |
| `cost_plan_json` on experiment, `config$cost_model`, parent attributes, sweep info, provenance and reproduction key `cost` | `cost_plan` at the same owner. [Cost record](../../../R/cost-model.R#L270-L286) with `cost_schema_version`, `type_id`, `version`, named `args` and ordered `steps` of type, version, stage and arguments. Preserve units by model and stage, hash and zero steps. No closures. |
| `risk_plan_json` on experiment, `config$risk_chain`, parent attributes, info, provenance, `sweep_meta`, audit rows, `source_sweep` and key `risk` | `risk_plan` at that owner. [Risk record](../../../R/risk-model.R#L203-L227) with `risk_schema_version`, `type_id` and ordered steps of `type_id`, `schema_version` and named `args`. Keep references distinct from resolved values. Preserve hash. Absent optional parent data stays NULL. |
| `alias_map_json` on config, candidate-feature tables and [provenance](../../../R/sweep.R#L2174-L2191) | Reuse `alias_map`, named character alias → concrete ID. Add `alias_identity_map`, named character alias → identity. Preserve [hash, version and order](../../../R/feature-alias-map.R#L93-L140) as `alias_map_hash`, `alias_map_version` and any recorded `alias_map_order`. Require matching keys. Respect author order where recorded. No map gives NULL maps and typed missing hash/version. Never reconstruct author order from sorted keys. |
| `candidate_features` on [precompute](../../../R/precompute-features.R#L582-L598), live and saved sweeps | Maintain `params` and `feature_params` list-columns, character vectors in `feature_ids` and `feature_fingerprints`, and both maps above. Empty, failed and unavailable remain distinct. Retain the original label and mapping order. |
| [Parent identity](../../../R/strategy-identity.R#L66-L86) in `strategy_identity_json` | Split outer `identity`, `record`, `capture_method` and `tier` as in Section 3. Preserve version, digest and all nine components. `strategy_record` keeps binding rule, kind, mapping rule, three signal quantities, providers, requirements and text hash. Retain named NULLs for unused settings. Verified extraction keeps its [existing digest and component fields](../../../R/strategy-extract.R#L246-L259). |
| `candidate$row`, `selection_view`, `sweep_meta`, review `ranked`, `top` and `issues`, filtered and walk-forward extractions | Apply the same column and attribute rules to each retained subset. Keep selected-row versus parent scope. Respect [compact extraction](../../../R/sweep.R#L510-L518) by stripping readable parent evidence, including the new parent record, wherever source was stripped. No forced hydration of absent sweep data. |
| [Selected and alternative audit rows](../../../R/promotion-context.R#L242-L268) `params_json`, `feature_params_json`, `provenance_json`, `risk_plan_json` | `params`, `feature_params`, `provenance` and `risk_plan` records within each element. Preserve IDs, original ordinals, status, metrics, execution seed, warning count/classes and errors as recorded. Keep the ordered list shape. Never invent warning messages from classes. |
| `provenance`, including the same record inside promotion | Apply nested aliases and plans above, retain snapshot, strategy and feature bindings, version, hashes, master seed, scope, both seed markers named below, schedule, quantity policy and [walk-forward selection](../../../R/walk-forward-inspection.R#L242-L265) when present. The two seed markers are required from native cut 1. Other optional fields remain absent. Keep source and executed identities separate. |
| [Walk-forward scheduling](../../../R/walk-forward.R#L530-L559) `strategy_schedule_json`, `resolved_schedule_json` | Internal intermediates. Reuse `strategy_schedule` declaration and `resolved_schedule` where recorded. Both carry character `type_id`, `version` and named `args`. Preserve references in declarations and concrete values in resolutions. Retain the corresponding hashes. Neither becomes a score column. Omission stays unscheduled. |
| [Objective](../../../R/business-objective.R#L41-L51) `plan_json` and [filter](../../../R/sweep-filter.R#L93-L111) `metadata$objective$plan_json` | Use `plan` at each owner, a validated data record with schema version, composition and ordered criterion payloads. Keep objective hash and live criteria. Preserve typed thresholds, directions, parameter names and source bindings. Missing required plan refuses. |

Keep [source sweep](../../../R/promotion-context.R#L180-L225) `scoring_range` with
`start` and `end`, ordered `universe`, `master_seed`, both seed markers,
`evaluation_scope`, `strategy_name`, `strategy_source_capture_method`,
`metric_context` and `identity_check`. Preserve the recorded IDs, hashes,
versions, risk plan and both schedule records when present. Optional fields
must remain distinguishable from recorded empty values. Keep existing schedule
and strategy classes on routes that already return them.

Seed markers follow [native Section 3.5](rfc_native_representation_v0_2_3_synthesis.md#35-draws-duplicates-and-replay--q4)
and its [version map](rfc_native_representation_v0_2_3_synthesis.md#8-contracts-and-versions-to-amend)
from native cut 1. Both scopes carry two markers under distinct names,
`candidate_seed_contract` for the candidate seed rule and `pulse_seed_contract`
for the pulse rule. Neither name is new. A walk-forward session and its result
[record this pair today](../../../R/walk-forward.R#L1109-L1110). Both markers
are required on sweep parents, candidate `provenance`, the reproduction key's
`seed` record, sessions and `p$source_sweep`, for sweep and walk-forward
candidates alike. The overloaded `seed_contract` retires in that cut and is
never kept beside them. [Today](../../../R/rng.R#L106-L141) it names the pulse
rule on a sweep and the derivation on a walk-forward candidate. The
[promotion writer](../../../R/promotion-context.R#L195-L218) and the
[reproduction key](../../../R/sweep.R#L680-L695) add `pulse_seed_contract` for
walk-forward only. Never infer one marker from the other or from scope. A
missing or stale marker refuses as it does now. Marker values follow the
native rule constants. These markers do not wait for the cut 2 record changes.

Single-record examples include `info$params`, `info$config$feature_params`,
`ledgr_candidate_reproduction_key(pick)$cost$cost_plan` and
`p$selected_candidate$provenance$walk_forward$selection_source_fold_seq`.
For a walk-forward selection, keep `session_id`, `fold_id`, `fold_seq`,
`train_candidate_key`, `test_run_id`, `selection_metric`, `selection_rationale`,
`selection_source` and integer `selection_source_fold_seq` where supplied.
Preserve `selected_train_metric_value` and `selected_test_metric_value` as
doubles, including `NA_real_`. Label the source training range and promotion
scope separately where recorded. Other candidates need no walk-forward record.

## 6. Completion, diagnostics and explanations

### Completion

Replace each exposed `completion_json` in place with the following block, in
table order below, removing duplicate projections. Apply also to saved, subset,
review and extracted rows where that evidence travels. The overview keeps its
existing focused completion value. Do not copy heavy records per metric or attach
an extra `completion` list-column. Use the same scalar vocabulary across reads.

| Current evidence | Proposed public fields in order | R type and rule |
| --- | --- | --- |
| Record present | `completion_evidence_available` | Logical. FALSE only for lawful absence. |
| `intended_terminal_status` | `completion_status` | Character. Keep evaluation `status` separate. |
| `intended_start_utc`, `intended_end_utc` | `requested_start_utc`, `requested_end_utc` | UTC instants for the requested interval. |
| Achieved interval | `achieved_start_utc`, `achieved_end_utc` | UTC instants. Preserve missing endpoints. |
| Stop | `stop_reason` | Character, NA without a stop. |
| Valuation and execution endpoints | `last_fully_valued_ts_utc`, `last_executed_ts_utc` | UTC instants. The last execution can fall outside the scoring interval. |
| Performance scope | `complete_performance` | Logical. No assumption from a missing record. |
| Stopped IDs | `affected_instrument_ids` | Ordered character vector per evaluation. Known none gives `character(0)`. Unavailable evidence gives `NA_character_` in the list-column. |
| Affected exposure | `affected_exposure`, `affected_exposure_ts_utc`, `affected_exposure_basis` | Double, UTC instant, character. A missing amount may still have a recorded basis or time. |
| Optional assumptions extension | `assumptions_available`, `valuation_state`, `frozen_instrument_sessions`, `max_frozen_equity_weight`, `frozen_at_end_value`, `assumed_terminal_outcomes` | Logical presence, character, integer, double, double, integer. FALSE for present record without the extension. NA if no completion. Retain all recorded zeros. |

Use [the record producer](../../../R/availability-economics.R#L363-L390),
[run vocabulary](../../../R/availability-results.R#L52-L94) and
[selection projections](../../../R/valuation-summary.R#L505-L535) as controls.
An absent optional record sets every payload field to typed missing. A missing
required record still refuses. The five assumption fields are selection evidence.
Do not add them to the focused completion value. Keep the existing run-list
and info scopes. Only single-run completion and the two run displays provide
`insufficient_cash_count`, integer, zero when observed and none, NA without
evidence. [Primary no-fill reasons only](../contracts.md#L3403-L3416).

### Diagnostic detail

Keep the [logical row sequence](../contracts.md#L3360-L3380), all untouched
column order, exact values, types, timestamps and associations. Replace
`feature_identity_json` in place with `feature_identity` (record list-column).
On the trace `NULL` means absent. On explanations add the character
`feature_identity_source` with `"recorded"`, `"absent"` or `"configured"`
under the [existing fallback](../../../R/availability-results.R#L807-L819).
The record carries `feature_set_hash` and any recorded `feature_fingerprints`
as character values. Preserve empty sets separately. Construct each distinct
record once. A detached row remains usable without a callback or disk read.
Never infer actual feature use from configured evidence.

Replace `detail_json` at its current position with `detail`. Keep the same
trace rows in the same order. Apply these substitutions to retained candidate
diagnostics where present. Do not start retaining more candidate rows.

- **[D3](rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md#d3-separate-reconciliation) · Separate reconciliation.** Add `"reconciliation"` to both raw
  result selectors. Return one row per recorded reconciliation, in diagnostic
  sequence order. Columns in order are character `run_id`, integer
  `diagnostic_seq`, UTC `ts_utc`, six doubles `cash_before`,
  `virtual_final_cash`, `recorded_final_cash`, `intended_gross_exposure`,
  `post_risk_gross_exposure`, `actual_gross_exposure` and character
  `exposure_basis`. Preserve `decision_mark_gross` and exact recorded zeros.
  These are diagnostic quantities, never inferred postings. Join on run
  and sequence, never timestamp. A lawful absence gives typed zero rows.
  Missing, duplicate, foreign or malformed required evidence refuses.
  No synthetic final pulse. Retain the reconciliation marker on the trace
  with `NULL` residual detail. No second copy of the seven values.
- `detail` is a list-column of remaining records. `NULL` for inapplicable
  residual detail, `list()` for an explicitly empty detail. Preserve [stop
  contributions](../../../R/availability-economics.R#L219-L249) by `instrument_id`,
  double `quantity`, `reference_price` and `contribution`, UTC `source_ts_utc`,
  integer `mark_age` and logical `mark_permissible`. Missing reference data
  stays missing. Keep recorded execution fields by name, [risk step](../../../R/fold-marks.R#L413)
  as character and [condition classes and message](../../../R/fold-loop.R#L1161)
  as character vector and scalar. Never reconstruct missing intent.
- The explanation retains `ts_utc` as decision time. Add the nullable UTC
  `execution_ts_utc` before `execution_outcome` under the seed's uniqueness
  rule. Keep author intent, all reason fields and resulting position. Recording
  pulse remains a fills field. The other seven raw result choices retain their names.

## 7. Metadata, clocks and provenance

- Snapshot `metadata` is a named record. Preserve [creation and seal](../../../R/snapshots-seal.R#L228-L295)
  evidence including `created_at`, `start_date` and `end_date` as UTC instants
  where these denote instants, counts `n_bars`, `n_instruments`, `fact_family_count`
  and `quarantined_observation_count` as integers, `price_basis` and
  `snapshot_hash_rule_version` with their declared types. Preserve admitted
  user metadata by name. Keep the existing top-level computed fields and their
  types distinct from recorded metadata. Envelope and sealed evidence have
  different identity roles.
- For a returned fact family, expose `civil_time` as a list-column of small
  tables keyed by clock `field`. Fields are character `field`, Date `civil_date`,
  character `calendar_id`, `timezone` and `venue_id`, UTC `resolved_ts_utc`.
  Unresolved declarations retain the civil date with missing resolution.
  [Session opens and closes](../../../R/availability-facts.R#L1189-L1198)
  [resolve different clocks](../../../R/availability-facts.R#L1273-L1283).
  Do not reinterpret them on read or add clocks to a family that lacks them.
- “Source fields” in Section 4 replace `provenance_json` with character
  `source`, `knowledge`, `knowledge_reason` and `source_text` where applicable.
  Reuse existing fields. Preserve typed `knowledge_time`, effective bounds,
  facts, revisions, vintage IDs, build IDs, evidence IDs and links at their
  owners. Keep family metadata keyed by family and scope. Where shared provider
  metadata is supplied, use a character `source_metadata_id` link and a
  `source_metadata` table in the owning metadata, one row per ID with the
  admitted typed fields. No key means no shared metadata. Preserve optional
  verbatim source text as uninterpreted evidence only. No ad hoc nested payload
  per fact. Apply [D11](rfc_native_representation_v0_2_3_synthesis.md#L168)
  and its required adapter probe before freezing allowed inputs.
- Apply those fields to the existing `evidence` of both `ledgr_facts_history()`
  and `ledgr_facts_resolve()`. Keep `rows` lean and `metadata` scoped to the
  original family, cutoff and query. History may be retrospective. Resolution
  includes only the evidence available to that answer. Retain IDs of empty
  membership sets. Preserve [quarantine](../../../R/snapshot-quarantine.R#L43-L54)
  original values separately from cleaned data and from the handling reason.

## 8. Coverage boundary

[Observed paths](../../../dev/spikes/inspection_reporting/fields_observed.txt#L6-L35)
include `experiment$availability$headers`, both kinds of reproduction key,
precomputation, ranked views and a walk-forward pick. The audit's detected
names are a minimum. This proposal covers all 45 registered columns and the
identified nested paths, including fields already decoded. It is not proof
that every runtime branch was observed. Add any further ledgr-owned text path
to this map before removing it. Do not apply a recursive suffix rewrite.

Keep unchanged raw ledger, returns, equity, fills, trades and availability,
including their validation boundaries. No new text substitute for the private
[store gate](../../../R/store-gate.R#L128-L131), seal validation outcomes,
candidate label inputs, config and seed projections, or internal worker and
schedule intermediates. Those have no reader of their own. Preserve public
condition classes and diagnostics. Verify producer and consumer together under
the [accepted version changes](rfc_native_representation_v0_2_3_synthesis.md#8-contracts-and-versions-to-amend).
