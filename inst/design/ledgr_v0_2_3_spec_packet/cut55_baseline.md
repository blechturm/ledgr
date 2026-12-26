# Cut 55 · Field and format baseline

Role: record, LDG-3402 controls on release/v0.3.0 at df69f65b
Status: consolidated
Receiver: [Integrated qualification](../../../dev/identity/native-boundary.md).
Authority: [Cut 55](tickets.yml) and the [accepted field register](../rfc/rfc_inspection_reporting_api_v0_2_3_native_fields.md) govern.
This crosswalk gives current producers, physical keys, independent checks
and receiving tickets. It confers no implementation authority.

## Independent observations

I built the archived product at df69f65b on Windows x64, R 4.6.1,
DuckDB 2.0.1, UTC, debug off. Use an empty private directory for each
pair. Set R_LIBS to the respective absolute library before each process.
The [checker](../../../dev/spikes/inspection_cost/check.R) matched all
three CSVs. Adding `gut` changed cash only, including 986 to 1,000 at
sequence 26. Both checked package scope. The session shim and scratch
tables are research controls only. Retain the [two trace shapes,
cold and repeated reads, counters, bytes and limits](../../../dev/spikes/inspection_cost/observations/notes.md).
H1, layout choices and the integrated resource comparison remain open.

```powershell
git -C $repo archive -o "$scratch/base.tar" df69f65b DESCRIPTION LICENSE NAMESPACE R src inst man
tar -xf "$scratch/base.tar" -C "$scratch/source"
& $Rexe CMD INSTALL --preclean -l "$scratch/base" "$scratch/source"
& $rr --vanilla "$repo/dev/spikes/inspection_cost/check.R"
& $rr --vanilla "$repo/dev/spikes/inspection_cost/check.R" gut
& $rr --vanilla "$repo/dev/identity/store.R" "$scratch/pair" base
& $rr --vanilla "$repo/dev/identity/store.R" "$scratch/inputs" base capture
```

[store.R](../../../dev/identity/store.R) retains the closed original and
copy, exact public objects (RDS preserves class, attributes, types,
column/row order, named lists, NULL, empty and missing), every physical
table, and times. Use complete keys on unordered SQL rows. Preserve
recorded times and IDs within a store. Across builds compare relative
links and calendar, isolate wall-clock stamps, absolute locators and
declared ID changes. A different logical value needs source proof.
Capture ran separately. Its 800 calls preserve original serializer inputs
including nested values before parsing. Hooking canonical_json changes
the engine ID. Use only untouched runs for engine, economics and clocks.

- Twelve split-adjusted bars, one purchase at the fifth open for 14,
  1,000 less 14 gives 986. At close 17 one share makes 1,003. Twelve
  reconciliation rows in 26 diagnostics, four pre-cash values of 1,000
  then eight of 986, no promotion context. Public and stored row 26 agree.
  Two folds, four pairs, 90 score rows. Full ledger, fills, equity,
  explanations, diagnostics, scores and folds compared exactly on copy.
  See [two-worker and alternative checks](../../../dev/identity/trace.R)
  for custom definitions and user fields ending in _json. These fields
  stay intact. The suffix confers no ownership.
- 1,000 candidates on five bars buy n modulo 3 at 11 and end at 14.
  Every final equity was 1,000 plus three times that quantity on both
  publications. One ledgr_missing_precomputed_features_warning per sweep.
  First/repeated seconds for sweep 14.42/14.51, save 1.06/1.11, reopen
  0.60/0.64. Setup 0.26, commit/repeat 0.99/0.19, trace 0.20/0.08,
  individual explanation 0.14/0.16, session 1.92, original/copied
  composite read 1.33/1.33, verified open 0.11. First use includes
  caches. No flush, timing gate or claim of a speed change.
- In a one-off probe on the populated copy a scratch transaction replaced only the metadata
  table, wrote an integer 134 and text v3 with opposite NULL slots using
  the package append, read the SQL types and forced a duplicate key.
  DuckDB raised CONSTRAINT. Rollback restored both original rows exactly.
  An earlier attempt to cast old text in place failed conversion. No such
  conversion belongs in the package. Other owners must probe write,
  damage, read and rollback on their layouts before adopting them.

## Fields and readers

The [register](../rfc/rfc_inspection_reporting_api_v0_2_3_native_fields.md)
defines each projection, missingness and refusal, including nested aliases
in Sections 5 and 6. The current catalogue has 40 text columns ending in
_json, down from 45. Below, names omit this suffix. Plain identifiers,
hashes, source, UTC stamps and user strings remain scalar evidence.
A required missing, conflicting or malformed value refuses at its owner
before projection. Never substitute empty for unknown or replay research
code. Inventory can omit heavy fields only where the register says so.

