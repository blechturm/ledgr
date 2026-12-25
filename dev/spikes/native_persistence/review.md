# Spike 2 · Independent execution review

**PASS with findings. No spike execution blocker.** Fresh Claude CLI Fable
5.2, high effort, Type 1 round 1, 2026-12-22. Condensed by Codex from the
review of [Spike 2](README.md) at `d29bd5fd`. The maintainer accepted the
Codex-drafted [framing](../../../inst/design/rfc_cycle.md#briefs) on
2026-12-22. The [charter verdict](charter.md#L38-L44) holds on
the eight inputs. PARAM-1 remains a release blocker.

**Independent execution.** Claude reproduced the [public probe](probe_findings.md)
row for row and [selection.csv](evidence/selection.csv) unchanged. The
[gutted reader](projection.R#L53) caused [check.R](check.R) to exit 1 at
line 10. Quantity rose from 1 to 2, equity from 1,003 to 1,006 and all
three equalities failed. Both checks reported unchanged package scope.

## Findings

1. **F1 · Existing product defect.** On a verified copy, promotion after
   reopening changed trades for `front` and `pair` despite unchanged seeds
   and displayed scores. [Storage](../../../R/sweep-persistence-schema.R#L18-L20)
   uses an [encoder](../../../R/config-canonical-json.R#L169-L189) that
   sorts names and converts named vectors into lists. [Reopening](../../../R/sweep-persistence.R#L568)
   and [promotion](../../../R/sweep.R#L860-L866) can therefore lose the
   [selected parameters](../../../inst/design/contracts.md#contract-promotion-commit).
2. **F2 · Numeric limits.** [Both](probe.R#L20-L24) [grids](runner.R#L38-L40)
   use exactly representable small integers or halves. Decimal round trips
   remain open. Default `identical()` also misses signed zero.
3. **F3 · Shapes.** [The fork](projection.R#L8-L16) admits untested named
   lists, longer integer vectors and partially named vectors. Only `mixed`
   has two fields. Field order was never isolated from type changes.
4. **F4 · Feature parameters.** The [same writer](../../../R/sweep-persistence-schema.R#L153-L154),
   [reader](../../../R/sweep-persistence.R#L568-L569) and promotion also
   carry feature parameters. Drift on this path is untested.
5. **F5 · Minor evidence redundancy.** [Early assertions](runner.R#L100)
   preclude a false `full_equal` or a point mismatch in `layouts_equal`
   reaching the [CSV](runner.R#L110-L113). Whole-sweep comparison adds evidence.
6. **F6 · Minor reporting limit.** The [checker](check.R#L41-L43) shows
   only the first difference. Claude predicted six affected rows.

**NEEDS_TYPE_2.** Typed storage sufficed for the live objects tested.
The [RFC](../../../inst/design/rfc/README.md#parameter-decisions) must
decide admission and equality before judging necessity. The observed loss
arises in the current encoding. Normalizing or refusing some inputs before
execution could change what storage must preserve. Claude recommends probing
a feature parameter, a decimal such as `0.1` and a named list before the seed.

**Verification limits.** Claude did not verify profiling, build provenance,
the commit object or work order, or test additional faults, scale or hostile
files. Codex separately checked the reviewer designation in the commit and
reran the gutted fork to scratch. The full diff confirmed F6 on lines
10–13, 15 and 17. Six inputs changed and four changed fills and equity.

**Reconciliation after review.** F1 stays under [PARAM-1](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#param-1).
The [public extension](probe_findings.md#extension) narrows F2–F4.
F4 is now confirmed for a labelled scalar. The [inventory](README.md#review)
records F5–F6 and the remaining limits. The [RFC](../../../inst/design/rfc/README.md#parameter-decisions)
owns the design question. The review above describes the frozen revision.
