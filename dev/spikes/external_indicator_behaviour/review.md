# Spike 1 · Independent execution review, round 1

**PASS with caveats. F7 returns NEEDS_TYPE_2.** No execution blocker.
Fresh Claude CLI, Fable 5.2, high effort, Type 1. Codex condensed the
review of the uncommitted spike on 24299fa7. The maintainer accepted
the framing and directed F1–F6 to the research work and F7 to the
[external indicator RFC](../../../inst/design/rfc/README.md#external-indicator-contract).
Line numbers refer to the reviewed tree.

Codex drafted the brief for the maintainer. Does the evidence answer the
charter question and what, if anything, can ledgr safely carry into the next
experiment? Rerun, gut one path and diff the evidence. Challenge inputs
and implications for supported research, separating blockers from caveats.

The reviewer ran `Rscript --vanilla check.R` here with exit 0. All 14
files matched and package scope was unchanged. With argument `gut`, exit
1, only evidence/TTR-future.csv differed. Line 41 lost four SAR changes
starting at bar 1. The alignment stop condition did not fire. No other R
commands were run. CSV references below are under evidence/.

1. **Supported TTR defect.** SMA and MFI are registered bounded forms
   (R/indicator-ttr.R:1058,1091,1163-1168). TTR-probe.csv:2-4 and
   TTR-flow.csv:2-3 show older bars changing fills under the
   [strict feature contract](../../../inst/design/contracts.md#contract-context-strict-features).
   Name [revision 46](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#revision-46)
   as owner. Preserve these as historical observations, never post-repair
   expectations. The 168.42 result extends the existing MFI examples.
2. **Limited threshold sensitivity.** Continuous simulated prices and
   fixed predicates (../indicator_compatibility/probe.R:37-41, runner.R:20-25)
   rarely meet exact ties. Neither zero flips nor the observed maximum
   3.52e-11 (TTR-history.csv:5) establishes prevalence or a tolerance.
   Include tick-rounded histories.
3. **Window alignment.** Removing 800 rows and five of six endpoints
   align with width 20 (runner.R:97,135). Only 313 differed for talib
   CCI (talib-windows.csv:20-25). Vary offsets relatively prime to the
   width. The possible mechanism is an inference.
4. **TA-Lib limits.** MFI < 20 was true in all six no-flow cases
   (talib-stress.csv:11,15-19). Sealed runs tested > 80 only. After the
   gap, CMF and RSI returned immediately and ended at 0 and 50
   (talib-gaps.csv:4,10). Custom history-dependent probes confer no
   bounded certification. Only TTR SAR demonstrated gut sensitivity.
5. **Other counterexamples.** TTR-stress.csv:49,53 shows opposite
   infinite percent B values at bar 80. Lines 25-26 and 34-35 show CMF
   negative infinity versus NaN and a CCI sign reversal on isolation.
   The predicates omit non-finite values. Pulse exposure was not tested.
6. **Minor record issues.** Cite the stable contract link above (lines
   3164-3168). The standalone probe lacks version checks. The provider
   runner checks backend versions (runner.R:7-8).
7. **NEEDS_TYPE_2.** Both isolated SMAs fall below a constant 100.10.
   The [framework](../../../inst/design/rfc/rfc_feature_engine_stages_v0_2_3_synthesis.md#indicator-certification)
   places calculation upstream and calls for reference equivalence and
   constant preservation (lines 609-610,715-716). Decide precedence in
   the external indicator RFC. Keep that choice open when comparing
   execution strategies.

Carry forward the aligned fixtures, isolated comparisons, SAR witness
and checker. No cross-platform, general independence or causality claim.