| Authority and key | Evidence, consumers and checks | LDG |
| --- | --- | --- |
| Store, metadata key | One schema value and exact bindings. Compare against independent literals even on attached, held, borrowed and copied reads. Classed rebuild on disagreement. | 3403 |
| runs, run_id, config and metric_context | Registration owns the path-free config and context. Bind data ID/root and source kind separately, use config and metric hashes, plan identities and versions. Preserve legitimate absent context. Resolve runtime locations from the handle. Check repeat, info, tags, inventory, results, metrics, linked extraction, timing and reconstruction before use. | 3404–05 |
| run_provenance, run_id, strategy_identity, schedule, dependency_versions | Compare admitted source, capture kind, tier, requirements, providers, component digests and config. Bind optional declaration to its hash, preserve unscheduled NULL, compiled counts and absent package versions. Inspection never activates code. Only trusted extraction rebuilds. | 3404–05 |
| Parameter owners and nodes, kind/id/member/role plus node | Cut 54 already removed run_provenance.strategy_params, sweep_candidates.params and feature_params and sweeps.grid. Run member 1 or map position owns constructed values, fingerprints, node counts and owner binding. Verify against config or both sweep memberships. Linked extraction takes inputs from test run, not label. Drop duplicate projections only. | 3405, 3409, 3412 |
| run_diagnostics, run_id/diagnostic_seq, detail and feature_identity | Residuals, compact pairs, headers, anchors and summary digest certify the logical stream. Compare against fold inputs and fill arithmetic. Preserve missing, empty, risk, stop and error detail. D3 gives one direct cash projection, no payload on other stages. Config fallback only on explanations with source named. | 3406–07 |
| Run completion and candidate completion | Run terminal record stays at run. sweep_candidates.completion at sweep_id/candidate_row, walk_forward_scores.completion repeated per metric becomes one per session/fold/role/key. Check endpoint, stop, exposure and extension against the evaluation, independently of metric presence. Keep no invocation distinct from failed scoring after return. | 3408 |
| sweeps, sweep_id | retention, metric_context, cost_plan, optional risk_plan, strategy_identity, execution_assumptions and candidate_features come from admitted parent and prepared map. Check hashes, versions, scoring bounds, seeds, union, ordered membership and definitions. Keep empty aliases distinct from missing resolution. Reconstruct parent attributes and info, not embedded copies. | 3404, 3409 |
| sweep_candidates, sweep_id/candidate_row | metrics includes typed-column duplicates. Check projections including undefined scores. warnings preserve order, class and empty case. feature_fingerprints, provenance and optional risk_plan must agree with the parent, map position, parameters, execution seed and row. Preserve failed, unresolved and detached alternatives through filtering, ranking, printing, reproduction and promotion. | 3408–10 |
| run_promotion_context, run_id, source_sweep and run_promotion_members, run_id/member, summary | Cut 54 replaced selected_candidate and candidate_summary with selected position and member rows, adding summary. Verify ordered alternatives, count, both hashes, links and origin, even without the parent. Selected row is a projection. Preserve missing metric, rationale, first audit, rollback warning and no backfill. | 3410 |
| walk_forward_sessions, session_id, meta | Bind recorded policies, version, fold list, selection, context, experiment, seed and entire admitted grid hash to requested ID. Verify scores, selected_at_utc, fallback, links and schedule against folds. No scores may be legitimate. Validate explicit grid payload against the whole pair set, including unused pairs, and keep it out of ordinary reads. | 3404, 3411–12 |
| Snapshot-only 16 fields | [Section 4](../rfc/rfc_inspection_reporting_api_v0_2_3_native_fields.md) by snapshot, family, instrument, fact, session or quarantine key. Preserve existing rule 5, all required provenance and optional source states. Verify the selected sealed source including split reconstruction. | Native cut 3 |

## Other text and compound values

I filtered the independent schema 134 rows to data_type VARCHAR excluding
names ending in _json. Of 218 scalar columns, 50 belong to snapshot*
and 168 to the store or experiment. The new text_value replaces an old
free-form value. The three parameter_nodes text arrays (strings, labels,
levels) are already typed and retain user order. I checked the producers
of the scalar columns for packing, including joins outside JSON.

