# Cut 65 proposal · WS127 · qualified retained exports

Role: record
Status: draft
Authority: [Maintainer approval](https://github.com/blechturm/ledgr/blob/b6e5bc1cc/dev/release/v0.3.0/maintainer_decisions_cut65.md)
subject to the [independent corrections](https://github.com/blechturm/ledgr/blob/b6e5bc1cc/dev/release/v0.3.0/cut65_proposal_check.md)
and reconciliation after Cut 64 integrates. Release lead owns registration
in tickets.yml. No implementation here.

[Q4](../../../inst/design/rfc/rfc_performance_admissibility_v0_3_0_synthesis.md#5-retained-observations-q4a-b)
and the [maintainer's choices](../../../inst/design/rfc/rfc_performance_admissibility_v0_3_0_maintainer_decisions.md)
govern. This corrects research population errors under the freeze.
Source references below use [integration c9ee62fb](https://github.com/blechturm/ledgr/tree/c9ee62fb)
unless otherwise stated. The return and trade resolvers remain unchanged.
Cut 64 adds stale-rate and membership proof. Neither proves which retained
observations belong to this selection. No change to its timing pin.
Report later R or src edits for the maintainer's timing disposition.

## Installed evidence

From the proposal root run Rscript --vanilla dev/audit/m1/exports65.R
with LEDGR_INTERNAL_DEBUG=0 before load and the matching installed ledgr
first. Uses only synthetic temporary stores. Verified closures on Windows
11 x64, R 4.6.1 UCRT, ledgr 0.3.0, DBI 1.3.0, duckdb 2.0.1. The private
green3-lib build c965788e4 has identical production code to the proposal
base 9a8a4017a (LDG-3448), not the integrated build. The independent
check above confirms the mixed defaults separately on c9ee62fb.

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

## LDG-3450 · qualify histories and refuse ambiguous wide requests

### Ownership before narrowing

Use this same boundary for trades in LDG-3451. Validate typed, exact
candidate_id and original candidate_row together with source sweep_id,
before dropping observations, changing IDs, coercing types or deduplicating.
Reject absent, repeated or malformed authority fields and ambiguous owner
keys. A child matching just one key or two different owners always fails.
Many observations per owner are expected. Never infer identity from position.

- At [base restoration](https://github.com/blechturm/ledgr/blob/c9ee62fb/R/sweep-retention.R#L1349-L1399)
  check associations on the template before either ID-only filter can
  erase a contradiction, including a contradiction on a row being omitted.
  Scope to the selected pairs in view order. For an ordinary narrow
  projection lacking keys, preserve analysis without granting admission
  or discarding unverified observations. No Q1 pass on every slice.
- dplyr filter, slice and arrange may carry the full parent's attributes.
  Apply the same rule before the next narrowing or first consuming export
  or save. When neither key is in view, omit a child only if its source
  and exact pair are proved by the intact parent or the original map
  (candidate_features, candidate_row and candidate_label). Unknown pairs
  fail. Check the in-view pairs against that map where present. No new
  dplyr dependency. Preserve [full inputs](https://github.com/blechturm/ledgr/blob/c9ee62fb/R/sweep-inputs.R#L22-L49)
  independently of retained membership.
- At the [resolvers](https://github.com/blechturm/ledgr/blob/c9ee62fb/R/sweep-retention.R#L1022-L1124)
  use [ledgr_evaluation_eligible](https://github.com/blechturm/ledgr/blob/c9ee62fb/R/evaluation-completion.R#L82)
  once on all supplied evaluation rows before completed projection.
  Retain LDG-3448 checks on the joint build. Validate evidence of the
  view before excluding owners. Reuse an already admitted population
  within one operation, never across public calls or via a trust flag.
- On [save](https://github.com/blechturm/ledgr/blob/c9ee62fb/R/sweep-persistence-schema.R#L105-L113)
  use the validated full map, check retention and membership, then write
  only the scoped observations. Check before [replacing the sweep ID](https://github.com/blechturm/ledgr/blob/c9ee62fb/R/sweep-persistence-schema.R#L170-L219),
  projecting columns or mutating storage. Keep save-as and saved_position.
- At [open](https://github.com/blechturm/ledgr/blob/c9ee62fb/R/sweep-persistence.R#L434-L488)
  keep the two existing child queries child-led, using left joins on stored
  sweep and original row. Refuse unmatched or ambiguous owners, including
  rows found only in the full grid, before projection. Only a saved member
  can supply its ID and status. Reconcile all children with validated
  [reconstruction](https://github.com/blechturm/ledgr/blob/c9ee62fb/R/sweep-persistence.R#L522-L640)
  before return. Preserve [both orders](https://github.com/blechturm/ledgr/blob/c9ee62fb/tests/testthat/test-native-sweep-inputs.R#L230-L238)
  (saved 4,2 and reopened original rows 2,4). Never clean up orphans.

### History and population

- Long retains DONE and INCOMPLETE with exact owner status on every
  observation including the first. Never synthesize DONE. No observations
  for FAILED, named FAILED refuses. Keep view order by default and named
  order otherwise. Validate structural first missing return and unique
  timestamps per owner. The first and last valued instants must equal
  achieved_start_utc and achieved_end_utc respectively. A dropped last
  observation can still be within bounds with contiguous indexes.
  Check stored pulse_index as 1 through count in strictly increasing
  time order before dropping it. Preserve a singleton and typed empty
  long output for a proved empty stopped prefix, even on named access.
  Do not infer missing interior dates from spacing.
- For both [wide values](https://github.com/blechturm/ledgr/blob/c9ee62fb/R/sweep-retention.R#L291-L312)
  resolve NULL against the supplied view, never surviving observations.
  Require a nonempty all-completed request. Refuse duplicate selector IDs
  only here, before names can collapse. Keep all other selectors unchanged.
  Preserve first-seen UTC union in candidate order, including unsorted
  unions, legitimate ragged missing observations and [reversible encoding](../../../inst/design/contracts.md#contract-result-return-panels)
  of ts_utc and ..ledgr_candidate_ collisions with lowercase UTF-8 hex.
- Keep the separate [panel path](https://github.com/blechturm/ledgr/blob/c9ee62fb/R/sweep-retention.R#L416-L514)
  with completed-only default, explicit exclusions, first-row handling,
  alignment and existing refusal classes. Keep matrix, data-frame and xts
  adapters on it. Preserve Cuts 59–60 including foreign-source refusal.

## LDG-3451 · separate the completed pool from deliberate trade access

- Apply the same ownership checks at subset, export, save and open.
  Require exact n_trades and per-owner trade_seq 1 through count.
  Detect duplicate, missing, excess, zero, gapped and orphan rows. Failed
  attempts have no scored rows. Never reconstruct trades from fills.
- Default to completed owners. Emit one ledgr_sweep_trades_excluded
  warning with excluded_candidate_ids in view order in text and payload
  even if none qualify. Return the typed empty result then. No warning
  for a genuinely empty view or all completed owners. A warning makes
  exclusions visible to pooled analyses that overlook metadata.
- Named DONE and INCOMPLETE requests, including mixed ones, return those
  owners in requested order then sequence. A failed ID refuses the request.
  Append character status from validated membership to every public trade
  including the typed zero-row schema. No stored status column.
  Preserve [filter objectives](https://github.com/blechturm/ledgr/blob/c9ee62fb/R/sweep-filter.R#L166-L185),
  their explicit completed population and scores. Share admission with
  both projections while independently validating each kind of evidence.

## Conditions in both tickets

Keep existing specific classes and parents at [selector validation](https://github.com/blechturm/ledgr/blob/c9ee62fb/R/sweep-retention.R#L1249-L1346).
Use this precedence for public long, wide and trade reads. Keep panels'
existing entry and alignment precedence.

1. Check object and argument type. With retention off use
   ledgr_sweep_returns_unretained or ledgr_sweep_trades_unretained.
   A promised but absent collection is missing evidence. Never convert
   unavailable retention to an observed zero.
2. Check selector syntax (ledgr_invalid_args including wide duplicates)
   and unknown IDs (ledgr_sweep_returns_candidate_not_found or
   ledgr_sweep_trades_candidate_not_found). Check typed admission,
   ownership and contradictions before narrowing. Use ledgr_invalid_args
   with reason corrupt_evidence for malformed live evidence absent a
   more specific class. Preserve ledgr_invalid_sweep_panel_input,
   ledgr_sweep_returns_first_row_invalid and ledgr_sweep_returns_incomplete_panel.
3. For ineligible requests retain ledgr_sweep_returns_candidate_not_completed
   or ledgr_sweep_trades_candidate_not_completed. Wide carries ordered
   excluded_candidate_ids. Empty view (character(0)) says “No candidates
   in this view. Supply a nonempty completed view.” Mixed says “Wide
   export requires completed candidates. Excluded <IDs>. Request completed
   IDs explicitly.” Where stopped owners exist, point to ledgr_sweep_returns()
   for qualified prefixes. If none completed, say so and direct to a
   different completed population. Failed-only says “All candidates failed
   (<IDs>). Inspect errors. No performance history is available.”
4. For missing promised observations use reason missing_promised_evidence,
   affected IDs and the missing endpoint, sequence or collection. Keep
   ledgr_sweep_returns_candidate_not_completed for absent required returns
   and ledgr_sweep_trades_candidate_not_retained for absent required trades.
   Distinguish proved losses from contradictory assignments, duplicates,
   excess or invalid types (corrupt_evidence). At open keep store and
   completion checks first, including ledgr_sweep_invalid_completion.
   Use ledgr_sweep_schema_incompatible with ledgr_invalid_store for invalid
   stored associations, distinguishing those same reasons.
5. Signal default trade exclusions only on successful validation. Say
   “Excluded <IDs> from the completed trade pool.” Add “Request stopped
   candidates <stopped IDs> explicitly to investigate their trades” only
   for INCOMPLETE. For failed-only say “All candidates failed. Excluded
   <IDs>. No completed trades are available. Inspect candidate errors.”

## Verification after integration

Retain the [accepted reviews](cut65-review.md), independent implementation
review and one independent Type 1 close across both tickets in order.
They share owner checks, retention readers and help. Separate witnesses
prevent a completed-only default from concealing lost history. Preserve
rejection reasons. Escalate a third correction or substantive public
departure through the lead. Return design questions to Type 2.

### Four approved existing test changes

1. [Retained evidence 85–87](https://github.com/blechturm/ledgr/blob/c9ee62fb/tests/testthat/test-return-panels-and-retained-evidence.R#L85-L87)
   drops an interior observation from owner-bearing rows for the ragged
   alignment refusal. Keep the original missing-owner case separately.
2. [Same topic 111–112](https://github.com/blechturm/ledgr/blob/c9ee62fb/tests/testthat/test-return-panels-and-retained-evidence.R#L111-L126)
   appends status in the exact column assertion. Keep the missing-trades
   class at 124–126.
3. [LDG-3448 99–130](https://github.com/blechturm/ledgr/blob/a9e5856aa/tests/testthat/test-return-panels-and-retained-evidence.R#L99-L130)
   on the other arm checks both trades by both explicit IDs. Separately
   verify completed-only default and exclusion disclosure.
4. [Fold core 259–262](https://github.com/blechturm/ledgr/blob/c9ee62fb/tests/testthat/test-fold-core.R#L259-L262)
   keeps both failed-only zero counts and adds the warning and typed empty.

Preserve economic assertions. No other existing setup or expectation
change without referral to the lead first.

### Repeat on the integrated pin

- Before registration reconcile exact sources and expectations after Cut
  64 integrates. Rebuild fresh format-137 stores. Repeat installed red,
  debug and production green on live, saved, reopened, closed copy and
  subset controls, serial and two workers. Check individual IDs and
  ordered mixed requests, all stopped, all failed, empty, zero, reserved
  labels, unavailable retention, singleton, ragged and aligned histories.
- Compare base and optional dplyr filter, slice, arrange and a subsequent
  base subset. Exercise one-sided and swapped keys before discard, wrong
  sweep, unknown pairs, missing status, endpoint deletion, gaps, count,
  sequence, duplicate and mapping-only orphans separately. Inspect raw
  saved child counts and keys including the omitted owner's sole win.
  Refuse invalid writes before mutation. Preserve the full grid.
- Check stored records and versions, snapshot and config hashes, keys,
  draws, order, metric context, panel hashes, selection and retry audit
  on like controls. A scoped subset intentionally loses extraneous
  observations. Recheck Q6, by-ID access including snapshot-scoped
  promotion reads, diagnostic statements and membership verification,
  stale-rate refusals, aligned walk-forward test runs including NULL,
  objective scores, DSR, MinTRL, PBO and foreign-source refusals.
- Update [result and diagnostic rules](../../../inst/design/contracts.md#contract-result-validation-diagnostics),
  [selection rules](../../../inst/design/contracts.md#contract-promotion-selection-status),
  ledgr_sweep_returns and aliases, ledgr_sweep_retention, sweep save/open
  and ledgr_condition_classes help and examples. WS12 teaches retention
  before execution, missing versus zero, completed exports and qualified
  investigation. Preserve WS136 prints. Coordinate combined qualification
  through the lead including full debug suite, debug comparison, build,
  both checks and applicable gates. No certification claim.

### Read cost and evidence limits

Reuse admitted vectors, map and existing row ordering. Match owner keys
once per child collection, group counts, endpoints and adjacent sequence
checks on those indexes, then project once. No added persistent queries,
per-candidate scans, R loops over growing collections, reconstruction,
fold work, public function, argument, dependency, stored field, format,
identity or hash change. Follow the [coding style](../../../inst/design/manual/optimization_coding_style.qmd).
Current evidence cannot prove every reassignment between indistinguishable
valid owners or a missing interior date with no remaining discrepancy.

Before close, book a window with the lead. Use paired measurements under
the [shared protocol](../../../inst/design/manual/benchmark_methodology.qmd)
on pinned installed integrated Cut 64 and candidate builds with the same
large retained inputs. Record candidate, history and trade counts, stable
orders, read/open, export, panel, filter and subset save costs separately.
Compare equal outputs first. Report changed populations and writes apart.
Report invocation counts, elapsed medians and spread, allocations and
peak memory with measurement limitations. No new gate or timing waiver.

## Update 54 correction index

- Base discard and one-sided matches → Ownership before narrowing, first bullet.
- dplyr inheritance and proved omissions → Ownership before narrowing, second bullet.
- Consistent export admission → Ownership before narrowing, third bullet.
- Full grid, subset writes and both orders → Ownership before narrowing, last two bullets.
- Stored orphans before projection → Ownership before narrowing, last bullet.
- Endpoints, sequence and legitimate gaps → History and population, first bullet.
- Wide-only duplicate refusal, encoding and order → History and population, second bullet.
- Warning class, payload and typed empty → LDG-3451, second and third bullets.
- Class precedence and distinct missing reason → Conditions, steps 1–4.
- Empty, mixed and failed-only guidance → Conditions, steps 3 and 5.
- Integration references → Authority and linked sources in both tickets.
- Existing expectations → Four approved existing test changes, items 1–4.
- Format-137 repeat and downstream checks → Repeat on the integrated pin.
- Grouped read plan and measured impact before close → Read cost and evidence limits.
