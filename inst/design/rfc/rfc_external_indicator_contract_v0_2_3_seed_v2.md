# Which indicator did I trade? · Verify the adapter

Stage 5 seed v2 by Codex, 2026-12-22. Target v0.3.0 on `release/v0.3.0`,
retained v0.2.3 packet. Evidence base `24299fa7`.

**Proposal for decision.** The maintainer favours verified adapters, fast
preparation and a small shared test suite. Section 8 identifies the
remaining product choices. The [current contract](../contracts.md#contract-context-indicator-computation)
and accepted amendments still bind. [Cut 53](../ledgr_v0_2_3_spec_packet/tickets.yml)
remains a draft.

Read [v1](rfc_external_indicator_contract_v0_2_3_seed.md),
[Type 2 response](rfc_external_indicator_contract_v0_2_3_response.md)
and [response review](rfc_external_indicator_contract_v0_2_3_response_review.md)
for the disagreement. V1 would let ledgr replace arithmetic behind a
provider name. The response exposed how far that responsibility could
spread. Stage 4 retained the existing numerical obligations pending an
explicit product decision. This revision proposes changing them.

## 1. What a researcher can rely on

```r
local_mean <- ledgr_ind_sma(20)
ttr_mean   <- ledgr_ind_ttr("SMA", input = "close", n = 20)
```

I would teach the first when the question is “what is the mean of these
20 closes?” and the second when it is “what did TTR compute on my price
history?” Keep both names. Each has a different reproducible answer.

| Choice | What ledgr promises | Who owns the arithmetic |
| --- | --- | --- |
| Native | The documented calculation on admitted inputs, checked against canonical scalar R and its mathematical properties | ledgr |
| Verified adapter | The requested provider call on the correct history, with the right arguments, output, readiness, identity and causal delivery | The provider, with ledgr responsible for named derivations such as MACD histogram |
| Custom | The declared input and execution contract, with existing preflight checks | The author owns the choice of computation, declarations and external assumptions |

A verified adapter describes one supported integration. It confers no
general endorsement of a library, formula, financial interpretation or
floating-point accuracy. ledgr still owns the decision to offer a form
when there is evidence of a defect.

Show the following distinctions on the definition, in help and from
resolved run metadata, even if the researcher renamed the feature.

- Native SMA · bounded · last 20 expected sessions · ready from 20.
- Verified adapter · TTR 0.24.4 SMA · provider series · period 20 ·
  ready from 20 · earlier prices since the last restart may matter.
- Custom · history declared by the author or defaulted · show which.

Keep existing IDs for retained calls. Show input, carry and restart
behaviour (R/indicator.R:251-276). Inspection must never invoke the
provider or strategy to explain a stored choice. Built-ins remain usable
without TTR.

## 2. What changes a trade?

The [sealed examples](../../../dev/spikes/indicator_numerics/probe_findings.md)
and [Spike 1](../../../dev/spikes/external_indicator_behaviour/README.md)
show two different problems. TTR SMA can fall below a constant 100.10
even on an isolated window. Changing earlier prices can change a strict
decision with identical recent prices. Both outcomes would be admissible
for the disclosed TTR series if the direct provider agrees. Native SMA
must preserve constants and give the same answer on the same window.

For native SMA use `mean(window$close)` on this runtime and preserve
constants exactly (R/indicator-builtins.R:14-34). A decimal tie can
already be gone in the [stored doubles](../contracts.md#contract-snapshot-bar-validation).
Of [115 selected cent ties](../../../dev/spikes/external_indicator_rolling/review.md),
14 were exact in storage, 100 rounded to equality and one traded.
Compare with the runtime scalar and its decision. Avoid a portable fill
pin for that marginal example. Keep the integer and constant controls.
Never round signals, add an epsilon, clip or change the strategy predicate.

**Different pasts may produce different provider values. Appending the
future must never change the past.** For the same effective history,
resolved definition, provider version and runtime, require identical
values, missingness, decisions and economics throughout the supported
paths. Changing the data start can change that history. Moving only the
[scoring start](../contracts.md#contract-execution-window-start) must
preserve the same feature prefix where the data and knowledge agree.

## 3. Period, readiness and history

Use the [two existing history classes](../contracts.md#contract-context-strict-features).
“Provider series” explains the input to a vectorized provider call.
It uses `history_dependent` and makes no claim that numerical residue
is economically meaningful state. Add no execution mode or width field.

- **Bounded** still means exactly the last `requires_bars` expected
  sessions on the instrument mask. With output carry off and readiness
  fixed, changing or removing older observations cannot change the
  calculated value or validity on this runtime. Compare with the isolated
  window. Keep this stronger promise wherever retained, including adapters.
- **Provider series** uses the entire eligible segment through the pulse.
  Its period describes the algorithm. `requires_bars` is the minimum
  input requirement. `stable_after` marks the first eligible position
  after each start or restart. Neither promises convergence, a valid
  result or independence from earlier rows. A 20-period series at row
  200 is checked against the provider through row 200.
- **A change of class can remove a signal.** On the declared-session
  clock, 19 good sessions, a nonterminal lifetime-inactive interval and
  one good session can complete a bounded 20-session window. The series
  restarts and has one row. Both restart after a terminal interval.
  Unavailable required inputs break the segment. Never delete missing
  rows to bridge a gap (R/history-features.R:283-318).

Keep field admission, family-specific input carry, volume never carried,
point-in-time masks, no inactive prints and separate output carry.
Warmup and re-warmup stay missing. Post-warmup `NA_real_` remains ready
but invalid with reason `calculation_non_finite`. It cannot itself trigger
output carry. Unexpected post-warmup NaN and infinities still refuse.
Keep the bar-native clock's own input rules. Compare equivalent histories
across paths and exercise both clocks separately.

## 4. Proposed TTR support in v0.3.0

Resolve support by function, input, variant, output and effective arguments
in the existing catalogue (R/indicator-ttr.R:366-405,1049-1097).
For new integrations prefer provider series. Retain existing bounded
commitments unless explicitly changed below. Making every TTR row a
series would also change gap behaviour for users of unaffected forms.

The [Stage 4 probe](../../../dev/spikes/external_indicator_contract/probe_findings.md)
changed or removed 41 old bars. **12 of 32 bounded output cases moved**
on one 900-bar history, including all four Bollinger outputs. ATR needed
a different fixture. This is a counterexample search on Windows R 4.6.1
and TTR 0.24.4. A pass cannot prove independence across inputs or versions.

| Form | Proposed disposition and cost |
| --- | --- |
| SMA and non-cumulative runMean | Keep both literal TTR calls as provider series. Withdraw exact window and constant promises for them. Direct strict-window users to native SMA. |
| MACD with SMA smoothing | Move all three outputs to provider series. Preserve TTR smoothing, period order, percent setting and documented histogram derivation. Accept provider residuals at zero. Keep default recursive history. |
| Bollinger `dn`, `mavg`, `up` | Move all three default outputs to provider series. Keep EMA variants as series. Preserve each output's own carry family. |
| RSI | Preserve default Wilder history and the current bounded SMA claim subject to the same exact checks as other bounded rows. Disclose that a flat start can abort preparation on NaN. Withdraw the proposed special invalid-cell conversion. |
| ATR | Withhold only SMA-smoothed `atr`. A [flat case](../../../dev/spikes/indicator_numerics/probe.csv) produced a negative range average. Keep default recursive ATR and the bounded true-range siblings of both variants. |
| MFI and CMF | Withhold both. Zero directional flow yielded 0 or 85.71 instead of TTR's 50. A [custom series](../../../dev/spikes/external_indicator_execution/evidence/TTR-sealed.csv) reached 168.42. All-zero volume yielded CMF of either sign. No neutral replacement. |
| CCI and Bollinger `pctB` | Withhold both registered variants of each. Zero deviation produced finite CCI and zero width produced extreme percent B. EMA-centred CCI can legitimately differ after movement. Withholding that variant is conservative pending evidence. |
| Remaining rows | Preserve current declarations. In particular WMA, ROC, momentum, aroon, Donchian and rolling dispersion retain exact boundedness. Keep EMA history. A new counterexample blocks that claim pending explicit disposition. |

For MACD use `max(nFast, nSlow) + nSig - 1` for shared readiness across
outputs and smoothings. Today's slow-only rule gives 20 instead of 34
for (26, 12, 9) (R/indicator-ttr.R:739-741,1069-1072). Check reversed,
equal and ordinary periods, short segments and both percent settings
against the resolved call. An input inside those 34 bars was never
evidence of leakage beyond them.

**Withhold** means refuse the affected request through the adapter before
execution, naming the variant, output, reason and available alternatives.
Apply this at concrete resolution, including sweep overrides, aliases and
width overrides. Refuse any bundle containing a withheld row.
Explain how to request only supported siblings through
`ledgr_ind_ttr_outputs()`. Never drop a column or silently switch to custom.
Apply the restriction until reviewed provider evidence justifies lifting it.
Disclose tested versions and record the actual version. Issue reports to
upstream remain a separate maintainer choice.

Withhold forms with a demonstrated finite result outside their domain
or a spurious signal at a singularity. Review uncertain variants separately.
A last-bit trade at a valid value is a real research risk. Disclose it
when explaining provider fidelity. An invalid
non-finite result already stops preparation. Withholding loses workflows,
including ordinary inputs that work today. It avoids per-indicator domain
detectors and local numerical repairs. These are proposed withdrawals of
accepted work, never permission to discard a failing witness.

## 5. What verification costs

**Ordinary preparation.** Keep one feature path and one fold. Resolve
declarations and support before use. Calculate vectorized segments and
share compatible raw calls within a preparation. Respect input fields,
carry, history, algorithm, version and segment boundaries even among
siblings (R/indicator-ttr.R:1134-1176). Preserve existing validation and
[sampled causality checks](../contracts.md#contract-context-feature-path)
(R/history-features.R:621-686). Add no standing scalar comparison, second
calculator, per-window R fallback or indicator-specific scan to a run.

**Development and CI.** Extend the
[existing adapter cases](../../../tests/testthat/test-context-ttr-adapter.R)
(lines 27-51,145). Adding a row normally adds call data and expected
mapping to shared checks. Keep a small number of named counterexamples
where they change support or a decision. A new handwritten numerical
reference for every provider function would recreate the work of an
indicator library.

1. Compare each supported variant and output with a direct provider
   call on independently selected, policy-correct inputs. Check exact
   values after documented warmup, alignment and normalization, including
   derived outputs, singles, bundles, cache hits and fresh preparation.
   A wrong column or wrong history must fail even if all ledgr paths agree.
2. Repeat a call. Append future data and compare the entire common
   prefix on small fixtures. Independently vary older inputs for every
   bounded row. For series compare a restart with a fresh segment. Check
   short histories, carry eligibility, unavailable volume, inactive and
   terminal intervals, first readiness and recovery.
3. Exercise the sealed threshold cases through run, sweep, precompute,
   promotion and inspection after reopening where applicable. Compare
   values, evidence, targets and fills. Check restricted requests fail
   before any strategy call. Preserve old observations and justify each
   changed expectation with the accepted rule and a failing control.

[Spike 2's direct calculation timings](../../../dev/spikes/external_indicator_execution/measurements/README.md)
on 252 bars went from 0.34 to 48.82 ms for TTR SMA and 1.83 to
165.87 ms for MFI when calling per window. They include harness costs.
[Spike 3](../../../dev/spikes/external_indicator_rolling/README.md) showed
that substituting a mean inside ATR and MACD can work. It changes the
calculation and leaves other families unresolved. Neither candidate
consistently won on speed. Reject both fallbacks. Four more scalar samples
per definition would still miss failures and repeat provider work.

Measure matched preparation, reuse, end-to-end workflows and peak memory
against the unchanged package on both clocks. Include shared outputs,
many candidates and fragmented histories. Separate changes in segment
counts and useful work from overhead. Withdrawing work earns no speed
credit. Investigate regressions under existing cut rules. No speed claim
or new benchmark gate follows from these probes.

## 6. Identity, custom work and hard stops

In a [disposable helper substitution](../../../dev/spikes/external_indicator_contract/identity.csv)
the engine hash changed but the indicator and config hashes did not.
The completed ID correctly returned its two fills. A fresh ID produced
zero. An engine hash alone cannot tell a researcher which rule ran
(R/run-registration.R:76-84, R/backtest-runner.R:384-388).

Bind the calculation and history rule revision in affected resolved
`params` alongside provider, version, input, arguments and selected
output. Reuse the existing fingerprints and config, including on the
bar-native clock which omits session declarations (R/indicator.R:284-310,
R/backtest-config.R:244-269). Apply the same principle to changed native
arithmetic. Bind effective readiness and derivations. Keep prose out of
identity. Re-resolve sweep parameters and verify the installed provider
matches before calculation. Test stale definitions separately from
engine-only precompute invalidation before strategy entry
(R/precompute-features.R:211-220). Preserve completed-run idempotence
and stored evidence. No new ledger, migration or compatibility mode.

For an unregistered compatible variant, disclose custom status. For
deliberate use of a withheld **causal** calculation, teach an explicit
`ledgr_indicator()` with the provider version and settings in params.
A window-only `fn` receives its declared window. Use a history-dependent
`series_fn` for a literal segment call. Preserve exact sampled prefix
checks. A custom bounded pair's optional tolerance applies only to its
sampled scalar comparison. It cannot change a feature, excuse reliance
on older rows or guarantee causality. No label, alias or passing sample
can turn custom code into a verified adapter.

Known future-dependent calls cannot qualify even as a numerical opt-in.
[Stage 4](../../../dev/spikes/external_indicator_contract/sealed.csv)
saw default DPO, SAR and ZigZag with explicit arguments refuse before
strategy entry on two histories each. Omitting optional arguments hit
an unrelated constructor error (R/indicator-ttr.R:223-224). Carry the
diagnostic to cut review. Preserve the
[planned v0.3.1 exclusions](rfc_feature_engine_stages_v0_2_3_synthesis.md#indicator-screen),
including aliases and fallback. Any supported lookahead bypass blocks
release immediately. Preflight cannot prove arbitrary R safe.

## 7. What acceptance would replace

| Authority | Proposed change |
| --- | --- |
| [Indicator identity](../contracts.md#contract-context-indicator-computation), [strict features](../contracts.md#contract-context-strict-features), [TTR adapter](../contracts.md#contract-context-ttr-adapter) and [teaching](../contracts.md#contract-documentation-indicators) | Distinguish readiness from dependency, verify the integration against its declared history, record changed rules and document restrictions. Preserve exact boundedness, provider mapping, causal admission and all unrelated refusals. |
| [Revision 45](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-45) and [four domain repairs](rfc_feature_engine_stages_v0_2_3_synthesis.md#ttr-degenerate-windows) | Replace special invalid cells with the RSI refusal behaviour and the CCI, percent B and CMF restrictions in Section 4. |
| [Revision 46](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-46), [numerical amendment](rfc_feature_engine_stages_v0_2_3_synthesis.md#indicator-numerics) and [roadmap](../ledgr_roadmap.md#indicator-numerics) | Retain native RSI, EMA, SMA and returns work. Replace the MFI repair, SMA ATR zero guarantee and named provider window guarantees with Section 4. Correct MACD readiness. Preserve evidence and measurement. |
| [C10](rfc_feature_engine_stages_v0_2_3_synthesis.md#c10-indicators), [coverage](../ledgr_roadmap.md#indicator-coverage) and [v0.3.1 verification](rfc_feature_engine_stages_v0_2_3_synthesis.md#indicator-certification) | Keep optional backends in core and arithmetic upstream. Recount supported forms and functions. Use shared integration properties for adapters, mathematical oracles for native work. Scope later debug comparisons to the promised reference. Keep broader coverage, consolidation and talib in v0.3.1. |

After synthesis reconcile [Cut 53](../ledgr_v0_2_3_spec_packet/tickets.yml)
before acceptance. Preserve WS91's evidence prerequisites and WS92's
native obligations. Rewrite WS93's LDG-3388 through LDG-3390 around the
accepted support table, history, identity, teaching and integrated proof.
Keep the [original failures](../../../dev/spikes/indicator_numerics/probe_findings.md)
and unaffected tests. No blanket repin or tolerance. Only tickets sequence
work. No new dependency, public registry or general framework in this cut.

## 8. Stage 6 · Product choices

1. **Keep literal TTR series for the named rolling forms? Recommend yes.**
   Accept different strict trades and restart behaviour as disclosed in
   Sections 2–4. The alternative keeps the existing bounded obligations
   and withholds any form that cannot meet them. Never silently substitute
   ledgr arithmetic under the TTR name.
2. **Trade coverage for a smaller support obligation? Recommend yes.**
   Adopt the Section 4 restrictions and retain generic refusal for RSI
   instead of shipping the pending special repairs. This also breaks
   some all-output requests. A no keeps those repairs due and requires
   explicit scope for their implementation and ongoing verification.

These decisions belong to the maintainer. A different author should
synthesize the result, including any rejected withdrawals. Neither this
seed nor a green probe changes shipped behaviour.
