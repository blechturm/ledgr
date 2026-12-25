# Inspection and reporting in R · Response review

Stage 4 · Codex, seed author · 2026-12-22 · v0.3.0 · `90fd1b91` plus working files

The maintainer accepted the [Stage 3 framing](rfc_inspection_reporting_api_v0_2_3_response.md)
and requested a challenge to F1. **REVISE the [seed](rfc_inspection_reporting_api_v0_2_3_seed.md).**
Recommend a reusable overview and a short, object-specific `what` selector for
its existing parts. Keep independent operations separate. The choice of public
names remains open. This review changes no contract, ticket or package behavior.

## 1. F1 · Accept the objection to duplication, challenge the conclusion

The strongest case for Claude's position is that `s <- summary(bt)` followed by
`s$actions` already solves repeated exploration. In every option below a researcher
can type `s$`, inspect the names and use exactly the same R values. A selector earns
its place only on the **first focused request**. It lets someone who knows the
object ask for one part without remembering an export or paying for all the others.

[Round 2](../../../dev/audit/ws11a/round2.md#L9-L22) established difficulty interpreting
results. It did not compare discovery of APIs. A successful guided call says little
about finding that call unaided. The maintainer's concern about learning another
name per topic is a design input. Neither side has human preference evidence.

[Current probe and limits](../../../dev/spikes/inspection_reporting/probe_findings.md).
The two literal summary exports sit beside two S3 summary methods, 61 print methods
and 184 exports overall ([namespace](../../../NAMESPACE#L38-L115), [valuation](../../../NAMESPACE#L280)).
Count focused answers separately from S3 methods. The same three run answers appear
on both the [print](../../../R/backtest-results.R#L665-L670) and
[summary](../../../R/backtest-results.R#L865-L872) paths. Sizing already has an
[internal producer](../../../R/sizing-evidence.R#L158-L167).

### Compare the same work

All three keep a visible, reusable `summary(bt)`, explicit extraction of raw tables,
the same proofs, independent metric calculation and one producer per answer.

- **A · Dedicated.** Claude's alternative. Keep the three public readers. Sizing
  starts in the overview. Add an export if a focused sizing request earns one.
- **B · Selectable.** Route every single-object report through `summary(x, what = ...)`,
  including standalone reports outside the overview. Preserve their focused read
  paths. Allow method-specific topics. Leave actual calculations and keyed lookups out.
- **C · Bounded hybrid.** Select an existing overview component directly when the
  object alone determines the question. Keep independently useful reports with their
  own inputs, lifecycle or evidence outside that vocabulary. No duplicate focused
  export for the same operation. This changes v1's exception for completion.

| Workflow | A · Dedicated | B · Selectable | C · Bounded hybrid |
| --- | --- | --- | --- |
| Read once, revisit several parts | `s$valuation`, `s$actions` | Same | Same |
| Check the stop before comparing runs | `ledgr_run_completion(bt)` | `summary(bt, what = "completion")` | Same as B |
| Inspect the mark policy alone | `ledgr_valuation_summary(bt)` | `summary(bt, what = "valuation")` | Same as B |
| Compare terminal treatments | `ledgr_corporate_action_summary(bt)$terminal_outcomes` | `summary(bt, what = "actions")$terminal_outcomes` | Same as B |
| Inspect sizing alone | `summary(bt)$sizing` reads the overview | `summary(bt, what = "sizing")` | Same as B |
| See the original selection and ordered alternatives | `ledgr_promotion_context(bt)` | `summary(bt, what = "promotion")` | Keep the audit reader and by-ID access |
| Review a sweep ranked by a supplied expression | `ledgr_sweep_review(x, rank_by, n)` | A review topic with its own ranking arguments | Keep the ranking operation |
| Investigate one decision, compute metrics locally or extract fills | Existing keyed, numeric and table readers | Same | Same |

**Count on a fixed denominator.** Overview plus completion, valuation, actions and
sizing take four public function names today with no public sizing value. A uses
four, or five for equal focused access. B and C each use one with four named topics.
Seed v1 uses two because it also keeps the completion export. These counts exclude
unrelated readers and future inventory additions. B and C diverge outside this group.

**F1's length claim fails for actions.** With `bt` and the spelling above, direct
actions takes 34 characters and the selector 29. Valuation goes from 27 to 31 and
completion from 24 to 32. The [terminal comparison](../../../vignettes/survivorship-bias.qmd#L1071-L1072),
[reopen check](../../../vignettes/survivorship-bias.qmd#L1172-L1197) and
[completion subset](../../../vignettes/point-in-time-inputs.qmd#L353-L361)
need the same fields either way. The choice turns on discovery and scope.

### Which trade is worth making?

A wins on autocomplete from a package prefix, dedicated help, typed signatures
and minimal edits. It can scale if new subjects enter the overview without a
focused export. Its cost then falls on callers who need only that subject. A
valuation query can establish inapplicability [before opening a connection](../../../R/valuation-summary.R#L53-L67).
The overview verifies the snapshot and computes unrelated evidence. Subsetting
afterwards cannot recover that shortcut. Keep A if the team values those focused
names more than a common entry point or cannot keep focused access equally narrow.

B offers the most uniform discovery. Its topic list can grow to mirror the
entire namespace. Promotion may carry a [filtered or unsaved selection](../../../dev/audit/ws11a/json/README.md#L68-L74).
Pulling that into every overview would make its cost depend on sweep size.
Keeping it selectable only introduces topics absent from `names(s)`. Sweep review
also has [ranking and top-count semantics](../../../R/sweep-review.R#L8-L43).
One selector would have to teach multiple signatures and invalid combinations.

**Prefer C.** For a new topic ask whether the ordinary overview already needs that
value, a researcher has a reason to request it alone, and it can be returned
unchanged without reading the whole overview. Require all three for a selector.
A field that is merely convenient to inspect stays a field. A new key, calculation,
independent audit or collection warrants its own operation only after an existing
table, component or reader fails the workflow. Apply this to completion too. Its
[diagnostic count](../../../R/availability-results.R#L159-L185) belongs to that
existing value. Status checks over many runs already have [inventory](../../../R/run-store.R#L905-L929).

For seed v2 propose `what` to match [results](../../../R/backtest-results.R#L1340-L1378).
Keep the second positional slot for `metrics`. Put exact, named-only `what` after
`...`. Start with overview, completion, valuation, actions and sizing. Reject unused
dots, partial or multiple topics and metric overrides on focused requests before
I/O. Today `what = "actions"` silently produced the same 60 or 80 lines as the
overview. Positional `"actions"` failed. Do not copy the positional results syntax.
List the choices in method help and errors, link topic help from each, and show
one relevant next call. Keep separate field documentation. Dispatch before the
overview hold. Require identical component values under the same evidence, including
classes, units and missing states. Never silently retry with an overview.

Removing `con` from the public surface is reasonable. A [corrupt-store test](../../../tests/testthat/test-result-reads-and-explanations.R#L467-L484)
passes it today. Keep that supplied-connection assertion against the internal
producer and exercise the same corruption through the public replacement.
Retain all existing source and diagnostic refusals. Update callers and NEWS together,
with no aliases. The [inventory](../../../dev/audit/ws11a/inventory.md#exports)
counts files including comments. It cannot establish popularity.

### Roadmap stress test

These are possible placements of research questions. The roadmap commits no
count of readers. Withdraw the earlier 15–33 estimate as a planning argument.
It assumed a new export per question and counted speculative work as growth.

| Roadmap question | A · Dedicated | B · Selectable | C · Bounded hybrid |
| --- | --- | --- | --- |
| [v0.3.1](../ledgr_roadmap.md#L576-L604) · Which revision was knowable for this instrument and date? | Focused evidence reader | Coverage topic plus keyed evidence | Reuse history or a keyed explanation. Add coverage only if the owning overview needs it. |
| [v0.3.2](../ledgr_roadmap.md#L705-L723) · What happened to a spin-off entitlement? | Extend actions | Extend actions | Same action component. Individual postings stay rows. No new summary name under any option. |
| [v0.3.3](../ledgr_roadmap.md#L726-L750) · How did ranks become holdings? | Allocation report if justified | Factor and allocation topics | Overview may carry an exposure headline. Keep a dated before, requested and realised comparison on the appropriate panel or table. |
| [v0.3.4–5](../ledgr_roadmap.md#L768-L811) · Which score drove this choice? How do vintages compare? | Trace and comparison readers | Provenance topic plus keyed reads | Extend decision evidence and cross-experiment comparison. A vintage pair is separate from one run. |
| [v0.4.x](../ledgr_roadmap.md#L814-L834) · Which refit was used? | Model-specific reader | Model summary topics | Summarise the fitted object if one exists. Link the run to the fit without loading it. |
| [Later direction](../ledgr_roadmap.md#L848-L858) · How did orders fill and what did financing cost? | Potential new readers | More run topics | An aggregate may earn a section. Order history needs keys and rows. Reassess when those capabilities exist. |

The nearer roadmap mainly adds scope, keys and time axes. A new chapter seldom
justifies another backtest topic. C gives contributors a test for that decision.
It cannot guarantee a smaller package. If adding a topic would force the default
to materialise a whole new history, the topic fails that test.

## 2. Disposition of the other findings

**F2 · Accept with precision.** Return a visible named summary with a pure printer,
run ID, effective metric context, withheld names and reason as fields. Use one
producer per component. [Metrics](../../../R/backtest-results.R#L424-L446) retain
their independent local path. Assignment preserved attributes in the probe.
Subsetting and flattening lost them. Keep essential qualifiers alongside the value
through supported projections. No promise covers arbitrary user transformations.
Audit loops and output capture, with explicit `print()` where side effects matter.

**F3 · Accept the disclosures, qualify “free”.** The stopped case reported
`current` marks before exhaustion. Lead with the stop. Preserve all eight
[disclosures](rfc_inspection_reporting_api_v0_2_3_response.md#L64-L74) at their
applicable scopes. Keep the primary count once even at zero. The [cash count](../../../R/availability-results.R#L180-L182)
discards the decoded rows after counting. Preserve the first actual instrument
and decision instant there if offering a point hint. [Sizing](../../../R/sizing-evidence.R#L199-L211)
already computes exposure where defined. Extra queries appear avoidable. Cost
is unmeasured. A printed handle still reads, a returned summary must reprint offline.

**F4 · Accept as the first seed v2 deliverable.** Complete a public field map
against the [45 stored fields and nested strings](../../../dev/audit/ws11a/json/README.md#3--field-register).
Distinguish public, internal and already decoded. Give each exposed field a name,
type, owner, missing-state rule and example caller. D15 governs parameter lists.
The [accepted handoff](rfc_native_representation_v0_2_3_synthesis.md#L321-L325)
requires agreement before experiment-record removal. It leaves storage layouts to probes.

- Prefer filterable completion columns to a duplicate record. Translate intended
  bounds to requested bounds. Include the [affected-exposure triple](../../../R/availability-economics.R#L363-L376)
  and all other available evidence beyond the [run listing](../../../R/run-store.R#L905-L929).
  Keep evaluation and completion status distinct, preserve the five assumption
  fields and distinguish absent, unknown and false. Never infer primary cash
  counts from score rows or require training candidates to have committed runs.
- The [identity help](../../../man/ledgr_identity_fields.Rd#L109-L114) and
  [cost guide](../../../vignettes/risk-and-cost.qmd#L339-L345) explicitly use
  `bt$config`. Treat these paths as public. Use the same location-free research
  fields in handle and detail. Keep runtime attachment separate from identity.
- Prefer typed reconciliation values at diagnostic sequence. Price wide sparse
  rows against keyed detail before fixing layout. Preserve explicit, absent and
  fallback feature evidence. A deduplicated identity must remain resolvable on
  a detached subset without hidden reads. Test that before adopting a side table.
  Preserve ordered promotion alternatives and the audit even without a parent.

**F5 · Accept the attempt instant, correct the recipe.** Keep decision time as
the input. [Matching](../../../R/availability-results.R#L784-L801) currently takes
the first match. Prove uniqueness or refuse ambiguity before publishing an attempt
instant. Keep recording time with [fills](../contracts.md#L3427-L3436). Use the
instrument history for reverse lookup, retaining all matches and explicit absence.
In the probe, `why[why$execution_ts_utc == t, ]` would return three rows for one
attempt because two missing instants produce missing indices. Teach the guarded
form below once the proposed field exists.

```r
at <- why$execution_ts_utc
why[!is.na(at) & at == t, ]
```

Portfolio diagnostics still matter for the other leg. Keep the existing history
recipe with the [cutoff, clock and carry cautions](../../../dev/audit/ws11a/round2.md#L37-L66).

**F6 · Accept the join correction and sequencing.** The verified 27 × 28 score
table had no run ID. Use session, fold, role and metric. Within train match the
selected key. Within a tested fold require a single test key and one unambiguous
row per recorded metric. Use the [fold's run ID](../../../R/db-schema-current.R#L195-L229)
to locate the linked run. Separate no test, missing score, failure, previous choice
and zero. Retain all training rows and labels without fabricating rejected inputs.
Prefer one comparison on the existing result over duplicating `wf$folds`.
Check its construction cost before making it eager. Ship with or after the
[previous-selection repair](rfc_native_representation_v0_2_3_synthesis.md#L151).
Keep the ranking rule. Correct the [unclassified metric error](../../../R/walk-forward-selection.R#L115-L126)
through a reviewed fix.

**F7 · Accept both workflows with limits.** A session inventory needs exact ID,
creation time, status, opening policy, metric, fold count and an invalid-evidence
flag. Filter by snapshot hash. Separate discovery from [verified opening](../../../R/walk-forward-inspection.R#L403-L428).
Prefer an explicit preparation reader, provisionally `ledgr_run_preparation(s, id)`.
Keep it out of ordinary run info. [Configured definitions](../../../R/backtest-config.R#L244-L281)
can distinguish an empty declaration from an expected set on this construction
path. Check all run states before requiring more storage. A failed preparation,
an empty selection and lost required rows need different answers. Preserve
[recorded sources](../../../dev/feature_parity/evidence/ldg3390/README.md#L121-L128),
ordered inputs and the distinction between declared, prepared and consulted.

**F8 · Accept the investigation, withhold performance conclusions.** The
[terminal read](../../../R/availability-results.R#L1-L31) builds evidence beyond
the [two fields consumed](../../../R/availability-results.R#L794-L800).
The [assumptions path](../../../R/valuation-summary.R#L490-L498) can reach
[ordered equity](../../../R/valuation-summary.R#L116-L120). Verify refusal parity
before narrowing it. Reuse an open walk-forward object for local changes.
The [by-ID readers](../../../R/walk-forward-inspection.R#L87-L95) returned equal
values on the probe. Opening also computes [derived views](../../../R/walk-forward-inspection.R#L51-L76).
Equal work is unproved. Keep both exports pending WS11b, including their
[mismatch refusals](../../../tests/testthat/test-walk-forward-fold-lifecycle.R#L675-L676).
Likewise [run info](../../../R/run-store.R#L1039-L1047) performs more work than a
[direct promotion read](../../../R/promotion-context.R#L392-L402).

Measure connection entries, proofs, decoder entries and rows decoded versus used
on cold and repeated reads before any optimization. Distinguish required validation
from wasted work. Keep elapsed time and memory for WS3 and WS9. No evidence yet
justifies a cache, persistent connection or extra index.

**F9 · Accept the split.** Presentation, guidance and the metric error can take
direct reviewed routes under current contracts. Keep public behavior, field names
and disclosure changes together here. Preserve the [freeze](../ledgr_roadmap.md#scope-freeze).
No new roadmap commitments or tickets follow from this review.

## 3. Decision for the maintainer

Recommend C with `what` and no separate completion exception. The product choice
is whether object-first discovery and isolated reads justify retiring the three
focused exports, or whether explicit names and individual help win under A.
B has no demonstrated advantage for the additional reports it would absorb.

Carry that choice and the field map into seed v2. A selector prototype cannot
settle a preference for names. No comparative spike is needed to choose the
vocabulary. Use the [spike protocol](../spike_protocol.md) if a disputed read
boundary or representation needs measurement. No new design has run.
