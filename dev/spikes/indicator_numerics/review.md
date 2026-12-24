# Original indicator numerics study · independent review

Role: record, independent Type 1 review
Status: accepted 2026-12-22, PASS for dated evidence
Authority: evidence only. Codex drafted the brief for the maintainer.
Reviewer: Codex (`original_rolling_study`), independent of the executor.

Are the original inputs and findings valid for draft Cut 53 revision 2?
Yes. The [charter](charter.md) stop condition was not reached on the
tested domain. This review is separate from the later rolling spike.
The maintainer accepted the brief's framing with the verdict
([Briefs](../../../inst/design/rfc_cycle.md#briefs)).

## Reproduction

On Windows R 4.6.1 and TTR 0.24.4 the reviewer verified the installed
commit marker against 24299fa7 and ran `Rscript --vanilla check.R` here,
then repeated with argument `gut`, with R_LIBS pointing to that build
and LEDGR_INTERNAL_DEBUG=1. The first exited 0 with identical lines in
probe.csv, windows.csv and runs.csv. Substituting TTR SMA for the local
mean (runner.R:7) exited 1. Ordinary SMA lost prefix and deletion
invariance (windows.csv:290). A sealed crossover went from zero fills
to two (runs.csv:38). Both scope checks held (check.R:4–17,24–43).

## Independent input check

The reviewer rebuilt both prefix pairs and called TTR directly through
bar 60. Only bars 1–26 differed. Bars 27–60 cover the longest required
window, including all nine MACD signal inputs (runner.R:9–41). Direct
values and the derived histogram reproduced every paired strategy input
and predicted two fills versus none for each of the six outputs
(probe.R:26–49, runs.csv:2–13). Direct CMF, MFI and reversed MACD calls
also reproduced the paired decisions (probe.csv:2–3,21–24). For reversed
MACD, bar 40 is inside the required 34 bars. The reported width of 20
is the defect (R/indicator-ttr.R:739–741).

## Reliance

Selective repair left both nonconstant crossovers and the ATR deletion
discrepancy (windows.csv:272–274). Local reductions matched the sampled
scalar comparisons. The sealed totals were 20, four and zero fills for
current, selective and local respectively. Retain the witnesses.
[Revision 55](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#revision-55)
and [synthesis revision 3](../../../inst/design/rfc/rfc_external_indicator_contract_v0_2_3_synthesis_v3.md)
Sections 5, 9 and 12 require each moved row's own eligible provider
series. Neither local arithmetic nor a fixed fill count becomes a product
expectation. The study sampled endpoints on finite histories. Preparation
costs (cost.R:9–29) were inspected without retiming. Full-prefix, gap,
clock, parity and matched cost checks remain with the cut. Name the
reviewer in any freeze commit (spike_protocol.md:37–40).
