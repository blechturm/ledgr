# Spike 3 · Independent execution review, round 1

**Claude's verdict was green on the charter with one narrow ATR
blocker. The maintainer accepted the framing and dismissed F1 on
the verified diff below.** Fresh Claude
CLI, Fable 5.2, high effort, Type 1. Codex condensed the review of
the uncommitted spike on 24299fa7. [Disposition and limits](README.md).
The Codex-drafted brief asked what the charter comparison establishes
and what the next step can rely on, challenging inputs, numerical
interpretation, cost and consequences for supported research.

**Executed.** Claude reproduced all five CSVs with unchanged package
scope. `check.R gut` exited 1. It changed 25 window rows, three grid
rows and eight run rows. The integer SMA tie went from zero fills to
two. All four preparation cells ran. Claude also used a read-only
`head` on the eight timing CSVs outside the six requested shell commands.

1. **ATR, blocker dismissed.** Claude inferred the five unchanged rows
   were all ATR because every isolated TTR ATR matched (evidence/windows.csv:4,10,16,22,28).
   It requested a discriminating fixture before a [revision 46](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#revision-46)
   disposition for volatility sizing and stops.
   **Codex verification.** Rerunning `runner.R <scratch> gut` and
   diffing every line showed unchanged lines 34, 46, 49, 52 and 58.
   Line 49 is MACD histogram. Line 40, tie ATR, changed on all 37
   older-data, deletion and scalar comparisons, first at bar 44
   (2.2405700000000017 versus 2.2405700000000004). Two strict signs
   changed. Isolated agreement does not establish segment agreement.
   This fixture discriminates. Only constant ATR reached a sealed
   strategy (runner.R:91-93), so no ATR fill reversal was demonstrated.
2. **No cost ranking.** Ordinary columns/external medians moved from
   353/363 to 391/340 ms and constant from 373/333 to 355/374 ms.
   Both orders reversed. Peak R heap remained near 171 MB. No current
   baseline, native memory or scaling evidence (cost.R:7-29).
3. **Overlapping counts.** On the selected paths, 14 of 115 cent ties
   had zero stored residual, 100 rounded back to equality and one
   traded (evidence/grids.csv:2-4). Codex verified the intersection
   from the three seeds. Neither the seeds nor the ratio estimate risk.
4. **Runtime limits.** Preserve the price and platform limits.
   Batched columns lack R mean's possible correction pass
   (../indicator_numerics/kernel.R:17, R/features-engine.R:278-281).
5. **Fault coverage.** Only the external mean was replaced (runner.R:7).
   Only the probe requires an installed commit marker (probe.R:4).
6. **NEEDS_TYPE_2.** Decide what a tie means for strict crossovers
   when a cent tie trades on correctly rounded doubles
   (evidence/runs.csv:10-11,20-21).
7. **NEEDS_TYPE_2.** Decide adapter naming and provenance. The fork
   replaces SMA and runMean entirely while retaining TTR identifiers
   (core.R:15-18, inst/design/contracts.md:3186-3188,3226-3229).
8. **NEEDS_TYPE_2.** talib agreed with itself and traded on constant
   100.10 (evidence/talib-probe.csv:4). Sampled parity checks agreement
   only (inst/design/contracts.md:3261-3269). The [RFC seed](../../../inst/design/rfc/rfc_external_indicator_contract_v0_2_3_seed.md)
   takes up F6–F8. The review grants no certification.
