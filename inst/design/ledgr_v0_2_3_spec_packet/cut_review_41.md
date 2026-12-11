**Verdict: CHANGES_REQUIRED**

Type 1, draft Cut 41 / WS69 / LDG-3337. Paths below are relative to
`C:/Users/maxth/ledgr-wt/cut41-removals`. The batch, sixth cell and
maintainer's keep rule are retained. The findings correct their inputs and
implementation conditions; they do not choose a different optimization plan.

| Item | Verdict | Reader/caller check and condition |
| --- | --- | --- |
| A-02 | holds with a condition | `fold-loop.R:556-558,710-713`: use the directional scalar predicate below, including missing/non-finite cases and division order. Keep both production refusals and their positions. |
| A-14 | holds | `prepared_facts:501-506`: initialize a character vector with empty strings and fill positive winner positions. Valid compiled winners are zero or an index into `lifetime_fact_ids`; unknown IDs remain empty. Preserve names, repeated IDs and empty output. Resolver/segment construction supplies this invariant. |
| A-13 | holds with a condition | `prepared_members_at`, `prepared_facts`, both views: carry positions only inside provider closures. Fixed members need their configured order; held nonmembers outside `key` need NA positions, not omission. Keep `facts(cutoff, ids)` and all returned shapes unchanged. F5. |
| A-20 | holds with a condition | `prepared_seek:324-340`: the remembered minimum next boundary is a cache. Recompute after initialization, every advance and every rewind; update `last_cutoff` even on a skipped scan; skip only strictly below the boundary. Compare cursor state without mutating production state in debug. F5. |
| A-21 | holds with a condition | `prepared_facts`, `decision_view`, `execution_view`, `ledgr_carrier_execution_view`, marks and disposition re-read: normalize at callable boundaries; use numeric epochs inside. Keep the class, tzone and value of `facts`/execution-view `cutoff`, and accept the same classed inputs as before. F5. |
| A-15 | wrong | `provider_from_plan:472-529` returns `fixed_ids` without deduplication. With no membership rule, configured `c("A","A")` and positions `c(A=0,Z=1)` produce axis `c("A","Z")` today, versus `c("A","A","Z")` after deletion. Public experiment normalization rejects duplicates, but the provider and config validator do not. F2. |
| A-11 | holds | Searched counters and lookup readers: only cache-set increments `build_counts`; `preparation_counts` is only carried. No maintained reader in R/, tests/, tools/, vignettes/ or non-design inst/. Fixture and inspection builders use the same lookup service. |
| A-01 | holds with a condition | `validate_strategy_targets:35-38`: clear attributes and restore exactly the axis names on `u`; retain storage type. `as.numeric(u)` is not the stated attribute-only edit. Keep the ordinary validation/normalization paths unchanged. |
| A-17 | holds | `marks_pulse:114-119`: provider `held` is named in axis order, including empty axes. `unname(view$held)` preserves the logical operands to valuation. `carrier_provider_view` already checks the name/axis invariant in debug. |
| A-16 | holds with a condition | The full axis is distinct members followed by distinct disjoint held nonmembers. Because A-15's universal claim fails, a prefix length must be the distinct-member length, not blindly `length(members)`. Retain the canonical `%in%` form on the duplicate-fixed-member case or drop this edit too. F2. |
| A-04 | holds | `p2_decide:401-408` hands P3 `sq = tq = pos_start` on a skip, after P1 settlement and any re-read. Actionable is empty; P3's remaining live-stage/epoch assignments and empty-plan return stay. P4 still binds the next boundary; P5 still reconciles. |
| A-22 | holds | `availability_restrictions:255-263`: status restrictions are already built; when the plain provider lifetime vector has no inactive entry, the lifetime branch writes nothing. Preserve the existing status reasons and named empty shapes. |
| A-03 | holds | On a scheduled skip `differs` is empty and the plan is NULL, so neither the residual-row path nor fill-cleanliness path reads `cleanc`. Keep `bind_boundary()` outside the guard. On deciding pulses retain the computation for both readers. |
| A-12 | not plain | Shrinking `next_open` changes the planner's run-axis input to actionable order and requires changing `next_open[pos]`. Direct suite callers still pass run-axis vectors, notably `test-fold-carrier.R:230-235` with two opens but one actionable row. Return under decision (4). F3. |
| A-05 | holds | P5 recomputes equal marked gross operands on a skip. With held valuation it first replaces `decision_pos`, `sq`, `tq` together at lines 699-701. With a full view or complete planes, no P4 fill changes positions. Reuse one gross for all three skip exposures, including with a risk plan. |
| A-06 | holds | Check NULL before reset/patch dispatch, retaining dispatch and validation order for every non-NULL state update. Reset, patch and complete replacement still reach their existing helpers; no skip update is invented. |
| A-07 | holds | `decision_names`, `decision_axis_ok`, `n_decision` have no skip reader. `decision_ids` and `pos_start` do: skip evidence needs them. Move only the three named locals. |
| A-09 | holds | `id_to_idx` has no lookup reader. The supplied-index alignment check is internal to the unexported refresh helper; no maintained caller supplies that argument. Public fixture universe validation remains. Remove its unused construction/helper/argument consistently, including fixtures. |
| A-10 | holds | Only writes to lookup `projection_idx` and `readable_feature_names`; feature reads use `feature_lookup` and `feature_vector`. Keep the actual fold projection index, cutoff, prepared readable sets and accessor captures. |
| C-01 | holds with a condition | The fold's `tick` is empty, but removing emitter formals breaks the three direct calls in `test-event-staging-and-parallel-sweeps.R:442,447,451`. Return under decision (4), without an unused compatibility argument. F3. |
| C-02 | holds | `explicit_keep` and `logical_keep` are installed by `parsed_keep` before all rebalance readers; `exits` is installed in adjust before its readers. `preserve` is read and must remain. |
| C-03 | wrong | Every route does call the normalizer, but `as.numeric()` can dispatch and return a class whose `names()` differs from the checked input names. The reproduced public helper input changes `sizing_skipped` from `"A"` to `c("A","A")` when both duplicate guards are removed. F1. |
| C-04 | holds | Omit only the temporary origin argument at `target_size:740`; the constructor's default NULL is valid and the final public origin list is installed immediately. No change to `ledgr_target()` or origin validation for its other callers. |
| C-05 | holds | `is.null(n) == is.null(fraction)` is exactly the refusal predicate. Preserve its location after score-name checks and before pool/argument validation; neither `is.null` dispatches. |
| C-06 | holds | Plain integer `source_position` subtraction already gives integer NA. The subsequent indexed NA assignment changes no value, name or type. The axis refusal and all valuation instrumentation remain. |
| C-07 | not plain | The removed production work captures a debug witness: `tail_before_append` is read by `lots$appended = tail > tail_before_append` at `lot_general:1008`. Capture it under the same `debug` flag before append; retain the comparison and `ledgr_lot_applied()` call. This touches debug plumbing, not economic behavior. F7. |
| C-08 | holds with a condition | `post_cash` reads only selected parent ID, gross cash and fact ID from `source_rows`. Select each column at `held` before its existing coercion. Preserve row order, repetition and the wide accounting event output. |
| C-09 | holds | `post_disposition` reads only `source_rows$fact_id`; use `state$rows$fact_id[selected]` with its existing coercion. All mark/disposition/refusal readers use other bindings. |
| C-10 | holds | Reuse the already converted selected gross-cash vector in cash effects and event evidence; multiplication and summation order remain. This overlaps C-08 and must not be counted as independent measured saving. |
| C-11 | holds | `entry_price` reads held quantities, unknown basis and cost basis, but neither anchor nor `known_entry`/`known_exit`. Move anchor preparation below its return; keep the quantity/held preparation it actually needs. |
| C-12 | holds | Exit fields use `exit_bar`/`known_exit`, not held quantities or entry anchors. Prepare entry operands in entry branches, preserving the unknown-field refusal and the independent anchor updates on fills/settlements/carry. |
| C-13 | holds | Hoist names once in the envelope; retain the schema constructor for the actual empty block. The published names still come from the canonical schema. |
| C-14 | holds | Schema first three names are exactly `run_id`, `diagnostic_seq`, `ts_utc`, matching the initial list. The remaining fields are appended in schema order by `setdiff`; the final reselection is an identity operation. |
| C-15 | holds | Handler construction copies `sink$diagnostic_keep`; NULL removes the field. Fold guards use with `!is.null(keep_fn)`; writer exposes it but does not invoke it. Memory keep remains. No suite reader of the durable method/capability was found. |
| C-18 | holds with a condition | Preserve the complete ordered list before framing, NULL/deletion behavior, `.n` coercion/refusals before unknown-column refusal, and the canonical nonplain `as.data.frame` path. Empty prototypes alone do not prove these. Add the construction comparison in F6/F7. |
| C-21 | holds with a condition | First max-weight validation must stay in place; only later checks on plain immutable inputs can be omitted. Classed inputs can dispatch differently on successive checks. Keep their original checks and every per-step price refusal. F6. |