| Stored value | Disposition and control |
| --- | --- |
| run_features.required_fields, by run and feature | See the preparation disposition below. The other five fields are single IDs or classification codes. |
| run_diagnostics.reasons | Keep the contracted string at diagnostic sequence in 3406–07. A pipe can join ordered restriction tokens or terminal choice/basis (fold-carrier:663–677, fold-marks:332, fold-facts:312, availability-economics:186, availability-provider:262, corporate-action-settlement:581). Sizing can carry one free strategy reason and uses the empty sentinel for absence (diagnostic-decoder:766–767). Never split arbitrary author text. Preserve primary reason_code separately and compare explanations and compact rows. |
| run_provenance.strategy_source and sweeps.strategy_source | Keep the single readable code block, including helper text and newlines. Verify its digest before reconstruction (3404–05, 3409). Preserve versions and capture method separately. No code activation on read. |
| runs.error_msg, sweep_candidates and walk_forward_scores error_msg/error_class, snapshot error_msg | Preserve scalar messages verbatim. Candidate and score errors carry one selected class, not a joined vector (precompute-features:700–707, walk-forward:966–1007). Diagnostic condition classes instead move from detail in 3406. Keep note, rationale, label, archive reason and each tag opaque, including commas and pipes. |
| Keys, locators, contract tags, generated labels, hashes, fingerprints and digests | Keep as indivisible strings even where constructed from multiple inputs. 3404–05 and 3409–12 verify from recorded inputs, never recover settings by parsing a key. The 3403 marker text slot holds one literal. ledger_events.source_fact_id is a single selected fact, including terminal cases (fold-facts:302, history-substrate:409–415). |
| Remaining scalar columns | Keep status, enum, stage, clock, measurement basis, selection source and other classification values at their current row keys. No further packed record found. Native cut 3 retains the 50 snapshot IDs, labels, tags, causes and provenance references under their sealed authority. |

**Maintainer decision, 2026-12-22.** Keep the existing required_fields
writer in WS102. In WS103, LDG-3405 replaces the comma join in
R/run-resume.R:12 with a non-null ordered `VARCHAR[]` at the same
run_id and feature_id within the single schema 134 rebuild. The field
set is closed, nonempty, unique and in open/high/low/close/volume order
(indicator-history:36–51). Compare with the prepared declaration and the
stored definition. Refuse missing, duplicated, unknown or reordered fields.
Exercise one and multiple fields, including high/low/close, after copy.
This avoids a delimiter parser without adding evidence or changing
identity. In WS11a [the preparation reader](../rfc/rfc_inspection_reporting_api_v0_2_3_synthesis.md)
returns the same ordered vector. No preparation reader lands in this cut.

Off-table text has separate owners. Trading winner and membership support
(history-substrate:391, availability-provider:196) are projections of
source facts. Blocking fields (indicator-history:311) and TTR catalogue
declarations (indicator-ttr:1230, indicator-history:261) do not supply
recorded preparation. Preserve these source and runtime semantics.
Assumption strings (availability-policy:337, valuation-summary:146) and
degradation warning_flags (walk-forward-inspection:834,898) are computed
summaries. WS11a owns their display. Use typed evidence for the 3408
completion extensions. No stored completion is recovered from a display.

## Identity and caller census

Locations below are in R at df69f65b. Read ranges include non-suffixed
text, constructor arguments, digest inputs, aliases and consumers. Repeat
the census with `git -C $repo grep -n -E 'canonical_json|ledgr_json_|yyjsonr::|digest::digest|ledgr_identity_hash|_json' df69f65b -- R`.
These are review aids. Text search alone cannot certify public values.

