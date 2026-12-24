# Which indicator did I trade? · Type 2 response

Role: RFC stage 3 for v0.3.0, retained v0.2.3 packet.
Status: response v1, record date 2026-12-22. Provisional. Codex drafted
the brief for the maintainer. Nothing here binds until the maintainer
has reread brief and response together and accepted the framing.
Reviewer: Claude Fable 5.2, fresh independent session with no part in
the seed, the spikes or the draft cut.
Reviewed range: `24299fa7` on `release/v0.3.0` with the uncommitted
[seed](rfc_external_indicator_contract_v0_2_3_seed.md), the four spike
folders under `dev/spikes/` and draft Cut 53 in
[tickets.yml](../ledgr_v0_2_3_spec_packet/tickets.yml).
Authority: design input only. No project file, commit or ticket changed.

## Disposition

**Revise before synthesis.** The defect is real and the seed's order of
admission, dependency, domain and provider agreement is sound. Keep the
moving-average seam for ATR and MACD, literal doubles for ties, invalid
cells for proven undefined results and TTR's MFI convention. Four parts
need to change before Cut 53 can be accepted.

1. Split the existing bounded-window contract from the new formula
   promise (F1). The first blocks close today. The second is a choice.
2. Replace "small shared operation, otherwise review" with a mechanical
   three-tier line that also fits the v0.3.1 catalogue (F3, F4).
3. Certify the plain mean once, as native SMA. Stop certifying SMA and
   runMean under the TTR name (F5).
4. Put the calculation rule in the resolved definition and add a
   standing scalar check for certified bounded rows (F2, F7).

## What ran

I ran each permitted command once, exactly as given: `check.R` in
`external_indicator_behaviour`, `external_indicator_execution` and
`external_indicator_rolling`. Each reported full reproduction with
package scope unchanged. The rolling checker printed its probe. A
custom bounded TTR SMA pair refused with `ledgr_indicator_gap_parity`
on the tick and constant fixtures. The talib pair refused on ticks,
then ran on constant 100.10 with two fills. I ran no `gut` variant, no
timing script and no new experiment. I recounted the seed's 3,757, 503
of 662, 564 of 592 and 14/100/1 of 115 from
[windows.csv](../../../dev/spikes/external_indicator_rolling/evidence/windows.csv)
and [grids.csv](../../../dev/spikes/external_indicator_rolling/evidence/grids.csv).
They match. All other statements come from reading.

## Findings

