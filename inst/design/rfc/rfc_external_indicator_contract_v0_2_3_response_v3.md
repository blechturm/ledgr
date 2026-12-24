# External indicator contract · Focused Type 2 response on WMA(1)

**REVISE.** Keep the registered one-period TTR WMA as a provider series.
Keep WMA periods of two or more bounded subject to the existing evidence
requirements. This recommendation needs a maintainer decision under
[D3](rfc_external_indicator_contract_v0_2_3_maintainer_decisions_v2.md).
No other row changes on this evidence.

Codex, coordinating session, 2026-12-22. Provisional, with framing drafted
by Codex for the maintainer. The maintainer accepted the
[revision 2 verification](rfc_external_indicator_contract_v0_2_3_final_review_v2.md)
framing. This response asks which promise ledgr can keep for a researcher
who includes period one in a WMA sweep. [D1–D2](rfc_external_indicator_contract_v0_2_3_maintainer_decisions.md),
D3–D4 and [P1–P3](rfc_external_indicator_contract_v0_2_3_maintainer_decisions_v3.md)
stand. The [synthesis](rfc_external_indicator_contract_v0_2_3_synthesis_v2.md)
remains a draft.

## 1. The first observation matters

A researcher can reasonably include one as the unsmoothed endpoint of a
grid. TTR 0.24.4 returns `NA` on the first observation of each call, then
the close on the ordinary prices tested. The Stage 8 sealed pair showed
two fills versus none on identical decision-day input. Both histories
agreed with their own TTR series. This is causal. It breaks the one-bar
guarantee because validity depends on whether the series has started
earlier ([strict features](../contracts.md#contract-context-strict-features),
lines 3151–3155). It does not show dependence on an earlier price level.

The choice matters at restarts too. In a declared-session run, the current
bounded form can skip a nonterminal lifetime-inactive interval. A provider
series restarts there (`R/history-features.R:291–323`). With TTR 0.24.4
the first close after that restart can therefore lose its signal. A user
who needs the close on the first bar should use the close directly.
Do not silently substitute it for the TTR call.

## 2. Compare the options

| Option | Consequence for the researcher |
| --- | --- |
| Keep WMA(1) as a provider series | A grid can still include one. The first cell can be ready and invalid after each start. Ordinary periods retain their window guarantee. |
| Refuse WMA(1) | A previously accepted candidate now fails resolution. Removing it changes the research grid. The call is causal and can be represented faithfully, so withdrawal buys little. |
| Increase `stable_after` alone | The isolated one-bar call still returns `NA` on the second date. Delaying readiness leaves the scalar and series in disagreement. |
| Declare a two-bar window | Matches this fixture but changes input, readiness, carry evidence and both clocks' identity. It would suppress a valid first result if a future TTR fixes the initial cell. |
| Move all WMA periods | Simpler catalogue, but changes restart behaviour and declared-session identity for ordinary users without supporting evidence. |
| Repair the first cell or compare on every window | Changes the provider result or adds recurring work contrary to D1–D2. |

## 3. Smallest handoff if accepted

- Select the registered variant once at concrete resolution. Keep `n = 1`
  and `n = 1L` together. Keep the ID, required close, eligible carry,
  `requires_bars = 1` and default `stable_after = 1`. Preserve generic
  post-warmup validity and explicit declaration checks
  (`contracts.md:3119–3123`, `R/indicator-ttr.R:230–265`). No version
  switch, persistent warning or special arithmetic. A later provider fix
  can improve the first result without an adapter change.
- The current variant matcher strips required arguments, including `n`,
  before selecting the default (`R/indicator-ttr.R:346,366–409,1073`).
  Make the distinction in the catalogue lookup for registered WMA only.
  Retain the custom boundary for unregistered arguments and width
  overrides (`contracts.md:3094–3100`). Use the same rule for direct
  calls, resolved parameters, aliases and certification. No per-bar work.
- Of the original 32 bounded rows, 14 move entirely, 17 stay entirely
  bounded and one splits. With a separate catalogue variant that gives
  18 bounded and 27 provider-series rows across 18 functions. Correct
  synthesis Sections 1, 4, 6, 8, 10 and the cut handoff. A provider series
  uses the eligible segment. Individual results need not depend on every
  earlier price.
- Keep the Stage 8 pair as dated evidence. Compare each segment with
  direct TTR including validity at the first two positions, after a real
  restart and across a nonterminal inactive interval. Include the minimum
  admitted period alongside a normal period in the shared offline checks
  where applicable. A new counterexample still requires disposition.
  Verify both clocks, class-only identity effects and stored classification
  under D4 (`contracts.md:3132–3139`). Resume the unfinished Stage 8
  checks, including its separate wording qualifications.

## Evidence and limits

Windows R 4.6.1, installed ledgr 0.3.0 at `24299fa7`, TTR 0.24.4,
`LEDGR_INTERNAL_DEBUG=1` before loading, `Rscript --vanilla` with the
Stage 8 library. Direct and parameterized definitions gave identical IDs
and computed fingerprints within each tested period (1, 2, 10). At one,
the ordinary and delayed one-bar calls both gave `NA` versus 102 on the
series. Overriding the width to two gave 102 in both calls and moved the
definition outside the catalogue. Explicitly declaring the registered
form history-dependent today raised `ledgr_indicator_history_contradiction`.

```r
library(ledgr)
b <- data.frame(close = as.numeric(101:110))
p <- ledgr_ind_ttr("WMA", "close", n = ledgr_param("period"))
fp <- ledgr:::ledgr_indicator_fingerprint
for (n in c(1L, 2L, 10L)) {
  d <- ledgr_ind_ttr("WMA", "close", n = n)
  z <- ledgr:::ledgr_resolve_feature_declaration(p, list(period = n))
  stopifnot(identical(d$id, z$id), identical(fp(d), fp(z)))
}
for (a in list(list(), list(stable_after = 2L), list(requires_bars = 2L))) {
  d <- do.call(ledgr_ind_ttr, c(list("WMA", "close", n = 1), a))
  print(c(d$history_source, d$fn(b[seq.int(3 - d$requires_bars, 2), , drop = FALSE]),
          d$series_fn(b)[2]))
}
print(TTR::WMA(b$close, 1))
print(c(TTR::WMA(b$close[1:4], 1), TTR::WMA(b$close[5:10], 1)))
```

Splitting the provider call changed the fifth observation from 105 to
`NA`. That is a direct provider control. The declared-session consequence
follows from code inspection. The independent reviewer ran the sealed
pair. I did not run a sweep, a modified catalogue, or a full suite.