F1 (high), C-03, `strategy-helpers.R:399-400,453-457,771-797`.
The upstream duplicate check does not prove uniqueness of the later
`names(weights)`/`names(add_value)` results. The source comment at 437-440
already identifies this class/normalization edge. Reproduction:
`as.double.review41_amount` returns a `review41_normalized` numeric;
`names.review41_normalized` returns `c("A","A")`, although the original
amount has names `c("A","B")`. With A unpriced, the baseline fallback
deduplicates skipped IDs with `union`; deletion selects the fast concatenation
and emits duplicate skipped IDs. This is a changed helper result, reachable
through `ledgr_target_adjust()`, not merely a different private allocation.

Append this exact text to decision (2):

> C-03 is dropped. Its normalizer checks the input names before a dispatched
> numeric conversion; this does not prove uniqueness of names read from the
> converted amount. Retain the fast-path duplicate guards. No replacement
> optimization or normalizer change enters this cut.

F2 (medium), A-15/A-16, `availability-provider-prepared.R:472-546`.
Key uniqueness does not imply fixed-member uniqueness: the no-rule closure
returns `fixed_ids`, not a subset of `key`. Public experiment entry establishes
uniqueness (`experiment.R:480-500`), but `validate_ledgr_config()` checks only
character/nonempty/nonmissing IDs (`config-validate.R:155-161`); provider
construction and the result-reader route do not establish the proposed
universal invariant. Held IDs outside the key are supported: stable-ID
deduplication of extras keeps them distinct without proving anything about
members. The synthetic direct-provider input in the table demonstrates the
value change; it is not evidence that an ordinary new experiment admits a
duplicate universe.