| Sites | Authority, verification and disposition |
| --- | --- |
| store-gate:3–42,98–232 | LDG-3403 retires discovery, parsed text and recorded_fingerprint. schema validation stays separate. db-schema-current:633–634 digests catalogue evidence only. |
| config-hash:1–66, backtest-config:184–384, config-validate:316,337, run-registration:15,25,62, backtest-handle:219, run-store:134,299,1044,1202, execution-timing:62, derived-state:8,43–51, diagnostic-decoder:139 | 3404–05 replace config encoding, automatic ID input and readback together. Keep seed and exclusions, timing, opening, universe, corporate, valuation and history policies. Compare immutable source before repair. The derived-state JSON exactness workaround leaves with its cause. |
| strategy-identity:40–86,163–169, strategy-provenance:35–100, strategy-extract:6,183–187, strategy-schedule:304–316,444,476, walk-forward:530–565 | 3404–05 bind declaration and resolved schedule separately, verify extracted source text and composition including raw capture parameters. Code digest stays separate. Strategies and signal wrappers retain original quantity and mapping semantics. |
| cost-model:289–329, risk-model:245–261, metric-context:390–396,534, business-objective:42–49,276–293,333–404,681–738, sweep-filter:93–111 | 3404 binds ordered plans, optional risk, objective criteria and validation source snapshot, canonical map keys and filter metadata. Compare context version and hash on config, parent, key and all audit alternatives. No silent fallback for a malformed plan. |
| feature-alias-map:23,93–149, determinism:162, indicator:303, indicator-adapters:150, features-engine:93–157, precompute-features:697,845, history-substrate:139–140, parallel-workers:309 | 3404 owns alias order versus identity, captured function, active definition, set, union, engine and staged input. Keep separate file checksum, axis and adapter data hash. Verify cold/precomputed, parent/worker and stale refusals. 3409 owns saved projections. |
| availability-results:291–298, availability-economics:225,392, fold-engine:59–108, fold-loop:576,1024–1036,1161, fold-marks:413, diagnostic-codec:192 | 3406–08 own diagnostic identity, completion and hidden text in error and action detail. Keep summary binding over typed columns. ledger_events is already typed under contract-accounting, no JSON event store. |
| sweep:633–695,1161–1223,1301,2174–2191, sweep-inputs:113, sweep-persistence-schema:16,415–416, sweep-persistence:498–503,614,670–685,725,796–804, sweep-retention:900–915 | 3404,3409–10 cover generated ID, return-panel hash, criteria, warnings, ordered view, live and saved attributes, precompute, reproduction key and repeated plan aliases. Compare map and saved subsets independently. |
| promotion-context:8,79,218,408, promotion-members:70 | 3410 checks every member, parent, effective key and immutable audit. Compare explicit source settings, selection and historical economics. |
| walk-forward-folds:482,576, walk-forward-identity:4,166,194–254, walk-forward-selection:66, walk-forward:556,563–565,1122, walk-forward-inspection:460,525,654–666 | 3404 and 3411–12 bind empty alias, fold, list, selection, experiment, candidate and session projections. Ascending key, Section 14 exception only across versions. Check both by-ID readers and linked test. |
| availability-facts, availability-ingest, availability-inspection, availability-persistence, availability-policy:166, snapshot*, snapshots-* | Native cut 3 owns family, normalized facts, civil evidence, identifiers, quarantine, metadata, hash SQL, verification and inspection. No alteration to causal inputs. config-canonical-json codec and direct dependency retire there. |

## Version decisions for the owners

[Independent literal oracle](../../../tests/testthat/test-verification-store-and-codebase-gates.R)
pins every key, type and value. The old 38 plus five overlooked scalars
(history substrate, schedule, promotion, sweep provenance, reproduction)
and four fixed accessors (alias map, metric context, availability provider,
execution spec) give 47. Store schema appears once. Package, R, provider
package and feature-engine digests vary by installation or evidence and
are verified by their consumers. They cannot gate an offline open.
Snapshot hash lookup, valuation record lookup and sweep assertions read
or check data. They are not constants.

- Change schema 133 to 134 here. Leave runs.schema_version DEFAULT 109
  alone. The runner explicitly stamps the current version. Never infer
  store format from that row.
- LDG-3404 owns execution 8 to 9, strategy identity 1 to 2, candidate
  v4 to v5 and session v3 to v4. Bump changed hash domains once at the
  writer, including feature-engine v3 to v4, active-feature v2 to v3,
  staged-history and return-panel v1 to v2. Pin config, plan, criterion,
  policy, context, alias, schedule, function, selector, fold/list, set,
  union and generated-ID projections separately from semantic versions.
  New hash domains start at 1. Unchanged model/algorithm and declaration
  versions stay fixed. Preserve source, axis and data digests.
- LDG-3406 owns diagnostic codec 2 to 3. LDG-3409 owns saved sweep 9 to
  10, provenance v4 to v5 and reproduction key v4 to v5 with the changed
  projections. LDG-3410 owns promotion v5 to v6. Stage a dependent writer
  and reader together if needed. No optional gate. No intermediate release.
- Keep parameter, encoding and candidate seed 1, pulse 2, grid 2,
  snapshot 5, JSON 1 until retirement. Literal domains outside discovery
  are parameter-store:21 owner 1, parameter-membership:33 map and saved 1,
  feature-parameters:300 bundle 1, param-grid:392 provisional label 1
  and walk-forward-identity:166 grid 2. Keep these byte layouts unchanged.
  Record constructors retain timing next_open and model versions 1,
  availability_open_v2, adapter csv_data_hash_v1, business validation
  snapshot 1, stable region v1 and validation estimators' own v1 tags.
  Facts, family, normalized terms, simulation inputs and adapter
  normalization retain v1 until the sealed decision. These tags are
  local record discriminators covered by owner schemas, not alternative
  store markers. Verify each when decoding its own value. Changing a
  durable format also requires changing its owning gate binding. At
  each owner close compare the changed writers and new constants against
  the literal test and format declaration, including fixed accessors.
  Search `git -C $repo grep -n -E "_version|_v[0-9]|ledgr[.]" -- R`.
  Regex discovery does not decide the gate or replace review.

