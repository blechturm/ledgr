# Inspection and reporting in R · Synthesis

RFC Stage 7, revision 3 · Decision synthesis · Claude Fable 5.2 · Record date 2026-12-22 · v0.3.0, retained v0.2.3 packet on `release/v0.3.0` at `90fd1b91` plus working files.

**Stage 7 framing accepted · 2026-12-22.** The maintainer accepted the [brief framing](../rfc_cycle.md#briefs) drafted by Codex and requested independent Stage 8 verification including [native amendment 1](rfc_native_representation_v0_2_3_synthesis.md#13-portable-walk-forward-grids). Shipped behavior and ticket order are unchanged.

**Resolution added by Codex · 2026-12-22.** The maintainer chose [B in D2](rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md#d2-retain-the-effective-walk-forward-grid).
This resolves Section 6 in place and carries it through the affected sections.
The original independent recommendation is recorded there. D1 and D2 bind.
The remaining proposals await verification and maintainer acceptance.

**Revision 2 · 2026-12-22.** The [Stage 8 review](rfc_inspection_reporting_api_v0_2_3_final_review.md) returned REVISE with five findings. The maintainer accepted its framing and all five on 2026-12-22. Codex drafted the brief for this revision. It patches F1 to F5 in place, as the [final review rule](../rfc_cycle.md#final-review-scope) provides. F1 requires the selected training evaluation, the single test evaluation and the linked run to agree before any comparison, degradation or extraction. F2 moves the comparison's qualifiers from print into its columns. F3 applies the accepted seed marker rule in the field register. F4 keeps the standard-only metric refusal ahead of focused dispatch and makes the offline reprint proof able to detect a hidden read. F5 completes the contract map and corrects two counts. Sections 3.1, 3.2, 3.3, 3.5, 4, 7, 8, 9, 11 and 12 changed, with the header paragraphs. The [field register](rfc_inspection_reporting_api_v0_2_3_native_fields.md) changed under F3 and carries its own note. Sections 1, 2, 3.4, 3.6, 3.7, 5, 6 and 10 did not. D1, D2, native revision 4 and its amendment bind as before. Every other decision, rationale, rejected alternative and evidence limit stands. No scope was added. The findings are accepted. The corrections that answer them await focused verification and maintainer acceptance of this revision. Nothing here is built. Each refusal, column and check below is pending design. Current readers behave as the cited code and the Stage 8 observations show. Shipped behavior and ticket order are unchanged.

**Revision 3 · 2026-12-22.** The [focused Stage 8 verification](rfc_inspection_reporting_api_v0_2_3_final_review_v2.md) of revision 2 returned REVISE. F2 to F5 passed. F1 stayed open for a fold that failed after its test ran. The maintainer accepted the focused framing and residual F1 on 2026-12-22 and requested this revision and F1-only verification. Codex drafted the brief. Revision 2 limited the required agreement to folds with status `DONE` or `PARTIAL`. The writer also records a test on a `FAILED` fold when scoring fails after the run executes. This revision ties the agreement to the recorded test. Any fold that holds a test evaluation needs its selected training evaluation and its linked run, and all three must name the same pair. A failed test invocation with training rows only stays legal. The revision also corrects the claim that today's verification already reads every run the check needs. Sections 3.5, 4, 7, 8 and 12 changed, with the header. Nothing else did. D1, D2, native revision 4 with its amendment, the field register and the F2 to F5 corrections stand. Every earlier decision, rationale, rejected alternative, review record and limit stands. No scope was added. The correction is pending design and awaits F1-only verification and maintainer acceptance. Nothing here is built. Current readers behave as the cited code and both Stage 8 records show. Shipped behavior and ticket order are unchanged.

This synthesis weighs [seed v1](rfc_inspection_reporting_api_v0_2_3_seed.md), the [Type 2 response](rfc_inspection_reporting_api_v0_2_3_response.md), the [Stage 4 review](rfc_inspection_reporting_api_v0_2_3_response_review.md), [seed v2](rfc_inspection_reporting_api_v0_2_3_seed_v2.md) and its [field register](rfc_inspection_reporting_api_v0_2_3_native_fields.md). [D1](rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md#d1-a-bounded-hybrid) binds with all three export retirements. [Native representation revision 4](rfc_native_representation_v0_2_3_synthesis.md#3-decisions) binds. Neither is reopened.

Process record. Stage 6 was settled ahead of Stage 5, as the decisions file states. Seed v2 is by Codex and this synthesis by Claude, which satisfies rotation. The Stage 3 response came from a separate session of the same model. The Stage 8 review is by a fresh Codex reviewer, a different author from this synthesis. Both synthesis sessions were read-only and executed nothing. Statements about code rest on the cited lines. Statements about runtime behavior rest on the WS11a record, the [Stage 4 reader checks](../../../dev/spikes/inspection_reporting/probe_findings.md) and, in revision 2, the Stage 8 review's recorded checks. Section 12 lists what that leaves open.

**Post-acceptance amendment 1, 2026-12-22.** After [Stage 9](rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md#stage-9-acceptance)
the maintainer accepted [D3](rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md#d3-separate-reconciliation). Codex applied the amendment below. Earlier reviews cover revision 3.
D3 resolves the measured trace escalation and the two pre-cut choices.
Implementation remains pending.
**Amended 2026-12-28.** The maintainer accepted [amendment 2](#public-workflow-audit) under [revision 65](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-65).
**Follow-up note 2026-12-29.** [Section 10](#ws12-workflow-evidence) routes WS12 evidence to later questions under [revision 67](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-67). No decision changes.

## 1. Verdict

v0.3.0 should ship seven things.

1. A visible, reusable `summary(bt)` value with four focused reads through `what`, and the three D1 retirements with no alias.
2. One disclosure rule. Every qualifier travels as data in the value it qualifies, and a short display may reorder but never omit.
3. The field register as the public name map for the three native cuts, with five rulings in Section 3.3. This discharges the [inspection-names obligation](rfc_native_representation_v0_2_3_synthesis.md#10-future-obligations-and-horizon).
4. `execution_ts_utc` and a compact print on the explanation, guarded by an ambiguity refusal that needs no new read.
5. `wf$candidate_comparison` on the opened result, with or after native cut 1.
6. Session discovery and preparation through `ledgr_walk_forward_list()` and `ledgr_run_preparation()`.
7. One complete effective candidate grid per walk-forward session, accessible on a copy under [D2](#6-choice-for-the-maintainer).

Only the grid adds required storage here. No cache, persistent connection, renderer or reporting dependency follows. D3 resolves the trace memory escalation. The execution association and preparation cases remain conditional.

## 2. Workflows and promises at stake

The [release promise](../ledgr_roadmap.md#scope-freeze) is that an author and an authorised colleague can reopen one file, check the inputs and explain a fill or a missed purchase without running the strategy. The [scope freeze](../ledgr_roadmap.md#scope-freeze) admits a change only for a demonstrated defect, a material obstacle to a research task or a publication requirement.

| Workflow | Evidence | What goes wrong today | Admitted because |
| --- | --- | --- | --- |
| Reuse one run's account in a script or report | `summary(bt)` prints while it reads and returns the handle invisibly ([method](../../../R/backtest-results.R#L834-L958)). Its help sends value users elsewhere ([return note](../../../R/backtest-results.R#L758-L760)). | A caller parses console text or repeats five reads. An unused argument vanishes silently ([probe](../../../dev/spikes/inspection_reporting/probe_findings.md)). | D1 |
| Explain a missed purchase | Two of four exercises needed the decision to attempt association ([round 2](../../../dev/audit/ws11a/round2.md#L82-L89)). The explanation matches the execution row and discards its time ([match](../../../R/availability-results.R#L784-L793)). | The reader joins two tables by field names to learn when the attempt happened. | Material obstacle to the release promise |
| See who reached the test | The natural join on fold and candidate key dropped the winner in a seeded session ([round 2](../../../dev/audit/ws11a/round2.md#L112-L120)). | A plausible recipe returns a wrong table with no error. | Material obstacle to [research question 3](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-research-questions) |
| Inspect a colleague's file | Two exercises could not find a session without its ID ([round 2](../../../dev/audit/ws11a/round2.md#L176-L180)). `run_features` has a writer and no public reader ([contract](../contracts.md#L1854-L1861)). | A session without a promotion is undiscoverable. Preparation evidence is unreachable. | Handoff promise and the [revision 55 assignment](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-inspection-reporting) |
| Read native results without a JSON parser | 45 text fields across 18 tables ([audit](../../../dev/audit/ws11a/json/README.md#3--field-register)). | A fee, a promoted parameter or a completion flag needs one or two decodes. | [Native Section 3.6](rfc_native_representation_v0_2_3_synthesis.md#36-experiment-records-and-results) |

The evidence is reproducible agent exercises and code reading. It establishes neither human usability nor speed at scale.

## 3. Decisions

### 3.1 One overview, four focused reads

**Signature.** Accept seed v2's method signature.

```r
summary.ledgr_backtest(object, metrics = "standard", metric_context = NULL,
                       risk_free_rate = NULL, ..., what = "overview")
```

`what` follows `...`, so R matches it by exact name only. A misspelt or abbreviated name lands in the dots, and an empty-dots check refuses it, as [`as_tibble()`](../../../R/backtest-results.R#L1202-L1203) already does. Refuse a `what` that is not one string among `overview`, `completion`, `valuation`, `actions` and `sizing`. The classed error lists the choices and fires before any connection opens.

**Metric arguments on a focused call.** Every call keeps the [standard-only rule](../../../R/backtest-results.R#L186-L199). A `metrics` value other than `"standard"` refuses with the existing `ledgr_invalid_args` before focused dispatch and before any connection opens. `metrics` is the second formal, so `summary(bt, "bogus", what = "actions")` binds it by position and never reaches the dots check. Today that refusal fires inside the metric computation, which a focused read does not enter. A focused call also refuses a non-NULL `metric_context` or `risk_free_rate`. The forwarded defaults pass, meaning `"standard"`, `NULL` and `NULL`, by name or by position. This replaces seed v2's rule that refuses any supplied metric argument, including a default. That rule needs `missing()`, which makes the outcome depend on call form and breaks a wrapper that forwards defaults, while protecting nothing.

**Overview value.** `summary(bt)` returns a visible named list of class `ledgr_backtest_summary`. Assignment prints nothing. Its print method performs no I/O and returns its input invisibly. The list holds exactly what today's report reads ([report](../../../R/backtest-results.R#L850-L958)), plus `run_id`.

- `metrics` is the value [`ledgr_compute_metrics()`](../../../R/backtest-results.R#L425-L449) returns for the same arguments, with `metric_context` as the context actually used.
- `withheld` and `withheld_reason` repeat the two metric attributes as fields. They are `character(0)` and `NA_character_` when nothing is withheld. Assignment keeps the attributes. Subsetting with `m[1]` and flattening with `unlist(m)` drop them ([probe](../../../dev/spikes/inspection_reporting/probe_findings.md)), and that loss is the reason for the fields.
- `completion`, `valuation`, `actions` and `sizing` are the focused values below.
- `schedule`, `warmup`, `execution_timing`, `quantity_step` and `off_session_bars` keep today's applicability.

Seed v2's separate `scope` record is not adopted. Status, both windows and the comparison limit already live in `completion`, and a second copy would need a second producer.

**Focused reads.** Each returns the value itself and dispatches before the overview's hold and before any connection.

| `what` | Producer and retained boundary | Export retired under D1 |
| --- | --- | --- |
| `"completion"` | [Completion details](../../../R/availability-results.R#L161-L185). The snapshot is proven only when a completion row exists. | `ledgr_run_completion()` |
| `"valuation"` | [Valuation](../../../R/valuation-summary.R#L53-L68). The inapplicable answer returns before a connection opens. | `ledgr_valuation_summary()` |
| `"actions"` | [Corporate actions](../../../R/corporate-action-results.R#L432-L462). Needs the proven snapshot. | `ledgr_corporate_action_summary()` |
| `"sizing"` | [Sizing evidence](../../../R/sizing-evidence.R#L158-L212). Needs the proven snapshot for currency. | None |

- `identical(summary(bt, what = k), s[[k]])` holds for each `k`, live and reopened, including class, order and missingness.
- A focused read keeps every refusal of its own route and never retries through the overview. It can succeed where the overview refuses.
- The three value classes and their field documentation stay as reference topics linked from the method page. Existing pointers are retargeted ([run list help](../../../R/run-store.R#L865), [summary help](../../../R/backtest-results.R#L786-L800)).
- The public `con` argument leaves with the two exports. The [corruption test](../../../tests/testthat/test-result-reads-and-explanations.R#L479-L481) keeps its supplied-connection assertion on the internal producer and asserts the same refusal through the public call.
- Sizing is an unclassed list today ([value](../../../R/sizing-evidence.R#L135-L156)). It gets a class and reuses the existing internal printer.

**What stays.** `ledgr_compute_metrics()` keeps its local evidence boundary ([contract](../contracts.md#L3328-L3340)), so `s$metrics` is no substitute where the snapshot is unavailable. The seven result tables, `tibble::as_tibble()`, `ledgr_run_fills()`, both promotion readers, sweep review and the panel projections stay. `print(bt)` still reads on every autoprint ([reads](../../../R/backtest-results.R#L659-L673)) and gains no read.

**Caller cost.** A call below top level stops printing. A pattern search found 96 mentions of the three exports in 28 files under `R/`, `tests/` and `vignettes/`, definitions and help included. The response counted 95 `summary(` sites in 30 files across all classes. Both are upper bounds. Each site is converted in the same cut, with explicit `print()` where output matters.

### 3.2 What a short display must retain

The [eight disclosures](rfc_inspection_reporting_api_v0_2_3_response.md#L64-L74) bind at each applicable scope, with one rule. A qualifier that exists only in print is gone once the value is assigned. One that exists only in an attribute survives assignment and is dropped by subsetting and flattening. So each one is a field or column of the returned value. The explanation is the model, since every row carries `completion_status` and `complete_performance` ([columns](../../../R/availability-results.R#L829-L830)).

- A lead adds to the [contracted lines](../contracts.md#L3403-L3416) and may reorder them. The cash count appears once, including zero and unavailable.
- A stop leads the pre-stop mark state. The stopped fixture reported `current` marks before exhaustion ([probe](../../../dev/spikes/inspection_reporting/probe_findings.md)).
- Counts are recomputed on the filtered object before truncation.
- No display fetches unrelated evidence to add a warning. No promise covers arbitrary user transformations.
- **Point hint.** The cash count decodes the refusal rows and keeps only their number ([count](../../../R/availability-results.R#L180-L182)). The completion value gains the instrument and decision time of the first primary refusal from those same rows, typed missing when there is none. The display then offers `ledgr_run_explain()` with both keys and keeps the contracted pointer to diagnostics. No extra query.

### 3.3 Native result fields

The [register](rfc_inspection_reporting_api_v0_2_3_native_fields.md) is accepted as the public name map for the receiving cuts. It names R values and leaves every layout to the [accepted probes](rfc_native_representation_v0_2_3_synthesis.md#7-proof-obligations). It is a proposal that has not run, and value parity per field is proved in the receiving cut. Five rulings follow.

1. **Completion is a typed block and never a record column.** The [Section 6 block](rfc_inspection_reporting_api_v0_2_3_native_fields.md#completion) replaces each exposed `completion_json` in place, using the run-list vocabulary ([columns](../../../R/run-store.R#L905-L929)). The full block is required. Today's projection carries seven fields ([projection](../../../R/valuation-summary.R#L505-L536)). Of the twelve base fields the [producer](../../../R/availability-economics.R#L363-L376) writes, it keeps `stop_reason` alone. It omits eleven, namely four window endpoints, terminal status, two last instants, completeness and the three exposure fields ([observed](../../../dev/spikes/inspection_reporting/fields_observed.txt#L46)). With both presence flags the block has 20 fields, and the register drops none. Dropping the string without the eleven would lose evidence a caller can reach today.
2. **`config` is one location-free record.** `info$config` and `bt$config` expose the same research fields. `bt$config` is public, since [identity help](../../../man/ledgr_identity_fields.Rd#L109-L114) and the [cost guide](../../../vignettes/risk-and-cost.qmd#L339-L345) teach it. Locators stay on the handle and on `info$db_path` outside the record, matching the [durable config](../contracts.md#L1850-L1852).
3. **[D3](rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md#d3-separate-reconciliation) separates reconciliation.** Add `ledgr_results(bt, "reconciliation")` and `tibble::as_tibble(bt, what = "reconciliation")` under the existing raw result contract. See the [ordered fields](rfc_inspection_reporting_api_v0_2_3_native_fields.md#diagnostic-detail). Project recorded reconciliation directly without constructing the logical decision trace. Keep the reconciliation row in diagnostics, with its time, sequence, stage and outcome. Use residual `detail` for remaining records and `feature_identity` for feature records. No reconciliation payload in either list-column. Keep the same shape at all scales.
4. **`feature_identity_source` lives on the explanation only.** There the configured fallback creates a state the record cannot express ([fallback](../../../R/availability-results.R#L807-L809)). On the trace a `NULL` element already says absent, so the register's second column on the widest table is not adopted.
5. **Parameters follow D15.** `info$params` sits beside `strategy_params_hash`, and help says the hash identifies that record.

**Collisions and changed meanings found.**

| Finding | Evidence | Disposition |
| --- | --- | --- |
| `strategy_identity` is a digest on run source inspection and a record on sweeps and provenance | [Extraction](../../../R/strategy-extract.R#L247-L250), [observed](../../../dev/spikes/inspection_reporting/fields_observed.txt#L44) | Existing native names. Keep both in cut 2 and state the difference in identity help. Alignment is a WS11b naming question. |
| `alias_map` already exists beside `alias_map_json` | The string holds two mappings ([storage](../../../R/feature-alias-map.R#L115-L141)) | Accept `alias_map` and `alias_identity_map`. Dropping the suffix would collide. |
| Empty fingerprints are character live and a list reopened | [Observed](../../../dev/spikes/inspection_reporting/fields_observed.txt#L56) | Normalize a known empty set to `character(0)`. Unavailable stays `NULL`. |
| Two completion vocabularies | [Stored](../../../R/availability-economics.R#L363-L376) against [public](../../../R/availability-results.R#L82-L94) | Public names only. `intended_*` never reaches a caller. |
| `config$strategy$params` beside the new `config$params` | [Config](../../../R/backtest-config.R#L284-L294) | Keep both. Help says only `config$params` is the call's effective input. |
| `seed_contract` names the pulse rule on a sweep and the candidate derivation on a walk-forward candidate | [Validation](../../../R/rng.R#L106-L141), [promotion writer](../../../R/promotion-context.R#L195-L218), [reproduction key](../../../R/sweep.R#L680-L695) | [Native Section 3.5](rfc_native_representation_v0_2_3_synthesis.md#35-draws-duplicates-and-replay--q4) and its [version map](rfc_native_representation_v0_2_3_synthesis.md#8-contracts-and-versions-to-amend) retire the overload in cut 1. The register now names distinct candidate and pulse markers on both scopes, promotion evidence included. They do not wait for cut 2. |

**Unavailable evidence, including copied files.**

- Today's session cannot generally recover the settings of candidates never selected. [D2](#6-choice-for-the-maintainer) adds that evidence under the new format. It leaves unobserved test results unavailable.
- A promotion's source ID may name an unsaved or filtered sweep. It is selection provenance and never a promise of a reopenable artifact ([round 2](../../../dev/audit/ws11a/round2.md#L169-L174)).
- Training candidates have no committed run, so nothing joins them to `run_completion`.

**New evidence.** D2 adds a session grid alongside the 45-field map. The internal `grid_json` below is a saved-sweep copy. It cannot supply a walk-forward grid.

**Boundaries.** Internal fields get no public name. That covers `grid_json`, `metrics_json`, instrument metadata, the store gate and schedule intermediates. The register is a minimum. Any further ledgr-owned text path gets a row before removal, and no recursive suffix rewrite is allowed. Snapshot-side names (`metadata`, `civil_time`, the source fields and `original_row`) are accepted for existing public surfaces. The `source_metadata` table is direction only until the [D11 adapter probe](rfc_native_representation_v0_2_3_synthesis.md#37-snapshot-and-dependency-removal).

### 3.4 Explain a missing purchase

Keep `ledgr_run_explain(bt, instrument_id, ts_utc)` keyed to decision time, with every existing row, field and default.

- **Attempt time.** Add nullable UTC `execution_ts_utc` before `execution_outcome`. The linked execution rows are already in the filtered decode ([window](../../../R/diagnostic-decoder.R#L720-L723)), so the column costs no read.
- **Minimum evidence for the association.** Count the execution rows per decision time for the instrument among the rows already decoded. Exactly one publishes its time. None gives a missing time under the `no_action` default. More than one refuses with `ledgr_run_explanation_unavailable`, as duplicate intent already does ([refusal](../../../R/availability-results.R#L744-L749)). The check governs all four execution-derived columns, because one index feeds them ([lookup](../../../R/availability-results.R#L801-L806)) and today's `match()` silently takes the first row.
- **Why no invariant proof is required first.** Uniqueness is not established by reading. The fold emits execution rows from a rejection carrier and a fill carrier ([emission](../../../R/fold-loop.R#L1002-L1021)), and the physical table keys on sequence alone ([schema](../../../R/db-schema-current.R#L332-L345)). The refusal makes publication safe either way. The cut adds one witness over repeated attempts, a stop session and a carried window boundary, the cases the [count contract](../contracts.md#L3403-L3411) names.
- **Conditional escalation.** If a supported run yields two execution rows for one decision, the one-row-per-decision return is in question. Bring that case to the maintainer.
- **Print.** A tibble subclass with a compact print. Named column selection keeps working ([caller](../../../vignettes/experiment-store.qmd#L475-L479)).
- **Reverse lookup.** No argument. Teach the guarded form, since plain equality returns the two missing rows as well ([probe](../../../dev/spikes/inspection_reporting/probe_findings.md)).

```r
at <- why$execution_ts_utc
why[!is.na(at) & at == t, ]
```

- **Recording pulse.** It stays a fills field ([contract](../contracts.md#L3427-L3436)). Trace integrity holds a physical row's recording time equal to its decision time ([check](../../../R/diagnostic-decoder.R#L363-L364)).
- **Other leg.** An explanation covers one instrument. Teach the portfolio rows at one decision time for the sale that funded a blocked purchase ([Q7](../../../dev/audit/ws11a/round2.md#L76-L80)).

### 3.5 See who reached the test

Amended 2026-12-22 by [D4](rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md#d4-complete-walk-forward-metrics). Every recorded evaluation requires
the complete metric set. A missing row on an existing evaluation is
invalid on all strict reads. The states below describe intact records.

Add `wf$candidate_comparison` to live and reopened results beside `folds`, `scores`, `selected` and `degradation`. `summary(wf)` is rejected, since the result already holds its values ([object](../../../R/walk-forward-inspection.R#L54-L77)).

- **Rows.** One per recorded training candidate per fold at the session's selection metric. A session without a recorded metric keeps its candidates with missing scores and a labelled missing criterion. No metric is substituted.
- **Columns.** Session, fold, label, key, both fingerprints, training status and score, selection flag, source and source fold, selection score, and for the selected row the test key, status, score and run ID. Under [Section 3.2](#32-what-a-short-display-must-retain) each row also carries its qualifiers as columns, taken from the session, fold and score rows already loaded. These are the recorded criterion, typed missing where the session records none, and the fold's train and test bounds and opening policy. Role-qualified names keep train and test scope apart. Each score has a state column, described under States. The five valuation flags sit beside the training evaluation on every row and beside the test evaluation on the selected row. A `DONE` evaluation that is frozen or rests on an assumed terminal value still ranks, and its flags must travel beside the ranking ([contract](../contracts.md#contract-promotion-selection-status)). The [score projection](../../../R/valuation-summary.R#L505-L535) already supplies the flags where recorded, and an unrecorded flag stays typed missing. Use the session and both parameter fingerprints to look up settings in the grid on demand. Parameter payloads stay out of this table.
- **Join.** Within session and fold, match `selected_candidate_key` on the train side. Score rows carry no run ID ([schema](../../../R/db-schema-current.R#L214-L229)), so the test side is the fold's test rows, and `test_run_id` only locates the run. Labels, grid position and keys across windows prove nothing. The score key cannot enforce agreement between a fold's train and test rows, and snapshot proof does not authenticate experiment rows. The refusal below checks those links.
- **Refusal.** This restores [seed v2's refusal](rfc_inspection_reporting_api_v0_2_3_seed_v2.md#L224-L234) of ambiguous or missing required links, which the first text of this section narrowed to a second test key. A fold with more than one test key, or more than one row per metric, is damaged evidence. So is a missing or contradictory required link. The first four items below are pending rules and nothing in them is built. The last two describe today's writer and readers.
  - **Recorded test.** A fold that holds any test score row requires its selected training evaluation, exactly one test evaluation and its linked run, whatever the fold status. All three must name the same effective pair of parameter fingerprints. The [writer](../../../R/walk-forward.R#L552-L581) carries both hashes from the selected training row into the test role, and the run records its own pair ([config](../../../R/backtest-config.R#L289-L294)). This covers `DONE` and `PARTIAL` folds and a `FAILED` fold whose test ran. Revision 2 limited the agreement to status `DONE` or `PARTIAL` and missed that last case.
  - **Finished selection.** A fold with status `DONE` or `PARTIAL` and source `train` or `previous` must hold all three. A missing test evaluation or run refuses there, as revision 2 required.
  - **Reads.** Strict reads refuse such a fold before any comparison, degradation or extraction is built. Strict reads are opening a session, the two by-ID readers and candidate extraction. The check uses the score rows already loaded and one run record for each fold with a recorded test. It needs no grid payload on ordinary reads. Under [D2](rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md#L44-L55) the run stays the authority for what executed. Revision 2 said linked-run verification already reads every run the check needs. That was wrong. It [reads a run](../../../R/walk-forward-inspection.R#L560-L575) for `DONE` and `PARTIAL` folds only, so the run of a failed fold with a test is a new read. The writer [stops at the first failed fold](../../../R/walk-forward.R#L261-L265), so an intact session adds at most one.
  - **Legal absence.** Genuine absence stays legal. A [none fold](../../../R/walk-forward.R#L888-L916) runs no test. A fold that failed before selecting records no key. A [failed test invocation](../../../R/walk-forward.R#L735-L747) returns before any test row exists and leaves its selection and an intended run ID with training rows only. That fold stays readable and its run is not required. The run can be recorded as failed ([test](../../../tests/testthat/test-walk-forward-fold-lifecycle.R#L273-L282)), which today's [run reader](../../../R/walk-forward-inspection.R#L520-L525) refuses. A previous fold keeps its current train score and a missing selection score under the [fold rule](../contracts.md#contract-execution-walk-forward-folds).
  - **Present behavior.** Today none of this is checked. Linked-run verification compares session identities only and skips a `FAILED` fold. [Extraction](../../../R/walk-forward-inspection.R#L173-L203) takes the label from the training rows ([label](../../../R/walk-forward-inspection.R#L226)) and both records from the run ([records](../../../R/walk-forward-inspection.R#L296-L297)). It and [degradation](../../../R/walk-forward-inspection.R#L741-L746) take every test row unchecked, and both adopt the same check. Degradation builds a row for [every fold](../../../R/walk-forward-inspection.R#L731-L754) whatever its status. Extraction refuses a failed fold [on status](../../../R/walk-forward-inspection.R#L163-L171). After the test run returns, a [scoring error](../../../R/walk-forward.R#L924-L949) or an [unusable final equity](../../../R/walk-forward.R#L953-L972) gives a failed test evaluation. The [failed fold](../../../R/walk-forward.R#L788-L807) keeps its test rows, selection time, key and run ID, and the session [persists before the error propagates](../../../R/walk-forward.R#L280-L296). On an incomplete run the same faults give a [`PARTIAL` fold](../../../R/walk-forward.R#L759-L787).
  - **Observed.** Stage 8 replaced one fold's selected key on a copy with another admitted candidate's valid training key. The verified open and the extraction succeeded and showed that candidate's name beside the other's quantity and held-out score ([F1](rfc_inspection_reporting_api_v0_2_3_final_review.md#f1--a-single-test-key-can-still-give-the-wrong-candidate)). The focused verification then induced a scoring error on the same fixture. The run was `DONE`, the fold and session were `FAILED` and the writer recorded nine failed test rows under one key. With only the selected training key changed on a verified copy, degradation named the other candidate, the strategy fingerprints disagreed and both by-ID readers succeeded ([residual F1](rfc_inspection_reporting_api_v0_2_3_final_review_v2.md#f1--a-failed-fold-can-have-a-finished-test)).
- **States.** No test, missing score, failed, incomplete, undefined, withheld and zero stay distinct in data and not only in print. Today an absent score row and a present undefined score both read NA through one [lookup](../../../R/walk-forward-inspection.R#L835-L842). The state column beside each score separates an absent evaluation, one that is present with an undefined value and one withheld for incomplete performance under the [completion rule](../contracts.md#contract-persistence-run-discovery). It is derived from the recorded rows, their status and their completion evidence. Where that evidence cannot separate two states the state is unknown and is never guessed. Nothing evaluates an alternative on read.
- **Eager by default.** Scores hold nine metric rows per evaluation ([audit](../../../dev/audit/ws11a/json/README.md#L45-L51)). For intact [nine-metric evaluations](../../../R/walk-forward.R#L997-L1041) the table therefore has one ninth as many rows as the training score rows already in memory. That row count holds for intact evidence only and establishes no memory bound. Record build time and size once on the cut 2 workload. A deviation to an explicit function needs a maintainer decision.
- **Sequence.** Ship with or after [native cut 1](rfc_native_representation_v0_2_3_synthesis.md#35-draws-duplicates-and-replay--q4). Until the previous-selection repair lands, a fallback fold can run another candidate's feature settings, and the table would pair a held-out result with a candidate that did not produce it. Teach `wf$degradation` until then.
- **Labels.** The print names bounds, opening policy, criterion, tie rule and return base. Bounds, opening policy and criterion come from the row's own columns, so a filtered or truncated table still names them. Counts are recomputed on the filtered rows before truncation. The tie rule and return base are fixed package rules stated in help. Per-window returns are never compounded across boundaries ([round 2](../../../dev/audit/ws11a/round2.md#L98-L110)).

### 3.6 Inspect a colleague's file

**`ledgr_walk_forward_list(snapshot)`.** One row per session for the snapshot hash, newest first.

- Columns are character `session_id`, `snapshot_hash`, `status`, `opening_state_policy` and `selection_metric`, UTC `created_at_utc`, integer `n_folds` and logical `invalid_evidence`.
- One grouped fold count, as the [sweep list](../../../R/sweep-persistence.R#L104-L131) does. No scores and no linked-run verification.
- Status and metric sit in `meta_json` until cut 2 ([writer](../../../R/walk-forward.R#L1101-L1112)). The strict parser aborts on damage ([parser](../../../R/walk-forward-inspection.R#L459-L497)), so the list flags a damaged row and leaves its values missing.
- Opening by ID stays strict.

**`ledgr_run_preparation(snapshot, run_id)`.** One row per prepared definition. The name `ledgr_run_features()` is rejected, because the package already tells users that features are pulse-time values ([refusal](../../../R/backtest-results.R#L1369-L1373)).

- Recorded columns come from `run_features`: `run_id`, `feature_id`, `kind`, `history_class`, `input_carry` and `required_fields` as an ordered character vector ([writer](../../../R/run-resume.R#L4-L16)).
- Parameters, output, period, readiness, fingerprint and resolution version join from the stored definition by concrete ID ([definitions](../../../R/backtest-config.R#L244-L283)). Registration versions come from provenance.
- Help labels each column with its source. A custom provider claim stays unverified. Preparation proves neither consultation nor motive ([recorded sources](../../../dev/feature_parity/evidence/ldg3390/README.md#L121-L128)).
- **Three answers.** No declared definitions and no rows is a proven empty set and returns typed zero rows. Declared definitions with no rows on a run that never reached preparation is classed unavailable. Declared definitions with missing rows on a terminal run is an integrity refusal. Rows are written in the attempt transaction before the first pulse ([write](../../../R/run-resume.R#L47-L56)) and only when definitions exist ([runner](../../../R/backtest-runner.R#L531-L546)).
- **Conditional escalation.** If run status and the stored config cannot separate these states on some route, report unavailable there. A stored marker is new storage and goes to the maintainer.
- Run info links to this reader and does not load it.

### 3.7 Routes outside this RFC

These proceed as direct reviewed tickets under current contracts.

- Print methods for the two fallbacks that produced 98 and 567 lines ([inventory](../../../dev/audit/ws11a/inventory.md#fallbacks)), and bounded previews.
- The `time_in_market` error. The registry lacks the name and the subscript fails before the classed abort ([lookup](../../../R/walk-forward-selection.R#L103-L126)).
- The conflicting warm-up and scoring help ([round 2](../../../dev/audit/ws11a/round2.md#L58-L66)).
- History and indicator recipes as WS12 teaching, with three stated limits. `input_carried` describes one cell. A bar-native clock can hide a missing session. A new cutoff can restate prices.

## 4. Rejected alternatives

| Alternative | Reason |
| --- | --- |
| Dedicated readers only (A) and one selector for every report (B) | D1 chose C. |
| A completion exception keeping `ledgr_run_completion()` (seed v1) | D1. It would leave two public routes for one request. |
| `section` as the selector name | `what` matches `ledgr_results()`. |
| Refusing any supplied metric argument on a focused call, defaults included (seed v2) | Depends on call form, breaks forwarding wrappers and protects nothing. |
| A separate `scope` record in the overview (seed v2) | Duplicates `completion` and needs a second producer. |
| A nullable `completion` record list-column (seed v1) | Parallel copy of typed, filterable columns. |
| Keeping only today's seven projected completion columns | Loses windows and exposure evidence the string exposes now. |
| `feature_identity_source` on the diagnostics trace (register) | Redundant with a `NULL` element on the widest table. |
| `detail` as one record column by kind (seed v1) | Why cash differed is a filter and plot question. |
| A recording pulse on explanations (seed v1) | The trace holds no third instant. |
| A reverse lookup argument | The new column answers it in history mode. |
| `summary(wf)` with `folds` and `candidates` (seed v1) | Duplicates `wf$folds`. The result already holds its values. |
| Joining train to test by label, grid position or candidate key | Seeded keys differ by window and unseeded keys recur. |
| Shipping the comparison before native cut 1 | It would show a pairing the fallback did not run. |
| `ledgr_run_features()` as the name, or a field on run info | Reads as values. Run info should not grow with definitions. |
| Retiring `ledgr_walk_forward_scores()`, `ledgr_walk_forward_folds()` or `ledgr_run_promotion_context()` here | D1 retires exactly three exports. These stay pending WS11b. |
| A cache, index, persistent connection or filter argument | Nothing is measured. |
| A multi-series history reader, a new reporting generic, renderers | Outside the freeze. Quarto and Shiny stay future consumers. |
| Evaluating unselected candidates on read, or substituting a similar saved sweep | Inspection never executes research code or guesses a link. |
| A single-test-key check as the whole link refusal (first text of Section 3.5) | It passes a fold whose selected key names another admitted candidate, so one name appears beside another's held-out result (F1). |
| Criterion, bounds and valuation flags in the comparison's print only (first text of Section 3.5) | Section 3.2 requires qualifiers in data. Filtering the table would lose them (F2). |
| `seed_contract` with an optional pulse marker on promotion evidence (register) | It describes today's writer. Native Section 3.5 retires the overload in cut 1 on both scopes (F3). |
| Closing the handle and snapshot as the offline print proof (first text of Section 7) | A closed handle may still read, so the test cannot detect a hidden reread (F4). |
| Fold status `DONE` or `PARTIAL` as the trigger for required agreement (revision 2 text of Section 3.5) | A fold can fail after its test ran and keep its test rows. Degradation then shows one candidate's name beside another's failed test (residual F1). |
| Requiring a linked run on every fold that records a selection | A failed test invocation legitimately leaves training rows and an intended run ID only. |

## 5. Answers to seed v2 Section 7

| Question | Answer |
| --- | --- |
| Q1 · Destinations, collisions, unavailable evidence | All 45 fields have public destinations or internal status under Section 3.3. D2 adds separate session evidence. Each receiving cut owes value parity. |
| Q2 · Focused proofs and the attempt-time association | Yes. Each focused read dispatches before the overview hold, keeps its own boundary and refusals and returns a value identical to the overview component. The minimum evidence for attempt time is a count of execution rows per decision in the rows already decoded, with a refusal above one. No fold invariant has to be proved first. |
| Q3 · Recorded facts against new storage | Existing facts support comparison, discovery and preparation subject to the stated proofs. D2 requires new session grid evidence. A preparation marker goes to the maintainer only if the state matrix fails. |
| Q4 · Measurement and owners | One measurement under the [spike protocol](../spike_protocol.md), on one availability-aware run and one multi-fold session. Section 7 names its four counters, the outcomes that would change a shape and the owners. |

## 6. Choice for the maintainer

**Choice 1 · Resolved for B.** The [score rows](../../../R/db-schema-current.R#L214-L229)
carry labels, fingerprints and scores. Today's session cannot generally
[recover the grid](../../../dev/audit/ws11a/round2.md#L140-L143). The linked
test run still supplies the settings of an executed selection.

- **A · Leave them unavailable in v0.3.0.** The comparison shows label, both fingerprints and scores, with `params` and `feature_params` marked unavailable and a stated reason. The author still holds the grid.
- **B · Store them.** Add a session grid owner to the native parameter relation and make the complete effective search space inspectable on a copy.

Claude originally recommended A because the exercises did not require these
values and the first native cut already carries a release blocker. The
maintainer chose [B](rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md#d2-retain-the-effective-walk-forward-grid) for portable research. Without the settings,
a recipient cannot reliably relate scores to lookback periods, thresholds or
other search dimensions.

The [native amendment](rfc_native_representation_v0_2_3_synthesis.md#13-portable-walk-forward-grids) places the storage and explicit reader in
native cut 2. The grid returns `session_id`, `candidate_label`, `params_hash`,
`feature_params_hash`, `params` and `feature_params`. The last two are native
list-columns. Use the complete admitted grid even on a partial session.
Keep declarations distinct from scored rows. Access requires no strategy
code, original grid, saved sweep or external sidecar. Retain the existing
selection and execution boundaries.

**[D3](rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md#d3-separate-reconciliation).** Use `ledgr_walk_forward_grid(snapshot, session_id)`. Return a
tibble in recorded admission order with the six columns above in that
order. Print the session once, admitted count, labels, compact settings
and abbreviated fingerprints within the display limit. Keep the complete
values available by ordinary selection. Join by session and both full
fingerprints. Display order, shortened hashes and labels have no identity
weight. Ordinary opening, listing, comparison and their prints load no
grid payload. Verify the grid only on its explicit route, retaining the
separate session and linked-run checks.

## 7. Proof and measurement before the cut

**Proof for accepted scope.**

1. **Component parity.** `identical()` between each focused read and the overview component, live and reopened, on ordinary, stopped, incomplete and inapplicable runs.
2. **Selector refusals.** Unknown, abbreviated, NA, empty and multiple values of `what`, unused dots, a `metrics` value other than `"standard"` supplied by name and by position, and a non-NULL `metric_context` or `risk_free_rate` on a focused call. Each fires before a connection opens. The forwarded defaults `"standard"`, `NULL` and `NULL` pass on every focused read, by name and by position.
3. **Offline print.** Assignment prints nothing. Reprinting a saved summary enters the store zero times, counted as connection entries, snapshot proofs and decoder entries. It also prints unchanged with its store unavailable. Closing the handle and snapshot proves neither, because a closed handle may still read ([contract](../contracts.md#contract-persistence-durability)). Today's reading method printed 60 lines after both closes ([Stage 8](rfc_inspection_reporting_api_v0_2_3_final_review.md#independent-checks-and-limits)).
4. **Independent failure.** With a damaged source, each focused read keeps its own refusal, and a focused read whose sources are intact succeeds while the overview refuses.
5. **Explanation.** One execution row publishes its time. None gives a missing time. A planted second row refuses. The witness covers repeated attempts, a stop session and a carried boundary.
6. **Comparison.** Seeded and unseeded sessions, a previous-selection fold, a fold with no selection, a failed test and a zero result. A planted second test key refuses. So does the Stage 8 wrong-key witness, in which a fold's selected key is replaced by another admitted candidate's valid training key, and so does a missing required link. Each refuses on opening, on both by-ID readers and on extraction, before any table is built. A none fold, a failed test invocation with training rows only and a previous fold with its current train score and missing selection score all still open. A fold that failed after its test ran is covered as well. The fault is induced in memory after the run executes, as in the [focused control](rfc_inspection_reporting_api_v0_2_3_final_review_v2.md#evidence-and-limits), and the package writes the failure evidence. The intact record stays readable on opening and on both by-ID readers. On its copy the same wrong-key change refuses, and so does a missing linked run. Each refuses on opening and on both by-ID readers before any table is built. Extraction returns no candidate from a failed fold in any of these cases. A failed invocation whose intended run is recorded as failed still opens. A filtered and truncated comparison that holds one assumption-backed evaluation and one with absent evidence keeps criterion, bounds, train and test scope, valuation flags and score states on its rows. It refuses a missing metric row on a recorded evaluation ([D4](rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md#d4-complete-walk-forward-metrics)). It separates no evaluation from an undefined and a withheld score, keeps unknowns and recomputes its counts. No evaluation runs.
7. **Readers on a copy.** A verified copy without research dependencies shows unchanged file bytes, released connections, no callback and no repair. The preparation reader returns each of its three answers.
8. **Unchanged economics.** No change here touches fills, equity or identity.
9. **Displays.** Replay the [gallery](../../../dev/audit/ws11a/gallery.md) at 80 and 120 columns, live and reopened, and record each before-and-after display and caller disposition in WS11a before WS11b.
10. **Grid.** Apply the [native grid proofs](rfc_native_representation_v0_2_3_synthesis.md#13-portable-walk-forward-grids) to publication, retrieval, damaged evidence and a copied file. Include storage and read costs in the existing measurement.
11. **[D3 reconciliation](rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md#d3-separate-reconciliation).** Compare directly projected rows with the complete original evidence, live, reopened and copied, including exact types, empty results, missing or ambiguous required values and sequence links. Verify a narrow read with no expansion of unrelated decisions. Exercise a long single-name run and a broad portfolio. Measure the trace and the separate read independently. Keep the full diagnostic integrity checks.

**Measurement.** Record connection entries, snapshot proofs, decoder entries and rows decoded against rows used, cold and repeated, with elapsed time and memory for the record. These are evidence and no gate.

| Read | Outcome that changes something | Owner |
| --- | --- | --- |
| Each focused read against the overview | A focused read that enters a source outside its own boundary fails D1's third test. Fix dispatch before that topic ships. No shape change. | Inspection cut |
| Overview inside its hold | More than one snapshot proof, or rows decoded that no component uses, is routed with the numbers. No shape change. | WS3 and WS9 |
| Two successive point explanations | The explanation builds full terminal evidence and uses two fields ([build](../../../R/availability-results.R#L1-L31), [use](../../../R/availability-results.R#L794-L800)). Narrow it only with refusal parity shown. | WS3 and WS9 |
| Full diagnostics and direct reconciliation | [D3 evidence](../../../dev/spikes/inspection_cost/observations/notes.md) triggered the maintainer return. Measure both final reads and retained memory against the same controls. Preserve the narrow trace. | Native cut 2 |
| Building `wf$candidate_comparison` at 1,000 candidates | Eager stands unless the maintainer decides otherwise on the recorded numbers. | Native cut 1 or later |
| By-ID walk-forward readers against one open | Values matched on the probe. Equal work is unproved. Both exports stay pending WS11b. | WS11b |

## 8. Contracts to amend on implementation

| Rule group | Change |
| --- | --- |
| [Result reads](../contracts.md#contract-result-read-surfaces) | `summary(bt)` returns a value whose print performs no I/O. Add the focused reads to the snapshot-proven list with their boundaries. Add `execution_ts_utc` and the ambiguity refusal. Correct the sentence that says the explanation uses the full `as_tibble()` path. It uses filtered reads under the same decoder ([audit](../../../dev/audit/ws11a/README.md)). |
| [Completion and valuation](../contracts.md#contract-result-completion-and-valuation) | Name `summary(bt, what = "completion")$insufficient_cash_count`. The overview carries the count through `completion`. Run info, metrics and inventory still do not acquire it. |
| [Selection status](../contracts.md#contract-promotion-selection-status) and [completion evidence](../contracts.md#contract-persistence-completion-evidence) | The completion block replaces `completion_json` in place. This supplies the names the [native map](rfc_native_representation_v0_2_3_synthesis.md#8-contracts-and-versions-to-amend) was waiting for. |
| Diagnostic reads in [result reads](../contracts.md#contract-result-read-surfaces) | [D3](rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md#d3-separate-reconciliation) adds the eighth raw result for reconciliation. Preserve logical rows, sequence and residual `detail` and `feature_identity`. Update both selector lists and candidate retention documentation. |
| [Walk-forward folds](../contracts.md#contract-execution-walk-forward-folds) | The comparison's join rule, the single-test-key refusal and the required-link agreement of Section 3.5, with the legal absences. The agreement applies to every recorded test, including one on a `FAILED` fold. The rule for a previous fold's train score and missing selection score does not change. |
| [Execution identity](../contracts.md#contract-execution-identity) | Correct the `candidate_key` sentence at contract lines 805 to 807. The [key builder](../../../R/walk-forward-identity.R#L143-L162) binds the derived execution seed and takes no fold or role input of its own. Fold and role need not produce different keys, and an unseeded session repeats them ([round 2](../../../dev/audit/ws11a/round2.md#L112-L120)). Identity help carries the same overstatement. |
| [Current format](../contracts.md#contract-persistence-current-format) | `run_features` gains its public reader and the three answers. The session inventory reads without verifying linked runs. |
| [Store](../contracts.md#contract-persistence-current-format), [session lifecycle](../contracts.md#contract-persistence-run-lifecycle) and [reads](../contracts.md#contract-result-read-surfaces) | Bind the complete effective grid to the session, keep test execution inputs with the run and expose the grid explicitly under D2. |
| [Calendar](../contracts.md#contract-availability-activation-and-calendar), [price basis](../contracts.md#contract-availability-units-and-universe), [availability disclosure](../contracts.md#contract-availability-disclosure), [fold evidence](../contracts.md#contract-persistence-fold-evidence) and [corporate actions and valuation](../contracts.md#contract-result-corporate-actions) | Retarget every mention of `ledgr_valuation_summary()` and `ledgr_corporate_action_summary()` to `summary(bt, what = "valuation")` and `summary(bt, what = "actions")`. The mentions sit at contract lines 1367, 1405, 1468, 1961 and 3470 to 3526. The rules and field names do not change. |
| [Run discovery](../contracts.md#contract-persistence-run-discovery) | At contract lines 2070 to 2086 the inventory's `schedule_json` column gives way to the `strategy_schedule` list-column of declarations when its native cut lands. `schedule_evidence_invalid` stays, and a flagged row offers no usable declaration. The hash, the counts and the refusals on detail routes do not change. |

`decisions.md` and the [pipeline](README.md#inspection-reporting-api) are updated at acceptance.

## 9. Open questions promoted to the spec cut

D3 settles items 7 and 8 for native cut 2. Carry the accepted
[inspection recommendations](../../../dev/spikes/inspection_cost/inspection_choices.md#ws11a-follow-through)
into the WS11a specification for items 1–6. Gallery, state and caller
proofs remain due there.

1. Use `first_insufficient_cash_instrument_id` and `first_insufficient_cash_decision_ts_utc` on the completion value and `ledgr_sizing_summary` for sizing.
2. Fix the overview's print layout from the WS11a before-and-after displays.
3. Use `ledgr_invalid_summary_what` inheriting `ledgr_invalid_args` and `ledgr_run_preparation_unavailable` for unavailable preparation. Document them as the [gate](../contracts.md#contract-verification-store-and-codebase-gates) requires.
4. Use `ledgr_candidate_comparison` and `ledgr_walk_forward_sessions` tibble subclasses. Carry the recommended column order and score states into WS11a. Verify the complete role-qualified and missing-state rules under Sections 3.5–3.6 beyond the intact prototype.
5. Confirm the preparation state matrix on every run status and route.
6. Enumerate every caller of the three retired exports and every `summary(` site that relied on printing.
7. Resolved by [D3](rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md#d3-separate-reconciliation). Land `execution_ts_utc`, `feature_identity`, `feature_identity_source` and the compact `ledgr_run_explanation` tibble subclass together in native cut 2. Section 3.4 binds all execution-derived fields.
8. Resolved by D3. Use `ledgr_walk_forward_grid(snapshot, session_id)` with the presentation in [Section 6](#6-choice-for-the-maintainer). D2 fixes content and access.

## 10. Future obligations and horizon

**Accepted obligations, for the pipeline.** [Amendment 2, 2026-12-28](#public-workflow-audit) adds a question to WS11b and a handoff to WS12.

- **D2, accepted separately.** [Native cut 2](rfc_native_representation_v0_2_3_synthesis.md#13-portable-walk-forward-grids) owns the session grid and explicit read. WS12 teaches which inputs a copy discloses and WS13 checks the handoff.
- **Native names discharged.** On acceptance, Section 3.3 satisfies the [inspection-names obligation](README.md#native-representation). Each native cut then proves parity for the fields it moves.
- **WS11b.** Settle the two by-ID walk-forward readers, the experiment-bound promotion reader and the `strategy_identity` alignment, with a working replacement for any removal.
- **WS12.** Teach the summary value, the four focused reads, the guarded reverse recipe, the comparison table and the handoff readers.
- **WS13.** Repeat the copied-file handoff with the new readers.

**Speculative, horizon only.** A multi-series history reader. A reverse-lookup argument. Filters or keyed reads for large traces. [Quarto](../horizon.md#h137) and [Shiny](../horizon.md#h067) consumers. None of this is authorized.

<a id="ws12-workflow-evidence"></a>
**WS12 evidence, 2026-12-29.** The [executed WS12 examples](../ledgr_roadmap.md#ws12-workflow-evidence) add evidence on three questions: explaining an individual execution or refusal in economic terms, the vocabulary of related results and the meaning of public joins, and reusing inspected evidence in analysis. [H141](../horizon.md#h141), [H001](../horizon.md#h001) and the [v0.3.1 review](../ledgr_roadmap.md#research-read-followups) take these up. The decisions, scope, result contracts and implementation obligations of this synthesis stand. The RFC does not reopen.

## 11. Disclosures for NEWS

- `ledgr_run_completion()`, `ledgr_valuation_summary()` and `ledgr_corporate_action_summary()` are removed. Use `summary(bt, what = )` with `"completion"`, `"valuation"` or `"actions"`. No aliases.
- `summary(bt)` returns a `ledgr_backtest_summary` value. It prints at top level and no longer prints when assigned or called inside a function or loop. Use `print(summary(bt))` there.
- `summary(bt)` refuses unused arguments that it used to ignore.
- `summary(bt, what = "sizing")` exposes sizing evidence as a documented value.
- `ledgr_run_explain()` gains `execution_ts_utc`, a compact print and a refusal for an ambiguous execution association.
- New `wf$candidate_comparison`, `ledgr_walk_forward_list()` and `ledgr_run_preparation()`.
- Under [D3](rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md#d3-separate-reconciliation) use `ledgr_results(bt, "reconciliation")` for cash and exposure. Join diagnostics by `run_id` and `diagnostic_seq`. Use `ledgr_walk_forward_grid(snapshot, session_id)` for all admitted settings, including those never tested. Disclose what sharing the file reveals.
- Public text columns give way to the typed names in Section 3.3 as each native cut lands.
- Opening a walk-forward session, reading its scores or folds by ID and extracting a candidate refuse a fold whose selected training evaluation, test evaluation and linked run are missing where required or disagree on the candidate.
- With native cut 1, `seed_contract` gives way to `candidate_seed_contract` and `pulse_seed_contract` on sweeps, candidates, reproduction keys and promotion evidence.
- Sharing a session includes the settings of every admitted candidate, even those never selected. The grid cannot supply unobserved test results or the author's environment.

## 12. Verification limits

- I executed nothing. The gallery, the four exercises and both probes were not rerun.
- The register was spot-checked and not verified row by row. I read the completion, run-list, diagnostics, explanation, sizing, valuation, alias-map, walk-forward and `run_features` code it cites. The snapshot-side rows in its Sections 4 and 7 were not checked against code.
- Uniqueness of execution rows per instrument and decision is not established. Section 3.4 is designed to be safe without it.
- I did not confirm that the stored config's definitions equal the resolved feature set on every route. Section 3.6 carries the fallback.
- The counts of 96 and 95 come from pattern searches and are upper bounds.
- The one-ninth row count for the comparison table follows from the score layout for intact nine-metric evaluations. It was not measured and bounds no memory.
- I did not read `gallery.md`, the full inventory, the vignettes beyond cited lines or the tests beyond one case.
- The claim that `what` cannot be partially matched rests on R's argument matching rules and was not run.
- Human usability, unaided discovery and speed at scale remain unmeasured, as every stage of this cycle says.
- **Revision 2.** I executed nothing in this revision. The F1 witness, the 60-line reprint control, the scratch method that put `wh` in the dots and the rerun of both probes are the [Stage 8 review's](rfc_inspection_reporting_api_v0_2_3_final_review.md#independent-checks-and-limits) recorded checks on Windows R 4.6.1. That review states its own limits, which stand.
- Every correction in this revision is unbuilt and unverified. The required-link refusal, the qualifier and state columns, the retained `metrics` refusal, the zero-entry reprint and the seed markers await focused verification, maintainer acceptance and the receiving cuts.
- For this revision I read the walk-forward writer, the test identity, linked-run verification, extraction, degradation, the score lookup, the key builder, the completion producer and projection, the promotion writer, the reproduction key and the seed validation. I ran none of them.
- By code reading the score rows and the run config hash their records through one helper ([scores](../../../R/walk-forward.R#L497-L498), [config](../../../R/backtest-config.R#L187-L188)). Stage 8 observed matching strategy fingerprints on the unchanged control and disagreeing ones on the witness. Equality of the feature fingerprint on a real session was not observed. After native cut 1 both sides are the admitted fingerprints.
- Which folds require links follows from the writer's fold states and from the folds that linked-run verification reads today. `INTERRUPTED` folds were not traced.
- I did not trace how a training evaluation records a withheld score. The state rule in Section 3.5 names its evidence and keeps unknown where that evidence is silent.
- The contract lines in Section 8 are those the Stage 8 review lists. A search of `contracts.md` for the three retired names found no further mention. Help, vignettes and tests were not searched again.
- The marker names in the register reuse the pair a walk-forward session records today. They have not run on a sweep, a reproduction key or a promotion audit.
- **Revision 3.** I executed nothing in this revision. The induced scoring failure and its single-key change are the [focused Stage 8 verification's](rfc_inspection_reporting_api_v0_2_3_final_review_v2.md#evidence-and-limits) recorded checks on Windows R 4.6.1. That review states its own limits, which stand.
- The revision 3 correction is unbuilt and unverified. It awaits F1-only verification, maintainer acceptance and the receiving cut.
- For this revision I read the fold writer's exits, the session loop and write, the run reuse rule, the session read, linked-run verification, the run reader, the selected rows, degradation, extraction and one lifecycle test. I ran none of them.
- This replaces the earlier limit that derived the folds requiring links from those linked-run verification reads today. That derivation missed a failed fold with a test. By reading, the writer gives a fold row status `DONE`, `PARTIAL` or `FAILED` only, and the [interrupt handler](../../../R/walk-forward.R#L221-L229) breaks before appending a fold. The schema also [admits](../../../R/db-schema-current.R#L209) `INTERRUPTED` on a fold. No such fold was observed.
- The observed failure had source `train`, a seeded one-fold fixture and a `DONE` run. A previous-sourced failure, the unusable final equity exit and an unseeded session were not observed. I did not trace every status a returned test run can hold, and today's run reader accepts `DONE` and `INCOMPLETE` only. Proof 6 keeps the intact failure readable, so a legitimate run that reader rejects would surface there. Errors raised elsewhere after execution, such as while building the carried opening, were not traced.
- On a training-only failure no record that must exist can contradict the selected key. A changed key there would still name another candidate in degradation beside a missing test value. F1 as accepted keeps that fold legal, and this revision does not address it.

<a id="public-workflow-audit"></a>
## Amendment 2 · Using the inspected result in R, 2026-12-28

In [WS11b](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws11b-public-workflows),
follow each of the six tasks beyond the display. Start with the integrated
public result. Can a reader find and reuse the right evidence without
guessing how records fit together? A documented field is a valid answer.
For example, follow the comparison's fold and linked run even when an
earlier fold has no test. Check who owns the opened run. For a sweep,
verify what a plot omits and which ordered population a selection retains.

Send the working calls and any limitations to [R2](rfc_documentation_roles_v0_2_3_synthesis.md#public-workflow-teaching).
Record defects or deferrals in the same review under the [scope freeze](../ledgr_roadmap.md#scope-freeze).
The [separate M1 decision](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-65)
owns review selection. The audit authorizes no new reader or retirement.

| Target | Addressed passage | Disposition | Replacement or retained address |
| --- | --- | --- | --- |
| This synthesis | Section 10, WS11b and WS12 handoff | Amended | [Public workflow audit](#public-workflow-audit) |
| This synthesis | Reader behaviour and evidence | Unchanged | [Section 3](#3-decisions) and [Section 7](#7-proof-and-measurement-before-the-cut) |
