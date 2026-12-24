# Which indicator did I trade? Response review

Role: RFC stage 4, Codex as seed author, v0.3.0, 2026-12-22.
Status: the maintainer accepted the [Stage 3 framing](rfc_external_indicator_contract_v0_2_3_response.md)
and stressed speed and the cost of maintaining indicator-specific checks.
Authority: design input for seed v2. [Cut 53](../ledgr_v0_2_3_spec_packet/tickets.yml)
remains a draft. The [seed](rfc_external_indicator_contract_v0_2_3_seed.md)
and response stay as reviewed. Findings below use Stage 3 numbering.

**Revise. Keep certification work out of ordinary execution.** A researcher
should pay for preparing the requested features and their existing safety
checks. Running a second calculator to find out whether the first was
trustworthy is a poor default. Writing an independent implementation for
each provider indicator would defeat the reason for using a provider.

## 1. What one shared check can tell us

The [Stage 4 probe](../../../dev/spikes/external_indicator_contract/probe_findings.md)
reused the package's existing TTR cases. Change or remove observations
older than the declared window, keep the full recent inputs fixed, and
compare the outputs. One comparison exposed 12 affected cases among
32 bounded outputs on one history. No indicator formula was needed.
All four Bollinger outputs moved. This invalidates a repair focused
solely on percent B. These are value changes, not 12 trade reversals.

