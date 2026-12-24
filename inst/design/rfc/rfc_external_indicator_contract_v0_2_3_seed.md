# Which indicator did I trade?

Role: RFC stage 2 for v0.3.0, retained v0.2.3 packet.
Status: seed v1 by Codex, 2026-12-22, against `24299fa7` on
`release/v0.3.0`. Independent Type 2 response next.
Authority: proposal only. The maintainer accepted the research framing
and direction below. [Cut 53](../ledgr_v0_2_3_spec_packet/tickets.yml)
remains a draft. No contract, certification or implementation changes here.

## 1. The researcher's question

I ask for a 20-day TTR moving average and buy when close exceeds it.
My colleague starts the chart a month earlier. Our last 20 prices are
identical, yet only one of us buys. We try the provider on just those
20 prices. Now we both buy on a constant price of 100.10.

**Propose that a certified indicator promises the documented calculation
on the admitted inputs.** Starting the chart earlier must leave a ready
bounded value unchanged when its inputs are unchanged. Constant prices
must reproduce the constant for a simple mean. Tell me when ledgr supplies
the arithmetic and how to use my own provider calculation instead.

The maintainer favours small shared numerical operations, continued
external package use, a clear distinction between certified and custom
calculations, and no silent rounding or new dependency. Challenge the
limits of that approach, particularly how much code an adapter can
replace and still earn its name.

## 2. Evidence and limits

Under [revision 46](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-46),
the [initial probe](../../../dev/spikes/indicator_numerics/probe_findings.md)
and three studies supply the evidence. They ran on Windows R 4.6.1 with ledgr at
`24299fa7`, TTR 0.24.4 and, for comparison, talib 0.9-6. Synthetic
histories establish counterexamples. They say little about prevalence.

- [Spike 1 F7](../../../dev/spikes/external_indicator_behaviour/review.md).
  TTR SMA and MFI exposed older-data effects in sealed runs. Both
  providers missed constant 100.10 even in isolation. Appending bars
  revised TTR SAR from the first row. Prefix dependence and future
  leakage require different tests.
- [Spike 2 F6](../../../dev/spikes/external_indicator_execution/review.md).
  In [sealed custom runs](../../../dev/spikes/external_indicator_execution/evidence/TTR-sealed.csv),
  TTR MFI reached 168.42 versus 50 in isolation. CCI changed sign at
  zero deviation. Both examples changed fills. The custom arms changed
  history class as well as call shape. A call per window eliminated
  older inputs but retained tie failures. Direct calculation became
  expensive. The full workflow timings did not establish a general cost.
- [Spike 3 F1–F8](../../../dev/spikes/external_indicator_rolling/review.md).
  A shared mean supplied through TTR's `maType` kept its ATR and MACD
  implementations. Both reducers matched 3,757 scalar comparisons each
  across six outputs. Reverting one to running SMA changed all 37 ATR
  values on the tie fixture and two strict signs. The maintainer
  dismissed F1 on that diff. Only constant ATR reached a sealed run.
  Both timing orders reversed. No unchanged baseline, cross-platform
  equivalence or speed advantage follows.
- [Parity probe](../../../dev/spikes/external_indicator_rolling/probe_findings.md).
  Both custom bounded scalar/series pairs refused on moving prices.
  On constant 100.10, talib agreed with itself and still traded.
  Agreement alone cannot certify a calculation.

## 3. What determines a certified answer?

Apply the following order per resolved form, including output, arguments
and history class. Keep one preparation path and one fold.

1. **Admit the right data.** Use sealed inputs as known at that pulse.
   Preserve required fields, expected sessions, input carry eligibility,
   lifetime and terminal boundaries. Compare the calculated cell before
   optional output carry. A missing input, warmup and a ready but invalid
   calculation have different meanings. Never borrow future observations.
2. **Apply the declared dependency.** A bounded value and validity depend
   only on the last `requires_bars` expected sessions on the instrument's
   mask. An incomplete window stays missing. Once ready, changing
   or deleting older inputs must preserve both exactly on the same runtime.
   A recursive series may remember earlier observations in the same
   contiguous segment. Preserve its seed, restart and warmup. Never relabel
   a leaking bounded calculation as recursive to make it pass.
3. **Establish the domain and reference.** Use the documented variant's
   formula and conventions. For each reviewed correction name an independent
   scalar R calculation on the window or a causal segment reference.
   Check identities and strict decisions separately. A mathematically
   undefined output can be finite. A defined convention can be valid
   at an apparent singularity.
4. **Preserve provider agreement elsewhere.** Keep direct provider checks
   on unchanged cells and record isolated and segment differences for
   corrected forms. Authorize departures by rule, output, variant and
   witness. A whole smoothing step may change ordinary values. No blanket
   tolerance, global replacement of expected values or per-cell fallback.
   A repeatable disagreement outside the named rule blocks certification.

