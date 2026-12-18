# Response review: one optional sizing basis (WS10 / U2)

Status: Stage 4 complete; `RESPONSE_ACCEPTED_AFTER_PATCHES`. Maintainer
decisions M1-M3 are pending. No seed v2 or product authorization.
Mode: Type 2 response review by Codex, the seed v1 author.
Date: 2026-12-06. Product source baseline: `42405c08`.
Inputs: [seed v1](rfc_portfolio_construction_v0_2_3_seed.md),
[Claude Fable 5 response](rfc_portfolio_construction_v0_2_3_response.md),
[five exercises](../../../dev/spikes/portfolio-sizing-basis/probe.R), and
the [stage 4 spot checks](../../../dev/spikes/portfolio-sizing-basis/response_review_probe.R).

## Overall disposition

The central challenge holds: the useful abstraction is binding the kept
exposure, exits, resize set and capital once for two budget-dependent
strategies. It is not a transition controller, mandatory portfolio plan
or revised cash/execution policy. The read-only helper is a useful control:
changing the exit after quoting the budget still produces a valid but
different target. Do not claim that every November 27 scenario was executed
as its own strategy: the five exercises ran full, partial and band examples;
the fixed partial move took a supplied parameter. A fitted/state-dependent
policy is an expressibility argument, not another executed trial. No
numerical claim about a new implementation or its cost is established.

## Findings and dispositions for seed v2

| Response | Disposition | What survives or needs correcting |
|---|---|---|
| F1: zero budget | Accept with correction; M1/M2 below | The native behavior is real, but the response treats a resize of a held stock on a zero base as if it were the ordinary no-addition long-only case. A real case required an explicit cash addition that used the whole base. That may be intentional. Do not classify all zero-base liquidations as defects. The original turnover example had an explicit hold guard; native capped rotation does not hold on zero budget merely because its cap calculation is skipped. |
| F2: competing `add_value` | Accept | Make `basis` mutually exclusive with `add_value`, `exit` and capital inputs supplied to the consuming call. An addition can change a remaining-equity budget; even on total equity, it changes the bound disposition. Keep ordinary `adjust()` available for additions. |
| F3: capital choice | Accept | The preparer should require a named capital choice, rather than copying the prototype's remaining-equity default or changing the existing verb's total-equity default. |
| F4: lifetime witness | Accept with scope | Fresh lookup environments exist on live folds (`R/fold-loop.R:239-262`), and two public inspection contexts at the same timestamp are distinct in the spot check. Prefer reference identity, not run/date equality or the shared notes environment. This is eligibility to consume in the same native context, not tamper-proofing arbitrary reconstructed contexts or permission to retain the lookup or basis durably. No hash or store read. |
| F5: history matrix | Accept with correction; M3 below | Class alone is insufficient: mutating column names in the probe preserved the class. Resolve native admitted IDs through the existing consistency/identity boundary, not a second extractor from arbitrary column labels. Character IDs remain an ordinary explicit input. |
| F6: marked value | Accept with qualification | A basis that reports current weights needs finite marked exposure for the held resize names; direct target sizing does not always need that read. Specify refusal as an inability to quote the inputs, not a redefinition of price admission. A permitted mark can value a position without supplying a current execution/sizing close. Do not claim a particular close/mark mismatch can reach a live strategy without a witness. |
| F7: shorts | Accept, narrow | Refuse a short **inside the resize set** in this first long-only basis. Do not redefine the accounting or reservation of any retained holding: for kept exposure, the existing absolute-reservation rule stands. No claim that a kept short should contribute a negative reservation. |
| F8: rebalance and sleeves | Accept | Keep the name and proposal explicitly adjust-scoped. Rebalance-with-keep is a plausible later use, not a gate. Separate mandates/sleeves still have their existing owner; neither this evidence nor future learned policies earns a new accounting or scheduling API. |

Retain the rejected alternatives and reasons from the response, including
the one-call solver closure: it could prevent reuse by construction, but
would hide the plain “prepare, optimize, size” sequence inside a target
function. Do not add a standalone weights export merely to retain an
alternative that failed to bind the sizing inputs.

## Decisions for the maintainer

### M1. Should the existing direct adjust change at zero base?

**Recommend keep its behavior in this RFC.** For a marked long-only book
with nonnegative cash, no additions, and a held resize member with positive
value, remaining equity includes that member. Merely reserving other
holdings cannot normally make its basis zero. The public probe reached
zero by requesting a separate addition: equity 10,000, kept value 4,400,
addition 5,600. Positive weight in held BBB took its target from 30 shares
to zero, and the actual run sold 30 BBB and bought 56 DDD. This could be
an intentional transfer of capital, not a failed estimate. There is also
a different valid input, `invest_fraction = 0`, which sizes to zero
without requiring a zero base. A sweeping guard could break declared
cash-out or mixed adjustment behavior.

The optional basis need not inherit that ambiguous behavior. Preserve
direct `adjust()` and explicit exits; document the difference. Reopen
native zero sizing only if a real case establishes a defect and its
owner can separate explicit zero targets, zero fraction, mixed additions
and unavailable valuation. A raw positive weight is not evidence that
every existing sale from zero sizing was accidental.

### M2. What should the new basis do when there are no dollars to size?

**Recommend return a readable zero budget, with `current_weights = NULL`,
then refuse any positive-weight sizing through that basis.** Decide on the
effective budget after the investment fraction, not just the capital base.
Zero from valid inputs is a normal book state, distinct from a missing mark
or invalid input. A strategy can branch in ordinary R:

```r
if (basis$budget == 0) return(ctx$hold())
```

Ledgr should not hold or sell on its own if the author doesn't branch.
No automatic partial action from a mixed zero/positive request: refuse
the positive-weight sizing request before issuing targets. Explicit zero
weights and separately chosen exits retain their existing meaning. Do not
silently convert a missing mark into a known zero budget or zero weight.

### M3. Can the strategy hand the basis its history matrix directly?

**Recommend accept intact ledgr history matrices as well as explicit
character IDs.** This is the common budget-dependent path demonstrated by
turnover-aware minimum variance. `instruments = returns` says to use the
admitted names once; it is clearer than extracting labels and feeding them
back into ledgr. But class is not identity. `ledgr_align_weights()` takes its
IDs from checked history metadata (`R/history-frame.R:1766-1768`,
`1418-1437`). In the spot check, relabeling retained the class but the
existing adapter refused with `ledgr_invalid_history_result`. Reuse that
identity discipline. Reject plain or inconsistent matrices and still
validate the selected set against the current context. No new history
fetch, copy of the value matrix, or scan of its numeric cells. Do not ask
Momento or a fixed basket to construct a history object just to pass IDs.

## Spot check and remaining evidence

Ran `Rscript --vanilla dev/spikes/portfolio-sizing-basis/response_review_probe.R`
from this checkout with R 4.6.1 and the installed Cut 30 frozen library.
Result: `WS10_RESPONSE_PROBE_OK`. The no-addition comparison had all equity
in preserved AAA, no cash, and an unheld BBB: zero base, no new BBB, and
AAA remained held. The same-time separate-inspection check and the relabeled
matrix check passed. The new basis does not exist yet; its zero-budget
refusals and booked parity are future evidence, not claims from this run.

Resolve M1-M3 explicitly before advancing the draft. Carry F2-F8 and
the F1 correction into the next design stage; do not edit seed v1 or
the response in place. No spec cut or implementation is open.