**F1 · The seed joins a shipped-contract defect to a new promise.**
Workflow: every run, sweep and precompute reading a bounded TTR feature.
Promise: the [bounded window](../contracts.md#contract-context-strict-features)
(contracts.md:3151-3155).
*Evidence.* A certified row is computed by one provider call over each
contiguous run (R/history-features.R:293-322, R/indicator-ttr.R:1152-1177,
855-866). The runtime prefix check removes later rows only
(R/history-features.R:635-650). The scalar comparison returns early for
every non-custom definition (652-655). Package parity compares against
direct TTR output (contracts.md:3226-3229). Older bars changed sealed fills
([TTR-sealed.csv](../../../dev/spikes/external_indicator_execution/evidence/TTR-sealed.csv):4-5,8-9).
*Inference.* Certification passed because no check compared a certified
cell with its own window. This is a defect in the certification method,
and it blocks close under existing authority.
*Choice.* Whether a formula overrides the provider inside a correct
window (constant 100.10, CCI ±66.67) is a separate product promise.
Record the two apart so the cut can close the first even if the second
is narrowed.

**F2 · The custom rule is stricter than the certified rule.**
Workflow: the same, plus every row added in v0.3.1.
*Evidence.* My rerun refused the custom bounded TTR SMA pair on both
fixtures. The catalogue row with the same arithmetic runs unchecked,
because rows are "certified by package tests, not runtime refutation"
(contracts.md:3265-3267).
*Consequence.* A future leaking row reaches strategies silently. The
[roadmap](../ledgr_roadmap.md#indicator-coverage) plans 33 to 40 TTR and
84 to 139 talib functions (ledgr_roadmap.md:637-641).
*Recommendation.* Extend the sampled `fn` versus series comparison to
bounded built-in and catalogue rows in production. It costs at most four
scalar calls per definition (R/history-features.R:572-575) and refuses
before strategy entry with an existing class. The synthesis left such
production checks to v0.3.1 measurement (synthesis:723-728). Pulling
this one forward needs a maintainer decision.

**F3 · Certified bounded rows have no proposed rule.**
Workflow: Bollinger bands, dispersion and money-flow features.
*Evidence.* BBands `dn`, `mavg` and `up` differ from their isolated
windows at all six endpoints, and `mavg` equals the SMA series bit for bit
([TTR-windows.csv](../../../dev/spikes/external_indicator_behaviour/evidence/TTR-windows.csv):2,27,26-49).
The seed's table names percent B only (seed:168). CCI, MFI and CMF
differ on ordinary data (TTR-windows.csv:8-25). LDG-3388 says to remove
that dependence and names no mechanism (tickets.yml:25423-25424). The
seed states the seam does not repair them (seed:179-181). runSD, runVar,
runMAD and WMA appear in no study
([provider.R](../../../dev/spikes/external_indicator_behaviour/provider.R):9-14),
though all are bounded rows (R/indicator-ttr.R:1073,1094-1096).
*Consequence.* The cut's own comparison blocks closure for any leaking
form (tickets.yml:11579-11580). The implementer must then write several
indicator calculations inside a correctness cut or return `NEEDS_TYPE_2`
mid-workstream. If only SMA is corrected, `ttr_sma_20` and
`ttr_bbands_20_mavg` become two certified answers to one specification.
*Timing.* Blocks acceptance. Every bounded row needs a mechanism or a
withdrawal in the cut record.

**F4 · The line needs a test an implementer can apply.**
Promise: [C10](rfc_feature_engine_stages_v0_2_3_synthesis.md#c10-indicators),
"upstream packages own the indicator calculations" (synthesis:608-612).
*Evidence.* The seed's brake is case-by-case review (seed:151-152).
talib leaked as well. Deleting 41 older bars flipped eight talib segment
predicates
([execution README](../../../dev/spikes/external_indicator_execution/README.md):26-28).
*Inference.* Owning arithmetic per defect across two providers builds a
second indicator library by accretion, the outcome the seed rejects.
*Recommendation.* Define the certified bounded value as the form's
scalar on the admitted window. A series path is an optimisation that
must match it exactly. Then decide each row by one test.

| Tier | Test | Rows today | Calculation | Exact reference |
| --- | --- | --- | --- | --- |
| Seam | Provider takes the reducer as an argument | ATR `atr`, MACD ×3 and RSI under `maType = "SMA"` | Provider composition, ledgr window mean | Provider on the isolated window with the same reducer |
| Window | No seam | MFI, CMF, CCI, BBands, runSD, runVar, runMAD | Provider once per admitted window, with the ledgr reducer where a seam exists | The same call |
| Native | The operation is the whole calculation | SMA, non-cumulative runMean | ledgr | `mean()` of the window |

Pointwise and order-statistic rows (true range outputs, ROC, momentum,
aroon, Donchian) and WMA stay unchanged. They still need an older-data
test, since none is recorded. The seam is demonstrated for ATR and MACD
only ([core.R](../../../dev/spikes/external_indicator_rolling/core.R):15-18).
RSI, BBands and CCI are untested.
*Cost.* 233 isolated TTR SMA calls took 48.82 ms against 0.34 ms for
one segment call, 65.39 ms on rerun
([review](../../../dev/spikes/external_indicator_execution/review.md):19-22).
At roughly 0.2 to 0.3 ms per window, 500 instruments over ten years
would cost minutes per feature and preparation. That figure is my
extrapolation. MFI, CCI and BBands are unmeasured.
*Choice.* The amendment bars a per-bar R callback (synthesis:480-482,
tickets.yml:25456). Preparation already iterates per window for fn-only
definitions and native SMA (R/history-features.R:258-264,
R/features-engine.R:282-284). Either relax that bar for the window tier
in preparation only, or withdraw those rows from v0.3.0 certification
with a refusal naming the custom route. I would measure once on the WS3
workload and then decide. Do not hand-write MFI, CMF, CCI or dispersion
in this cut.

**F5 · A TTR name cannot honestly cover a calculation TTR never performs.**
Workflow: a researcher or colleague reading a stored run's feature list.
Promise: [adapter teaching](../contracts.md#contract-documentation-indicators)
(contracts.md:3885-3888) and provenance.
*Evidence.* Under the proposal `ttr_sma_20` would need TTR installed,
record a TTR version that cannot affect the value
(R/indicator-ttr.R:151-156,245) and compute what `sma_20` computes
(R/indicator-builtins.R:24-26,251-255). The disclosure sits outside
identity (seed:141-143). Print shows neither source nor parameters
(R/indicator.R:251-282).
*Consequence.* `sma_20`, `ttr_sma_20` and `ttr_runmean_20` become three
fingerprints for the same doubles. A stored ID tells the reader a
provider calculated a number it never touched.
*Recommendation.* Remove SMA and non-cumulative runMean from the
certified TTR rows (R/indicator-ttr.R:1058,1093). An undeclared
`ledgr_ind_ttr("SMA", ...)` should refuse and name `ledgr_ind_sma(n)`.
The seed's own rule against silent fall-through supports this (seed:95).
An explicit `history_class = "history_dependent"` keeps the literal
provider series as a custom definition. For ATR, MACD and RSI the name
holds, because TTR still supplies ranges, composition and ordering.
*Cost.* `ttr_sma_*` examples and tests change (R/indicator-ttr.R:756),
and the roadmap count of 18 becomes 16 certified functions
(ledgr_roadmap.md:639). Pre-CRAN policy carries that.
*Fallback.* If the maintainer keeps the name, share one function with
native SMA, prove bit equality between the two and apply F7.

**F6 · The reducer is unnamed and the shippable one is unmeasured.**
Workflow: preparation of every corrected mean.
*Evidence.* The seed says "strict window mean" (seed:165). LDG-3387
points at R/features-engine.R:272-286, a per-window `mean()`. Spike 3
measured two other reducers. One is batched `colMeans` with an explicit
constant patch
([kernel.R](../../../dev/spikes/indicator_numerics/kernel.R):17-20).
The other is data.table, which DESCRIPTION does not import. No unchanged
baseline ran
([measurements](../../../dev/spikes/external_indicator_rolling/measurements/README.md):28).
*Inference.* In the "columns" evidence the constant identity comes from
a special case. With `mean()` it follows from the correction pass on
any IEEE double runtime. The residual `x - m` is exact, n copies sum
exactly and division by n returns it. `colMeans` has no such pass.
*Recommendation.* Name `mean()` of the admitted window as the normative
scalar for every ledgr-supplied mean. Require the series to match it
bit for bit. Time that function under six outputs before acceptance.

**F7 · The rule is bound where a committed run cannot show it.**
Workflow: reopening or rerunning a stored run. Promise: reproducibility
and "explain a fill" (ledgr_roadmap.md:113-120).
*Evidence.* The feature-engine hash is stored for sweeps and precompute
payloads (R/db-schema-current.R:144, R/precompute-features.R:213-221).
A run stores the package version as `engine_version`
(R/run-registration.R:35, R/db-schema-current.R:40-42). The TTR
indicator's `fn` body calls `ledgr_ttr_call` (R/indicator-ttr.R:290-296).
The fingerprint covers body, formals and direct variable captures
(R/determinism.R:139,166-171).
*Inference, not executed.* A correction placed in the raw call, where
the spike placed it, changes values while the indicator fingerprint and
config hash stay equal. The draft expects changed fingerprints
(tickets.yml:11584-11586). A rerun under the same run ID would pass the
hash comparison (R/run-registration.R:83).
*Recommendation.* Add one calculation token to `params` for every form
whose arithmetic is not purely the provider's. Params already enter
identity and stored config (contracts.md:3212-3215). The token changes
exactly the affected fingerprints, separates cached raw calls
(R/indicator-ttr.R:1136-1149) and makes the rule recoverable from any
stored definition under any alias. Display wording derives from it.
No migration is involved.

**F8 · Literal doubles are right. The seed-37 fill is an unsafe pin.**
Workflow: strict crossovers at decimal ties.
*Evidence.* 100 of 115 cent ties compared equal after rounding, 14 were
exact and one traded on a 0.55 step margin (grids.csv:2-4,
[runs.csv](../../../dev/spikes/external_indicator_rolling/evidence/runs.csv):10-11).
`mean()` may use extended precision that varies by platform
(R/features-engine.R:278-281).
*Inference.* Adjusted prices have no tick grid at all, so stored
doubles are the only general authority (contracts.md:1209-1215). A fill
count pinned at 0.55 steps may flip on another runtime.
*Recommendation.* Test that scalar, series and pulse agree and that the
decision equals the scalar's decision on the running platform. Keep the
trade as a recorded observation. Teach that a strict cross at a decimal
tie depends on representation.

**F9 · Custom ownership needs one visible fact, and tolerance weakens bounded.**
Workflow: a literal provider calculation through `ledgr_indicator()`.
*Evidence.* A bounded pair takes its values from `series_fn`
(contracts.md:3188-3190). A declared tolerance governs the comparison
only (seed:198-200). Catalogued and uncatalogued TTR forms share
`source = "TTR"` and `ttr_` IDs (R/indicator-ttr.R:300,794). Declaration
provenance stays out of identity (contracts.md:3139).
*Consequence.* A toleranced bounded pair hands the strategy values that
move with older data, which is the defect this RFC repairs in certified
rows. Stored IDs cannot tell certified from custom.
*Recommendation.* Print one certification line from the result of
`ledgr_feature_certify()` (R/history-features.R:61-85) on the indicator
and wherever a stored run lists features. Teach fn-only as the exact
bounded route for a literal provider, and the history-dependent series
as the fast one. The semantics of a toleranced pair can wait.

**F10 · Known non-causal provider functions are still constructible.**
Promise: no lookahead.
*Evidence.* TTR SAR revised values from bar 1 when bars were appended
([Spike 1 README](../../../dev/spikes/external_indicator_behaviour/README.md):20).
The adapter refusal for SAR, DPO and ZigZag is v0.3.1 text
(synthesis:684-688). Today an unknown function with `requires_bars`
becomes a custom definition (R/indicator-ttr.R:209-224), guarded by at
most four sampled positions that do not prove causality
(contracts.md:3267-3269). No study ran SAR through a sealed preparation.
*Inference.* The sampled check probably refuses all three.
*Recommendation.* Run one sealed probe per function before acceptance.
If any position passes, move the three-name refusal into v0.3.0 as a
correctness fix.

## Answers to section 9

1. **Promise and identities.** A formula on admitted doubles is right
   for native forms and for a reducer ledgr supplies. For provider
   compositions the checkable promise is the provider's function at the
   recorded version on the admitted window, with named substitutions
   and named undefined cells. "Documented" has no authority there. The
   MFI value of 50 comes from TTR's code (synthesis:544-550). Constrain
   by identities that follow from `mean()` itself: a constant window
   returns the constant, an exactly summable window returns its exact
   mean, flat ATR is zero and constant MACD outputs are zero. Use no
   identity that needs tick reasoning. Where strict decisions disagree
   with the tick grid, the stored doubles win and the strategy states
   any margin (F8).
2. **Name.** No for complete substitution (F5). Native-only keeps one
   certified mean with one fingerprint and no phantom dependency. A
   distinct name would duplicate `sma_<n>`. The seed's option keeps
   familiar calls at the cost of three identities and a disclosure that
   lives outside the record.
3. **Line.** Use the three tiers in F4. RSI, CCI, percent B and CMF
   publish an invalid cell for the proven undefined cases in the seed's
   table. MFI keeps 50 and its one-sided limits. An output outside a
   provable range, MFI or RSI beyond [0, 100], refuses. No row is
   relabelled history-dependent. Window-tier rows withdraw if the
   measured cost is unacceptable. Once arithmetic is window-local, a
   zero denominator should surface as a true NaN, so the domain test
   and the provider result can cross-check each other. That is untested.
4. **Custom route.** Sampled parity proves agreement at four positions
   on one instrument. My rerun showed talib agreeing with itself and
   trading on a constant. It suffices as a tripwire only. The visible
   evidence needed is the certification line and the calculation token
   (F7, F9), plus a plain statement that a toleranced pair is
   approximately bounded.
5. **Falsifiers.** The approach fails if a seam form's composition
   changes when a function replaces `"SMA"`, on any TTR version in
   range. It fails if run, sweep, precompute and pulse inspection
   disagree on a corrected cell. It fails if a second supported runtime
   breaks a named identity or the scalar and series match. It fails if
   a retained bounded row has no window-local route short of
   reimplementation. MFI, CMF and dispersion are already close to that
   last case.

## Alternatives considered

| Option | Bounded holds | Identities hold | Arithmetic ledgr owns | Main cost |
| --- | --- | --- | --- | --- |
| Seed as written | Named rows only | Yes for means | Grows per defect | F3, F5, F7 |
| Provider per window for all rows | Yes, by construction | No, 100.10 still trades | None | Minutes per feature at scale |
| Three tiers (recommended) | Yes | Yes for seam and native | One mean | Window-tier cost or withdrawal |
| Withdraw every leaking row | Yes | n/a | None | Loses most of the catalogue |
| Relabel as history-dependent | By redefinition | No | None | Certifies rounding residue as state |

## Changes before implementation

**Authority.** Add to [strict features](../contracts.md#contract-context-strict-features):
a certified bounded cell equals its scalar on the admitted window,
sampled in production. Rewrite [TTR parity](../contracts.md#contract-context-ttr-adapter)
(contracts.md:3226-3229) to name the reference per tier. Add older-data
variation to the certification sentence (contracts.md:3094-3097). Amend
teaching and C10 with one narrow exception: ledgr may supply a reducer
through a provider argument, and it owns the window. Correct the roadmap
count.

**Cut 53.** Add a disposition per bounded row, including the unstudied
ones. Give LDG-3388 a mechanism or withdrawals. Decide the callback
constraint for the window tier. Add the standing check, the params
token and the SMA and runMean withdrawal. Measure the shippable reducer
and one window-tier form. Probe SAR, DPO and ZigZag. Stop pinning the
seed-37 fills. Keep MACD's `max(nFast, nSlow) + nSig - 1` as proposed.

**Release decisions.** Every retained bounded row passes the exact
older-data comparison. Undefined cells and the MFI convention ship.
The naming choice, the token and the teaching ship. That teaching
covers ties, post-warmup `NA` in halted or zero-volume names, and
certified versus custom.

**Later obligations.** Evidence on a second runtime and on real data.
Tier assignment for talib, which exposes no function seam and would
therefore sit in the window tier. The shared certification framework.
Semantics of toleranced bounded pairs. A clearer missing reason than
`calculation_non_finite` for an undefined cell whose provider result is
finite.