Append to decision (2):

> A-15 is dropped: fixed_ids is not proved unique at every provider entry,
> and removing unique() changes the existing provider answer for duplicate
> configured members. Keep the existing axis construction. A-16 may use a
> member-prefix construction only where the member list is proved distinct;
> preserve the canonical membership result for duplicate fixed members, or
> drop A-16 and record why. Do not strengthen config validation in this cut.

F3 (high), A-12 and C-01, decision (4) and LDG-3337 scope.
The draft names C-15 as a possible test dependency but misses two actual
dependencies. The planner tests supply full run-axis opens. Replacing
`open <- next_open[pos]` with an actionable-vector read changes their input
meaning; e.g. `context_pos=1:2`, `actionable_k=2L`, `next_open=c(10,20)` must
price at 20. The emitter test supplies a sixth positional callback even on
its empty tail call. Removing that formal gives `unused argument` instead of
the tested next-row result. The brief forbids test migration, and decision
(4) explicitly returns affected items to the maintainer.

Append to decision (4), and use it to qualify the scope/acceptance references
to all 36 items:

> A-12 and C-01 return to the maintainer before implementation. Existing
> tests consume the planner's run-axis next_open argument and the emitter's
> tick argument. Their proposed interface changes are not authorized by
> this no-test-change cut. Until an explicit disposition, leave both items
> unimplemented and record them as returned, not done. Keep no unused
> compatibility argument and do not alter a fixture to make either edit fit.

