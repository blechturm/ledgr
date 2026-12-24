# Bounded TTR arithmetic · exploratory charter

**Question.** Which calculation, if either, can keep SMA, non-cumulative
runMean, SMA ATR and SMA MACD independent of older prices at a measured
preparation cost?

**Prerequisite answered.** [The probe](probe_findings.md) moved real
decisions with old data. Even a direct isolated upstream call sometimes
breaks a mathematical tie. Keep it as a comparator.

**Boundary.** At the raw TTR call compare stable window-local reduction
with selective repair of constant inputs. Recalculate isolated windows
as the reference, with independent arithmetic for ties. Require exact
same-runtime invariance to older data, deletion and future extension,
correct strict decisions and defined values on the observed domain.
Report direct TTR differences separately. Measure feature preparation
time and peak R heap on ordinary and degenerate inputs. No speed gate.

**Stop and recharter** if neither candidate meets those correctness
conditions for the four forms at this seam. Report per-form results.
No package edits, new certification scheme or claim about recursive
variants. Evidence feeds review under macro revisions 45 and 46.
