# Inspection and reporting in R · Response

RFC Stage 3 · Type 2 response · Claude Fable 5.2 · Record date 2026-12-22 · v0.3.0, retained v0.2.3 packet on `release/v0.3.0` at `90fd1b91` plus working files.

Responds to [seed v1](rfc_inspection_reporting_api_v0_2_3_seed.md). Codex drafted the brief for the maintainer. The maintainer accepted the [Type 2 framing](../rfc_cycle.md#briefs) on 2026-12-22 and asked [Stage 4](rfc_inspection_reporting_api_v0_2_3_response_review.md) to challenge F1. The seed is by Codex and this response by Claude, which satisfies rotation. I executed nothing. Statements about current code rest on the cited lines. The last section lists what that leaves open.

## Disposition

**REVISE. A seed v2 is warranted.** The first view and the evidence are right. The largest public change answers a problem the evidence does not show.

Round 2 found that researchers could reconcile trades and scores and struggled to tell which observations, choices, dates and account a number belonged to ([round 2](../../../dev/audit/ws11a/round2.md#L9-L12)). No exercise and no gallery case reports difficulty finding or calling the valuation or corporate-action reader. The `section` selector and the export contraction rename working readers and leave the demonstrated obstacles where they are.

| Seed proposal | Disposition | Finding |
| --- | --- | --- |
| `section` argument and removal of two exports | Reject | 1 |
| Visible, reusable `summary(bt)` | Accept with four conditions | 2 |
| Outcome first, limitation beside the number, specific next call | Accept with corrections | 3 |
| Section 4 names and shapes | Change four and complete the register | 4 |
| `execution_ts_utc` and a compact print on the explanation | Accept. Drop the recording pulse and the reverse argument | 5 |
| `summary(wf)` fold comparison | Accept the table, change the vehicle, sequence after cut 1 | 6 |
| `ledgr_walk_forward_list()` and `ledgr_run_features()` | Accept both readers with changes | 7 |
| Cost and proof plan | Narrow to four counters and two corrections | 8 |
| One RFC for everything | Split by route | 9 |

## Findings

### 1. Reject the `section` selector and keep the three readers

**Workflow.** A researcher checks one run's valuation, corporate actions or completion in a script, live or reopened.

**Evidence.** Each answer already has one producer. Print and summary call the two exported readers ([print](../../../R/backtest-results.R#L665-L666), [summary](../../../R/backtest-results.R#L865-L870)) and one internal completion producer ([details](../../../R/availability-results.R#L156-L185)). The readers already scope their work. Valuation returns the inapplicable case before any connection opens ([early return](../../../R/valuation-summary.R#L59-L61)). The real callers are short ([terminal outcomes](../../../vignettes/survivorship-bias.qmd#L1071-L1072), [reopened equality](../../../vignettes/survivorship-bias.qmd#L1197), [valuation](../../../vignettes/missing-data-and-sessions.qmd#L498)).

**What the selector costs.**

- The return class of one call depends on a string.
- The field documentation of two values moves from its own help topic to a method page ([valuation](../../../R/valuation-summary.R#L1-L52), [actions](../../../R/corporate-action-results.R#L400-L431)). Existing pointers lose their target ([run list help](../../../R/run-store.R#L865), [print pointer](../../../R/corporate-action-results.R#L716)).
- The refusal matrix for metric arguments against sections exists only because of the selector.
- Afterwards completion has two routes, valuation and actions one each, and metrics two. The seed asks reviewers to challenge an overlap that the selector creates ([seed](rfc_inspection_reporting_api_v0_2_3_seed.md#L85-L94)).
- Every caller gets longer and none gains a capability.

**The stated reason does not need a removal.** The `con` argument is documented as internal ([valuation](../../../R/valuation-summary.R#L49-L50), [actions](../../../R/corporate-action-results.R#L428-L429)). A search of `R/` found no call that passes it to either reader. Remove the argument from the two exported signatures and keep the exports. I did not search tests.

**Recommendation.** Keep `ledgr_run_completion()`, `ledgr_valuation_summary()` and `ledgr_corporate_action_summary()`. Add no `section`. Sizing is internal today ([reader](../../../R/sizing-evidence.R#L158-L212)). Expose it as `summary(bt)$sizing` and export a focused reader only when a caller needs one.

**If any exports leave, three have a better case.** `ledgr_walk_forward_scores()` and `ledgr_walk_forward_folds()` return elements of the same verified session read that `ledgr_walk_forward_open()` returns, at the same cost ([readers](../../../R/walk-forward-inspection.R#L51-L95)). `ledgr_run_promotion_context(exp, run_id)` needs an experiment object, which a recipient of a copy has no reason to build. `ledgr_run_info(s, id)$promotion_context` returns the same fetch ([by ID](../../../R/promotion-context.R#L392-L402), [run info](../../../R/run-store.R#L1042)). Guide counts are low for all three ([inventory](../../../dev/audit/ws11a/inventory.md#L215)) and justify nothing alone. These are candidates for WS11b and the maintainer.

### 2. Accept the visible summary value, with four conditions

Today the method prints while it reads and returns the handle invisibly ([method](../../../R/backtest-results.R#L834-L958)). Its own help sends value users elsewhere ([return note](../../../R/backtest-results.R#L758-L760)). A classed list with a print method is ordinary R. It gives a script, a report and an explorer one value, and it makes a reprint free (finding 8).

1. **One producer.** Each component is the value its reader returns, checked with `identical()` live and reopened. Then `s$valuation` and `ledgr_valuation_summary(bt)` cannot drift.
2. **Withheld survives subsetting.** The withheld names and reason live in attributes of the metrics list ([attributes](../../../R/backtest-results.R#L442-L446)). `unlist()` and `[` drop attributes. Carry both as fields.
3. **Context is recorded.** The value names the run and the metric context actually used, since two arguments can override the stored one ([arguments](../../../R/backtest-results.R#L834-L838)).
4. **The source boundary is stated.** The overview needs the verified snapshot. `ledgr_compute_metrics()` uses local evidence alone ([contract](../contracts.md#L3328-L3340)). `s$metrics` is no replacement where the source is unavailable. Keep both and say so in help.

**Caller cost.** A call below top level stops printing. That covers loops, functions and tests that capture output from an unprinted call. A pattern search found 95 `summary(` sites in 30 guide and test files. The pattern also matches other classes, so the count is an upper bound. Each site needs a look before the cut. No alias.

### 3. The first view is right. Four corrections

- **The hint is free, and it needs the time.** The cash count already decodes the refusal rows ([count](../../../R/availability-results.R#L180-L182)). The instrument and decision time of the first refusal are in hand with no further query. Without a time the call returns every retained decision for the instrument ([history mode](../../../R/availability-results.R#L660-L665)). The seed's example omits it ([seed](rfc_inspection_reporting_api_v0_2_3_seed.md#L19-L20)).
- **Final exposure needs no new read.** Sizing already computes it ([exposure](../../../R/sizing-evidence.R#L200-L210)).
- **The handle print is not cheap.** Each autoprint proves the snapshot and rebuilds actions, valuation, sizing and completion ([reads](../../../R/backtest-results.R#L659-L673)). A print that performs no I/O is possible for the summary value and impossible for the handle. Say so and add no reads to the handle print.
- **The lead adds to contracted lines.** The count is disclosed once, including zero and unavailable ([contract](../contracts.md#L3403-L3416)). A compact lead may reorder. It may not omit.

**What must survive narrowing, truncation and assignment.**

1. Completeness with achieved and requested windows, beside any return.
2. Withheld, missing, unavailable, inapplicable and genuine zero as distinct values.
3. A stop ahead of the pre-stop mark state.
4. The cash refusal count with zero and unavailable distinct.
5. The four fidelity states and whether an event source was supplied.
6. The five valuation flags and assumed terminal outcomes.
7. Selection counts recomputed on the filtered object.
8. Scope, including inapplicability.

The explanation is the model. Every row carries `completion_status` and `complete_performance` ([columns](../../../R/availability-results.R#L829-L830)). A compact answer meets its obligations when the qualifier travels as data in the returned value. A qualifier that exists only in print or in an attribute does not survive assignment.

### 4. Section 4 has four concrete problems and owes a complete register

The native synthesis makes these names a precondition for cut 2 ([obligation](rfc_native_representation_v0_2_3_synthesis.md#L324), [Section 3.6](rfc_native_representation_v0_2_3_synthesis.md#L162)). The seed offers seven prose rows over a 45-field register and defers the rest until before removal ([seed](rfc_inspection_reporting_api_v0_2_3_seed.md#L148-L153)). That hands the decision back to the cut this RFC exists to constrain. Seed v2 should carry one row per exposed field of the [register](../../../dev/audit/ws11a/json/README.md#3--field-register) with its R name, type and missing-state rule.

1. **Completion has two vocabularies.** The stored record says `intended_start_utc`, `intended_end_utc` and `intended_terminal_status` ([record](../../../R/availability-economics.R#L363-L376)). The public value says `requested_start_utc`, `requested_end_utc` and `completion_status` ([value](../../../R/availability-results.R#L82-L94)). A record column decoded from storage would publish the second set beside the first.
2. **The `completion` list-column is a parallel copy.** Everything selection disclosure needs is already projected as typed columns ([projection](../../../R/valuation-summary.R#L505-L536)). The run list already carries eleven typed completion columns, including `completion_evidence_available` ([columns](../../../R/run-store.R#L905-L929)). Use those names on sweep and walk-forward rows. The availability flag, typed missing values and `FALSE` keep an absent record, a missing field and false apart, and the columns stay filterable. Reject the nullable record column. The contract text that names `completion_json` is already mapped for amendment ([map](rfc_native_representation_v0_2_3_synthesis.md#L295)).
3. **`config` already exists on the handle with another shape.** `bt$config` keeps inner plan strings ([audit](../../../dev/audit/ws11a/json/README.md#L63)). Readers attach a runtime location to a decoded config ([example](../../../R/walk-forward-inspection.R#L537-L538)), while the durable config omits both paths ([contract](../contracts.md#L1850-L1852)). Name one location-free projection and say whether the handle field is that projection or internal. I did not establish whether `bt$config` is documented as public.
4. **`detail` as a record column sits on a typed trace.** The diagnostics contract promises column order and types ([contract](../contracts.md#L3360-L3367)). The synthesis binds reconciliation to six typed numbers and a basis at the diagnostic sequence ([Section 3.6](rfc_native_representation_v0_2_3_synthesis.md#L158)). Why cash differed is a filter and plot question. Typed columns answer it directly, and a record by kind needs unnesting first. Decide at the layout probe, and keep a record column only for the residual stop, risk and fault kinds.

**Repeated heavyweight records.** Feature identity was absent in all 60 physical rows and was one distinct value over twelve explanation rows ([audit](../../../dev/audit/ws11a/json/README.md#L38-L44)). The reader fills it silently from config ([fallback](../../../R/availability-results.R#L807-L809)). Accept `feature_identity_source`. Return the structured identity once per distinct set and key it from the rows. Promotion alternatives repeat provenance and the risk plan per row ([writer](../../../R/promotion-context.R#L242-L267)). Keep them reachable, fix the print, and let the cut 2 layout probe decide whether storage holds them once.

**One pairing to document.** Run info publishes `strategy_params_hash` beside the record D15 names `params` ([fields](../../../R/run-store.R#L115-L118)). D15 stands. The pairing needs one sentence in help.

### 5. Add `execution_ts_utc`. Drop the recording pulse and the reverse argument

**Attempt time. Accept.** The explanation already reads the linked execution rows and matches them on decision time ([match](../../../R/availability-results.R#L784-L793)). The filtered decode already includes them ([window](../../../R/diagnostic-decoder.R#L720-L723)). The column costs no read. It is missing under the `no_action` default.

**One condition.** `match()` takes the first execution row per decision time. I did not establish that an instrument has at most one execution diagnostic per decision. State that invariant in the cut or refuse an ambiguous match, as the function already does for duplicate intent ([refusal](../../../R/availability-results.R#L744-L749)).

**Recording pulse. Drop it here.** Trace integrity requires every stored row's recording time to equal its decision time ([check](../../../R/diagnostic-decoder.R#L363-L364)). The trace holds no third instant. The recording pulse is a derived column on fills ([contract](../contracts.md#L3427-L3436)) and is undefined for an attempt that did not fill. Point to fills.

**Reverse lookup. No argument.** With the new column, history mode answers the reverse question for one instrument through the filtered read, as `why[why$execution_ts_utc == t, ]`. The seed's recipe goes through the full diagnostics table, which decodes the whole trace ([read](../../../R/backtest-results.R#L1223-L1226)). Teach the history form first. This is inference from code. For the other leg in Q7, teach the portfolio rows at one decision time, since an explanation covers one instrument by design.

**Compact print. Accept** as a tibble subclass. Guides subset the result by column name ([caller](../../../vignettes/experiment-store.qmd#L476-L477)) and that must keep working.

**History recipes.** Adequate as teaching on the Round 2 evidence, provided the recipe states three things. `input_carried` describes the cell and says nothing about earlier inputs in its window. On a bar-native clock a missing session can be invisible ([round 2](../../../dev/audit/ws11a/round2.md#L45-L47)), so the recipe cannot show a gap there. A new cutoff can restate prices. Repair the conflicting help first. Deferring a multi-series reader is right. I ran neither recipe.

### 6. Fold comparison. Right table, simpler vehicle, later sequence

**It is derivable in memory.** Score rows carry label, both parameter hashes, window, status and nine metrics ([rows](../../../R/walk-forward.R#L997-L1041)). Fold rows carry the selected key, the test run and the source ([schema](../../../R/db-schema-current.R#L195-L213)). Live and reopened objects hold both ([live](../../../R/walk-forward.R#L313-L321), [reopened](../../../R/walk-forward-inspection.R#L61-L62)).

**Vehicle.** `summary(wf)$folds` would duplicate `wf$folds`. The object already carries the derived `degradation` and `selected`. Add one derived table beside them and improve `print(wf)`. A backtest needs `summary()` because its handle points at a store. A walk-forward result already holds its values.

**Key correction.** Score rows have no run ID ([schema](../../../R/db-schema-current.R#L214-L229)). `test_run_id` sits on the fold row. The test side is the fold's test-window rows, and current code takes all of them without checking for one key ([extraction](../../../R/walk-forward-inspection.R#L180-L185), [degradation](../../../R/walk-forward-inspection.R#L741-L746)). The table must refuse a fold with more than one test key. The rest of the seed's join rule is right, and the seed-dependent key supports it ([key](../../../R/walk-forward-identity.R#L143-L162)).

**Sequence after cut 1.** Under the default `previous`, today's fallback can run another candidate's feature settings by grid order ([current behavior](rfc_native_representation_v0_2_3_synthesis.md#L42)). The repair is bound to cut 1 ([Section 3.5](rfc_native_representation_v0_2_3_synthesis.md#L152)). Before it lands, the table would pair a held-out result with a candidate that did not produce it, in the display a researcher will trust most. The two hashes on score rows are also the PARAM-1 hashes. Ship the table with or after cut 1. Until then teach `wf$degradation`.

**Absent evidence.** A walk-forward session stores no parameters for rejected candidates, and cut 1 adds no owner for them ([owners](rfc_native_representation_v0_2_3_synthesis.md#L117)). The smallest honest answer is label and fingerprint, with `params` missing and a stated reason. Storing them means a new owner in the parameter relation. That is a product choice for the maintainer and outside this RFC.

**Two small items.** Route the `time_in_market` error as a direct ticket. By reading, the lookup subscripts a named vector before the classed abort can fire ([lookup](../../../R/walk-forward-selection.R#L117-L126)). Show the tie rule where it applies. Ties go to the smallest key ([tie](../../../R/walk-forward-selection.R#L176-L181)), which is deterministic and carries no research meaning.

### 7. The session list and prepared features can be derived, within limits

**`ledgr_walk_forward_list(s)`. Accept.** Two of four exercises could not find a session without its ID ([round 2](../../../dev/audit/ws11a/round2.md#L176-L180)). That is a material obstacle under the [scope freeze](../ledgr_roadmap.md#scope-freeze).

- Typed session columns give ID, creation time, policy and seed ([schema](../../../R/db-schema-current.R#L182-L194)).
- Status and the selection metric live in `meta_json` ([read](../../../R/walk-forward-inspection.R#L413-L433)). Until cut 2 the list parses one string per session.
- Fold counts need one grouped query, as the sweep list does ([sweep list](../../../R/sweep-persistence.R#L110-L131)).
- Sessions key on snapshot hash. Saved sweeps filter on snapshot ID.
- Flag a damaged session row as the run list flags schedule evidence ([flag](../../../R/run-store.R#L892-L902)). The strict parser would otherwise abort the whole listing ([parser](../../../R/walk-forward-inspection.R#L469-L494)).
- List without verifying linked runs. Opening does that ([verify](../../../R/walk-forward-inspection.R#L425-L427)).
- Replace "available scope" with named columns in seed v2.

**Prepared features. Accept the reader and change three things.**

1. **Sources.** `run_features` stores only kind, history class, required fields and carry ([schema](../../../R/db-schema-current.R#L314-L320)). Arguments, output, period and readiness come from the stored definition, and versions from provenance ([evidence](../../../dev/feature_parity/evidence/ldg3390/README.md#L121-L127)). Label each column with its source so a recorded claim never reads as a verified fact. `required_fields` is stored comma-joined ([writer](../../../R/run-resume.R#L12)). Return a character vector.
2. **Empty against missing.** A run with no feature definitions writes no rows ([runner](../../../R/backtest-runner.R#L529-L546), [write](../../../R/run-resume.R#L47)). A run that failed before preparation also has none. The table alone cannot tell them apart. The smallest change compares against the definitions in the stored config, with no format change. I did not confirm that the config supplies that count on every route. If it does not, evidence is absent there, and a stored count belongs to the cut 2 format bump.
3. **Name.** `ledgr_results()` already tells users that features are pulse-time values ([refusal](../../../R/backtest-results.R#L1369-L1373)). `ledgr_run_features()` reads as the values of a run. Prefer a name that says preparation, or a field on run info, which is the portable single-run record and already loads the promotion audit.

### 8. Repeated reads. Four counters and two small corrections

All of this is code reading. Nothing was measured.

- **Print then summary.** Both rebuild actions through an accounting replay ([replay](../../../R/corporate-action-results.R#L455-L462)), plus valuation, sizing and completion ([print](../../../R/backtest-results.R#L659-L673), [summary](../../../R/backtest-results.R#L846-L870)). The visible summary of finding 2 removes the repeat for every later use of `s`. No cache is needed.
- **Inside one summary.** An availability-aware run enters the diagnostic decoder at least three times, for the cash count, valuation marks and the valuation stop ([marks](../../../R/valuation-summary.R#L100-L104), [stop](../../../R/valuation-summary.R#L77-L83)). Each entry passes the coverage check ([check](../../../R/diagnostic-decoder.R#L680-L683)). Whether the proof and connection are reused depends on the hold ([handle](../../../R/backtest-handle.R#L165-L218)), which I could not settle by reading.
- **Every point explanation.** Terminal evidence builds a canonical completion string. For that it decodes stopped rows, computes valuation evidence and reads the run's whole equity curve ([terminal evidence](../../../R/availability-results.R#L11-L30), [equity read](../../../R/valuation-summary.R#L116-L120)). The explanation then uses only the status and the completion row ([use](../../../R/availability-results.R#L794-L800)). An explorer pays that per click. **Correction 1.** Read the status and the completion row directly.
- **Walk-forward by ID.** Scores, folds and candidate extraction each reread the session and validate every linked run's config in an R loop ([readers](../../../R/walk-forward-inspection.R#L87-L95), [extraction](../../../R/walk-forward-inspection.R#L155), [loop](../../../R/walk-forward-inspection.R#L560-L576)). **Correction 2.** Teach opening once and reusing `wf$scores` and `wf$folds`.

**Measurement.** Run one comparison under the [spike protocol](../spike_protocol.md) on one availability-aware run and one multi-fold session. Cover print, summary, two successive point explanations and each walk-forward reader, cold and warm. Record entries to the read connection, snapshot proofs, decoder entries and rows decoded against rows used. The result discriminates when a repeated operation shows more than one proof or decodes rows its answer does not use. Those cases get the two corrections. Anything left goes to WS3 and WS9 with the numbers. No filter, index or cache before that.

### 9. Split the work by route and lead with what has a deadline

The scope freeze admits work that removes a material obstacle to a research task ([freeze](../ledgr_roadmap.md#scope-freeze)). The seed mixes three routes.

| Route | Items |
| --- | --- |
| Direct tickets inside existing contracts | Print methods for the two fallbacks that produced 98 and 567 lines ([inventory](../../../dev/audit/ws11a/inventory.md#L87-L93)), bounded previews, help repairs, the metric error, hint text |
| This RFC | Summary value, explanation column and print, fold table, session list, prepared-feature reader, Section 4 register |
| Rejected or deferred | `section`, the two export removals, `summary(wf)`, a recording pulse on explanations, a reverse argument, a multi-series reader |

Section 4 is the only part another accepted decision is waiting for. Put the complete register first in seed v2.

## Answers to Section 7

| Question | Answer |
| --- | --- |
| Q1 · Overview, section and exports | The reusable overview serves callers. The named section does not. Keep the three readers and drop their public `con`. If any exports leave, the better candidates are the two by-ID walk-forward table readers and the experiment-bound promotion reader (findings 1 and 2). |
| Q2 · Disclosures | The eight items in finding 3. A compact answer meets its obligations when each qualifier travels as data in the returned value and the lead adds to contracted lines. |
| Q3 · Names and shapes | Not yet. Two completion vocabularies, a parallel `completion` column, a `config` collision and a record column on the typed trace. Feature identity and promotion provenance are the repeated records. The register is incomplete (finding 4). |
| Q4 · Attempt time and reverse lookup | Attempt time yes, with a uniqueness rule. Reverse lookup no, since the new column answers it in history mode. No recording pulse on explanations. Recipes are adequate with three stated limits (finding 5). |
| Q5 · Copied file | All three derive from stored evidence without research code. The fold table waits for cut 1. Rejected parameters are absent and stay absent. The empty feature set needs a config comparison (findings 6 and 7). |
| Q6 · Repeated reads | Print then summary, per-click terminal evidence and by-ID walk-forward rereads. Four counters, two small corrections, then WS3 and WS9 (finding 8). |

## Verification limits

- I executed nothing. Every statement about behavior comes from reading the cited lines or from the WS11a record. I did not rerun the gallery, the four exercises or the JSON probe.
- Codex drafted the brief. The maintainer subsequently accepted the framing. Findings are assessed separately in Stage 4.
- I did not read `gallery.md`, `capture.R`, the history and indicator development code, the sweep print or the full vignettes. Guide citations cover the cited lines only.
- The 95 `summary(` sites come from a pattern search that also matches other classes. The claim about tests that capture unprinted output rests on my knowledge of testthat.
- The search for callers passing `con` covered `R/`, the guides and the README. Tests were not searched.
- The decoder entry count in finding 8 covers three calls I traced. Corporate actions, warmup and stopped-ID reads may add more. Reuse of proofs and connections under the hold is not established.
- Uniqueness of execution diagnostics per instrument and decision is not established. Neither is the public status of `bt$config`, nor whether the stored config supplies a feature definition count on every route.
- The `time_in_market` error is confirmed by reading only. Round 2 reports a reproduction.
- Findings 6 and 7 rely on the native synthesis for the previous-selection defect and the owner list. I did not re-derive either.
- Human usability and speed at scale remain unmeasured, as the seed says.