F4 (medium), A-02, decision (3).
For two length-one doubles and the fixed nonnegative tolerance, this is the
scalar test equal to `isTRUE(all.equal(as.numeric(a), as.numeric(b),
tolerance=t))` (the conversion drops names/attributes):

```r
a <- as.numeric(a)
b <- as.numeric(b)
if (is.na(a)) {
  equal <- is.na(b)
} else if (is.na(b)) {
  equal <- FALSE
} else if (a == b) {
  equal <- TRUE
} else {
  scale <- abs(a)
  if (!is.finite(scale) || scale <= t) scale <- 1
  d <- abs(a - b) / scale
  equal <- !is.na(d) && d <= t
}
```

The target operand is **recorded**, not expected cash, in P3; it is **cash**
in P5. The expected cash is `b` in both. At `t=1e-8`, `(a,b)=(t,2*t)` passes
but `(2*t,t)` fails. A pure relative test rejects `(0,t)` and tiny finite
pairs that the canonical absolute branch accepts. Missing pairs NA/NA,
NA/NaN and NaN/NaN pass canonically; one missing operand fails. Equal signed
infinities pass, opposite infinities and finite/infinite pairs fail. A naive
`abs(a-b) <= t*abs(a)` mishandles all these non-finite cases (Inf <= Inf can
even accept unequal infinities). At the boundary, use `<=`, and retain
division rather than substituting a multiplied threshold: floating-point
rounding can move equality. `max(1,abs(a),abs(b))` also changes the finite
relative rule for `t < abs(a) < 1` and makes it symmetric.

Append to decision (3):

> A-02 preserves all.equal's target/current direction: recorded cash is the
> target at P3 and posted cash at P5. After numeric conversion, paired
> missing operands compare equal; exactly equal operands, including equal
> infinities, compare equal. Otherwise use abs(target-current)/scale <= t,
> rejecting missing differences, with scale = abs(target) only when that
> scale is finite and greater than t, and scale = 1 otherwise. Keep the
> exact-equality short circuit and both refusals in their existing order.
> Debug compares the replacement Boolean with the canonical expression on
> every evaluation that reaches the tolerance test, before acting on it.

F5 (medium), provider edits A-13/A-20/A-21, decisions (2)-(3).
`availability-results.R:448-474` reconstructs views outside execution;
`availability-economics.R:207` obtains one for frozen-opening detection.
Pulse inspection calls the same fold through `pulse-snapshot.R:409-439`.
The public provider-list operations remain callable independently. I found
no maintained direct `provider$facts(...)` call outside its view closures in
this tree; the reading's inspection-specific direct-facts claim is not
supported by that search. That is not permission to change its arguments or
answers. In the fold, execution-time facts can be queried after a close and
then the next decision cutoff can be earlier; rewinds are not hypothetical.

For A-20, boundaries and codes are immutable closure-local data. A cached
minimum next boundary is consistent with the manual's cursor/incremental
maintenance rules; caching is allowed, but the scan cannot be suppressed by
an incompletely invalidated value. For example, on boundaries A=(2,5), B=3,
query 6, rewind to 1, then query 3: retaining the post-6 boundary misses both
advances. Equality at 2 must advance A. Repeated cutoffs must remain inert.
This is a correctness condition, not a Type 2 objection to having a cursor.

Append to decision (2):

> A-13 and A-21 change only provider-internal plumbing. facts, decision_view
> and execution_view keep their existing arguments, output field order,
> names, types, attributes, cutoff values and refusal behavior for all
> callers. Preserve configured member order, duplicate requested IDs,
> unknown held IDs and empty selections. Before timing, compare complete
> baseline/candidate operation results on mixed calls with repeated and
> descending cutoffs, including a next-open cutoff followed by an earlier
> close. Numeric epoch plumbing does not replace the classed boundary
> behavior seen by independent callers.

Append to decision (3):

> A-20 caches the earliest unread boundary of its own immutable segment
> table. Initialize or recompute it after every full re-seek and every
> advancing scan, including rewinds. A skip requires a nondecreasing cutoff
> strictly below that boundary, and still records last_cutoff. Equality
> takes the canonical scan. Define the exhausted/empty case as Inf without
> adding warnings. Debug evaluates the full scan from a copy of the
> pre-seek cursor and compares the resulting cursor and readable codes,
> without changing production cursor state or instrumentation.

