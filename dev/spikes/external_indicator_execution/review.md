# Spike 2 · Independent execution review, round 1

**PASS with caveats.** No execution blocker. F1 requests a record
correction. F6 returns NEEDS_TYPE_2 under [Spike 1 F7](../../../inst/design/rfc/README.md#external-indicator-contract).
Fresh Claude CLI, Fable 5.2, high effort, Type 1. Codex condensed the
review of the uncommitted spike on 24299fa7. The maintainer accepted
the framing. The brief asked whether the comparison answers
the [charter](charter.md), what the next step can rely on, and where
the inputs, costs or interpretation could mislead a researcher.

**Execution.** `check.R` exited 0, reproducing all 12 CSVs with package
scope unchanged. The alignment stop did not fire. `check.R gut` exited 1
with six diffs. Both providers lost exact window agreement at bar 59
(evidence/*-endpoints.csv:2). The TTR segment's 195 differences in 196
rows fell to zero (TTR-history.csv:2). Both `cost.R` runs completed.
Recorded medians recomputed correctly. Heap peaks agreed at reported
precision. Below are segment / window medians in ms, four pairs each.

| Clock | [Recorded](measurements/README.md) | Independent rerun |
| --- | ---: | ---: |
| TTR SMA calculation | 0.34 / 48.82 | 0.39 / 65.39 |
| talib SMA calculation | 0.12 / 12.21 | 0.13 / 13.14 |
| TTR warm workflow | 542 / 637 | 524 / 634 |
| talib warm workflow | 533 / 611 | 543 / 511 |
| TTR cold workflow | 870 / 964 | 882 / 970 |
| talib cold workflow | 976 / 960 | 947 / 900 |

1. **Correct the cost interpretation.** Withdraw the +78 ms talib warm
   estimate from the conclusion (README.md:20). The rerun gave −32 ms,
   with windows faster in three pairs. Even TTR warm ranges overlapped
   on rerun. Treat its direction as exploratory. Preserve both samples.
2. **Separate clocks.** The 233 SMA calls belong to the harness
   (core.R:10-20). By inspection, ledgr also recomputes full and sampled
   prefix results for one instrument (R/history-features.R:258-264,443,
   572-575,621-650). Neither clock establishes scaling.
3. **No ranking.** The 11 versus 18 counts measure one side of ties
   on one path (runner.R:19-23,79-82). Stronger boundedness evidence
   comes from dropping 41 older bars. This flipped 3 TTR and 8 talib
   segment predicates. Perturbing them flipped 5 each. Isolated calls
   had zero flips (evidence/TTR-history.csv:82-83, talib-history.csv:74-75).
   Revision 46 owns the [bounded promise](../../../inst/design/contracts.md#contract-context-strict-features).
4. **Controls have limits.** Symmetric tick CMF stays zero. Tick TTR MFI
   agrees across arms on the original path, though perturbing older bars
   changes segment values. EMA/RSI reuse the same call. Identical windows and the
   matching gap endpoint add little discrimination (core.R:10,
   evidence/TTR-history.csv:46-53, TTR-sealed.csv:10-11). Only SMA
   directly addresses Spike 1 F2 on tick ties.
5. **Custom definitions.** The sealed comparison also changes history
   class (probe.R:23-25, sealed.R:22-25). Avoid extrapolating to other
   masks or the bounded TTR catalogue series (R/history-features.R:293-297,
   R/indicator-ttr.R:1152-1170).
6. **NEEDS_TYPE_2.** Decide how to treat finite yet questionable outputs.
   CCI ±66.67 at zero deviation, TTR MFI 168.42 and talib MFI zero
   can affect trades even when non-finite results refuse
   (evidence/TTR-sealed.csv:4-9, talib-sealed.csv:2-5). Also address
   existing sampled parity when a bounded custom definition supplies
   both functions (R/history-features.R:652-686). At zero tolerance
   a mismatch would refuse. The reviewer inferred this risk from code.
   Neither arm exercised that combination.
7. **Minor limits.** The commit check depends on an installed marker
   (probe.R:9-10). The gut targets direct SMA only and the checker prints
   the first difference per file (runner.R:38, check.R:43-46).

Carry forward the fixtures, the observed impact of older bars and the
failure of isolation to preserve decimal ties. Provider precedence,
refusal policy and production design remain open.