For a new failure, distinguish a missing input, a proven undefined result,
a violated invariant and an unverified claim. If a form cannot meet its
promise within scope, return it for explicit repair or withdrawal before
cut closure. Never silently fall through to a weaker declaration.

## 4. What counts as a tie?

Use the stored prices and the declared scalar result representable in R.
Apply the researcher's comparison literally. Preserve exact identities
such as the mean of a constant window. Do not infer exchange ticks from
the number of printed decimals, snap a result to close or add an epsilon.
A researcher who wants a minimum separation should put that rule explicitly
in the strategy. It can change the strategy's economics.

On [seed 37 at bar 3316](../../../dev/spikes/external_indicator_rolling/evidence/grids.csv),
the last 20 generated prices average exactly 100.04 in cents. Around
that price adjacent doubles are 2^-46 apart. The stored prices sum to
11 such steps below 20 copies of the stored close, measured as centered
differences. The mean is 0.55 steps below close, rounding one step down.
Both [sealed SMA runs](../../../dev/spikes/external_indicator_rolling/evidence/runs.csv)
therefore bought and sold. **Allow this trade.** The nonconstant
integer tie at 100 and a constant 100.10 must stay flat.

Across the selected paths, 14 of 115 cent ties were also exact stored
ties, 100 rounded back to equality and one traded. The independent
rounding check applies to those positive prices and width 20 only.
Exact same-runtime window independence remains mandatory. Exact rational
arithmetic and identical last bits across platforms are outside this promise.
The [snapshot price rule](../contracts.md#contract-snapshot-bar-validation)
already preserves admitted doubles (contracts.md:1209-1215).

## 5. Where does TTR end and ledgr begin?

Keep the TTR constructor, argument conventions, optional dependency
and generated IDs. Let the name identify the requested adapter family.
Require a visible explanation of the actual calculation for every exception.

```r
ma <- ledgr_ind_ttr("SMA", input = "close", n = 20)
ledgr_feature_id(ma)
print(ma)
```

Today this prints `ttr_sma_20`, bounded catalogue history, width and
readiness 20, close and carry eligibility. Its parameters record TTR
0.24.4 (R/indicator-ttr.R:239-253, R/indicator.R:251-276).
**Proposed disclosure** on the existing definition and in its reference
would read “TTR SMA specification, calculated by ledgr using the 20-close
window mean.” For ATR it might read “TTR ATR with ledgr SMA smoothing.”
For an unchanged calculation name the provider. Keep display wording
out of identity. Make the rule recoverable from the resolved definition
and engine version even with a user-supplied ID or alias.

This requires an explicit exception to [C10's upstream ownership](rfc_feature_engine_stages_v0_2_3_synthesis.md#c10-indicators)
and [indicator teaching](../contracts.md#contract-documentation-indicators).
Allow replacement of a small shared operation when a reproducible defect
defeats the certified contract. For SMA and non-cumulative runMean that
operation is the entire calculation. Prefer the existing native SMA for
new research requiring only a mean. Keep TTR responsible for the other
parts where possible. Any exception that amounts to maintaining a second
complex indicator implementation returns for review. Keep TTR required for
its adapter even when a particular form uses local arithmetic. No automatic
choice based on installed packages, new dependency or parallel catalogue.

## 6. Which corrections belong in v0.3.0?

Keep the [domain amendment](rfc_feature_engine_stages_v0_2_3_synthesis.md#ttr-degenerate-windows)
and [numerical amendment](rfc_feature_engine_stages_v0_2_3_synthesis.md#indicator-numerics).
The following are proposed dispositions for review, not a claim that the
spikes solved every row.

| Registered form | Rule to verify before retaining certification |
| --- | --- |
| SMA and non-cumulative runMean | Use the strict window mean. Test ordinary data, constants and both sides of ties. |
| SMA-smoothed ATR | Preserve TTR true ranges and siblings. Average the last n ranges using n + 1 bars. Include the discriminating prefix fixture and a sealed decision. Preserve default recursive ATR state. |
| SMA MACD | Retain TTR composition if verified. Correct each mean including the signal. Keep the histogram derivation. Prefer preserving period order with shared readiness max(fast, slow) + signal − 1. Verify reversed, equal and ordinary periods and both percent settings. Default smoothing retains history. |
| TTR RSI, CCI, Bollinger percent B, CMF | Mark respectively zero smoothed gain and loss together, zero mean deviation about the chosen centre, zero band width and all-zero window volume undefined. Respect legitimate recursive state and valid siblings. |
| TTR MFI | Both directional flows zero means 50 under TTR's convention. Retain one-sided limits. Never clip 168.42 to 100. Verify ordinary and degenerate windows independently. A talib convention is no authority for TTR. |

For a proven undefined output after warmup, publish `NA_real_` with
`ready = TRUE`, `calculation_valid = FALSE` and reason
`calculation_non_finite`. No neutral substitute or output carry over it.
Unexpected NaN or infinity still refuses. A certified result outside
a defined invariant after correction should refuse before strategy
entry with the form and offending cell identified. Propose no new
general validation layer for arbitrary custom code.

The moving-average seam does not establish a repair for MFI, CMF,
dispersion or every oscillator. Treat each as unresolved until verified.
A guard for flat inputs alone leaves ordinary prefix dependence.
Native RSI, EMA, SMA and the returns control remain with the existing
native work. The TTR conventions do not redefine native indicators.

## 7. What remains available to researchers?

Keep `ledgr_indicator()` for an explicit custom calculation, including
a direct provider call. An unregistered compatible variant follows the
custom rules. Do not confer catalogue status by function name, source
label or alias. Keep the default history-dependent declaration, and
explain the difference between a window-only function and a series
that carries state. A researcher choosing provider fidelity owns its
numerical conventions and should record the provider version in params.

Retain exact sampled prefix checks. For a bounded custom pair, compare
the scalar window with the series value at the sampled positions.
Default to exact equality. An explicit scaled tolerance belongs only
to that comparison and enters identity. It never changes the values,
a strategy comparison or the causality check. A sampled scalar mismatch
outside the declared tolerance refuses with
`ledgr_indicator_gap_parity`. A history-dependent pair gets no scalar
parity promise. A successful check establishes neither universal
causality nor mathematical validity (R/history-features.R:621-686).

Known future-dependent outputs cannot earn certification or bypass
exclusion through an adapter alias. Preserve the existing
[compatibility screen's scope](rfc_feature_engine_stages_v0_2_3_synthesis.md#indicator-screen).
If a supported route exposes lookahead, escalate it as a correctness
defect immediately. No claim that arbitrary R is sandboxed.

## 8. Consequences for acceptance

- **Authority.** Keep [indicator identity](../contracts.md#contract-context-indicator-computation),
  [strict features](../contracts.md#contract-context-strict-features) and
  [feature path](../contracts.md#contract-context-feature-path). A synthesis
  accepting exceptions must name the changes to [TTR parity](../contracts.md#contract-context-ttr-adapter),
  teaching, [roadmap claims](../ledgr_roadmap.md#indicator-coverage), C10
  and [reference equivalence](rfc_feature_engine_stages_v0_2_3_synthesis.md#indicator-certification).
  Preserve the provider reference for every unaffected form.
- **Identity.** Keep provider version, arguments, selected output, width
  and applicable declarations. Bind the calculation rule to the existing
  feature engine and any changed definition to its fingerprint. Rebuild
  resolved sweep definitions consistently. Never let a cached raw call
  mix incompatible rules (R/indicator-ttr.R:1134-1176). If two rules
  could produce different results under the same engine, distinguish
  them in the resolved definition. Check engine-only
  and config changes separately, old precompute refusal before strategy
  entry and fresh reuse (R/features-engine.R:1-17, R/precompute-features.R:211-220).
  Preserve run idempotence, snapshot verification and historical reads
  under the current store contract. No migrations or compatibility flags.
- **Cut handoff.** Reconcile the draft after synthesis, before acceptance.
  WS91 owns evidence integrity, WS92 native calculations and WS93 adapter
  corrections and integrated evidence. Require independent references,
  per-form dispositions, carry and restart cases, scalar, series, cache
  and bundle agreement, bar-native and declared-session clocks, runs,
  sweeps, precompute, reopening, inspection, fills and matched preparation
  and workflow costs. Preserve
  historical counterexamples and explain every changed expectation.
  Only [tickets.yml](../ledgr_v0_2_3_spec_packet/tickets.yml) sequences work.
- **Later scope.** The [v0.3.1 catalogue work](rfc_feature_engine_stages_v0_2_3_synthesis.md#indicator-coverage)
  retains wider coverage, consolidation and the planned talib adapter.
  No new framework, tick model or public registration API here.

## 9. Alternatives and questions for the Type 2 response

Literal segment parity preserves familiar charts but fails boundedness.
Calling the provider per window costs more calculation work and can
still trade on constants. A second indicator library increases maintenance
and splits conventions. Dropping every disputed form protects the name
at the cost of useful workflows. Selective withdrawal remains available
when the proposed exception cannot be defended.

1. Is a documented formula on admitted doubles the right promise? Which
   exact identities should constrain it when strict decisions disagree
   with the source tick grid or an isolated provider?
2. Can a TTR name honestly cover complete arithmetic substitution for
   SMA and runMean? Compare the proposal with directing those users
   exclusively to native SMA or requiring a distinct name.
3. Where should ledgr draw the line between a shared correction and owning
   an indicator, particularly for money flow and dispersion? Which forms
   should refuse, return an invalid cell, preserve a convention or withdraw?
4. Is sampled parity plus explicit custom ownership enough for researchers
   who need a literal external calculation? What user-visible evidence
   would prevent a mistaken inference of certification?
5. What would falsify this approach in supported research, and what must
   change in accepted authority, identity and Cut 53 before implementation?
   Separate release decisions from later obligations.
