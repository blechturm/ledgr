# External indicator contract · Stage 8 verification of revision 2

**NEEDS_TYPE_2. Hold acceptance.** Independent Type 1 review by a fresh
Codex agent, 2026-12-22. Codex drafted the brief for the maintainer.
The review remains provisional pending acceptance of the framing.
D1–D4 and [Section 13 P1–P3](rfc_external_indicator_contract_v0_2_3_maintainer_decisions_v3.md)
were treated as accepted. The synthesis remains a draft.

Reviewed `release/v0.3.0` at `24299fa7de9eb828d05b79db9b6ed278dcc67aed`
with the uncommitted cycle files, spike evidence and draft Cut 53.
Unqualified lines refer to [synthesis revision 2](rfc_external_indicator_contract_v0_2_3_synthesis_v2.md),
SHA-256 `186fd971459ae070fd1feb9312017319a8c073bc99012b34d1dafb095cbe1ef5`.

## 1. WMA(1) fails the retained bounded guarantee

**Blocking.** Lines 147, 150–155, 167–170, 189–193 and 440. A researcher
starting a history one day earlier gets a valid signal and two fills where
the identical current bar alone gives a missing signal and no fills.

`ledgr_ind_ttr("WMA", "close", n = 1)` is an accepted catalogue definition
with `requires_bars = stable_after = 1`
(`R/indicator-ttr.R:346,726,746–750,1073`). The existing shared case uses
10 (`tests/testthat/test-context-ttr-adapter.R:30`). The
[bounded contract](../contracts.md#contract-context-strict-features) and
[D1](rfc_external_indicator_contract_v0_2_3_maintainer_decisions.md)
require independence of both value and validity from older rows
(`contracts.md:3151–3155`, `maintainer_decisions.md:25–27`).

### Independent reproduction

Windows 11 x64, R 4.6.1, installed ledgr 0.3.0 with the matching commit
marker under `.tmp/indicator53-24299/lib-base`, `LEDGR_INTERNAL_DEBUG=1`
before loading, TTR 0.24.4. Run with `Rscript --vanilla` in a fresh
process. The direct calculation is sufficient to see the issue.

```r
x <- 101:110
TTR::WMA(x, n = 1)[2]       # 102
TTR::WMA(x[-1], n = 1)[1]   # NA
TTR::WMA(x[2], n = 1)[1]    # NA
```

The installed `TTR::WMA` body assigns `ma[1:(n - 1)] <- NA`. At `n = 1`,
`1:0` still selects the first element. The package computes the whole
segment (`R/history-features.R:314–322`, `R/indicator-ttr.R:1152–1176`).
Post-warmup `NA` is ready but invalid (`contracts.md:3119–3123`). The
sampled scalar comparison excludes catalogue definitions
(`R/history-features.R:651–656`).

I separately sealed daily `AAA` histories starting 2020-01-01 UTC and with
that first row dropped. Open and close were `101:110`, high and low one
unit above and below, volume 1,000, split-adjusted, no input or output
carry, opening cash 10,000 and zero costs. The strategy returned
`ctx$flat()` except for a one-share target on January 2 when
`isTRUE(ctx$ttr_wma_1[["AAA"]] > 101)`.

| History | January 2 pulse | Fills |
| --- | ---: | ---: |
| January 1–10 | 102 | 2, buy January 3 and sell January 4 |
| January 2–10 | NA | 0 |

The isolated indicator `fn` returned `NA` on January 2. Both runs agreed
with their direct provider series. The failure concerns the retained
dependency claim, independent of any judgement about provider arithmetic.

**Required disposition.** Retain this control and bring the affected WMA
form to the maintainer under [D3](rfc_external_indicator_contract_v0_2_3_maintainer_decisions_v2.md#d3-f1--treat-sma-smoothed-ttr-rsi-as-a-provider-series),
lines 31–35. Correct the support table, rejection reason and cut handoff
to reflect the disposition. The witness concerns `n = 1` only. It grants
no authority to change the whole family.

## Earlier findings and limits

The revision explicitly addresses the original RSI witness, MACD acceptance
contradiction, stale-version check, preparation-derived run record and
authority scope (lines 65–69, 171–175, 225–242, 288–342, 454–496 and
518–540). I checked the catalogue, raw provider and preparation paths
against those texts. The installed TTR namespace exposes only `DPO`, `SAR`
and `ZigZag` as identical exports of those functions. Two details merit
attention when verification resumes.

- The version statement at lines 225–229 applies at **concrete resolution**.
  Parameterized constructors return unresolved declarations without a
  version (`R/indicator-ttr.R:162–178,503–534`,
  `R/feature-parameters.R:239–254,275–277`). Also, declared-session
  experiment validation can call certification before registration
  (`R/experiment.R:368–372`, `R/availability-policy.R:274–280`).
  Distinguish that admission stage from a durable preparation failure
  when verifying P2.
- Line 200 omits a qualification. For a history-dependent row,
  `used_before_window` requires a valid or output-carried cell in addition
  to a later window start (`R/history-frame.R:1256,1262–1271`).
  Lines 266–267 and 444 should retain the existing ledgr histogram
  derivation (`R/indicator-ttr.R:995–997`) when explaining why P3 adds no
  TTR token.

The [Type 1 stop rule](../rfc_cycle.md#review-modes-workstreams-and-routes)
applies to the new counterexample. I stopped before completing the
remaining authority, workflow and execution checks. The other findings
remain unverified in full. No implementation, repository edits, upstream
submission or package suite run by the reviewer.

## Follow-up check by the coordinating agent

On the same installed build and TTR version, I compared the first complete
window with and without one earlier close and against the isolated window.
The `n = 1` result reproduced. Periods 2–5 agreed on this fixture. This
control establishes no general guarantee for other periods.

```r
x <- 101:110
for (n in 1:5) {
  d <- ledgr::ledgr_ind_ttr("WMA", "close", n = n)
  print(c(n = n, width = d$requires_bars, stable = d$stable_after,
          class = d$history_class, with_older = TTR::WMA(x, n = n)[n + 1],
          no_older = TTR::WMA(x[-1], n = n)[n],
          single = tail(TTR::WMA(x[seq.int(2, n + 1)], n = n), 1)))
}
```