F6 (high), C-18/C-21, decision (2).
C-18's caveat is real. `ledgr_accounting_rows(bogus=1,.n=-1L)` currently fails
in default construction with `invalid 'times' argument`, before checking the
unknown name. Starting with an empty schema and checking names first changes
the refusal. NULL replacement deletes a list entry today; expanding defaults
after deletion can instead turn that refusal into a valid frame. Named,
matrix, list, classed and POSIXct-subclass supplied columns must retain the
same `as.data.frame()` dispatch. The existing topic test covers many of
these, but not every construction/refusal edge.

C-21's immutable-input reasoning holds for the fold's plain primitives.
It is not a proof over arbitrary accepted numeric objects: a numeric close
with `length.review41_close` returning 1 on its first call and 2 on its
second makes two cap steps refuse with `ledgr_invalid_risk_context` today;
an unconditional once-only validation returns 1. This was reproduced on a
copied function in the probe process. Retaining first validation alone does
not preserve that nonplain behavior.

Append to decision (2):

> C-18 preserves the canonical ordered column list before framing, including
> supplied NULLs, repeated names and original replacement order. Invalid or
> nonplain .n inputs retain the original constructor path and its refusal
> before unknown-column checks; do not normalize .n earlier or differently.
> Supplied columns retain their existing handling and nonplain framing
> delegates to as.data.frame() exactly as before. C-21 omits later repeated
> shape/equity checks only on the fold's plain immutable operands: sq,
> equity, close, IDs and the primitive compiled-step contents. Inputs that
> can dispatch user methods retain the original checks at every max-weight
> step. Do not coerce them into the optimized domain. The first
> check remains at the first max-weight step, after any preceding long-only
> steps, and every per-step price refusal and debug post-risk check stays.

F7 (medium), decision (3), scope and debug acceptance.
The four named checks are not a complete list: C-18 relies on a changed
default-construction invariant and already has a canonical framing
comparison. Preserve that comparison and add one at the column-list
boundary. A-15's proposed check cannot legalize a production value change;
with that item dropped it has no purpose. A-13 and A-20 need the prescribed
differentials; A-02 does too. A-16's distinct-member condition must be
asserted where its prefix shortcut is used. A-17 already has an appropriate
name/axis assertion in the carrier. C-07 must use the kernel's `debug`
argument, not the global flag: its witness is read under that argument.

Replace the sentence starting "The other items are deletions" in decision
(3) with:

> The A-15 check is omitted with that dropped item. Where A-16 uses the
> member-prefix shortcut, debug compares its flags with axis %in% members.
> For C-18, debug constructs the canonical ordered column list using the
> original defaults and replacement operations and compares it with the
> replacement list by identical() before framing; a difference raises
> ledgr_internal_error. Keep the existing direct-frame/as.data.frame debug
> comparison on its existing plain-input domain. Do not invoke user S3
> framing methods an extra time. C-07 captures tail_before_append under the
> same debug argument that reads the witness, before tail is modified; the
> appended-lot assertion and its inputs remain unchanged. Other existing
> debug checks stay. Each new comparison must fail under a scratch fault.

In LDG-3337 scope and acceptance, and the WS69 review instruction, replace
"four debug checks" / "The four debug checks" with "debug checks required
by decision (3)" / "The debug checks required by decision (3)" and replace
the named four-item scope sentence with:

> Decision (3) owns the debug comparisons for A-02, A-13, A-16, A-20 and
> C-18, where those items are retained, and the preservation of C-07's
> existing witness. Dropped items add no checks.

F8 (medium), decisions (5)-(8), measurement.
"A/A noise" is undefined for elapsed time: median absolute differences,
MAD about a median, a ratio margin and a median percentage are different
statistics. The blanket "a tie ... reverts" also conflicts with allowing
regression cells to be unchanged or exactly at their allowed noise. The
shared checker does not implement decision (8): `foreign_r` is expressly an
annotation, never a rejection (`check.R:13-15`). A frozen Cut 41 script
must make that return observable instead of inheriting Cut 40's behavior.

