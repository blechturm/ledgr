# Candidate extraction from sweep reviews

Role: record
Status: draft
Authority: Non-binding focused Type 2 response by review_q6, 2026-12-28.
Reviewed [seed v2](rfc_performance_admissibility_v0_3_0_seed_v2.md)
at 8aa6075c and the maintainer's Q1–Q6 direction.

## Recommendation

Offer the existing generic on a review with **explicit** `which` only,
subject to the maintainer's [freeze decision](../ledgr_roadmap.md#scope-freeze).
Keep this separately verifiable after Q1. If deferred, teach extraction
from the full ranked table and keep the admission repair moving.

The strongest objection is that the [documented ranked view](../../../R/sweep-review.R#L12-L23)
already works. Q1 need not invalidate it. Saving a field access alone would
not clear the freeze. The material issue for [tasks 5 and 6](../ledgr_roadmap.md#research-ux-completion)
is which comparison population survives. Moving the ID back to the original
sweep can change selection evidence and break a retry even with an identical
reproduction key. The natural direct call currently produces a tibble error.
I would include the method as a way to preserve the reviewed choice without
manual transfer. There is no evidence that the refusal on different audits
is itself defective, or that users cannot learn the existing field.

## Executed on Cut 60

Run from the RFC branch root with the [probe environment](../../../dev/spikes/performance_admissibility/probe_findings.md)
and `Rscript --vanilla`. Disposable synthetic store, Windows x64, R 4.6.1,
installed ledgr 0.3.0. No method prototype. This compares current operations.

```r
library(ledgr)
source("tests/testthat/helper-data.R")
s <- availability_snapshot(list(A=c(100,100,103,101,105)))
ex <- ledgr_experiment(s, function(ctx,params) c(A=params$q),
  opening=ledgr_opening(1000), cost_model=ledgr_cost_zero())
sw <- ledgr_sweep(ex, data.frame(q=0:2),seed=8L)
invisible(ledgr_sweep_save(sw,s,"review"))
v <- ledgr_sweep_open(s,"review")
calls <- 0L
key <- function(x) {calls <<- calls+1L; -x}
r <- ledgr_sweep_review(v,key(candidate_row),n=1)
a <- ledgr_candidate(r$ranked,1)
b <- ledgr_candidate(r$ranked,r$top$candidate_id[1])
c1 <- ledgr_candidate(v,a$candidate_id)
print(c(a$selected_position,a$candidate_row,c1$selected_position))
print(identical(a,b))
print(ledgr_candidate(r$ranked,3)$row$sharpe_ratio)
print(tryCatch(ledgr_candidate(r,1),error=function(e) class(e)[1]))
p <- ledgr_promote(ex,a,"repeated")
audit <- ledgr_promotion_context(p)
close(p)
p <- ledgr_promote(ex,b,"repeated")
print(identical(audit,ledgr_promotion_context(p)))
close(p)
print(tryCatch(ledgr_promote(ex,c1,"repeated"),error=function(e) class(e)[1]))
print(calls)
print(identical(ledgr_candidate_reproduction_key(c1),
                ledgr_candidate_reproduction_key(a)))
for (x in list(sw,v,as.data.frame(v))) {
  z <- NA_real_
  u <- ledgr_sweep_review(x,rep(z,length(candidate_id)),1L)
  z <- 3
  t1 <- ledgr_sweep_review(x,rep(z,length(candidate_id)),1L)
  other <- ledgr_sweep_review(x,ifelse(candidate_row==2,"A","B"),1L)
  print(identical(u,t1))
  print(other$ranked$candidate_row)
  cash <- ledgr_sweep_review(x[1,,drop=FALSE],desc(sharpe_ratio))
  print(c(cash$top$sharpe_ratio,ledgr_candidate(cash$ranked)$candidate_row))
  other$ranked <- u$ranked
  print(c(other$top$candidate_row,ledgr_candidate(other$ranked,1)$candidate_row))
}
ledgr_snapshot_close(s)
```

- The position, original row and original-view position were 1, 3 and 3.
  Ranked ID and position produced identical candidates and equal repeat
  audits. The original-view retry gave `ledgr_selection_conflict` with the
  same reproduction key. The ranking function ran once. Direct review
  extraction gave `tibble_error_incompatible_size`.
- Across live, reopened and detached inputs the **whole reviews were
  identical** for an all-missing key and a finite tie. The character key
  gave original rows 2, 1, 3. Position 3 in the reversed review was valid
  beyond the preview and had undefined Sharpe. Cash alone gave undefined
  Sharpe and default table extraction still selected row 1.
- Replacing one ranked component in a local copy left the preview showing
  row 2 while direct table extraction selected row 1. This is a deliberately
  inconsistent object. The proposed convenience call would hide that split
  if it only forwarded a list element.

## Minimal semantics

1. Require one positive whole **position in the full stored order** or one
   unique exact character ID there. Use [existing resolution](../../../R/sweep.R#L1039-L1059).
   `n` limits the preview. Document "showing k of m, select positions 1 to m"
   alongside both `ledgr_candidate(review, 2)` and the pipe equivalent.
   Refuse omitted selectors even for one row, empty rankings, invalid or
   ambiguous choices, and unused arguments. No route through issues or
   `allow_failed`. Keep the [ordinary table default](../../../man/ledgr_candidate.Rd)
   and failed diagnosis on the original sweep.
2. Keep the existing [order and tie behavior](../../../R/sweep-review.R#L112-L144).
   Explicit selection can include an eligible benchmark with undefined
   Sharpe, including in an all-missing or partly missing population.
   Position conveys no statistical qualification. No implicit winner can
   be certified from `rank_by` text. Never parse or reevaluate it. For
   optimization teach a finite screen with an empty-set branch on an
   explicitly chosen numeric criterion before ranking and deliberate choice.
   This changes the population recorded. Arbitrary expressions have no
   general finite-score rule.
3. Require the exact unique review components, full data-frame ranked
   evidence with sequential integer ranks and only Q1-admitted completed
   members. Reject incoherent shape, counts or preview. Check preview length
   against `n`, position and ID against the prefix and agreement of shared
   native evidence such as status, valuation flags and scores. Compare only
   untransformed fields. Display strings cannot prove parameters. Never
   select from `top`, reconstruct fields or authorize from counts. Rebuild a
   review after editing its population. Filtered or reordered full tables
   remain selectable directly. These safeguards cannot authenticate a
   coherently rewritten R object or recover an original ranking key.
4. Delegate once to the [ordinary extraction path](../../../R/sweep.R#L518-L597)
   on the intact ranked view. Avoid redispatch on arbitrary substituted
   analytical classes. Combine member checks with Q1, no extra candidate
   pass. Preview work scales with displayed rows, potentially all rows.
   No rebuilding a full table, lookup in a store, change to identity, or
   new ranking evidence. Preserve [lineage and its absence](../contracts.md#contract-result-fills-and-sweep-restoration),
   seed, settings, caller RNG behavior and independent promotion readmission.
   Require exact candidate and [audit](../contracts.md#contract-promotion-commit)
   equivalence to explicit ranked-table extraction for valid reviews.
   The audit records ordered members, not why a researcher chose this order.
5. The [filter](../contracts.md#contract-result-business-objectives) reports
   criteria for each candidate and expressly disallows extraction. A review
   instead carries full candidates in an authored order. [Walk-forward](../../../R/walk-forward-inspection.R#L107-L178)
   needs an explicit fold and verified linked test. Neither rule changes.
   Keep [eligibility](../contracts.md#contract-promotion-selection-status),
   withholding, qualified exports and format decisions independent.

## Integration checks

Extend [restoration coverage](../../../tests/testthat/test-fills-and-sweep-restoration.R#L49-L85)
with the probe above, a stopped and failed mixture, empty population, stale
preview, corrupted nonselected evidence, missing selector and independent
repeat refusal. Recheck after Cut 58. Its [local print](https://github.com/blechturm/ledgr/blob/9088bbf45931ec468cb2c6054f68303cb1f0d310/R/sweep-review.R#L383-L408)
projects settings by ranked position beside preview fields. The [issue hint](https://github.com/blechturm/ledgr/blob/9088bbf45931ec468cb2c6054f68303cb1f0d310/R/sweep-review.R#L179-L189)
mentions `allow_failed`. Teach that incomplete rows still require original
table inspection. These Cut 58 observations are source-only. If safe review
admission requires certifying arbitrary expressions, new stored evidence or
a second review engine, defer the method.
