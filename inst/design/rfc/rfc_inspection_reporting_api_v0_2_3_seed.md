# Inspection and reporting in R

Stage 2 · Seed v1 · Codex · 2026-12-22 · v0.3.0, retained v0.2.3 packet

**Proposal for independent Type 2 review.** [WS11a](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-inspection-reporting)
resumes after [native representation revision 4](rfc_native_representation_v0_2_3_synthesis.md#3-decisions).
The [decision index](../decisions.md#native-representation) distinguishes pending changes from
[current read contracts](../contracts.md#contract-result-read-surfaces).
All examples of new calls and displays below are sketches. No cut or export change is authorized.

## 1. What should a researcher learn first?

Three $100 accounts end at $100 with zero closed trades. One stayed flat, one owns
a share and one tried to buy two. [Today's print](../../../dev/audit/ws11a/README.md#three-books-that-finished-at-100)
already lets a careful reader distinguish them. Keep that. Make the next question easy
to ask with the same object, in the console and in a script.

```text
AAA   0 closed trades   0% final exposure   1 cash refusal
Inspect the decision    ledgr_run_explain(bt, "AAA")
All execution reasons   ledgr_results(bt, "diagnostics")

AAA   Jan 6 decision   target 2   Jan 7 attempt   no fill
      Insufficient cash   held 0 after the attempt
```

These are excerpts. A different book needs a different lead.

```text
INCOMPLETE   +6.67% through Jan 8   requested through Jan 15
Valuation STOPPED   AAA could not be marked on Jan 9
Annualized return withheld   summary(bt, section = "valuation")
```

Show the most consequential limitation next to the number it qualifies.
Lead with the outcome, then offer a specific next call using a known identifier
when one is available. Never query the entire trace just to suggest an example.
Keep full precision, UTC instants, units and identifiers in the returned values.

[Round 1](../../../dev/audit/ws11a/README.md) captured the [method and caller inventory](../../../dev/audit/ws11a/inventory.md)
and [gallery](../../../dev/audit/ws11a/gallery.md). [Round 2](../../../dev/audit/ws11a/round2.md)
reconciled four independent agent exercises on installed ledgr at `54fc8c27`.
The [field audit](../../../dev/audit/ws11a/json/README.md) traced evidence through storage.
These are reproducible examples and research judgments. Human usability and speed
at scale remain unmeasured. Neither a user study nor a new app is a release gate.

## 2. A small public vocabulary

Propose a hybrid. Use `print()` for orientation, `summary()` for a reusable account of
one object, `ledgr_results()` for the seven existing tables and dedicated readers where
a question needs distinct keys, evidence or computation.

```r
bt
s <- summary(bt)
s$metrics
s$completion$insufficient_cash_count
a <- summary(bt, section = "actions")
a$corporate_action_fidelity
why <- ledgr_run_explain(bt, "AAA")
why[why$execution_outcome == "no_fill", ]
fills <- ledgr_results(bt, "fills")
```

[Today](../../../R/backtest-results.R#L834-L958) `summary(bt)` prints while it reads
and invisibly returns `bt`. Propose a visible, named S3 list for the default overview.
Assignment is quiet. Its print method returns the input invisibly and performs no I/O.
Keep the existing metric arguments and their order. Add one exact, named-only
`section` after `...`. Advertise the choices together in method help and on invalid input.
A focused selection returns the actual section value, directly usable with `$`.

| Section | Return and boundary |
| --- | --- |
| `"overview"` (default) | Run and scope, numeric metrics with context, completion, valuation, actions, sizing, schedule, timing, quantity-step, off-session, warm-up and trade evidence. Use the same values as the focused reads. Exclude traces, full provenance, candidate sets and prepared definitions. |
| `"completion"` | The existing [completion value](../../../R/availability-results.R#L148), including primary refusal count, stop evidence and achieved versus requested windows. |
| `"valuation"` | The [valuation value](../../../R/valuation-summary.R#L53-L67) with mark state, stop and policy. Preserve the cheap inapplicable case. |
| `"actions"` | The full [corporate action value](../../../R/corporate-action-results.R#L402-L438), including price basis, event coverage, assumptions, unsupported facts and counts. |
| `"sizing"` | The [existing sizing evidence](../../../R/sizing-evidence.R#L158) as a documented R value. Preserve unavailable intent separately from a zero target. |

Reject unknown or multiple sections and metric arguments supplied to an unrelated section.
Dispatch before acquiring the overview's sources. An actions request does no metric,
valuation or sizing work beyond its own dependencies. Reuse shared proofs within a read.
A missing required source still refuses. No persistent connection belongs in a summary.

**Proposed contraction.** Replace `ledgr_corporate_action_summary()` and
`ledgr_valuation_summary()` as exports with the two focused sections. Their optional
connection is [documented for internal use](../../../R/valuation-summary.R#L47-L52).
Update [actions guidance](../../../vignettes/corporate-action-cash.qmd#L202) and
[valuation examples](../../../vignettes/missing-data-and-sessions.qmd#L498).
Retain `ledgr_run_completion()` as a direct status check used in
[execution workflows](../../../vignettes/execution-semantics.qmd#L232). Challenge this
overlap in review. Each shared answer has one producer. Before removing an export,
show the replacement on its real callers, including class, evidence, validation and
read cost. Pre-CRAN changes get updated callers, help and NEWS without aliases.

Keep `ledgr_compute_metrics()` for numeric work with its own local evidence rules,
both [promotion entry points](../../../R/promotion-context.R#L368-L396) for handle and
by-ID work, and the keyed decision reader. Keep `ledgr_run_fills()` for [direct callers](../../../vignettes/experiment-store.qmd#L475).
Leave [streaming](rfc_api_naming_consistency_v0_1_9_5_synthesis.md#8-future-obligations-recorded) separate. Preserve raw `tibble::as_tibble()` access.
[Panel projections](../../../dev/audit/ws11a/README.md#which-readers-overlap) differ in time
index and structural missingness. Similar names alone do not justify merging them.

## 3. What must survive a short display?

- Count closed trades separately from fills and final exposure. Show primary cash
  refusals once, including zero, and distinguish unavailable counts. A positive count
  points to diagnostics. Preserve [completion and valuation disclosures](../contracts.md#contract-result-completion-and-valuation),
  comparison limits, stale or frozen marks, assumed terminal values and withheld metrics.
  A stop outranks the pre-stop mark headline. Keep scope explicit, including inapplicability.
- [Action detail](../../../dev/audit/ws11a/gallery.md#corporate-actions) takes 98 lines at 80 columns.
  Lead with “Economic events NOT SUPPLIED · split-adjusted prices · returns may omit
  distributions” where true. Distinguish all [four states](../../../R/corporate-action-results.R#L1-L5)
  and offer the full policy and counts. Keep unsupported facts and actual postings separate.
- A [promotion](../../../dev/audit/ws11a/gallery.md#promotion) printed 567 lines for a one-line note.
  Show choice, author note if supplied, selection scope, source ID and identity differences.
  Keep [metric context](../../../vignettes/metric-contexts-and-conventions.qmd#L253) and ordered
  alternatives accessible. An ID can name an unsaved or filtered source. Only claim a
  reopenable link when verified. A missing audit proves no motive or origin.
- Preserve [selection counts and eligibility](../contracts.md#contract-promotion-selection-status).
  Recount on the filtered object before truncation. Four displayed successes can hide
  one failure in sixteen. Give its lookup route. Keep incomplete, failed, unranked,
  unavailable, withheld, inapplicable and genuine zero separate in data and display.
- Apply the [inventory](../../../dev/audit/ws11a/inventory.md#fallbacks) across the package.
  Bound previews of large histories, return panels, targets and tables. Retain axes,
  policy, units, omitted counts and access to attributes. For snapshots, inputs, plans,
  strategies, validation objects and small settings keep adequate existing methods.
  Require a demonstrated lost distinction or unwieldy default before adding a method.
  Never change base printing for unrelated R classes.

## 4. Native results

[Section 3.6](rfc_native_representation_v0_2_3_synthesis.md#36-experiment-records-and-results)
requires public replacements before experiment records change. These are proposed
R names and shapes. Storage layouts still require the accepted probes. Retain existing
native fields, keys and hashes. Map only fields actually exposed by the corresponding
reader. Never parse an arbitrary user string.

| Surface today | Proposed R value |
| --- | --- |
| Parameter text on any public surface | D15 already binds the first repair. Use `params` and `feature_params` as lists or table list-columns. Preserve types, names, order within values, empty values and missingness under the admission rules. |
| [Run detail](../../../R/run-store.R#L1026-L1048) `config_json` | `config`, the named execution record with typed subrecords, also on the handle. Replace nested plan strings with `cost_plan` and `risk_plan`, ordered steps with named arguments and units. Keep declaration, effective references and hashes. |
| Run metadata, source inspection and [inventory](../../../R/run-store.R#L892-L904) | `metric_context`, `strategy_identity`, `dependency_versions` and `strategy_schedule` where exposed. Reuse the decoded schedule. Preserve absence and invalid flags. The listing already drops config, dependencies and strategy parameter text. Keep them out. |
| Live and reopened sweep and walk-forward rows, `completion_json` | `completion`, a nullable record list-column. Keep projected scalar columns, ordered `affected_instrument_ids`, `stop_reason` and all five valuation flags. Preserve absent record, missing field and false separately. Join the one stored evaluation to its metric rows. Training need not have a run. |
| Candidate and promotion records | Keep `selected_candidate`, `source_sweep` and the ordered `candidate_summary` where present. Use `provenance`, `alias_map`, `risk_plan`, `warnings` and the D15 records inside them. Keep the original selection view and both selected and executed identities. |
| Diagnostics and [explanation](../../../R/availability-results.R#L807-L837) | `detail` as typed records by kind on diagnostics, with six numbers and basis for reconciliation. `feature_identity` as structured evidence, with `feature_identity_source` distinguishing recorded, configured fallback and absent. Preserve empty detail, stop, risk and fault semantics, sequence and associations. |
| History evidence and quarantine | `provenance` and `original_row` as named records where exposed, with typed source, vintage, knowledge and civil-time evidence. Preserve required exact source material separately. Apply D11 at the snapshot boundary. |

No new raw text parallel to the native answer. Resolve name collisions and enumerate
remaining nested fields against the [register](../../../dev/audit/ws11a/json/README.md#3--field-register)
before removal. In particular test plans, schedule evidence and repeated score rows.
Amend literal byte, column and ordering rules explicitly using the
[version map](rfc_native_representation_v0_2_3_synthesis.md#8-contracts-and-versions-to-amend).
Preserve exact logical values, read refusals and promotion equality.

## 5. Four workflows that test the proposal

### A. Reproduce the input

Keep [one series per history call](../../../dev/audit/ws11a/round2.md#L37-L66) and teach
a dated join by instrument and session for a close and two bands. Check uniqueness,
retain missing sessions, label the SD convention and retain the history metadata.
Zoom after computing. Earlier eligible history can warm a scored window. A new
cutoff can restate prices. Preserve feature evidence at each decision.

Teach `ledgr_indicator_dev()` against the experiment-bound pulse at the same cutoff,
calendar, observation minimum and carry policy. A median of 14 over actual bars can
be missing over expected sessions without carry. The current cell's carry flag says
nothing about earlier inputs in the window. Show the long view with source dates.
Repair [conflicting help](../../../dev/audit/ws11a/round2.md#L58-L66). Defer a multi-series API.

### B. Explain a missing purchase

Keep `ledgr_run_explain(bt, instrument_id, ts_utc)` keyed to **decision time**.
Preserve all rows, fields and defaults subject to Section 4. Add a compact table
print and a nullable `execution_ts_utc` from the linked execution diagnostic.
Expose the recording pulse only where established. Lead with before- and after-risk
targets, primary and secondary blockers, result and position. Distinguish an author
reason from recorded execution evidence and the existing no-change default.
Missing decision evidence retains its [classed refusal](../contracts.md#contract-result-read-surfaces).

For the reverse question, teach matching instrument and execution time in diagnostics,
then looking up every matching decision time. Report zero matches explicitly.
Keep the portfolio rows available. In [Q7](../../../dev/audit/ws11a/round2.md#L68-L89)
selling A left $100.95. B was halted. The secondary cash reason adds no primary refusal.
The $108.054 hypothetical purchase cost includes an unposted fee. A Jan 2 close decision,
Jan 3 open attempt and Jan 3 close recording are different events. Defer a reverse lookup
argument unless the recipe fails on real evidence or costs too much.

### C. See who reached the test

Propose `summary(wf)` over an already opened walk-forward result. Return a named
list with `folds` for every fold, including no selection, and `candidates` for every
recorded training candidate at the selection metric. Print the chosen rows, bounds,
criterion, opening policy, counts and warnings. Keep `wf$degradation` for the selected
metric pair and `wf$scores` for all available metrics. No database read on reprint.

Use the [fold record](../../../R/db-schema-current.R#L195-L229) within the session.
Match `selected_candidate_key` on the training side and `test_run_id` on the test
side with fold, role and metric. Never join train to test by a shared label, grid
position or candidate key alone. Seeded keys may differ and unseeded keys can recur.
Refuse ambiguous matches. Preserve training score separately from the value used for
selection. A previous choice names its source fold and has a missing selection train
metric even if the current training row has a score. Respect the [accepted fallback](rfc_native_representation_v0_2_3_synthesis.md#L151).

Show the [tie rule](../../../R/walk-forward-selection.R#L169-L180) when it matters.
Show evaluation status separately from numeric result. An unselected candidate has
no held-out result. A selected test can fail, stop, finish with an undefined metric
or return zero. Preserve warnings, including short windows and cold starts. Keep
unknown valuation flags unknown. Never evaluate alternatives on read. Use recorded
labels and fingerprints when inputs are unavailable. [Selected inputs](../../../R/walk-forward-inspection.R#L193-L202)
can come from the linked test run through explicit extraction. Do not promise
rejected candidates' full parameters on a copy or silently fetch every test run.

[Fold 2](../../../dev/audit/ws11a/round2.md#L91-L110) trained to $1,008 and separately
tested to $996 from $1,000. Two flat test P&Ls sum to +$6. One carried account
ended at $996, a $4 loss. The promoted 40-bar run includes training and ended at
$994. Label bounds, policy, selected metric, tie rule and return base. Avoid
compounding [first-close returns](../../../R/backtest-results.R#L381) across boundaries.
Route the [`time_in_market` refusal defect](../../../R/walk-forward-selection.R#L117) to a reviewed
correction. Keep eligibility and ranking policy unchanged.

### D. Inspect a colleague's file

```r
ledgr_run_list(s)
ledgr_sweep_list(s)
ledgr_walk_forward_list(s)
info <- ledgr_run_info(s, id)
info$promotion_context
ledgr_run_features(s, id)
```

Propose two additions. `ledgr_walk_forward_list(s)` returns one row per stored
session with exact ID, status and available scope for `ledgr_walk_forward_open()`.
Follow the existing inventory conventions. Avoid score hydration, strategy recovery,
folders and general search. `ledgr_run_features(s, id)` returns one row per concrete
prepared feature for that run, including ID, kind, class, required inputs, carry,
arguments, output, period, readiness, history and version evidence. Use the
[recorded sources](../../../dev/feature_parity/evidence/ldg3390/README.md#L121-L128).
Separate registration, resolution and unverified custom claims. Distinguish a valid
empty set from missing required records. Link from run info and distinguish the
existing definition checks from preparation. No installed TTR or reclassification.

[On the copy](../../../dev/audit/ws11a/round2.md#L158-L180) the prepared SMA was visible
without evidence of use. The order came before its earliest possible value. Display selection
rationale and source separately from the executed run. Preserve missing train or
test values and source fold in [promotion evidence](../../../R/walk-forward-inspection.R#L250-L262).
Never substitute a similarly named saved sweep. Keep source inspection inert.

## 6. Cost and proof before a cut

1. Replay the [gallery](../../../dev/audit/ws11a/gallery.md) at 80 and 120 columns, live
   and reopened. Check ordinary, empty, large, truncated, filtered, failed and incomplete
   results. Compare raw values, classes, visibility, warning scope and next calls.
   Record each affected caller, proposed change and reason in WS11a before WS11b.
2. On a verified copy without research dependencies, check unchanged file contents,
   no callbacks, no repair and released connections. Exercise missing and damaged sources.
   Retain independent local economics and [per-operation source rules](rfc_snapshot_portability_v0_2_3_synthesis.md#reader-dependencies).
   Clarify the shared-decoder wording against [filtered reads](../../../R/availability-results.R#L707-L768).
   Keep whole-trace integrity and decode only the required window for a point explanation.
3. For each task change one selection. Compare the current recipe, focused reader and
   reuse of returned R values. Separate cold verified open, subsequent reads, local
   subset and reprint. Record elapsed time, memory, queries, rows read, returned and
   shown, and repeated validation or decoding. A local subset saves no initial I/O.
   [Folds and scores](../../../R/walk-forward-inspection.R#L87-L95) currently load the session
   and verify linked runs. Compare with opening once. Route measured issues to WS3 and
   WS9 before adding filters, indexes or caching. Use the [spike protocol](../spike_protocol.md)
   for runnable comparisons. No performance claim follows from a short print.
4. Recheck helper and portable examples, rename affected callers together and teach
   the chosen paths in WS12. [Quarto](../horizon.md#h137) and [Shiny](../horizon.md#h067)
   are future consumers of these R values. Exclude renderers, a query language,
   continuous connections and a new reporting dependency.

## 7. Alternatives and questions for Stage 3

Better printing alone is the control. It leaves the summary's invisible handle,
missing preparation reader and cross-fold joins. Dedicated functions preserve
obvious signatures but add a name per topic. A single giant report risks unrelated
reads and failures. A new reporting generic duplicates the existing R entry point.
The hybrid adds a selector and changes the summary return. It needs to earn both.

1. Does a reusable overview plus one named section serve the actual callers better
   than improved prints and dedicated readers? Which exports, if any, should leave?
2. Which disclosures must survive narrowing, truncation and assignment? Can a
   compact answer still meet every existing obligation at its own evidence boundary?
3. Do the Section 4 names and shapes preserve every exposed answer without repeated
   heavyweight records? Identify concrete collisions or missing evidence before cut 2.
4. Does the decision view need the proposed attempt time or a reverse lookup?
   Are the history recipes adequate under both clocks and carry policies?
5. Can the fold comparison, session list and prepared-feature table be derived safely
   on a copied file? What is the smallest justified change where evidence is absent?
6. Which repeated reads materially impede interactive reuse? Specify a discriminating
   measurement and the smallest correction before proposing new infrastructure.