That comparison is cheap to maintain because the input cases already
exist (tests/testthat/test-context-ttr-adapter.R:27-51,145). Run it in
package tests. Exercise prefix extension separately for causality and
respect declared warmup, validity, carry and restarts. A constant wrong
answer can pass all these checks. Keep the existing provider comparisons
and a small set of demonstrated regressions where a rule matters to a
decision. Test a shared primitive once against its reference. Adding an
adapter should usually mean supplying data to the same checks. If it
needs bespoke numerical code and a shadow reference, reconsider support.
Do not weaken the existing [certification requirements](rfc_feature_engine_stages_v0_2_3_synthesis.md#indicator-certification).

## 2. Response findings

**F1 — agree with the distinction.** Exact same-runtime boundedness
already binds ([strict features](../contracts.md#contract-context-strict-features)).
The response cites Spike 2's custom definitions for a catalogue claim.
Use the [original sealed cases](../../../dev/spikes/indicator_numerics/probe_findings.md)
and the actual catalogue series above. Direct agreement with TTR can
preserve an error. The [numerical amendment](rfc_feature_engine_stages_v0_2_3_synthesis.md#indicator-numerics)
already requires specific mathematical corrections. Any general priority
rule beyond those cases remains a choice.

**F2 — reject new standing production comparisons.** Four additional
scalar calls per resolved definition can repeat slicing, provider dispatch
and work shared by a bundle. Four samples also miss failures. No measured
increment or assurance gain justifies changing production defaults. Keep
the current causal and custom probes, input validation, domain handling
and contracted refusals (R/history-features.R:621-686). Do not remove
checks on the assumption they are slow. Preserve the [later debug and
measurement decision](rfc_feature_engine_stages_v0_2_3_synthesis.md#indicator-certification)
at lines 723-728. No new framework for this cut.

**F3 — accept the coverage gap, narrow the burden.** Review the existing
bounded cases as a group. Require a disposition for each demonstrated
failure, including sibling outputs. Do not prescribe a separate numerical
test suite for each row. WMA, runSD, runVar and runMAD showed no difference
here. This is limited evidence. Even ATR passed on this history despite
the [earlier discriminating input](../../../dev/spikes/external_indicator_rolling/review.md).
Do not revive the dismissed Spike 3 blocker.

**F4 — reject a blanket window-by-window fallback.** The response says
MFI, CCI and BBands were unmeasured. [Spike 2's calculation clock](../../../dev/spikes/external_indicator_execution/measurements/README.md)
measured all three. TTR MFI rose from 1.83 to 165.87 ms and CCI from
1.35 to 145.35 ms on 252 rows. These include the harness and cannot
price a production workflow. The response's extrapolation is no gate.
The [amendment](rfc_feature_engine_stages_v0_2_3_synthesis.md#ttr-degenerate-windows)
also excludes new per-bar R callbacks. An existing scalar escape hatch
does not authorize making it the package default.

Prefer a provider series that satisfies the declared contract. Next,
use a supported provider argument to supply a verified shared operation.
Check the full composition, since changing the mean alone says little
about dispersion. If the provider cannot meet the contract without
rebuilding it, return the affected certification to the maintainer.
Offer deliberate custom use for compatible, causal calculations. Never
silently downgrade, withdraw a promised repair or relabel residuals as
recursive state. The accepted MFI, CMF and related repairs remain due
unless explicitly amended.

**F5 — prefer one certified plain mean, decision required.** Where
ledgr performs the whole calculation, native `ledgr_ind_sma(n)` is
the clearest answer. Where TTR still computes ATR or composes MACD,
retain the adapter name and disclose substituted smoothing. Removing
certified TTR SMA and non-cumulative runMean changes published examples,
identities, the roadmap inventory and the pending repair. It also needs
a clear refusal directing existing calls to the native mean and an
explicit route to literal TTR. Today a contradictory history declaration
refuses (R/indicator-ttr.R:252-275). Claude's proposed override is new
behaviour. Compare withdrawal with the seed's disclosed shared mean
before deciding. No aliases or silent redirection.

**F6 — accept the scalar reference and measurement gap.** Use R
`mean(window)` on this runtime as the ordinary scalar reference. Preserve
constant inputs explicitly. Do not infer universal exactness from an
assumed correction pass (R/features-engine.R:272-285). The two Spike 3
reducers and the shipped strict SMA are different. Measure the candidate
against unchanged preparation and matched research workflows before
making any speed claim. Compare peak memory separately. No dependency
or timing campaign is justified by the current samples alone.

**F7 — accept, now reproduced.** Changing only the raw helper in a
disposable process changed the feature engine hash. The same definition
and config hashes produced two fills originally and zero on a fresh ID.
The completed ID correctly returned its original two fills without
executing the strategy ([evidence](../../../dev/spikes/external_indicator_contract/identity.csv),
R/run-registration.R:76-84, R/backtest-runner.R:384-388).
The risk is confusing two calculations under one identity.

Propose a stable calculation rule and revision in the affected resolved
definition, using existing params and fingerprint paths
(R/backtest-config.R:244-269, R/indicator.R:284-310). Preserve provider
version and algorithm arguments. Keep compatible sibling calls shareable
and incompatible arithmetic separate (R/indicator-ttr.R:1134-1176).
Retain engine invalidation for prepared objects. Verify identity at
definition resolution and reuse. No new per-pulse calculation or ledger.

**F8 — agree.** The cent tie is useful teaching evidence. Test the
strategy against the running platform's scalar decision, with exact
agreement across execution paths. Preserve the known integer and
constant identities. Avoid a portable fill pin at the 0.55-step margin,
price rounding or an implicit trading tolerance.

**F9 — agree on disclosure, reject a weaker meaning of bounded.**
Show whether a definition is certified or custom and who calculates
it from resolved metadata. A print or stored-run read must not execute
the provider or rerun certification. A custom tolerance governs sampled
agreement only. It cannot grant permission to depend on old data.
Teach a window function for literal bounded calculation and an explicitly
history-dependent series for a causal provider sequence. Explain that
user declarations remain the author's responsibility and that sampling
cannot prove them ([feature path](../contracts.md#contract-context-feature-path)).

**F10 — tested, no bypass observed.** With explicit defaults, DPO,
SAR and ZigZag each refused on two sealed histories before any strategy
call. WMA reached all pulses. Without optional arguments the three calls
failed earlier at `sort(names(args))` (R/indicator-ttr.R:223-224).
That unrelated constructor error offers no protection. Carry the diagnostic
to cut review. Keep [adapter exclusions](rfc_feature_engine_stages_v0_2_3_synthesis.md#indicator-screen)
in their existing scope. Never certify these defaults on this evidence.
Any supported lookahead bypass still blocks release.

## 3. What the next seed must resolve

1. Decide whether to retire duplicate certified TTR mean names or keep
   the explicitly labelled route. State what replaces each user workflow.
2. Bound package ownership of corrections. Require evidence for each
   affected family before choosing substitution, restricted certification
   or withdrawal. Neither the moving-average study nor a provider name
   resolves money flow or dispersion. Escalate conflicts with accepted
   release scope before changing tickets.
3. Put the calculation rule in identity. Reuse shared offline checks
   and existing production safeguards. Keep the proposed v0.3.1 debug
   expansion, wider catalogue and talib work separate.

No additional runtime comparison or new indicator implementation is
authorized by this review. A further experiment is warranted only if
a concrete unresolved choice depends on it.
