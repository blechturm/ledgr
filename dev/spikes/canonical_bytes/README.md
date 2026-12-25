# Spike 3 · Does typed JSON earn a place in experiment identity?

**Red · No JSON advantage shown under the [comparative rule](charter_v2.md#L116-L131).**
Both writers qualified on nine admitted plain inputs. The measured speed difference
was small for the priced calls and the JSON arm still needed ledgr's
type and order rules. This verdict leaves the choice to the RFC.

**What ran.** The [inventory](dependencies.md) came first. The smallest
fork tried signed zero. A literal conditional yielded two positive zeros
in the projected values. Arithmetic construction and reciprocal checks
then showed both signs. Both [writers](writers.R) separated them.
[Four fresh processes](evidence/environment.csv) repeated the experiment
twice per Windows R patch on the same five-bar fixture. R 4.6.0 warned
about the 4.6.1 package build. Explicit run IDs isolated execution from
reuse. The slice kept instrument IDs, cash, pulse, seed, timing type,
strategy and feature values. Temporary RDS files carried reference R
values and observed bytes between trusted children. No transport bytes
entered an identity. Scratch files are discarded.

**Fidelity.** [The pairs](evidence/pairs.csv#L2-L17) compare inputs,
raw bytes and hashes independently of fills and equity. Direct and live
grid construction agreed. Reversing named weights or changing vector to list
moved one share to two and 1,002 to 1,004. Both writers kept those
differences, ±0, adjacent doubles, typed missing values and partial
names distinct. JSON used numbers throughout. Every [observed encoding](evidence/observed.csv)
matched the corresponding first process byte for byte. Only weights
affected the strategy. Escaped UTF-8 text was common to admitted cases.
The equivalent Latin-1 text [failed admission](evidence/admission.csv#L10)
with an invalid UTF-8 error in today's writer. Neither arm received it.
The RFC must decide that boundary.

**Trade-off.** [The debug-on profile](cost.md) found a per-call advantage for
compiled JSON over the R prototype on a 100-name slice, roughly half a
millisecond once in a synthetic 606 ms run. The eight-candidate sweep made
zero full config hashes. Only 40 of 121 lookups were priced before the
early stop. JSON delegated formatting but still needed
ordered entries, explicit tags, shape, UTF-8 handling and version tests.
Native framing uses more R code and reuses the Spike 1 writer. No clear
maintenance saving justifies keeping the dependency solely for this job.

**Limits.** One locale and one installed formatter (0.1.22) were available
in the compared libraries. No cross-formatter, cross-platform or general
type claim follows. Duplicate names were untested. No native cost or risk
plan was included. This does not establish full identity, seed stability
or reconstruction from stored rows. Whether readable hash inputs help
inspection remains a product choice. No package path was deleted. PARAM-1 stays open.

**Reproduce.** With the [recorded build](probe_findings.md), set `R_LIBS`
for both child runtimes and run `Rscript --vanilla <absolute-path>/check.R`.
[The checker](check.R) reproduced four CSVs. Appending `gut` deliberately
[sorted weights](worker.R#L8-L15) and exited 1. On lines 17, 89, 161 and
233 of `pairs.csv`, bytes and hashes became equal for unequal inputs with
different trades. Both checks left package scope unchanged. Use
`runner.R <absolute-output-directory> [profile]` for fresh observations.

<a id="reconciliation"></a>
**After [independent review](review.md).** The comparison at `c4393f9c`
recorded byte equality within each invocation. The new [digest column](evidence/observed.csv)
also checks future reruns against this reconciliation. The original bytes
cannot be established retroactively. All earlier cells matched before the
addition. The checker reproduced all four CSVs. The same gut failed on the
four pairs above and on observations 4, 22, 40 and 58 despite unchanged
lengths. Both checks left package scope unchanged. [Exploratory timings](serialization_notes.md)
remain separate from the verdict.
