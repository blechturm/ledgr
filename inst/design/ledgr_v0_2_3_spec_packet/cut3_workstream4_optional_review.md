# Cut 3 WS4 optional extension: independent Type 1 review

Verdict: **CHANGES_REQUIRED**, 2026-10-29, independent Codex
`/root/optional_pair_close_review`, candidate `8d4dd9f1`. Scope: optional
vectorbt/PMwR adapter/checker, native CSV input, PMwR trace cleanup and pair
ordering. This invocation reviews a maintainer-directed addition; no Type 2
concern is identified. No implementation, ticket, fixture or clock was edited.

1. **Medium - visible report omits the discovered ordering limitation.**
   `records/20261029-vectorbt-pmwr/measured_retry1/report.md` and committed
   `reports/20261029-vectorbt-pmwr/peer_comparison.html` show five valid pairs
   and observed medians without disclosing that every historical pair ran
   PMwR first. The corrected two-engine scheduler alternates AB/BA, but this
   does not counterbalance the existing observations. Label the historical
   figures visibly as provisional and non-counterbalanced; preserve clocks
   and disclose that no new PMwR trace-cleanup speedup has been measured.
   Authority: peer-suite synthesis D7 and D10; optional protocol scope.
2. **Low - generated report prints code instead of attempt statuses.**
   `suite/python/vectorbt_check.py:123` escapes the comprehension braces in
   its f-string, so the source expression appears literally in both report
   artifacts. Evaluate and render actual status counts; repair the visible
   `Num?ba` and `recipe?s` substitutions. Regenerate only presentation from
   the same frozen measurement, without replacing any clock or attempt.
   Authority: D10's visible status and reproducible evidence requirement.

Independent captured-data execution uses the existing optional Python and
current checker with `--raw TEMP/ledgr-vectorbt-qualification-2 --out
TEMP/ledgr-vectorbt-independent-optional-review-captured-small`. Both native
cold/warm financial controls exactly reproduce committed small controls.
Each engine has109 fills,90 equity/cash rows and1080 holdings/scores rows.
The fixed score bound qualifies; intent, ordered fill keys/quantities,
holdings, cash and equity match. The first consequential difference is the
reported price at P05,2020-01-16T21:00Z: PMwR74.23009787 versus
vectorbt74.21064469; maximum price gap3.03996444. The correct disjoint label
is **same decisions only**, with no trade-equivalent speed ratio.

Static inspection confirms fresh MA/signals and native independent books in
both arms; all four required outputs are materialized inside clocks. Ledgr's
public CSV reader runs in cold preparation, with separate input time
unavailable and sealed-snapshot reuse in warm. PMwR gates only trace slicing
and index derivation. The current pair scheduler alternates; normal nine-row
order and the six-peer/105 assignments are unchanged. Product/frozen scopes
against765c4e31 are empty. R2000/Python2000 approvals are separate from host
and timing limits.

**Verification pending:** another session's foreign R timing process was
present throughout this review, so no R/native rerun or JIT gut was launched.
The required independent small scratch rerun, actual same-bar gut and exact
diff remain pending under spike protocol7; captured-data comparison alone is
not a scoped PASS. Full-suite integration and LDG-3143/WS4 closure remain
open. Missing five-repeat headline evidence is not waived; the original
14400-second cumulative lane budget still binds and clocks are not pooled.
