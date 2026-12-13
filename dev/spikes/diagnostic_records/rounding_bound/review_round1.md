# WS17 rounding bound - Type 2 spike review

**Verdict: unsound as written; do not discharge Section 2.3.** Reviewed
`9e77c643fe282bff1f2955aeb612a9612efcde59`, Windows R 4.6.1, installed
`C:/Users/maxth/ledgr-wt/quiet-shared/lib-cand42-2fc398a0`. Locations below
refer to the target's `derivation.md` unless another file is named.

1. **The candidate failure is real** (15-20). Rerunning `check.R` reproduced
   `cases.csv` exactly. `plain4` ends with discrepancy `2.273181642920008e-14`
   versus local allowance `8.88178419700133e-15`; running allowance is
   `8.88267237542103e-12`. This establishes a kernel witness, not an integrated
   execution of those exact four fill quantities.

2. **Step 4 asserts a false movement bound** (116-122;
   `R/lot-accounting.R:767-789`). Buy `1e-16`, then sell `1e-300`: the kernel
   accepts and snaps the entire lot, moving the net by `-1e-16`, far beyond
   `Q(1+x)`. Include additive snap error and net-rounding error in a joint
   induction for intermediate sizes; explicitly close the recurrence currently
   described as "up to the errors bounded here." Steps 1-3 and 5 match the
   operations/counts on a zero-start book. For Steps 6-7, flattening really
   resets drift to zero; pre-reset history and post-reset rounding are disjoint,
   so their combined budget need not be doubled. Those constants still depend
   on repairing Step 4.

3. **Step 8's no-overflow premise does not follow from kernel acceptance**
   (60-63, 141-151, 166-168). The any-order sum estimate requires finite
   intermediates. This runnable sequence uses the pinned library:

   ```r
   library(ledgr, lib.loc="C:/Users/maxth/ledgr-wt/quiet-shared/lib-cand42-2fc398a0")
   b <- ledgr:::ledgr_lot_book(1L)
   b <- ledgr:::ledgr_lot_fill(b, 1L, 1L, 1e308, 1e-8, 0)$book
   b <- ledgr:::ledgr_lot_fill(b, 1L, -1L, 1e308, 1e-8, 0)$book
   c <- DBI::dbConnect(duckdb::duckdb())
   DBI::dbGetQuery(c, "SELECT SUM(x) d, SUM(ABS(x)) t FROM
     (VALUES (1e308::DOUBLE),(-1e308::DOUBLE)) v(x)")
   DBI::dbDisconnect(c, shutdown=TRUE)
   ```

   Both fills and nets are finite; one grouped boundary gives `d=0, t=Inf`.
   The proposed finite-input/bound guard refuses an accepted sequence. Derive
   overflow-safe reductions/evaluation, or obtain an explicit domain restriction.
   No counterexample to the finite-turnover, zero-start kernel inequality was
   found; the universal guarded-check claim is nevertheless false.

4. **"For the cut" omits imported-position authority** (169-172).
   `R/backtest-runner.R:524-538` builds the book from carried lots but installs
   opening positions separately; `R/config-validate.R:228-242` permits last-bit
   differences. A carried-shaped opening with position `(1000+0.1)-1000` and
   one `0.1` lot completes through `ledgr_run()`: its opening ledger delta/book
   net is `0.1`, diagnostics retain `0.10000000000002274`. Using that diagnostic
   value as anchor exceeds the new-run bound (`2.27e-14 > 3.55e-15`); using the
   book net loses exactness. Prove a carried-entry allowance and first-touch
   transition, preserving `C#contract-execution-fold-core`. Replay's selector
   covers every current lot operation; the missing source is imported positions,
   not a fourth event kind. The cases also omit real P1 coalescing, continued
   final fills, recovery capture, and compiled execution.

5. **The disposition refusal is a reachable product defect** (176-187).
   [Public reproduction](rounding_bound_public.R), debug `1` and `0`, uses ten
   daily $10 sessions, cash `1e6`, targets
   `c(.1,1000.1,.1,.3,10.1,1000.1,.3)`, then holds. Without a terminal fact it
   finishes DONE; known inactivity on day 9 raises `ledgr_lot_state_invariant`,
   "Disposition left live lots after reaching zero position." Ordinary accepted
   arithmetic prevents supported terminal settlement
   (`C#contract-execution-accounting-events`), rather than exposing corrupt input.
   Correct disposition exhaustion for drifted books while preserving its cash,
   quantity and realization contracts; retain this witness.

Evidence: [focused probes](rounding_bound_probe.R), [carried entry](rounding_bound_carry.R),
[gut runner](rounding_bound_gut.R), [evidence diff](rounding_bound_gut_diff.csv).
Gutting running scale to local made 1,112 valid boundaries fail. `check.R:16-24`
ignored Git's ownership-error exit and printed PASS; an explicit-gitdir scope
check and diff against the target independently confirmed no worktree changes.
No timing job, suite, package check, or private input was used.

## Installation note (Claude, 2026-12-13)

Codex's Type 2 review of `9e77c643`, on a brief Claude drafted and the
maintainer issued ("yes"). Verbatim except that typographic dashes and quotes
are ASCII. The files it links stay in scratch
(`C:/Users/maxth/ledgr-wt/quiet-shared/reviews/`) and are not in the
repository; the public reproduction of item 5 is quoted in full in the review
(targets, sessions, terminal day).
