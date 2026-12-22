# Strategy reproducibility — Stage 8 verification

Role: record, independent Type 1 review by a fresh Codex agent, 2026-12-22.
Status: accepted framing, 2026-12-22. [PASS after corrections](#confirmation). The maintainer accepted
the [Codex-drafted framing](../rfc_cycle.md#briefs), requested the corrections
and accepted the focused framing and corrected synthesis on 2026-12-22.
Authority: verification only. [Cut 52](../ledgr_v0_2_3_spec_packet/tickets.yml)
remains paused at WS85. The reviewer found no new design decision needed
to apply the five corrections below.

Reviewed `release/v0.3.0` at `28d8053d` plus working records. Unqualified
lines refer to the [Stage 7 draft](rfc_strategy_reproducibility_v0_2_3_synthesis.md),
SHA-256 `ecfbe39a5e3601fb8814db231ed0c9f87efc5b8ed986c5c9ba48f8afc8f23916`.

## Independent findings

1. **Apply R1 to visible conflicts even for unused entries.** Lines 36,
   164–173, 258 and 335 exempt unreachable entries from the stale check.
   [Stage 6 R1](rfc_strategy_reproducibility_v0_2_3_maintainer_decisions.md#r1-refuse-a-visibly-stale-helper)
   (lines 11–22) says a *listed* helper. The [response](rfc_strategy_reproducibility_v0_2_3_response.md)
   (lines 109–124) separates checking each listed name from composing only
   reachable definitions. Suppose the root calls only `score`, the list
   contains `score` and `allocate`, and the author visibly redefines
   `allocate`. Refuse that conflict with rebuild or rename guidance. A
   consistent edit to an unused entry leaves identity and requirements
   unchanged. Keep both cases in Section 8. A narrower rule would require
   an explicit maintainer change to R1.

2. **Correct the workspace-method guarantee.** Lines 176 and 360 conflict.
   With the prepared function below, the same Tier 1 call returned 1,
   then 7 after defining global `median.lot`, then 1 after removing it.
   No method registration was involved. Direct `stats::median` in a
   separately prepared function stayed at 2.5. The builder closes lexical
   lookup (`R/strategy-definition.R:51–57`). Dispatch inside package code
   can still find workspace methods. State that limit alongside registered
   methods and retain the narrower observation about `summary.lot`.

   ```r
   p <- ledgr:::ledgr_strategy_prepare_definition(function(ctx, params)
     c(AAA = stats::mad(structure(1:4, class = "lot"), constant = 1)))
   p$fn(NULL, NULL)
   median.lot <- function(x, ...) 7
   p$fn(NULL, NULL)
   rm(median.lot)
   p$fn(NULL, NULL)
   ```

3. **Correct the corpus claim and account for affected failure controls.**
   Lines 80, 281–283, 302 and 344 cite the [WS85 review](../ledgr_v0_2_3_spec_packet/ws85_close_review.md)
   at line 56, which supports the absence of formula cases only. Inspecting
   `all.names()` on the 639 captured literals at
   `dev/spikes/strategy_reproducibility/response_review_probe.R:227–245`
   found eight `getOption` uses (four Tier 1, three Tier 2, one Tier 3),
   one `.GlobalEnv` use (Tier 3), and no `~`. The affected files were
   unchanged from `19c05266`. Examples in `tests/testthat/` include
   `helper-workloads.R:335–349`, `test-fold-core.R:659–670` and
   `test-strategy-outputs.R:242–256`. Route these controls into cut
   reconciliation. Preserve the same-ID failure and restart assertions.
   Changing parameters between attempts would change the recorded inputs.

4. **Limit the quotation exemption to actual literal operands.** At lines
   139, 154 and 322–329, the name `quote` alone does not establish literal
   semantics. The function below passed current Tier 1 preparation and
   returned 2 then 7 on the same built closure as the option changed.
   Apply the exemption only to the base quotation operation and its `expr`
   argument. Check executable arguments such as `splice`, both interpolations
   and shadowed calls. Preserve the existing supplied-`where` refusal
   (`R/strategy-preflight.R:564–575`). Add the shadowed call as an R2
   witness. The proposed analyser has yet to run.

   ```r
   function(ctx, params) {
     quote <- function(x) x
     c(AAA = quote(getOption("ledgr.qty")))
   }
   ```

5. **Align costs and evidence with the rules.** Lines 134 and 350 describe
   a visible function alone as a refusal, contradicting lines 123–127,
   133, 214 and 318. Restrict this cost to conflicting or unsafe fallbacks.
   At lines 72 and 184, the Stage 4 `na.action` and collation examples
   changed scalar results. Only the other examples measured trades. The
   [runner](../../../dev/spikes/strategy_reproducibility/response_review_probe.R)
   (lines 166–175, 195–201 and 269–284) contains no explicit missing-data
   control. A separate direct check using `na.action = stats::na.omit` held
   residual length at 2 under both settings. Label the evidence accordingly.

## Verification and limits

Windows x64, R 4.6.1, `English_United States.utf8`, debug on, paused ledgr
0.3.0, DuckDB 2.0.1, dplyr 1.2.1 and rlang 1.3.0. The independent reviewer
ran the following with the paused library on `R_LIBS`.

```text
Rscript --vanilla dev/spikes/strategy_reproducibility/probe.R
Rscript --vanilla dev/spikes/strategy_reproducibility/response_review_probe.R --check
```

Both 99-to-1 witnesses and all eleven CSVs reproduced. Four of eight public
reruns changed fills under matching hashes. Equity matched `1000 + 7 * qty`.
For SR7, sourcing the same braced helper twice with
`sys.source(..., keep.source = TRUE)` and then changing only its comment
gave `FALSE, FALSE` under the raw definition comparator and `TRUE, TRUE`
after `utils::removeSource()` on both definitions
(`R/strategy-definition.R:43–49,93–94`). Keep the normalization.

The preview, provider lookup, registry and trust boundaries exist at
`R/experiment.R:347–350,376–379`, `R/pulse-snapshot.R:79–89`,
`R/strategy-bindings.R:4–64`, `R/backtest-runner.R:1039–1044` and
`R/strategy-extract.R:225–257`. Revised admission, composition, activation,
worker parity, the WS85 F2 stored-path sentinel and speed checks remain due.
No implementation, full suite, worker, timing or cross-host verification.

## Additional editorial check by the coordinating agent

At lines 27, 50 and 93, reserve “reproduced” for a fresh execution whose
compared results **matched**. A comparison can also find a difference,
as four of the eight examples did. This follows [seed v2, Section 1](rfc_strategy_reproducibility_v0_2_3_seed_v2.md#1-the-promise)
and the [Stage 4 review](rfc_strategy_reproducibility_v0_2_3_response_review.md).

## Focused recheck

**CHANGES_REQUIRED**, 2026-12-22. Fresh Codex Type 1 reviewer. The
Codex-drafted recheck framing was provisional at recheck. Compared the original
draft above with Claude's corrected [synthesis](rfc_strategy_reproducibility_v0_2_3_synthesis.md),
SHA-256 `4091a6cce4d255607f9cebcb231c160cdc6a17d63e90a9b15232f4e9f3c75172`,
at `28d8053d` plus working records. Two bounded corrections remained.
Neither requires reopening R1 or R2.

1. **Distinguish primitives from closures.** SR7 lines 176–186 correctly
   check every listed name from the root and every listed enclosure,
   including visible package functions. See R1, response lines 112–114
   and helper synthesis S2.1, S7–S8. The lookup found `base::min`. Its
   formals and body are both `NULL`, so `R/strategy-definition.R:43–49`
   projected it and `function() NULL` to identical definitions even after
   `utils::removeSource()`. Refuse a visible primitive against a listed
   plain closure before comparing two closures. Add the witness to Section 8.
2. **Preserve quotation controls.** At line 324, four of 639 captured
   literals already contain quotation, all Tier 3. See
   `tests/testthat/test-strategy-reproducibility.R:121–123,189–191,237–240,259–261`.
   The corpus has no formula cases. Section 8 supplies the missing positive
   quotation and shadowed-call witnesses. Preserve the refusal controls.

The other corrections and matched-results wording agree with the decisions.
The reviewer reran both commands above on Windows R 4.6.1, debug on, paused
ledgr 0.3.0. Both original witnesses and all eleven CSVs reproduced.
Independent checks confirmed the option counts, indirect dispatch
`1 → 7 → 1` versus direct `2.5`, rebound quotation `2 → 7`, explicit
missing-data results `2 → 2` and source normalization. No revised analyser,
implementation, full suite, worker, timing or cross-host verification.

## Confirmation

**PASS**, 2026-12-22, Type 1 confirmation by the focused reviewer.
Codex applied the two corrections in place. The reviewer compared the four
changed lines and their context against the rechecked draft. Lines 182 and
362 close the primitive comparison gap, line 324 preserves all four quotation
controls and line 463 records the changes. No scope or Stage 6 decision
changed. Confirmed synthesis SHA-256
`7884458f807737a3767f946e7e26bbe5b0ff073c30a678694a6d0e88e52a9fa5`.
The hash identifies the corrected text before the Stage 9 acceptance annotations. The maintainer accepted the focused framing and synthesis on 2026-12-22.
