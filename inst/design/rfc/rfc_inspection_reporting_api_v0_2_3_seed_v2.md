# Inspection and reporting in R

Stage 5 · Seed v2 · Codex · 2026-12-22 · v0.3.0, retained v0.2.3 packet

**For independent synthesis.** The maintainer chose [C in D1](rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md#d1-a-bounded-hybrid).
The [native representation decisions](../decisions.md#native-representation) also bind.
The remaining proposals, including the [field register](rfc_inspection_reporting_api_v0_2_3_native_fields.md),
await synthesis. [Current contracts](../contracts.md#contract-result-read-surfaces)
still govern the package. Examples below show intended use. No cut is authorized.
Here v1 and v2 identify drafts of this RFC.

## 1. Start with the research question

[Three accounts](../../../dev/audit/ws11a/README.md#three-books-that-finished-at-100)
finished at $100 with no closed trades. One stayed flat, one held a share
and one tried to buy two. Keep that distinction visible. Give the researcher
one useful next call and a value they can inspect without reading the run again.

```r
bt
s <- summary(bt)
s$completion$insufficient_cash_count
s$actions$terminal_outcomes
summary(bt, what = "valuation")  # when valuation alone is the question
why <- ledgr_run_explain(bt, "AAA")
why[why$execution_outcome == "no_fill", ]
```

Possible excerpts from two different books at 80 columns follow.

```text
0 closed trades   0% final exposure   1 cash refusal
Inspect the decision    ledgr_run_explain(bt, "AAA")
AAA   Jan 6 decision   target 2   Jan 7 attempt   no fill   held 0
      Insufficient cash

INCOMPLETE   +6.67% through Jan 8   requested through Jan 15
Valuation STOPPED   AAA could not be marked on Jan 9
Annualized return withheld   summary(bt, what = "valuation")
```

The [gallery](../../../dev/audit/ws11a/gallery.md), [four exercises](../../../dev/audit/ws11a/round2.md)
and [reader checks](../../../dev/spikes/inspection_reporting/probe_findings.md)
establish current workflows and failures. They measure neither unaided human
discovery nor the cost of the new design. The [response](rfc_inspection_reporting_api_v0_2_3_response.md)
challenged duplication. The [comparison](rfc_inspection_reporting_api_v0_2_3_response_review.md#compare-the-same-work)
found that reusing `s$actions` solves repeat access. A focused call also avoids
reading unrelated evidence on the first request. D1 settles the vocabulary.

## 2. Native results

The **[complete native result field map](rfc_inspection_reporting_api_v0_2_3_native_fields.md)**
is part of this seed. Review it with the main proposal. It accounts for 45 stored
fields across 18 tables, including private fields, existing decoded answers and
additional nested paths. It names owners, public destinations, types, missing
states and example consumers. It proposes R values independently of disk layout.

- [Runs and diagnostics](rfc_inspection_reporting_api_v0_2_3_native_fields.md#2-runs-promotion-and-diagnostics--11),
  [selection](rfc_inspection_reporting_api_v0_2_3_native_fields.md#3-sweeps-and-walk-forward--18)
  and [snapshot evidence](rfc_inspection_reporting_api_v0_2_3_native_fields.md#4-snapshot-facts-and-quarantine--16)
  cover the physical register. Keep inventories narrow. Display and attachment
  paths never become identity inputs. Keep source records inert.
- [Nested records](rfc_inspection_reporting_api_v0_2_3_native_fields.md#5-nested-records-and-collisions)
  include `bt$config`, ordered plans, filters, promotion alternatives, attributes
  and reproduction keys. Keep alias IDs distinct from alias identities and the
  readable strategy record separate from its existing identity. Normalize known
  empty fingerprints to `character(0)`. The [probe](../../../dev/spikes/inspection_reporting/probe_findings.md#field-inventory-for-seed-v2)
  found a list after reopening. An unavailable set remains distinct.
- [Completion and trace](rfc_inspection_reporting_api_v0_2_3_native_fields.md#6-completion-diagnostics-and-explanations)
  use filterable completion columns, typed reconciliation values and native
  detail. Return resolvable feature evidence on a detached row. Keep the five
  valuation fields and their presence flag. Never infer primary cash counts
  from scores. [Clocks and provenance](rfc_inspection_reporting_api_v0_2_3_native_fields.md#7-metadata-clocks-and-provenance)
  keep recorded time, source and knowledge separate.

D15 fixes parameter names for the [first repair](../ledgr_v0_2_3_spec_packet/macro_plan.md#param-1).
That repair also preserves missing walk-forward selection scores in promotion.
Agree the remaining public replacements before removing their experiment records.
Preserve existing literal rules until the appropriate [version and contract amendments](rfc_native_representation_v0_2_3_synthesis.md#8-contracts-and-versions-to-amend).
Exercise live, saved, filtered, promoted, copied and damaged cases before each
layout freezes. A complete register cannot establish value parity by itself.

## 3. One overview, four focused reads

Propose the following method signature. Call the base generic.

```r
summary.ledgr_backtest(object, metrics = "standard", metric_context = NULL,
                       risk_free_rate = NULL, ..., what = "overview")
```

Keep the second positional argument for metrics. If supplied, `what` must
be named exactly and match one choice. Reject unused dots, abbreviations,
unknown values, NA, empty or multiple choices and any explicit metric argument
on focused calls, even defaults or NULL. Give a classed error listing the choices
before opening a connection. Today [unused arguments can disappear](../../../R/backtest-results.R#L834-L848).
Publish one method help page with all choices and linked field-level references.

`summary(bt)` returns a visible named list of class `ledgr_backtest_summary`.
Assignment produces no report. Retain applicable warnings. The printer returns
its input invisibly and can run offline. Use explicit `print(summary(bt))` in
loops and captures. Printing `bt` itself can still read. The overview contains

- `run_id` and `scope` with status, evaluation interval and comparison limits,
- `metrics` from [the numeric reader](../../../R/backtest-results.R#L424-L446),
  effective `metric_context`, character `withheld` and `withheld_reason`
  (empty vector and missing scalar when none), with closed trades and exposure
  keeping their current definitions,
- `completion`, `valuation`, `actions` and `sizing` as below,
- `schedule`, `warmup`, `execution_timing` including clock and version,
  `quantity_step` and snapshot-wide `off_session_bars` from the
  [current report](../../../R/backtest-results.R#L850-L958). Preserve applicability.

| `what` | Value and read boundary | Export retired under D1 |
| --- | --- | --- |
| `"completion"` | [Completion](../../../R/availability-results.R#L148-L185), requested and achieved scope, stop, affected exposure and primary cash refusals | `ledgr_run_completion()` |
| `"valuation"` | [Marks, stops and policy](../../../R/valuation-summary.R#L53-L67), retaining the early inapplicable answer | `ledgr_valuation_summary()` |
| `"actions"` | [Full action value](../../../R/corporate-action-results.R#L402-L462), including coverage, assumptions, unsupported facts and counts | `ledgr_corporate_action_summary()` |
| `"sizing"` | [Existing sizing evidence](../../../R/sizing-evidence.R#L135-L211), including unavailable intent, coverage and rounding | None |

Require `identical(summary(bt, what = k), s[[k]])` for each focused choice
under the same evidence, including class, units, order and missingness. One
producer per answer. Dispatch before the overview hold. Validate only the
required sources and retain every refusal for that route. Never retry by
building the overview. Share applicable proofs within a read. No retained
connection or cached handle. A focused read can succeed when the overview fails.

Keep the [supplied-connection corruption test](../../../tests/testthat/test-result-reads-and-explanations.R#L467-L484)
on the internal producer and assert the same refusal publicly. Remove public
`con` on those routes. Convert [completion](../../../vignettes/execution-semantics.qmd#L232),
[valuation](../../../vignettes/missing-data-and-sessions.qmd#L498) and
[actions](../../../vignettes/corporate-action-cash.qmd#L202) callers, tests, help,
namespace and NEWS together. No aliases, old-format readers or migrations.

Keep `ledgr_compute_metrics()` independently usable, the [seven raw tables](../../../R/backtest-results.R#L1340-L1378),
`tibble::as_tibble()`, direct fills, panels with distinct axes, both promotion
routes and ranked sweep review. Keep streaming separate. A new selector must
pass all three [D1 tests](rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md#d1-a-bounded-hybrid).
A dated lookup, new calculation or independent audit stays outside this method.

## 4. What a short display must retain

Apply the [eight disclosures](rfc_inspection_reporting_api_v0_2_3_response.md#L64-L74)
at each applicable scope. Keep qualifiers alongside values through assignment,
supported projections, filtering and truncation. Arbitrary user transformations
can discard them. Do not fetch unrelated evidence just to add a warning.

- Put achieved and requested windows and completeness beside returns. Lead
  with a stop even when the last mark was current. Distinguish stale, frozen
  and assumed terminal outcomes. Keep [valuation obligations](../contracts.md#contract-result-completion-and-valuation),
  the five selection flags, warm-up, policy and comparison limits. Separate
  withheld, undefined, missing, unavailable, inapplicable and zero.
- Keep fills, closed trades and final invested exposure distinct. Show the
  primary cash count once on each required display, including zero or unavailable.
  Offer a point hint only if the existing [count read](../../../R/availability-results.R#L180-L182)
  supplies a real instrument and decision instant. Otherwise point to diagnostics.
- The [98-line action value](../../../dev/audit/ws11a/gallery.md#corporate-actions)
  needs a headline. For example, “Economic events NOT SUPPLIED · split-adjusted
  prices · returns may omit distributions”. Preserve `not_supplied`, `none`,
  `modeled` and `unsupported`, source coverage, policy and actual postings.
- For the [567-line promotion](../../../dev/audit/ws11a/gallery.md#promotion)
  lead with choice, note, selection scope, source ID and differences from the
  executed run. Retain the ordered alternatives, metric context and original
  audit even for filtered or unsaved parents. Never infer motive or substitute
  a similar saved sweep. Advertise reopening only with verified evidence.
- Recompute [counts and eligibility](../contracts.md#contract-promotion-selection-status)
  on the filtered object before showing the first rows. Surface hidden failures,
  incomplete and unranked evaluations, omitted counts and how to inspect them.
  Bound large previews across the [inventory](../../../dev/audit/ws11a/inventory.md#fallbacks).
  Retain axes, units, attributes and exact identifiers in data. Leave adequate
  methods and unrelated base classes alone.

## 5. Workflows beyond the overview

### A. Reproduce the input

Use [one call per series](../../../dev/audit/ws11a/round2.md#L37-L66) for a close
and two bands. Check unique instrument and session keys, preserve gaps, align
cutoffs and calendars, state the SD convention and zoom after computing. Keep
history metadata. A bar-native clock can hide a missing session entirely.
Warm-up may precede scoring and a later cutoff can restate prices.
Teach `ledgr_indicator_dev()` on the experiment-bound pulse with the same clock,
minimum observations and carry. Show source dates across the window. A current
carry flag cannot describe earlier inputs. Correct the conflicting examples.

### B. Explain a missing purchase

Keep `ledgr_run_explain(bt, instrument_id, ts_utc)` keyed to decision time.
Retain existing defaults, author reason, targets before and after risk, primary
and secondary reasons, position, mark and completion. Use a tibble subclass
with compact printing and ordinary named column selection.
Add nullable UTC `execution_ts_utc` from the linked execution diagnostic.
[First-match lookup](../../../R/availability-results.R#L784-L801) needs a proof
of uniqueness per run, instrument and decision or a classed ambiguity refusal.
Keep recording time on [fills](../contracts.md#L3427-L3436). Preserve missing
decision refusals and distinguish no linked attempt from a no-fill attempt.

```r
at <- why$execution_ts_utc
why[!is.na(at) & at == t, ]   # all attempts at t for this instrument, possibly none
```

Keep the guard. Missing indices can manufacture rows in R. Use portfolio
diagnostics for the other leg. In [Q7](../../../dev/audit/ws11a/round2.md#L68-L89)
A sold and B was halted. The secondary cash reason contributes zero primary
refusals. The Jan 2 decision, Jan 3 open attempt and Jan 3 close recording
answer different questions. No new reverse lookup or multi-series API.

### C. See who reached the test

Propose `wf$candidate_comparison` on live and reopened results alongside
`wf$folds`, `wf$scores`, `wf$selected` and `wf$degradation`. Improve `print(wf)`.
Drop the [first draft's](rfc_inspection_reporting_api_v0_2_3_seed.md) duplicate
`summary(wf)$folds`. Derive the comparison from loaded evidence only. Measure
incremental construction and memory before adopting eager assembly.

- One row per recorded training candidate. Use the selection metric when
  recorded. Otherwise keep candidates with unavailable scores and label the
  missing criterion. Never substitute a metric. Keep session, fold,
  label, key, both fingerprints, training status and score, selection flag,
  source and source fold, selection score, test key, status, score and run ID
  for the selected row. Keep every fold in `wf$folds`, even without a selection.
  Preserve missing evidence and warnings. Label rejected inputs as unavailable.
- Within [session and fold](../../../R/db-schema-current.R#L195-L229), use
  `window` and `metric_name`. Match `selected_candidate_key` on train. For a
  recorded test require one test key and at most one row per metric. Refuse
  ambiguous or missing required links. Use `test_run_id` from the fold only to
  locate a run. Keys across windows can differ. Labels and grid position cannot
  prove a match. Keep no test, missing score, failure, incomplete, undefined and
  zero distinct. Never evaluate alternatives or silently open all test runs.
- Ship with or after the [previous-selection repair](rfc_native_representation_v0_2_3_synthesis.md#L151).
  Carry the last training choice's **pair** of fingerprints. A fallback keeps
  the current train score and a missing selection score. Preserve the existing
  [tie rule](../../../R/walk-forward-selection.R#L176-L181), eligibility and ranking.
- Label bounds, policy, cold starts, criterion and return base. [Two flat tests](../../../dev/audit/ws11a/round2.md#L91-L110)
  summed to +$6. One carried account lost $4. The promoted run included training.
  Do not compound first-close returns across those boundaries.

### D. Inspect a colleague's file

Here `s` denotes the verified snapshot. Propose two readers outside the overview.

1. `ledgr_walk_forward_list(s)` returns one row per session for the snapshot
   hash. Return character `session_id`, `snapshot_hash`, `status`,
   `opening_state_policy` and `selection_metric`, UTC `created_at_utc`,
   integer `n_folds` and logical `invalid_evidence`. Group fold counts once.
   Flag malformed metadata and leave affected values missing. Allow valid
   missing optional fields. Discovery skips scores and linked-run checks.
   [Opening by ID](../../../R/walk-forward-inspection.R#L403-L433) remains strict.
2. `ledgr_run_preparation(s, id)` returns one row per prepared definition.
   [Recorded](../../../R/run-resume.R#L4-L17) character `run_id`, `feature_id`,
   `kind`, `history_class` and `input_carry` accompany ordered character
   vectors in `required_fields`. Join [definitions](../../../R/backtest-config.R#L244-L281)
   by concrete ID for parameters, output, period, readiness, fingerprint and
   resolution version where recorded. Label registration versions from
   [provenance](../../../dev/feature_parity/evidence/ldg3390/README.md#L121-L128).
   Leave custom claims unverified. Distinguish a proven empty set (typed zero
   rows), unavailable preparation (classed unavailable) and lost required rows
   (integrity refusal). Check declarations against [attempt publication](../../../R/run-resume.R#L38-L57)
   across all run states. If ambiguous, report unavailable and identify the
   smallest additional evidence before the format decision.

Keep preparation out of ordinary run info. Link to it there. [On the copy](../../../dev/audit/ws11a/round2.md#L158-L180)
the order preceded the SMA's earliest possible value. Preparation proves neither
consultation nor motive. No installed TTR, strategy evaluation or reclassification.

## 6. Proof and routing

1. Replay the gallery at 80 and 120 columns, live and reopened. Check quiet
   assignment, explicit print, offline reprint, exact component parity, failed
   and filtered rows, disclosure scope and working next calls. Cover changed
   callers and negative selectors. Use the register for field-level fixtures.
2. Use a verified copy without research dependencies. Require unchanged files,
   released connections, no recovery, callbacks or lookahead, and identical
   economics. Exercise missing and damaged sources independently under the
   [reader rules](rfc_snapshot_portability_v0_2_3_synthesis.md#reader-dependencies).
   Preserve full trace integrity while [filtering point reads](../../../R/availability-results.R#L707-L768).
3. Under the [spike protocol](../spike_protocol.md), compare one availability
   run and a multi-fold session. Measure cold and repeated print, overview,
   each focused read, successive point queries, by-ID fold and score reads,
   open once, local selection and reprint. Count connection entries, snapshot
   proofs, decoder entries and rows decoded versus used. Record time, memory,
   queries and rows returned and shown. Price the derived table separately.
4. Distinguish validation from waste. Investigate [terminal evidence](../../../R/availability-results.R#L1-L31)
   and [ordered equity work](../../../R/valuation-summary.R#L116-L120) only
   with refusal parity. Route measured issues to WS3 and WS9. Keep both
   walk-forward by-ID readers and mismatch refusals pending WS11b. No cache,
   index, persistent connection or speed claim follows from the current probe.
5. [WS11a](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-inspection-reporting)
   records before-and-after displays, caller dispositions and portable and
   helper workflow checks before WS11b. Within-contract print and help fixes
   and the [unclassified `time_in_market` error](../../../R/walk-forward-selection.R#L115-L126)
   can take direct reviewed cuts. Public changes require synthesis and contract
   amendments. WS12 teaches the chosen paths. [Quarto](../horizon.md#h137) and
   [Shiny](../horizon.md#h067) remain future consumers. No rendering dependency.

## 7. Questions for independent synthesis

D1 is settled. Assess these proposals against the [review](rfc_inspection_reporting_api_v0_2_3_response_review.md)
and the [scope freeze](../ledgr_roadmap.md#scope-freeze). Record rejected alternatives.

1. Does every exposed value have a usable destination in the register? Identify
   any collision, changed meaning or unavailable evidence, including copied files.
2. Can each focused answer preserve its own proofs and disclosures while matching
   the overview? Specify the minimum evidence for the attempt-time association.
3. Which fold, inventory and preparation answers are supported by recorded facts?
   Separate product decisions about new storage from proof work for accepted scope.
4. Which read costs need measurement before a cut, and what outcome would change
   a proposed shape or justify deferring it? Name owners for remaining obligations.
