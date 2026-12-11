# Reading pass of the fold core: the sorted list

For the maintainer, 2026-12-11. Measurement only; no product change. Product
read at fb4b2113. Terms: macro plan, "Next measurement after Cut 40".

Sources: [Claude half](reading_pass_claude.md) (A items),
[Codex half](reading_pass_codex.md) (C items). Each half was read against the
other: Codex checked the overlapping A items and moved three of them (A-08,
A-18, A-19); Claude read the cited lines behind C-01, C-03, C-05, C-06, C-07,
C-14 and C-15 and found them as described. Items not named there were not
cross-checked line by line.

## What the sizes mean

- S: scheduled full-history Sharadar run, 12.55 s. U: the same run with no
  schedule, 41.23 s, every pulse decides. W: scheduled full-history sweep of
  three candidates, 25.68 s.
- "p" is a profile figure (one sample is about 15.5 ms). "m" is a per-call
  time of the expression multiplied by its calls per run, unpinned, an order
  of magnitude. C items carry allocation counts on a small fixture; none has
  a time.
- Nothing here is an end-to-end saving. Items overlap, so sums are upper
  estimates.

## 1. Plain removals (the candidate batch)

| id | where | what goes | kind | net lines | size |
|---|---|---|---|---:|---|
| A-02 | fold-loop.R:556, 710 | `all.equal()` on two scalars, twice per pulse with fills; write the scalar test out | plain | +2 | U 0.40 s p; S 10 ms m |
| A-14 | availability-provider-prepared.R:506 | `ifelse()` and `pmax()` for lifetime fact IDs; indexed fill | plain | 0 | U 0.34 s p; S 0.05 s m |
| A-13 | availability-provider-prepared.R:491 | key positions turned into IDs and matched back on every view | plain | +4 | U 0.25 s m; S 0.12 s m |
| A-20 | availability-provider-prepared.R:329 | cursor scan of every instrument when none advances | skip | +3 | U 0.23 s p; S 0.10 s p |
| A-21 | provider views, fold-carrier.R:686 | pulse time classed and unclassed twice per view | plain | +2 | U 0.17 s p; S 0.07 s p |
| A-15 | availability-provider-prepared.R:529 | `unique()` over IDs that are distinct by construction | deletion | 0 | U 0.11 s p; S 0.04 s p |
| A-11 | pulse-context.R:122; fold-loop.R:103 | context read counters nobody reads | deletion | -12 | U 0.1 s m |
| A-01 | strategy-contracts.R:37 | targets looked up by names just proven identical | deletion | 0 | U 0.09 s m |
| A-17 | fold-marks.R:116 | the view's held flags looked up by their own keys | plain | 0 | U 0.09 s m |
| A-16 | availability-provider-prepared.R:546 | `axis %in% members` on an axis that starts with the members | plain | 0 | U 0.08 s m |
| A-04 | fold-loop.R:532 | P3's actionable set on a scheduled skip (always empty) | skip | +1 | S 0.05 s p |
| A-22 | availability-provider.R:255 | restriction reasons built when nothing is inactive | skip | +1 | U 0.05 s m |
| A-03 | fold-loop.R:588 | clean-mark vector on a scheduled skip, then discarded | skip | 0 | S 10 to 30 ms |
| A-12 | fold-loop.R:545 | whole next-open column copied for a few rows | plain | 0 | U 25 ms m |
| A-05 | fold-loop.R:717 | the same gross exposure computed twice on a skip | skip | +1 | S 17 ms m |
| A-06 | fold-loop.R:728 | two `inherits()` calls on a NULL state update | plain | 0 | 7 ms m |
| A-07 | fold-loop.R:398 | three locals built before the skip return | plain | 0 | under 10 ms |
| A-09 | fold-loop.R:215, 251; pulse-context.R | `id_to_idx`, written and never read | deletion | -18 | U 7 ms m |
| A-10 | fold-loop.R:245; pulse-context.R | two lookup fields never read | deletion | -4 | nil |
| C-01 | fold-loop.R:837; fold-facts.R:347 | empty `tick()` closure passed through both emitters | deletion | -6 | no time |
| C-02 | strategy-helpers.R:478 | three initial values overwritten before any reader | deletion | -3 | no time |
| C-03 | strategy-helpers.R:457 | duplicate-name check repeated after the normalizer's | deletion | -1 | no time |
| C-04 | strategy-helpers.R:740 | origin string built, validated and replaced | deletion | 0 | no time |
| C-05 | strategy-helpers.R:124 | list and `vapply()` to compare two NULL tests | deletion | 0 | no time |
| C-06 | availability-economics.R:119 | NA written where the subtraction already gives NA | deletion | -1 | no time |
| C-07 | lot-accounting.R:972 | debug-only copy of the lot tails made in production | skip | 0 | 1 allocation per kernel call |
| C-08 | corporate-action-settlement.R:486 | full source subset for three columns | deletion | -1 | no time |
| C-09 | corporate-action-settlement.R:591 | full source subset for one column | deletion | -1 | no time |
| C-10 | corporate-action-settlement.R:489 | gross cash coerced twice | deletion | +1 | no time |
| C-11 | position-facts.R:221 | anchor work before an `entry_price` return that ignores it | skip | 0 | no time |
| C-12 | position-facts.R:219 | entry preparation on the exit-fact branches | skip | +2 | no time |
| C-13 | fold-loop.R:1062 | empty diagnostic schema built to read its names, per range | deletion | +1 | no time |
| C-14 | fold-loop.R:1095 | list reselected in the order it was built | deletion | 0 | no time |
| C-15 | output-handler.R:88 | all-TRUE keep rule that copies every explicit column | deletion | -4 | no time |
| C-18 | accounting-replay.R:21 | defaults allocated for columns that are supplied | deletion | +1 | no time |
| C-21 | risk-model.R:417 | equity and close shape rechecked per max-weight step | skip | +4 | no risk plan in the workloads |

