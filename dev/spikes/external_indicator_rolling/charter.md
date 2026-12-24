# Spike 3 · Reusing a window mean under TTR

**Question.** Can a single interchangeable window mean preserve bounded
results and strict decisions against isolated scalar arithmetic for
the four [revision 46](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#revision-46)
forms while retaining TTR's ATR and MACD, at what preparation cost?

**Cheaper prerequisite answered.** [The probe](probe_findings.md)
exercised TTR's moving-average argument and ledgr's sampled parity
check. Agreement with a provider and correctness at a tie can diverge.

**One seam.** Compare the [earlier batched R mean](../indicator_numerics/kernel.R)
and an existing external exact-mode rolling mean. Supply each directly
for SMA and non-cumulative runMean, and through maType for TTR ATR
and percent MACD. Use periods 20 and 12/26/9. Isolated scalar R,
stored-number arithmetic where independently checkable, tick counts
and unmodified provider values are references. Measure preparation
and R heap only. No timing gate or workflow inference.

**Stop and recharter** if neither reducer can run the four forms through
this seam with aligned ready rows, unchanged values after earlier or
future data changes and matching strict decisions on the stored-input
controls. Record any numerical disagreement, including a different
answer on the source cent grid. The [RFC](../../../inst/design/rfc/README.md#external-indicator-contract)
owns that distinction. No dependency decision, new catalogue, identity
claim, production edit or certification.