Replace decision (6) with:

> (6) Keep rule, set by the maintainer on 2026-12-11 ("Faster beyond
> noise"). For each cell let d_i = 1000 * (candidate_seconds_i -
> base_seconds_i) for its twelve registered pairs, and N = median(abs(d_i))
> from that cell's baseline A/A record. N is in milliseconds and is not MAD
> about the paired median or a percentage/ratio statistic. Keep only if
> median(d_i) <= N for every cell, and, for
> run_sharadar_long_unscheduled, -median(d_i) > N and sum(d_i < 0) >= 7.
> Equality of a pair's times does not count as faster. Equality of the main
> saving to noise fails; equality of a regression-cell slowdown to noise
> satisfies its non-regression bound. The seven-pair condition additionally
> rejects a six-faster/six-slower split whose even-sample median saving
> exceeds noise. There is no 5% threshold. A failed bound or count, invalid
> record, contradictory record or output difference reverts the entire
> batch and returns to the maintainer. No retry, widened noise or retained
> subset is authorized.

Append to decision (5):

> The frozen script checks all six cells and all twelve unaltered pairs in
> both windows, with matching work and baseline identity. Preserve Cut 40's
> five workloads exactly; the sixth differs from its long Sharadar run only
> by schedule = NULL and carries a distinct work descriptor. Ratio bounds
> remain validity sentinels. Before the first slot, demonstrate the frozen
> decision logic on synthetic records that separately violate a regression
> bound, the main saving bound, the seven-pair count, the peak-memory return
> and the foreign-R rule; none may report KEEP. These are checker probes,
> not product tests or a timing window.

Append to decision (8):

> The Cut 41 script checks foreign_r in every raw.csv row and every
> host.csv before/during/after snapshot for both windows. Any nonempty
> annotation returns the window to the maintainer; missing required host
> evidence refuses it. No annotation is silently filtered. The host must
> remain reserved throughout; endpoint samples cannot establish the absence
> of a process that starts and exits entirely between samples. Record that
> observation limit. The shared checker's background-activity policy does
> not discharge this cut-specific rule.

The unscheduled cell adds about `24 * 41.23 = 989.52` seconds of timed calls
per window, or 16.5 minutes; A/A plus comparison add about 33 minutes, before
store copies, verified opens, preparation, startup and host probes. There are
144 slots per six-cell window. `runner.R:233` uses synchronous `system2()`
without a nonzero timeout; `thresholds.csv`'s 1000 is a **ratio**, not a
1,000-second timeout. There is no intrinsic 41-second slot problem. Freeze
any external launcher's window allowance from the full lifecycle, before
launch, rather than discovering a short supervision timeout mid-window.
Peak noise is already defined correctly in (7); its return must prevent an
automatic KEEP while leaving the numerical memory result report-only.

F9 (low), decision (10), review grain.
One ticket can serve the maintainer-selected batch. Net lines and function
samples alone do not identify which edit a close reviewer accepted,
especially A-13/A-15/A-16 and C-08/C-10. No ticket split is needed if the
per-item account is made concrete; independently shipping subsets would
conflict with this batch's keep rule.

Replace decision (10) with:

> (10) One item table records all 36 candidates as done, dropped or returned,
> with reason, changed symbols and final diff locations, actual net
> production lines, the invariant/reader or refusal argument, and a pointer
> to the applicable existing test or baseline/candidate probe. Record shared
> edits once and cross-reference overlapping items. Give the total and,
> where the list gives a profile size, the functions' before/after samples
> in one scheduled and one unscheduled profile per build. Before timing,
> exercise retained changes outside the six workloads with small exact
> comparisons: corporate cash/disposition, declared state with skip and
> changing axes, multiple max-weight steps and refusal order, provider
> mixed/rewinding reads, fixture contexts and pulse inspection. Reuse
> suitable existing suite cases; missing equivalence evidence uses a small
> probe, without changing tests or adding one test per item. These records
> support the one batch decision and do not authorize keeping a subset.

Checked and found clean:

