# WS11a · Where JSON still does work

2026-12-22 · release/v0.3.0 at `54fc8c27` · Research evidence for the
[inspection discussion](../round2.md). No change to contracts or release scope.

**A researcher should be able to ask what ran, why a candidate won and
what stopped a run using ordinary R values.** Keep canonical bytes where
they prove identity or preserve source evidence. Give each repeated
measurement a typed home at the level where it happened. Hiding columns
in a print method would leave the problem in scripts and interactive tools.

[Observed output](evidence.txt) · [Runnable probe](probe.R) · [Earlier hot-path audit](../../../spikes/json-hot-path-audit/audit.md)

## 1 · What survived the core rewrite

The checked store had **45 columns ending in `_json` across 18 tables**,
all `VARCHAR`. This counts fields, including nullable fields. It says
nothing about their share of runtime, memory or compressed file size.

- **Clean economic tables.** The fixture returned no such columns in
  ledger, fills, trades, returns, equity or availability. The same held
  for run completion, valuation and corporate-action summaries and run
  comparison. [Ledger events](../../../../R/db-schema-current.R#L69) and
  [run completion](../../../../R/db-schema-current.R#L319) have typed fields.
  The old per-fill payload is gone. Keep reading those columns directly.
- **Real per-pulse serialization remains.** Both clocks formatted six
  reconciliation records for six pulses and twelve for twelve. Even a
  zero-fill run formatted twelve. Three 12-pulse sweep candidates formatted
  36. The regular fold already puts six doubles in a
  [matrix](../../../../R/fold-loop.R#L734). During [publication](../../../../R/fold-loop.R#L833)
  a [loop over reconciled pulses](../../../../R/fold-loop.R#L1022) calls the
  [writer](../../../../R/fold-engine.R#L59) once per record, adding a fixed
  exposure basis. Timing the strategy loop alone misses this work.
  Counting `canonical_json()` misses it too, since the writer calls the
  serializer directly. The observed 25 cache-key calls per ordinary run
  stayed constant across lengths. Cache hits still require a
  [digest](../../../../R/config-canonical-json.R#L61).
- **Repeated output can be cheap to construct.** All 60 physical diagnostic
  feature identities were NULL. Twelve explanation rows had one distinct
  identity, [filled from the config](../../../../R/availability-results.R#L807).
  Both point and full reads called `ledgr_completion_json()` once via
  [terminal evidence](../../../../R/availability-results.R#L17). A point query
  repeated by an app pays that fixed work again. The diagnostic read itself
  made no nested-parser calls. Never infer one parse per printed row.
- **Repeated storage can still be real.** Two folds produced six train
  evaluations and two test evaluations. Eight completion calls became
  72 score rows, four distinct payloads and 43,200 characters.
  [Indexing](../../../../R/walk-forward.R#L998) copies each result to nine
  metrics. [Projection](../../../../R/valuation-summary.R#L504) parses distinct
  nonempty values once per invocation. Eight evaluations remain eight even
  when their contents match. Preserve the evaluation key.
- **Repeated parsing is visible on the snapshot side.** Twelve session rows
  held one distinct provenance string. Reading their history entered the
  nested reader 13 times. [Source recovery](../../../../R/availability-inspection.R#L493)
  parses each row when a typed source is absent. This is separate from
  run execution. During fact construction the nested-reader count grew
  from 10 to 16 as sessions grew from six to twelve.

## 2 · Where the researcher gets stuck

| Question | Current route and evidence | Useful R result |
| --- | --- | --- |
| What fee did this run use? | `ledgr_run_info(s, id)$config_json` needs decoding, then `cost_model$cost_plan_json` needs decoding again. Even `bt$config` retains the inner string. | A list of plan steps with named, typed arguments and units. Keep the plan hash alongside it. |
| What did I promote? | `ledgr_promotion_context(bt)` decodes three outer records. The selected candidate and every selection-view row still have `params_json`, `feature_params_json`, `provenance_json` and `risk_plan_json`. Decoding provenance exposes alias and plan strings again. | Direct parameter lists, a selected-source record including walk-forward evidence when present, and a table of alternatives keyed by candidate. |
| Did the test finish? | Both live and reopened sweeps and walk-forward scores carry `completion_json` beside projected columns. | Scalar status, dates and exposure on the evaluation, affected IDs as a vector or linked rows, explicit assumption flags. |
| Why was cash different? | The single declared-session run stored 12 reconciliation details, five distinct strings, 2,590 characters. An additional sizing detail was `{}`. | Numeric before, planned and recorded cash, three exposures and the basis, keyed to the diagnostic sequence. |
| What evidence led to a fact? | Session and membership history expose clean `rows` and text in `evidence$provenance_json`. Quarantine exposes both original and provenance text. | Typed source and knowledge labels, plus requested payloads as lists. Preserve original evidence separately when exact text matters. |

The [promotion writer](../../../../R/promotion-context.R#L228) actually embeds
strings. The [reader](../../../../R/promotion-context.R#L433) normalizes a few
scalars but leaves those strings in place. The selected candidate can
come from an unsaved sweep or a filtered view. Reopening a similarly named
sweep cannot recover the selection. The [handoff exercise](../round2.md#d--what-travels-with-the-file)
is a practical example.

## 3 · Field register

Each row names one physical field. The proposed treatment concerns the
research view unless a storage change is explicit. “Keep” retains the
current evidence and verification boundary. “Replace” and “remove” are
candidates for separately authorized format work.

### Runs and promotions · 11

| Table | Column | Role, frequency and treatment |
| --- | --- | --- |
| `runs` | `config_json` | One execution config per run. Keep the authoritative record. Project costs, risks, features and parameters by name. Config hashing uses a projection excluding the database path. |
| `runs` | `metric_context_json` | Versioned metric assumptions per run. Keep hash checks and expose typed settings. |
| `run_provenance` | `strategy_identity_json` | Effective strategy identity per run. Keep source verification. Show identity components without evaluating code. |
| `run_provenance` | `strategy_params_json` | Parameters checked against config and hash. Reuse the existing decoded list. |
| `run_provenance` | `schedule_json` | Optional schedule checked against hash and config. Exposed even on inventory. Show the schedule and preserve missing and invalid states. |
| `run_provenance` | `dependency_versions_json` | Recorded versions per run. Return named values. Registration does not prove use. |
| `run_promotion_context` | `selected_candidate_json` | One selection per promoted run. Project nested inputs and provenance. Retain equality checks. |
| `run_promotion_context` | `source_sweep_json` | Source, identity comparison, seeds and policy per promotion. Project the nested risk plan. Preserve selected and executed identities separately. |
| `run_promotion_context` | `candidate_summary_json` | Compact selection view per promotion, proportional to its rows. Preserve membership and order. Fetch details only when requested. |
| `run_diagnostics` | `feature_identity_json` | Nullable row evidence. Preserve explicit values and the documented fallback. Expose configured features once per distinct set. Never infer use. |
| `run_diagnostics` | `detail_json` | Mixed payload per stored diagnostic. Replace regular reconciliation with typed values first. Keep distinct stop, risk, fault and empty-detail semantics. |

[Config identity](../../../../R/config-hash.R#L1), [nested plans](../../../../R/backtest-config.R#L238),
[metric validation](../../../../R/metric-context.R#L655), [provenance](../../../../R/strategy-provenance.R#L76)
and [strategy inspection](../../../../R/strategy-extract.R#L197) already
provide much of this information. [Run info](../../../../R/run-store.R#L1039)
loads promotion context as well. A small display alone cannot bound that read.
The [promotion comparison](../../../../R/promotion-context.R#L80) checks all
three strings. [Selection evidence](../../../../inst/design/contracts.md#L1020)
sits outside economic identity and still binds idempotence.
[Implicit diagnostic rows](../../../../R/diagnostic-decoder.R#L28),
[stops](../../../../R/fold-marks.R#L290) and [faults](../../../../R/fold-loop.R#L1161)
explain why the six numbers cannot replace all detail.

### Sweeps and walk-forward · 18

| Table | Column | Role, frequency and treatment |
| --- | --- | --- |
| `sweeps` | `retention_json` | One retention policy. Reuse the restored R object to explain missing artifacts. |
| `sweeps` | `metric_context_json` | One versioned scoring context. Reuse the decoded record and preserve the hash. |
| `sweeps` | `cost_plan_json` | One canonical execution plan. Keep identity bytes, expose typed steps. |
| `sweeps` | `risk_plan_json` | One canonical parent plan. Keep the parent and candidate agreement check. |
| `sweeps` | `strategy_identity_json` | One source identity. Reuse verified strategy components. |
| `sweeps` | `execution_assumptions_json` | One record of execution settings and identity evidence used in comparisons. Reuse the restored list. |
| `sweeps` | `candidate_features_json` | One grid-sized feature mapping, restored as a table. Retain the mapping. Consider keyed rows if selective reads need it. |
| `sweeps` | `grid_json` | One full copy of candidate IDs, row numbers, parameters, feature parameters and seeds. Remove after checking edge cases. |
| `sweep_candidates` | `completion_json` | One optional terminal record per candidate. Replace with typed evaluation evidence including optional extensions. |
| `sweep_candidates` | `metrics_json` | Nine measures already in candidate columns. Remove after checking missing and nonfinite cases. |
| `sweep_candidates` | `params_json` | Per-candidate heterogeneous strategy inputs. Already restored as lists. Preserve names, shapes and schedule checks. |
| `sweep_candidates` | `feature_params_json` | Per-candidate feature inputs. Reuse lists, preserve empty sets and parameter identity. |
| `sweep_candidates` | `warnings_json` | Per-candidate sequence of class and message records. Expose linked rows with ordinal if queried across candidates. |
| `sweep_candidates` | `feature_fingerprints_json` | Per-candidate feature identities. Use restored vectors or keyed rows. Preserve ordering and names. |
| `sweep_candidates` | `provenance_json` | Per-candidate audit. Three identical records here. Reopen already parses distinct strings. Project inner aliases and plans, preserve actual row differences. |
| `sweep_candidates` | `risk_plan_json` | Repeated parent plan, explicitly checked per candidate. Keep until that verification contract changes. |
| `walk_forward_sessions` | `meta_json` | One status, selection, distortion, seed and version record per session. Project scalar fields for discovery. |
| `walk_forward_scores` | `completion_json` | Repeated per metric. Store once per session, fold, window and candidate, joined by that key. Keep train and test separate. |

The [sweep writer](../../../../R/sweep-persistence-schema.R#L74) serializes
the parent and then [each candidate](../../../../R/sweep-persistence-schema.R#L130).
Reopen [deduplicates provenance](../../../../R/sweep-persistence.R#L526)
and [risk plans](../../../../R/sweep-persistence.R#L642), reads numeric
metrics directly and [parses parameters and warnings per row](../../../../R/sweep-persistence.R#L568).
[Sweep info](../../../../R/sweep-persistence.R#L192) still returns both plans
as strings. [Session metadata](../../../../R/walk-forward.R#L1101) differs
from the [score rows](../../../../R/walk-forward.R#L1038).

**Two likely redundant copies.** A search of `R/` for `grid_json` and
`metrics_json` found schema, column inventory and writers, with no named
consumer. Whole-row queries can still retrieve both. The probe compared
the [five grid fields and nine measures](../../../../R/sweep-persistence-schema.R#L280)
against the three candidate rows. All 15 grid fields and 27 metric values
matched under the stated missing-value convention. Before dropping either,
check failed and incomplete rows, reordered or subset grids, nested inputs,
empty arrays, numeric fidelity and external consumers. Neither copy is a
substitute for the separate candidate-feature mapping or selection view.

**Completion has more information than status.** Preserve
[stopped instruments and assumptions](../../../../R/availability-economics.R#L378),
including unavailable flags, absence of evidence and genuinely false values.
A training candidate need not have a committed run. Joining everything to
`run_completion` would lose information. The current [score projection](../../../../inst/design/contracts.md#L1059)
and [saved-sweep contract](../../../../inst/design/contracts.md#L1982)
explicitly name the JSON field.

### Snapshots · 16

| Table | Column | Role, frequency and treatment |
| --- | --- | --- |
| `snapshots` | `meta_json` | Created and sealed per snapshot. List and info expose text. Project known fields such as date range and price basis. Outside the Rule 5 content manifest, still operational metadata. |
| `snapshot_instruments` | `meta_json` | Optional per-instrument text included in content identity. Preserve supplied bytes. Decode only where the input format is known. |
| `snapshot_fact_families` | `metadata_json` | Per family and scope. Sealed policy, timezone or quarantine acknowledgement. Project by family. |
| `snapshot_membership_sets` | `civil_time_json` | Set boundary labels per header. Keep civil semantics alongside instants. |
| `snapshot_membership_sets` | `provenance_json` | Source and knowledge per set, including empty sets. Keep header evidence separately. |
| `snapshot_membership` | `civil_time_json` | Per assertion clock labels. Preserve effective and knowledge distinctions. |
| `snapshot_membership` | `provenance_json` | Per assertion source, knowledge and payload. Project labels and requested payload. |
| `snapshot_trading_status` | `civil_time_json` | Per status record clock labels. Preserve resolution. |
| `snapshot_trading_status` | `provenance_json` | Per status evidence. Prefer existing typed source and revision fields. |
| `snapshot_lifetime` | `civil_time_json` | Per lifetime assertion clock labels. Preserve resolution. |
| `snapshot_lifetime` | `provenance_json` | Per lifetime assertion evidence. Project source and knowledge. |
| `snapshot_equity_corporate_actions` | `civil_time_json` | Per action clock labels. Keep entitlement, effective and payment semantics distinct. |
| `snapshot_equity_corporate_actions` | `provenance_json` | Per action evidence. Prefer typed provenance tier and vintage fields where available. |
| `snapshot_sessions` | `provenance_json` | Per session evidence. Use typed session columns, avoid repeated source parsing. |
| `snapshot_observation_quarantine` | `original_row_json` | Per excluded or off-session observation. Retain original evidence. Expose a requested row as named values. |
| `snapshot_observation_quarantine` | `provenance_json` | Origin and handling of each observation. Preserve the hash rule's distinction between excluded and derived off-session rows. |

[Rule 5](../../../../R/snapshot-hash-sql.R#L4) includes family, civil-time and
fact provenance strings. [Instrument metadata](../../../../R/snapshots-hash.R#L375)
can be [supplied directly](../../../../R/snapshot_adapters.R#L216).
[Quarantine hashing](../../../../R/snapshots-hash.R#L324) projects selected
original fields and excludes derived off-session rows. Do not recanonicalize
sealed evidence on read. [Civil labels](../../../../R/availability-facts.R#L1057)
are encoded by distinct date and field. UTC alone cannot recover the original
declaration. [Provenance construction](../../../../R/availability-facts.R#L1778)
still parses and canonicalizes per fact, and fact identity can depend on
that evidence. [Invalid rows](../../../../R/availability-ingest.R#L199)
and bulk off-session records follow different construction paths.
Keep snapshot format changes outside the inspection work.

## 4 · What to decide before changing code

1. **Take the R representation into the inspection RFC.** Make ordinary
   research questions answerable without a JSON parser. Use typed columns
   for filtering and plotting, named lists for variable details, and
   explicit access to exact evidence. Reuse verified readers. Avoid
   recursively parsing everything in a run list or on every click.
   Distinguish an overview, one selected item and all rows. Test a copied
   file without the author environment. No strategy execution, lookahead,
   persistent read-side writes or changes to economics.
2. **Route reconciliation as a separate correctness and performance
   decision.** It conflicts with [macro rule 14](../../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#L353).
   The [diagnostic contract](../../../../inst/design/contracts.md#L3360)
   promises exact bytes, column types, order, sequence, whole-trace integrity
   and bounded filtered decoding. Decide explicitly whether canonical detail
   bytes remain a public obligation. Preserve the actual recorded values,
   including the original six doubles, even if those bytes retire. Moving a
   per-pulse serialization loop to the reader would leave the cost in place.
   A [prior batching experiment](../../../../inst/design/ledgr_v0_2_3_spec_packet/tickets.yml#L16181)
   saved under 1% in one workload. It did not measure removal or explain
   the separate flat-run slowdown.
3. **Bundle physical cleanup with a justified format change.** Start with
   the two verified copies, then assess keyed completion and selection
   records. Preserve candidate identity, metric validity, promotion conflict
   detection and absent versus empty values. Bump affected versions and
   update the [schema evidence](../../../../tests/testthat/fixtures/persistence-current-format/schema-current-golden-rows.csv#L349).
   Refuse older stores with a classed condition. No migrations or dual readers.
4. **Leave identity and sealed content alone in this exercise.** In
   particular [cost and risk](../../../../inst/design/contracts.md#L746),
   [schedule evidence](../../../../inst/design/contracts.md#L2070) and
   [business objective plans](../../../../R/business-objective.R#L42)
   have explicit contracts. Fields such as `alias_map_json`, `feature_params_json`
   in config and `plan_json` on an objective also exist outside the physical
   column count. Use schema-aware projection. Even ledgr's two
   [JSON readers](../../../../R/config-canonical-json.R#L12) differ on
   singleton arrays. Do not treat arbitrary strings as encoded objects.

## Reproduction and limits

Run `Rscript --vanilla <absolute-path-to-probe.R>` twice in fresh processes
with this revision installed. Compare stdout to [evidence.txt](evidence.txt)
after normalizing line endings and trailing whitespace. Both runs here
agreed. The expected flat-test-state warning goes to stderr. This fixture
examines representation only. It makes no claim about investment performance.

The probe creates disposable synthetic stores and opens the last one
read-only for the catalogue and equality checks. It traces seven named
functions with internal debug off. Counts are nested function entries,
not additive totals. The process cache warms across cases. Other writers,
including batch NDJSON, are outside those counters. The last session case
also adds one quarantined bar. Only the last store contributes to the
physical counts. `distinct` excludes SQL NULL. Characters are summed
before compression. Metric comparison maps JSON null to missing and
compares nonmissing numbers exactly as doubles.

The catalogue covers named `_json` columns in the current main schema.
The R checks inspect names at the levels shown, including selected nested
objects. A dash means no matching names at that level. They do not prove
every arbitrary payload is free of encoded text. The fixture uses one
instrument, successful candidates and a simple parameter grid. Failure
and stop paths above were inspected in source. No timing, memory, disk
savings, corruption testing or exhaustive API coverage is claimed.