Totals: 36 items, about 28 production lines fewer. By kind: 27 deletions or
plain rewrites, 9 skips, no second path. If every A estimate held and none
overlapped: about 0.5 s of S (4%) and about 1.9 s of U (5%). The C items add
no measurable time on these workloads.

Doubts that travel with the batch:

- A-02 rewrites how two contracted refusals are evaluated. It needs a one-off
  comparison with `all.equal()` on finite, zero, NA and infinite operands.
- A-13 and A-21 stay inside the provider's closures; `provider$facts` is also
  called from inspection code with IDs and classed times.
- A-20 adds one remembered number per cursor. It is the item closest to a
  cache.
- C-15 changes which handler methods exist; capability-shape tests may read
  it.
- C-18: equivalence on non-plain inputs and refusals was not established.

## 2. For the sweep-architecture RFC

| id | where | what | size |
|---|---|---|---|
| A-27 | sweep, P1 per candidate | membership, the context axis, lifetime facts and the valuation advance are recomputed for every candidate | W: P1 is 10.4 s of 25.7 s p; the shared part was not separated |
| C-23 | fold-loop.R:937-1095; output-handler.R | a sweep candidate builds complete explicit diagnostic rows, then its keep rule discards 99% of them (1,187 of 1,196 on the fixture) | rows, not time |
| A-25 | availability-economics.R:85; fold-carrier.R:627 | the same IDs translated to positions three times per pulse in three index spaces | S 0.33 s p; U 0.25 s p |
| A-24 | provider view, valuation, carrier | planes keyed by ID, stripped by the carrier, named again for P2 | U at most 0.6 s p |
| A-08 | fold-loop.R:247 | open, high, low, volume copied for every decision, read lazily if at all | U 0.05 s m |
| C-16 | fold-loop.R:1011; fold-facts.R:221 | a memory sink builds and sorts position-change history only the codec reads | no time |
| C-17 | fold-loop.R:861; diagnostic writer | an implicit block that fits is subset twice | no time |
| C-19 | diagnostic writer | fresh full buffers allocated at the final flush, then released | once per run |
| C-20 | lot-accounting.R:237 | cash scan stores every prefix; P4 reads the last | no time |
| A-26 | fold-loop.R:760-767 | each stage returns a fresh list per pulse | a few us per pulse |
| A-23 | fold-plan.R:115 | two plan fields read only by debug checks | nil |

## 3. Need a contract or amendment change

| id | where | what | rule in the way | size |
|---|---|---|---|---|
| A-28 | provider held view; fold-carrier.R:625 | a scheduled skip builds the complete 503-instrument context to value ten holdings | contracts.md, Fold Core: "Every valuation-state view preserves the complete ordered context"; the strategy state and the corporate-action context follow that axis on skips | S about 0.45 s p (3.5%) |
| A-18 | availability-economics.R:89 | production check of the valuation axis on every pulse | a production refusal (`ledgr_invalid_fold_execution`); no earlier check covers every caller of `advance`, so it is not shown to be internal | U 0.05 s m |
| A-19 | availability-economics.R:49-58, 152; fold-marks.R | valuation counters, `stats()` and `count_lookups` | the held-valuation amendment (Section 2.5) names production instrumentation the debug comparison must not change; one test reads `stats()` | nil; -20 lines |
| C-22 | lot-accounting.R:466 | `position_before` built in the lot input and read by neither kernel | contracts.md:347 lists the field in the lot-input shape | no time |

## What the pass did not find

No large removable item. In U the time sits in work the result needs: the
strategy helpers (about 6.1 s), the lot kernel (about 2.3 s), publication
(8.9 s) and the provider's views (about 5.4 s including the items above).
The reading found waste at their edges, not in them.

## Not read

Strategy-state updates (no workload declares state), the schedule query,
`rng.R`, the feature-name resolver, provider membership internals below the
cursor, the DBI append and diagnostic SQL below the sink, inspection and
recovery paths, sweep and walk-forward code outside the fold.