## Gate verification

Run the candidate with the same store.R command, replacing base with
candidate and setting R_LIBS to the fresh WS102 library. Schema 134.
It rejected the actual schema-133 book as older, with version 133, from
both init and verified open without changing file bytes. The two clean
installations agree on root
`8e3ea9d9f38b96b153c423268879e8285928ff16e0a40552c5f95af5d300ac5f`,
feature engine
`c2f2299a57defcfb7ac7c2692a52f17811394e55bf0b68328b5038da3b37c66d`
and the exact cross-build fields in store.R. Schema only, no changed
engine fixture. Initial and repeated 500 checks took 1.17/1.05 seconds
on 133 and 0.80/0.79 on 134. File creation/checked open took 0.20/0.04
and 0.15/0.05 respectively. Final candidate setup 0.25, commit/repeat
0.98/0.19, trace 0.18/0.10, point 0.12/0.12, session 1.86, read/copy
1.37/1.29, verify 0.08. Sweeps 14.73/15.13, save 1.10/0.97, reopen
0.57/0.58. Background work overlapped. Do not infer a regression or gain.

In a separate one-off check on a closed candidate copy, a raw read-only connection passed the gate,
catalogue and snapshot info. File bytes stayed fixed. On another copy
change only ledgr_candidate_reproduction_key_version to the v3 string.
Verified open refused with fingerprint_mismatch, version 134 and that
name alone. No repair. In a disposable R process, short-circuiting the
gate just before expected-marker comparison let that same copy open.

Debug on, Windows installed libraries, testthat::test_dir with installed
loading. All 13 topics below passed again after widening empty-store
detection (1,978 expectations). Also ran
[trace.R](../../../dev/identity/trace.R) on the final installation with
two workers. The three processes, both promotions, closed copy, repeat
and negative lookahead control passed.

- persistence-current-format, verification-store-and-codebase-gates,
  persistence-connections, scoring-and-feature-start, snapshot-open-and-trust.
- event-staging-and-parallel-sweeps, execution-and-feature-identity,
  native-parameter-storage, native-selection, persistence-snapshot-workflows,
  persistence-telemetry-and-recovery, snapshot-identity-and-verification,
  state-reconstruction.

The [format topic](../../../tests/testthat/test-persistence-current-format.R)
retains the independent duplicate, missing, wrong-type, stale, unrelated
engine error and post-append rollback controls. Recomputing each schema
134 digest from CSV rows as in [fixture provenance](../../../tests/testthat/fixtures/persistence-current-format/PROVENANCE.md)
matched all four summaries (40 tables, 2,874 column, 483 constraint and
54 index properties). The control pins its three input files before
selecting fixture lines. Keep dev/spikes/inspection_cost with it.

The seven optimization checks concern collections growing with data.
One qualified query reads the fixed declarations, one append publishes
all rows. Match once without joining against experiment data. No expanding
frame, repeated filtering, row parsing, reconstruction loop, string
round trip, new dependency or change to the fold. A fresh query on each
entry is required even on a previously verified connection. Catalogue
shape validation remains separate. No full suite or release gate claim here.

Supplementary floor check on Ubuntu 24.04 under WSL, installed from the
same working R and src files, R 4.6.0, DuckDB 2.0.0, debug on, UTC.
An unmarked database containing a sentinel raised
`ledgr_store_rebuild_required` with cause `missing_marker`. A newly
initialized database validated. The entire persistence-current-format
topic passed by the same test_dir invocation.

## WS103 installed comparisons

Use the [selection runner](../../../dev/identity/selection-keys.R) with
two fresh R 4.6.1 processes, internal debug off, DuckDB 2.0.1 and UTC.
Point R_LIBS to the 6f25eec9 installation first, then the WS103 build.
Use the same empty output directory and pass old then new. This is a
cross-version control, separate from the unchanged candidate seed rule.

- Four training days, four test days, master seed 42. A strict annualized
  return winner and a near winner (gap 9.126777111845286e-10) both selected
  k = 2 in both installations. The eight finite equal Sharpe scores selected
  k = 1 (340989ee...) then k = 3 (0baaf581...). Both were the first key
  in radix order, also on the reversed grid. One versus three shares at
  14 closed the first test at 1,000. The next training window had no
  finite Sharpe. The previous pair carried one versus three shares to
  1,003 versus 1,009. Each of the eight independent fixed-pair runs
  matched across builds including seed, opening, ledger economics, fills,
  decisions and equity through both folds. Each selected branch matched
  its fixed pair. Run IDs and dependent event IDs are labels.
