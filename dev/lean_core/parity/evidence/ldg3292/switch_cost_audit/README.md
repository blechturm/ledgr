# Switch cost audit (Cut 28): per-pulse work the switch added

Read-only audit: `pre-lean-core` (dev/lean_core/*.R) against `cut28-switch` HEAD
(8a6021fc). Nothing was run or timed. The rows are in `findings.csv`.

## Answer

Yes, but the additions are few and small. Only one of them affects every run:
the guards dropped in P2.

- **8 per-pulse additions** (A1-A8). Three of them are guards that were
  dropped, all in one P2 block (R/fold-loop.R:465-469) from the risk merge
  2289e647. The other five are extra calls or scalar tests in merged package
  functions.
- **No change** on the fast path for: sizing evidence, addendum 1 rules 1, 2,
  3, 5, 6, 7 and 8 (the lot kernel's production path is the fifo.R body,
  unchanged), and the strategy call (N1-N5).
- **Removed from the per-pulse path** (R1-R6): check_uncovered() after every
  strategy call; the rejection record's ten whole-record c() copies per
  rejecting pulse; the empty cost resolve; on marked runs, 17 key compares per
  pulse in ledgr_carrier_provider_view(); the settlement shape check; the full
  accounting validation of corporate-action rows. R7-R8 are per-run and
  terminal removals.
- **Debug only** (D1-D2, not counted): the LR-29 kind check in P3, the
  resolver output-shape check, the full lot-input contract, and the record
  sortedness asserts.

## Largest additions (likely cost per pulse; nothing timed)

1. **A2, R/fold-loop.R:467**: with a risk step, the short-exposure validator
   now runs on every pulse. Before, it ran only when `any(tq < 0 & tq < pos)`.
   It adds a `stats::setNames` copy and two `as.numeric` copies, plus pmin
   and the validator call.
2. **A1, R/fold-loop.R:466**: with a risk step, the post-risk validator now
   runs on every pulse. Before, it ran only when the inline admissibility test
   failed. It adds a `stats::setNames` copy and the call. The vector test
   itself costs about the same as the old guard.
3. **A3, R/fold-loop.R:469**: without a risk step (the default run), the
   short-exposure validator runs on every pulse. Before, it ran only when
   `any(sq < 0 & sq < pos)`. It adds two length-n copies, pmin and the call.
4. **A5, R/pulse-context.R:10-37** (called at R/fold-loop.R:250): the
   context builder is one more closure call per pulse, plus an `is.null` drop
   vector that never fires from the fold. There is no length-n work.
5. **A6, R/cost-model.R:387-438** (from R/fold-plan.R:143): the cost resolve
   now goes through two calls instead of one. It also runs the input-shape
   tests, which the planner's own columns cannot fail, and `as.integer(digits)`
   on each pulse that has fill candidates.

A4 (risk-model.R:417-431: wider equity tests, a close-shape test, and a
redundant `is.na(close)`), A7 and A8 are a few scalar operations each.

My rough estimate for A1-A3 is a few microseconds per pulse at 500
instruments: a handful of closure calls and 2-4 length-n double copies.
That is small next to a pulse's total cost, but it is pure overhead.

## Which are needed and which are overhead

- **A1-A3: the refusals are needed, but the unguarded calls are overhead.**
  Each old inline guard is exactly the validator's own failure predicate,
  given finite targets and positions. Putting the guards back changes no
  refusal, class, message, payload or precedence: post-risk is still checked
  before short exposure.
  - The short-exposure refusal (`ledgr_short_exposure_unsupported`) is
    contracted and reachable.
  - The post-risk refusal cannot fire for the compiled steps (long_only,
    max_weight), but it is cheap to keep behind its guard.
  - Fix: put the three guards back in R/fold-loop.R, and call
    `stats::setNames` only inside them.
- **A4:**
  - The equity refusal is needed, because equity changes every pulse.
  - The close-shape test re-checks a fact fixed at setup. The fold always
    passes a close of length(ids). It has direct tests and costs two scalar
    tests, so leave it.
  - `is.na(close)` is pure overhead, because `!is.finite()` already covers
    NA. Drop it.
- **A6:** the shape refusals are documented resolver-seam classes
  (R/condition-reference.R, test-documentation-contracts.R), so the function
  keeps them. From the fold they are unreachable: overhead, but cheap.
- **A5, A7, A8:** no refusal is involved. They are overhead of a scalar or
  one-call size. Leave them unless A5's call shows up in a profile.
