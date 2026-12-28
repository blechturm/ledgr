# Cut 62 · independent cut review

Role: record
Status: accepted
Authority: Maintainer accepted on 2026-12-28, including the agent-drafted
brief and responses together. [Proposal](../../../dev/audit/m1/cut62.md), first reviewed at
`160c2802` against [integration](../../../dev/audit/m1/integration.md) and [Q1](../../../inst/design/rfc/rfc_performance_admissibility_v0_3_0_synthesis.md#2-positive-admission-at-both-boundaries-q1).

Agent-drafted brief. Type 1 — Does every accepted requirement have an
owner in Cut 62, and are the inputs and verification evidence right for the
affected workflows? Then Type 2 — Are the grouping, dependencies and review
points sensible? Challenge the proposal independently, citing concrete
evidence. The appropriate next step is open.

## First independent response · cut62_verify

**Type 1 NEEDS_TYPE_2.** Verify the stored walk-forward member across the
error-field handoff. Require a mixed-grid witness before relying on
completed-only objective inputs.

**Type 2 REVISE.** Retain WS124, LDG-3445 before LDG-3446 and one independent
close before dependent work. Resolve the mixed-grid question and preserve
compact audit equality. Keep genuine carried executions after the final
scored close. Reuse validation within nested population projections.
Preserve existing fixture coverage while supplying the new proof.

### Reproductions

Windows R 4.6.1, installed ledgr 0.3.0 from `e4bcaa6f`, identical product
to `346216d7`, schema 136, LEDGR_INTERNAL_DEBUG=0 before load. Run each
block from the root with Rscript --vanilla against that build. Disposable
stores only. These are the planner's smaller reruns of the independent
reviewer's two controls. No product changes.

**Retry.** The reviewer selected one of two allocations on a 14-day study.
Adding the two successful test error fields changed summary binding
`91ba38d8…` to `9cf5d07b…`. The [summary](../../../R/promotion-context.R#L226-L247)
distinguishes absence from typed NA. The [binding](../../../R/promotion-members.R#L66-L77)
therefore changes and [retry](../../../R/promotion-context.R#L86-L91)
correctly refuses. This simulates a naive producer change. Ordinary repeat
after reopening succeeded. The simulation returned ledgr_selection_conflict
despite an identical key, with the original audit intact.

```r
# Schema 136 design input. Model the two fields in memory on a disposable study.
library(ledgr)
source("tests/testthat/helper-data.R")
check <- function() {
  s <- availability_snapshot(list(A=rep(c(100,100,110,97,103,91,104),2)))
  on.exit(ledgr_snapshot_close(s))
  ex <- ledgr_experiment(s,function(ctx,params) c(A=params$q),
    opening=ledgr_opening(1000),cost_model=ledgr_cost_zero())
  f <- ledgr_folds_rolling("2020-01-01","2020-01-14T23:59:59Z","7 days","7 days")
  w <- ledgr_walk_forward(ex,data.frame(q=1),f,ledgr_rule_argmax("sharpe_ratio"),seed=8L)
  on.exit(invisible(lapply(w$test_runs,close)),add=TRUE,after=FALSE)
  a <- ledgr_candidate(w,1L)
  bt <- ledgr_promote(ex,a,"choice")
  first <- ledgr_promotion_context(bt)
  close(bt)
  b <- ledgr_candidate(ledgr_walk_forward_open(s,w$session_id),1L)
  again <- ledgr_promote(ex,b,"choice")
  stopifnot(identical(ledgr_promotion_context(again),first))
  close(again)
  for (field in c("error_class","error_msg")) {
    b$row[[field]] <- NA_character_
    b$selection_view[[field]] <- NA_character_
  }
  stopifnot(identical(ledgr_candidate_reproduction_key(a),ledgr_candidate_reproduction_key(b)))
  result <- tryCatch(ledgr_promote(ex,b,"choice"),error=identity)
  if (inherits(result,"error")) print(class(result)[1]) else close(result)
  stopifnot(identical(first,ledgr_run_promotion_context(ex,"choice")))
}
check()
```

**False support.** The reviewer used x = 1:4, a strategy error at 2 and
total return 0.004 elsewhere. With minimum one, all three passed. The
[filter](../../../R/sweep-filter.R#L191-L199) supplies only completed rows
to the [grid builder](../../../R/sweep-filter.R#L263-L278).
[Level indexing](../../../R/business-objective.R#L1222-L1281) makes 1 and
3 neighbors. The earlier [edge exclusion](../../../dev/spikes/performance_admissibility/boundaries.R)
could not reveal this. Both INCOMPLETE and FAILED at 2 gave counts 1, 2, 1
at 1, 3, 4 below. At minimum two only 3 passed, even though its sole eligible
original neighbor is 4. This changes criterion eligibility. The filter
does not itself select or execute a candidate.

```r
library(ledgr)
source("tests/testthat/helper-data.R")
check <- function() {
  s <- availability_snapshot(list(
    A=c(rep(c(100,100,110,97,103,91,104),2),101,108,100),
    B=c(100,100,101,103,104,106,108,rep(NA_real_,10))),
    families=list(availability_terminal("B",6L,"delisted")))
  on.exit(ledgr_snapshot_close(s))
  ex <- ledgr_experiment(s,function(ctx,params) {
    if (params$x==2L && params$bad) stop("disallowed")
    if (params$x==2L) c(A=0,B=1) else c(A=1,B=0)
  }, opening=ledgr_opening(1000),cost_model=ledgr_cost_zero(),
  corporate_action_policy=ledgr_corporate_actions(
    held_terminal_position=c(delisted="refuse",default="last_permissible")))
  for(bad in c(FALSE,TRUE)) {
    sw <- ledgr_sweep(ex,data.frame(x=1:4,bad=bad),seed=8L)
    print(sw$status)
    for(k in 1:2) {
      obj <- ledgr_business_objective(ledgr_objective_stable_region(
        min_neighbors=k,metric="total_return",parameter_columns="x"))
      td <- ledgr_sweep_filter(sw,obj)$tear_down
      print(as.data.frame(td[c("candidate_row","observed_value","eligible")]))
    }
  }
}
check()
```

## Disposition and focused independent re-review

Revision `0d5b420e` requires LDG-3445 to validate the full input before
preserving the canonical walk-forward compact encoding. Never relax retry
equality, erase sweep errors or default missing authority. Compare actual
baseline and revised promotions across builds. The simulation demonstrates
the risk only. Preserve carry and shared mask behavior as proposed.

For LDG-3446 the maintainer chose a complete contiguous eligible rectangle
on the original supplied axes (clarification at `5d2281f5`). Removing an
edge preserves distances within the rectangle. Compressing an interior gap
creates false support. Refuse invalid exclusions specifically at the stable
criterion. Do not score sparse grids or introduce a new neighborhood rule.
Use public irregular numeric sweeps. With x = 1, 3, 10, 30 and failure at
3, the planner reproduced counts 1, 2, 1 using the same single-asset
fixture above with a constant one-share target except the failure, seed 8L.
On the supplied subset 3, 10, 30 the failure is at an edge and counts 1, 1
remain valid. For ordered factors exercise the [detector](../../../R/business-objective.R#L1325-L1336)
with declared levels before exclusions. Existing [parameter admission](../../../R/parameter-value.R#L86-L96)
does not admit ordered factors for execution. No new parameter type.

Agent-drafted focused brief. Type 2 first on the returned design concern —
is the proposed handling of the findings justified within existing authority,
and what needs maintainer disposition? Then, if resolved for the proposal,
repeat the Type 1 coverage and Type 2 grouping questions against the revision.

**cut62_verify at `5d2281f5` · Type 2 PASS on the returned concern.**
The clarification preserves [strict full-factorial adjacency](../../../inst/design/contracts.md#contract-result-business-objectives)
and Q1 original-grid context. Surviving index distances stay fixed. Preserve
existing support, tolerance and audit. Keep classed refusals informative and
local. No further design decision identified.

**Type 1 coverage PASS, Type 2 grouping PASS.** Both findings addressed for
the proposal. Keep one WS124 close after both tickets. Independent of
recovery and withholding. One original review and one focused rerun.
Review of proposals only. Findings retained in the packet at
registration after joint acceptance. Implementation and verification remain
outstanding.
