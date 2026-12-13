# WS17 rounding bound - Type 2 review, round 2

**Verdict: sound with corrections. No remaining numerical blocker.** Reviewed
`9ed03ccc2dbf8b28d86c2ca709bf370ec2e79644` against the pinned
`lib-cand42-2fc398a0`, R 4.6.1. Locations refer to `derivation.md`.

1. **The cut-facing overflow description overstates the rule** (280).
   "The refusal above `2^1022`" must say "refuse non-finite difference/bound;
   magnitudes and exact compared-boundary turnovers at most `2^1022` guarantee
   no arithmetic refusal." This is a sufficient domain, not a hard ceiling.
   The following accepted kernel sequence has turnover `2^1023`; its SQL
   difference is zero and its finite bound is `4.79001674288335e293`, so the
   check accepts it:

   ```r
   library(ledgr, lib.loc="C:/Users/maxth/ledgr-wt/quiet-shared/lib-cand42-2fc398a0")
   b <- ledgr:::ledgr_lot_book(1L)
   b <- ledgr:::ledgr_lot_fill(b, 1L, 1L, 2^1022, 1e-8, 0)$book
   b <- ledgr:::ledgr_lot_fill(b, 1L, -1L, 2^1022, 1e-8, 0)$book
   ```

   Step 8's limit is sufficient; it applies after merging opening postings.
   For finite typed inputs, overflowing delta sums reach the difference,
   overflowing absolute sums reach the running scale/bound, and subsequent
   arithmetic overflow remains non-finite. No missed overflow was found.

**Proof checks.** Steps 4-7 now close: consumption steps plus twice the
consuming-event count give `3h`; drift at both ends gives `14h`. The current
event's steps and possible append together number at most `h`, so `5h`
covers its rounding. Thus `22hu(1+z) < 0.002697 < z`. Snap error is additive;
pre-reset and post-reset histories are disjoint, preserving step 7's `7h`.

Step 0 matches the opening/fill/disposition code: ordered opening lots build
the book, configuration supplies the shown opening position, and each later
event installs that instrument's kernel net. Arbitrary `Q` covers quantities
taken from the shown position; merging openings preserves the zero-start
proof. No accepted sequence, including predecessor-lot/cached-net carry, was
found refused inside the limit. An additional **99,965 named scalar values**
in `opening.positions`, including extreme doubles and signed zeros, survived
configuration encoding/reading unchanged. This is tested, not proved.

"What the rule cannot see" discloses the material blind spots. "For the cut"
must retain its outstanding stored-writer, P1, continued-fill and recovery
witnesses; kernel evidence alone does not establish those producers.
LDG-3339 remains outside this review.

**Execution evidence.** `check.R` reproduced both CSVs and printed `CHECK PASS`.
An initial scope check failed on sandbox Git-config permissions; using explicit
read-only Git metadata paths and scratch `XDG_CONFIG_HOME` resolved it. My
scratch runner gutted only the bound's running scale to its local scale:
**1,074** valid boundaries newly failed. [The six-cell evidence diff](rounding_bound_review2_scratch/gut_diff.csv),
[edge results](rounding_bound_review2_scratch/edge_cases.csv) and
[runnable probe](rounding_bound_review2_probe.R) are retained. Git status remained
clean. No worktree edits or prohibited jobs ran.

**Section 2.3:** this result may discharge the numerical-bound obligation after
the wording correction; production capture/validation witnesses remain due.

## Installation note (Claude, 2026-12-13)

Codex's Type 2 review, round 2, of `9ed03ccc`, on a brief Claude drafted and
the maintainer issued ("yes"). Verbatim. The files it links stay in scratch
(`C:/Users/maxth/ledgr-wt/quiet-shared/reviews/`) and are not in the
repository. Its one correction, the wording of the overflow limit under "For
the cut", is applied in the derivation.