- Scheduled skip: P1 performs settlement and any full re-read before P2
  installs the identical `sq`/`tq`/`pos_start` binding. P3 has no other reader
  requiring its actionable scan; P4 has no other reader requiring clean
  marks on that path. P5's held-valuation projection changes those local
  operands together, so its exposure reuse remains valid. No state update
  runs on a skip, but P1 still aligns carried declared state and P4 still
  binds entitlement. Do not replace these scoped guards with an early return
  from P4/P5. This covers complete planes, full marked skip views, held
  views, corporate actions and risk/no-risk cases by reading their branches.
- Context lookups: searched every removed identifier in R/, tests/, tools/,
  vignettes/ and inst/ outside design records. No consumer of A-09 to A-11's
  fields was found. The private lookup read in the cleanup test changes
  `feature_lookup$available_message`, which these items preserve. The durable
  keep method has no suite shape pin. C-01 and A-12 are the actual suite
  interface conflicts. C-18's existing accounting topic case must keep all
  its nonplain inputs and independent framing expectations.
- Routing: run and sweep enter `ledgr_execute_fold()`/the one envelope;
  walk-forward uses sweep/run orchestration; inspection captures P2 from
  that same fold; hand-built contexts use the common builder plus refresh.
  None of these edits needs an availability/dense branch. The existing
  complete-plane path stays frozen. No contracted production refusal may
  be moved to debug: especially A-02 (affordability LR-14) and C-21 (fold
  LR-16). C-07 removes only production witness capture, with its debug check
  retained. A-18/A-19/C-22 remain outside this cut. Relevant stable groups:
  `contract-execution-fold-core`, `contract-execution-fold-carrier`,
  `contract-availability-provider-and-timing`, `contract-availability-valuation`,
  `contract-execution-target-risk`, `contract-availability-affordability`.
- Identity: none of the cited edited functions is a bound helper in
  `R/features-engine.R` or the adapters' bind lists, or a row in the current
  preparation census. No item must drop for feature identity. Nearby
  `ledgr_availability_prepared_seconds`, `..._segments`,
  `ledgr_availability_provider_prepare` and `..._membership_plan` are
  census rows explicitly excluded as fold facts; presence in the census
  alone is not binding. `ledgr_availability_provider_data` and
  `ledgr_projection_pulse_names` are bound and must remain unedited.
  Baseline census executed: 323 reachable, 162 bound, 161 excluded, replacement
  proof PASS. Engine marker `ecf366fe76fae75e3d42e06fbe784f583a5dc72872e288f4a1da6a6183418dce`.
- Seven-shape review: the proposed edits principally remove shape 5 work
  and class/conversion work. They add no per-row/per-ID R iteration,
  per-row frames/JSON or pairwise validators. Cursor advance remains the
  existing vectorized algorithm. This is a draft review, not a walk of an
  implementation diff.

Evidence and limits:

Read AGENTS.md, the named contract groups (including affordability), design
index/roadmap routing, RFC record rule, optimization manual, tests/README,
the reading list and both source halves, Cut 40's model and timing protocol,
Cut 41/WS69/LDG-3337, and cited implementations and their maintained callers.
Focused installed-baseline probes and their outputs are
[review41_probe.R](review41_probe.R) and [review41_probe.txt](review41_probe.txt).
The scalar predicate matched all.equal on 400 operand pairs; the output also
contains the C-03/C-21 counterexamples, duplicate-member provider example,
lifetime expiration/repeated/rewind reads and accounting refusal examples.
The candidate functions in that probe are local copies only. Census proof:
[review41_census/census_proof.csv](review41_census/census_proof.csv).

Git refused `show d6ee6b72 -- inst` for ownership. No Git configuration was
changed; draft and product files were read directly, so the commit/range
designation comes from the brief, not an independently verified Git diff.
No product edits, commits, installs, load_all, suite, package check, timing
job or power-plan operation ran. No E: private store was opened. Only files
under quiet-shared/reviews were written. R startup reported locale-setting
warnings; probes completed successfully. No candidate implementation exists
to certify yet, and no new end-to-end equivalence or speed claim is made.