- Reused the small store.R fixture with the old cross-version equality
  loop separated from the same-build close and verified copy check.
  Root 8e3ea9d9..., ledger, fills, equity and all 26 logical diagnostics
  matched exactly. Only the feature identity changed in the explanation.
  Sorted by fold, window, pair and metric, all 90 scores retained values,
  pair fingerprints, status, completion and execution seed. Training labels
  stayed fixed. Test labels are generated test IDs. Session, fold and
  candidate keys and feature, alias, metric, cost and risk hashes changed.
  Reopening the older schema-134 file refused the four changed markers
  (execution, strategy, candidate, session), leaving its checksum intact.
  A separate moved-run test checked the whole configuration and file
  checksum with the original absent. Substituting volume for close refused.
  Disabling the field check in a disposable process admitted that fault.
- Debug-off observations in seconds on the same small book, four fresh
  run IDs per installation. Warm medians for registration and execution,
  repeat, info, open, trace and equity were 0.50/0.11/0.11/0.08/0.13/0.06
  before and 0.57/0.18/0.13/0.11/0.19/0.06 after (run timed before close).
  Both files occupied 20,197,376 bytes. Three separate owner reads took
  0.92 s for 15 repetitions against 0.36 s grouped with identical results.
  Batched detail reduced warm open from 0.17 to 0.11 s. These small,
  concurrent observations expose residual setup and read costs for WS9.
  They do not replace the integrated measurements in LDG-3413.
- Seven shapes. No frame per node, run lookup by key, vectorized label
  conversion, no per-row JSON for the moved owners, one bounded scan of
  related detail roles, indexed definition matching, typed block appends.
  The recursive visitor is for heterogeneous bounded records only.
  Equity summaries now return one SQL row per run. Existing close-count
  accounting replay remains in the inventory cost. No new FIFO algorithm,
  pulse work, user callback or retained candidate history.

## WS104 installed comparisons

R 4.6.1 and DuckDB 2.0.1, debug off. Use the same
[inspection fixtures](../../../dev/spikes/inspection_cost/fixtures.R)
on WS103 (2b5a36fd) and WS104, separate installations and stores.
Run book, close, reopen verified, portfolio, close, then read twice on
one reopened handle per process. Compare all 20 unchanged trace vectors
in sequence order, fills, ledger, equity and the selected explanation's
unchanged columns. Match each original reconciliation by sequence and
compare all seven fields exactly. Both shapes passed. The small
[store control](../../../dev/identity/store.R) with capture in the base
arm checked pre-encoding inputs, direct reads, repeat, reopen, verified
copy and an unchanged refusal checksum on the previous schema. It retained
26 logical rows, 12 reconciliations, the sealed root and the fill at 14.
Key and score comparisons remain in the WS103 controls.

| Workload | WS103 trace | WS104 trace | Direct reconciliation |
| --- | ---: | ---: | ---: |
| 1 x 10,000, rows | 24,692 | 24,692 | 10,000 |
| Repeat, retained MB / seconds | 4.76 / 0.14 | 4.06 / 0.16 | 0.77 / 0.10 |
| 1,000 x 1,000, rows | 1,001,168 | 1,001,168 | 1,000 |
| Repeat, retained MB / seconds | 164.38 / 0.80 | 164.20 / 0.78 | 0.08 / 0.08 |

Same GC calculation as the [probe](../../../dev/spikes/inspection_cost/measure.R).
One observation each, decimal MB. Object.size counts shared empty lists
repeatedly. Temporary memory matters too. Summed heap maxima above baseline
on the broad repeat were 205 MB before, 320 MB when every exception field
crossed the whole result and 228 MB after restricting those fields to
exception rows. This proxy is neither peak RSS nor a gate. The initial typed
writer measured 3.61 vs 3.83 seconds single and 8.14 vs 7.47 broad from
portfolio through handle return. Closed bytes were 13,381,632 vs 12,857,344
and 76,296,192 on both. Concurrent tests, no speed inference. Retain the
broad publication and temporary memory observations for WS9 and WS108.

On the broad handle, instrument the entry, snapshot verification, hash,
trace validator and decoder as in the probe, after timing. Two successive
calls each entered once, checked the snapshot once and rehashed zero times.
Only the first point validated cold. Both point reads decoded two rows for
one answer, histories 1,167 for 1,000, direct cash zero for 1,000, full
trace 1,001,168 for as many. Printing the history twice took 15 lines
each with zero entries, verification or decode. Duplicating the decoded
execution refused. Removing only the uniqueness check from a disposable
function returned the first fill silently.

