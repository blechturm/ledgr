# Cut 65 proposal · WS127 · qualified retained exports

Role: record
Status: draft
Authority: For independent cut review and maintainer acceptance. The lead
owns registration and sequencing in tickets.yml. No implementation here.

[Q4](../../../inst/design/rfc/rfc_performance_admissibility_v0_3_0_synthesis.md#5-retained-observations-q4a-b)
and the [maintainer's choices](../../../inst/design/rfc/rfc_performance_admissibility_v0_3_0_maintainer_decisions.md)
govern. This corrects research population errors under the freeze.
Base 9a8a4017a includes the Cut 70 test correction and LDG-3448.
Reconcile on integrated Cut 64 before registration, including WS132's
format and integrated Cuts 63 and 68. No changes to the timing pin.
Report any later R or src edits for the maintainer's timing disposition.

## Installed evidence

From the proposal root run Rscript --vanilla dev/audit/m1/exports65.R
with LEDGR_INTERNAL_DEBUG=0 before load and the matching installed ledgr
first. Uses only synthetic temporary stores. Verified closures on Windows
11 x64, R 4.6.1 UCRT, ledgr 0.3.0, DBI 1.3.0, duckdb 2.0.1. The private
green3-lib build c965788e4 has identical production code.

- Live and reopened, c8030c45 completed and c34aec45 stopped. Default
  wide returned 7 and 4 nonmissing returns, 8 and 5 equities. Explicit
  stopped wide refused. The diagnostic panel used only c8030c45.
  The stopped candidate supplied the sole win (+1) to the default pool
  yet explicit access refused. The completed owner had zero trades.
- Separate manual damage on each result turned all 13 long rows into
  DONE by removing status and returned trade sequence 2 for one trade.
  Moving five stored return rows or the only trade to absent row 77
  independently reopened as eight returns or zero trades. The
  [inner joins](../../../R/sweep-persistence.R#L434-L487) lost evidence.
  These corruption probes establish refusal obligations. Ordinary
  mixed exports need no manipulation.

- With optional dplyr 1.2.1, filter to DONE or slice the first row.
  Both views expose eight returns and no trades, like base subsetting.
  Unlike the base subset they keep both owners in attached attributes.
  Saving each view persisted 13 returns and one trade. A stricter read
  alone would refuse artifacts just written by a supported workflow.

## LDG-3450 · qualify long histories and refuse ambiguous wide requests

1. At the [resolvers](../../../R/sweep-retention.R#L1022-L1075) retain
   opt-in and unknown-ID errors. Validate supplied membership with
   [WS124 admission](../../../R/evaluation-completion.R#L107) including
   LDG-3448, before a completed projection. Validate original row and
   candidate ID as unambiguous owner keys, with source sweep ID. Reject
   missing, duplicate, malformed and conflicting authority before coercion
   or deduplication. Use exact matching and the original row even on a
   filtered or reordered view. Keep view order by default and explicit
   ID order otherwise. Refuse repeated requests with ledgr_invalid_args
   before wide names can collapse. Do not recover missing fields from labels.
   For both histories and trades scope inherited attributes to the view
   before export or save. A match on either ID or original row requires
   both to identify the same member in this sweep. Never filter away a
   one-sided or cross-wired match. Exclude out-of-view parent observations
   without dropping their [grid settings](../../../inst/design/contracts.md#contract-native-sweep-inputs).
   On save check omitted pairs against the already admitted full map.
   Use the same scoping in both tickets for the respective child.
2. Keep DONE and INCOMPLETE long rows in scope and qualify every row,
   including the first, against its owner. No invented DONE. Explicit
   FAILED refuses, default supplies no failed observations. Require
   structural first missing period return, unique timestamps within
   owner, ordered retained history within achieved bounds. Distinguish
   an evidenced empty stopped prefix (typed empty long result even on
   named access) from absent promised history. Preserve one-observation
   prefixes. No inferred interior dates, synthetic values or mandatory
   alignment for exploratory exports.
3. For both wide values require a nonempty all-admitted requested
   population. Resolve NULL against the supplied view before consulting
   which IDs happen to have retained rows. On mixed default, no eligible
   rows or explicit ineligible requests, use the existing
   ledgr_sweep_returns_candidate_not_completed class with ordered
   excluded_candidate_ids and guidance to request completed IDs or use
   ledgr_sweep_returns() for qualified prefixes. Never silently narrow.
   Keep the [reversible encoding](../../../inst/design/contracts.md#contract-result-standard-metrics),
   UTC union and ragged missing observations among completed candidates.
4. Retain the separate [panel path](../../../R/sweep-retention.R#L416-L469)
   with completed-only default, explicit exclusions, first-row handling,
   alignment and current refusal classes. Keep matrix, data-frame and xts
   adapters on it. Reuse an already admitted population inside the same
   operation. Keep Q1 checks on every supplied row and the Cuts 59–60
   diagnostic and foreign-source boundaries. No new public trust flag.
5. In [save](../../../R/sweep-persistence-schema.R#L170-L219) verify
   retention, source ownership and status before replacing the sweep ID
   or narrowing columns. Re-saving a valid subset under a new ID stays
   supported. At open preserve every child for this sweep, for example
   by a child-led left join, rejecting missing owners before projection.
   Check recorded pulse indexes in order, and reconcile histories
   against validated owners before returning results. Every stored child
   must belong to a saved member, even when its row exists in the full
   grid. Preserve saved_position separately from the reader's original
   candidate_row order. Never backfill or silently clean up orphans.
   Keep unretained,
   missing and corrupt evidence distinct. No new lookup per candidate.
   A malformed live owner or saved association needs a classed invalid
   input or invalid store refusal respectively. Preserve existing
   specific missing-history, first-row and panel refusals.

## LDG-3451 · separate the completed pool from deliberate trade access

- Reuse the same ownership boundary for closed trades at save, open
  and [export](../../../R/sweep-retention.R#L1076-L1124). Validate
  exact n_trades and per-owner sequence 1 through that count, including
  duplicate, missing, excess, zero, gapped and orphan rows. Do not trust
  a single surviving row as proof of the count. Failed attempts have
  no scored rows. Validate supplied evidence before excluding owners.
  No fills reconstruction or status column in storage.
- Default to completed owners. On exclusions signal one classed warning
  ledgr_sweep_trades_excluded with excluded_candidate_ids in view order,
  identify the IDs and explain named investigative access only for
  INCOMPLETE owners. Never suggest requesting FAILED rows. Signal even
  when none qualify, returning a typed empty tibble. No warning on a
  genuinely empty view or all-complete request. A warning is visible to
  pooled analyses where a column alone or a quiet attribute can be missed.
  This disclosure choice is proposed for review.
- Named DONE and INCOMPLETE requests, including mixed ones, return only
  those owners in requested order then trade sequence. A failed ID
  refuses the request. Append character status from validated membership
  to every public trade, including the typed zero-row schema. Keep
  unretained, not-found, not-completed and candidate-not-retained
  refusals. Preserve closed-trade objectives' [explicit completed
  population](../../../R/sweep-filter.R#L165-L185) and scores. As for
  panels, reuse the filter's admitted population inside that call while
  independently checking trade evidence. No second Q1 traversal.
- Group validation at existing boundaries using aligned vectors and
  grouped counts. No R loop over rows or new per-candidate scan, additional
  persistent query, execution, hash, schema, retention mode or API.
  A moved child assigned to another valid owner with indistinguishable
  evidence cannot in general be proven from current storage. Verify
  recorded consistency only. Escalate a need for new authority.

## Review and verification

Obtain Type 2 review of the proposed disclosure and evidence boundaries
before implementation. One WS127 in ticket order with an independent
Type 1 close across both tickets. They share owner checks, retention readers and help. Separate
witnesses prevent a completed-only default from concealing lost history.
Keep WS126 and the format transition independent. Return unresolved
semantics to Type 2. Preserve rejection reasons and escalate a third
correction. Lead sequences WS136, revalidation and identity evidence.

- Extend the existing retained-evidence, selection, native sweep input,
  restoration, persistence and objective topics. Prove installed red
  then debug and production green, live, restored, saved, reopened,
  closed copy, serial and two workers. Include mixed, all stopped, all
  failed, empty, zero, explicit subsets and order, reserved labels,
  unretained, ragged and aligned controls. Exercise wrong sweep, missing
  and swapped IDs, wrong row, missing status, malformed counts, partial
  deletion, duplicate/gap and saved orphans independently. Refuse invalid
  writes before mutation. Preserve legitimate completed rankings,
  diagnostic results, panel hashes, membership, selection and retry audit.
- Compare base subsets to optional dplyr filter, slice and arrange on
  exports and save-as. Check raw saved child counts and member keys,
  including the omitted owner's sole win, before reopening. Preserve
  the [full map and both orders](../../../tests/testthat/test-native-sweep-inputs.R#L230-L238).
  Test one-sided ID and row matches, cross-wiring and orphans owned
  by mapping-only candidates. No new dependency.
- Preserve the [ragged panel refusal](../../../tests/testthat/test-return-panels-and-retained-evidence.R#L85-L87)
  with a genuine owner-bearing control. The current fixture substitutes
  public long output without candidate_row. Keep that missing-owner case
  separately. Retain LDG-3448's two-trade assertion via both IDs,
  add the qualified default and exact public column order. Assert the
  failed-only warning and typed zero in test-fold-core.R. No weakening.
- Update the result and diagnostic [contracts](../../../inst/design/contracts.md#contract-result-validation-diagnostics),
  [selection rules](../../../inst/design/contracts.md#contract-promotion-selection-status),
  affected retention and condition help and examples. WS12 teaches
  retention choices before execution, missing versus zero, completed
  exports and deliberate qualified investigation. Preserve WS136 prints.
- Compare exact stored records, versions, snapshot and config hashes,
  candidate keys and draws, saved order, metric context and applicable
  panel and promotion evidence on matched valid controls. Only public
  qualification, exclusions, refusals and trade shape should change.
  Coordinate one full debug suite, debug comparison, build, both checks
  and applicable gates through the lead. Revalidate integrated Q6,
  aligned walk-forward evidence and Cut 64. No certification claim.