Optimization review. P5 still writes six doubles once. Fixed-size fields
cross the same chunk boundary. The memory predicate is unchanged.
Reduce stop contributions in stable order and associate by identifier.
Use indexed writes, grouped SQL and vectorized scatter at the result
boundary. Empty records share a value. Construct feature records per
distinct set, stop detail only on exceptional rows and never a cash
record per pulse. No per-cell validator or lookup inside the fold.

Follow-up for WS9. Include the cold read and digest of all reconciliation
rows in publication and validation profiles. Check the distinct feature
set grouping before adding a feature evidence producer. Current folds
emit no such sets. The injected producer case exercises that projection.
The 12-workload debug comparison matched all 63 outputs. Installed
fold-carrier, compiled accounting and persistence connection tests passed.

## WS105 evaluation layout

Before choosing the physical key, use the [cost fixture](../../../dev/spikes/inspection_cost/fixtures.R)
on the installed WS104 parent 2d08ee69, debug off, 24 candidates and
two folds. Repeat the 450 raw scores under 200 distinct SHA-256 session
IDs, retaining the same candidates and completion values. Adapt the
[layout probe](../../../dev/spikes/inspection_cost/layout.R) to build
only the two score arms, with and without keys and the explicit fold
index. Reopen fresh files, order by the full score key and compare every
name and value to the input. This measures a compressible repeated
workload. It does not simulate 200 independent experiments.

| 10,000 evaluations, 90,000 scores | Repeated | Natural keys |
| --- | ---: | ---: |
| Heap table only, used 256 KiB blocks | 5 | 5 |
| With keys and index, used blocks | 48 | 54 |
| Indexed closed bytes | 12,595,200 | 14,168,064 |
| Bulk transaction including indexes, seconds | 0.34 | 0.17 |
| Full ordered projection, seconds | 0.26 | 0.20 |
| Full retained R heap, GC delta MB | 17.5 | 29.5 |
| One session, seconds / GC delta MB | 0.01 / 0.1 | below 0.01 / 0.1 |

The typed public answer is wider. Even at ten sessions the indexed
files used six versus eight blocks. Retain the natural keys. No extra
reference, index or translation layer to optimize this synthetic case.
The larger result and extra blocks remain visible to WS9 and WS108.
On the installed candidate, debug off, one genuine session used 50
evaluations and 450 scores, 55 of 77 blocks for the whole store,
20,197,376 bytes after close, with the explicit fold index on evaluations.
Trial including setup took 3.48 s and repeat 2.02 s, reopen 0.20 s,
by-ID score read 0.22 s and 0.1 MB retained. Live, reopened, by-ID and
repeated score tables were identical. The [copy control](../../../dev/identity/store.R)
also verified 90 scores and the moved file. Concurrent tests, observations
only. All timings here use Windows R 4.6.1.

Optimization check. Carry one wide row per candidate until publication.
Expand fixed metric columns as a matrix, sort only the narrow metric
relation, index evaluations by the full composite key and project at
the boundary. Degradation and selected views use grouped matching.
Keep seed verification per distinct draw and run verification per
returned fold, never per metric. The sweep still owns its pre-existing
per-candidate provenance conversion until WS106. The completion block
is spliced in bulk. A changed last key field on a unique prefix refused.
Changing only collapse fmatch overid from 2 to 0 in a disposable copy
silently attached the metric to the wrong candidate. The first run's
overidentification warnings disappeared with 2, which checks every field.

The installed rerun matched all 27 retained public columns on all 450
WS104 score rows, including order and missingness. The full nine topics
passed on the corrected build. Two new test expectations named integer
rather than the driver's double deletion counts. Corrected the expected
type and retained exact counts. A planted duplicate on the final append
exposed DuckDB cleanup masking the original error. Both publication
paths now use the existing transaction helper. All 33 focused assertions
passed including the original CONSTRAINT cause and unchanged prior tables.

## WS106 saved sweeps and promotion

Windows x64, R 4.6.1 and DuckDB. Compare installed d3151584 with the
working native build, debug off, concurrent tests. Use selection_book
and selection_experiment from test-native-selection. Cross SMA windows
2:5 with strategy qty 1:6, seed 42. Save as demo, reopen, extract the
first, promote as audit, inspect context, repeat, close, copy, reopen
verified and compare the audit by ID. Both copies matched all 24 members.
One observation per step in seconds, no timing threshold.

| Operation | WS105 | Native |
| --- | ---: | ---: |
| sweep | 0.94 | 0.85 |
| save | 0.43 | 0.36 |
| reopen | 0.20 | 0.21 |
| extract | 0.02 | below clock resolution |
| promote | 0.85 | 0.97 |
| audit | 0.11 | 0.17 |
| repeat | 0.35 | 0.42 |
| used blocks | 57 | 55 |
| reopened object.size bytes | 338240 | 390040 |
| audit object.size bytes | 359392 | 420776 |

These are early observations before adding the detached metric field
list. WS9 should price repeated promotion, the 1,375 promotion-record
nodes versus 81 sweep-record nodes here, and larger native R objects on
representative filtered views. Object size is not peak memory. A direct
DBI probe of DOUBLE preserved NA, NaN and both infinities. Keep metrics
in typed columns. A native record probe rejected classed opening and
timing objects, so store the plain records and restore their known classes.
Preserve the actual selected universe rather than querying all instruments.

Optimization check. Replace per-member one-row frames and text conversion
with column projections, indexed membership and ordered grouped pulse
numbers. Heterogeneous alias, schedule, warning and provenance records
require per-record checks and public list construction. No per-candidate
queries. Commit a fixed set of sweep parent records, one definition
vector per field, original map edges and separately ordered saved rows.
Wrap detached audit records independently because a member can lack a
parent. Reuse checked parameter storage and keep metric and selection
columns directly typed. Listing reads selectors only. No added hot
loop, cache, mutable environment or pairwise scan.

Sensitivity. In a disposable installed namespace remove the ordered
identities from `ledgr_parameter_membership`. Replace the first saved
map identity for average by "altered". The unchanged reader refused
with `ledgr_parameter_evidence_invalid`. The mutant returned "altered".
The first 19-topic run found a test assuming alphabetical order from
JSON. Check the exact native cost record against the run and its
identity projection separately. The six focused topics passed on
retest, as did the other thirteen on the first pass.

WS9 should also measure repeated schedule validation and hashing on
large filtered views with schedules and price the duplicated risk plan
in self-contained promotion records alongside detached reconstruction.

## WS107 session grids

Before fixing the layout, run the installed WS106 D build with debug
off. A bulk probe of 1,000 integer strategy and 1,000 empty feature
records using the existing sweep owner wrote 3,000 nodes in 0.09 s
and reconstructed identical values in 0.21 s. Reuse the bounded
relation. Keep only the membership, header count and an ordered binding
in addition to the existing session envelope. Protect the strategy
hash too, after a valid-looking replacement escaped the first grid
reader on seeded and unseeded sessions.

On Windows R 4.6.1 use [book and trial](../../../dev/spikes/inspection_cost/fixtures.R)
lines 3 to 33, n = 1,000, folds = 1 then 2, fresh embedded files. Wrap
the session writer in system.time, checkpoint, inspect database_size,
close, copy and open verified. Compare the reopened scores to the live
ones and every grid column after session_id to the admitted map.
Debug off. Initial product build before the added strategy check,
print abbreviation and rollback handle fix. Descriptive only.

| Build and folds | Trial s | Publish s | Checkpoint s | Used / free blocks | File bytes | Ordinary open s | Explicit grid s |
| --- | ---: | ---: | ---: | --- | ---: | ---: | ---: |
| WS106 one | 23.08 | 0.11 | 0.01 | 58 / 0 | 15216640 | 0.25 | unavailable |
| WS107 one | 22.90 | 0.25 | 0.00 | 61 / 4 | 17051648 | 0.24 | 0.31 |
| WS106 two | 41.34 | 0.15 | 0.00 | 66 / 11 | 20197376 | 0.40 | unavailable |
| WS107 two | 42.59 | 0.23 | 0.00 | 69 / 8 | 20197376 | 0.36 | 0.33 |

Blocks are 262144 bytes. Both copies matched. Both stored 2,000 roots
and 4,000 nodes. The grid occupied 906128 bytes by object.size each.
Ordinary objects went from 3416872 to 3417072 and 6621816 to 6622016
bytes. First print clipped the distinguishing suffix of generated labels.
Show both ends. Retain the publication cost and grid decode observations
for WS9. No speed claim from these single runs.

Optimization check. Project primitive membership columns once. Bind the
unordered grid separately from display order. Bulk write existing owner
and node buffers. One anti join checks recorded training pairs. The
existing grouped reader bounds payloads and reconstructs heterogeneous
records once per explicit request. No per-candidate query, repeated
frame, cache, fold expansion or pairwise scan. Limit printing to six
settings and two fields per record. Ordinary reads check their own
evidence including linked test roots.

The reused owner helper hashes one binding per slot in R, 2,000 calls
on publication and again on explicit retrieval here. Include those calls
in WS9. These digests check consistency, with no claim of authenticating
a file against deliberate changes. The final installed rerun passed
all seven topics with debug on, then native selection passed again with
the absent criterion and current source column. The help example ran
from the corrected Rd source. Injection at both grid appends exposed a
handle left to finalization. Now both test handles close on each failure.
