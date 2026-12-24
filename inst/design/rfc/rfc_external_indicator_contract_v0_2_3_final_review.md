# External indicator contract · Stage 8 final review

**NEEDS_TYPE_2. Hold acceptance.** Independent Type 1 verification by a
fresh Codex agent, 2026-12-22. Provisional pending maintainer review of
the [framing](../rfc_cycle.md#briefs) and findings. The coordinating
agent condensed the independent report and added separate execution
evidence below. This record changes no design, ticket or shipped rule.

The Codex-drafted brief asked whether the synthesis faithfully translates
the decisions and evidence into actionable requirements, whether the
inputs are right, and which claims fail for supported research workflows.
It asked the reviewer to distinguish the four proposals in Section 13
from the [Stage 6 decisions](rfc_external_indicator_contract_v0_2_3_maintainer_decisions.md).

Reviewed `release/v0.3.0` at `24299fa7` with uncommitted cycle files,
probes and draft [Cut 53](../ledgr_v0_2_3_spec_packet/tickets.yml).
Unqualified lines refer to the [Stage 7 synthesis](rfc_external_indicator_contract_v0_2_3_synthesis.md),
SHA-256 `32feabc4f15abdcbff076744c21fea85345a7ce110278e36a3ed9f2a3eba9390`.

The synthesis follows D1 and D2 on literal provider arithmetic, retained
coverage, generic validation, native corrections and withdrawal of local
TTR repairs. A retained bounded row changes actual fills when only an
older price changes. Section 13 leaves authority to reclassify it
unconfirmed. Stop for focused disposition.

## Independent findings

### F1. SMA-smoothed TTR RSI fails the bounded promise

**Blocking.** Lines 130–134, 149–153 and 405–407.
`R/indicator-ttr.R:1057` declares a width of `n + 1`.
The [strict feature rule](../contracts.md#contract-context-strict-features)
requires independence from earlier prices. The clean result on one
[Stage 4 history](../../../dev/spikes/external_indicator_contract/bounded.csv)
(line 26) does not survive this second input.

```r
a <- c(56.45, 51.82, 71, 78.31, 65.61, 51.58, 66.58, 53.87,
       50.2, 56.27, 67.63, 79.25, 51.57, 54.98, 72.7, 51.82,
       52, 53, 54, 55)
b <- replace(a, 1, 51.82)
stopifnot(identical(a[2:16], b[2:16]))
```

The reviewer ran `ledgr_ind_ttr("RSI", "close", n = 14, maType = "SMA")`
on two separately sealed daily histories from 2020-01-01. OHLC equal
the vector, volume 1,000, split-adjusted, no input or output carry,
opening cash 10,000, zero costs. Target one share only at bar 16 if
RSI exceeds 50, otherwise flat. Both scalar windows gave
`50.000000000000007`.

| Input | Direct series and pulse at bar 16 | Fills |
| --- | ---: | ---: |
| a | 49.999999999999993 | 0 |
| b | 50.000000000000007 | 2 |

The sampled prefix check tests future leakage, leaving older-data
dependence undetected (`R/history-features.R:634–655`). D1 requires
exactness for retained bounded rows. D2 preserves ordinary provider and
validation behaviour. Dispose of this row explicitly, including the
restart and identity consequences, and update the counts and handoff.
Authority over future failures remains a separate choice.

### F2. The MACD handoff retains a contradictory acceptance test

Lines 167–170, 247–251, 315 and 349–351 keep LDG-3389's first acceptance
item. `tickets.yml:25459–25464` requires equality outside the corrected
width and a fixed fill pair. A 34-bar readiness boundary does not limit
the provider series to 34 bars. All three SMA MACD rows contradict
that test (`bounded.csv:31–33`). Keep reversed periods, readiness,
parameter and bundle checks. Compare each history's values and decisions
with its own causal provider result. Keep the historical fill pair as an
observation. Distinguish class-only bar-native invariance from a reversed
period width change at lines 202–210.

### F3. The installed-version check disappeared

[Seed v2](rfc_external_indicator_contract_v0_2_3_seed_v2.md) lines 225–235
require checking the actual provider before calculation. Lines 193–207
and 218–225 cover recorded identity and engine invalidation only.
Construction records TTR's version (`R/indicator-ttr.R:243–249`).
A rebuilt candidate can fail to match and fall through to custom
computation (`R/indicator-ttr.R:1103–1131`, `R/history-features.R:61–85`).
The raw call resolves the installed function (`R/indicator-ttr.R:855–865`).
A saved definition can therefore run under different provider code.
Restore explicit verification and stale-definition evidence separately
from engine-only invalidation and completed-ID reads.

### F4. Stored inspection promises facts absent from the record

Lines 72–74, 267–281 and 360–363. Live definitions include declaration
sources (`R/precompute-features.R:664–683`). Stored definitions omit those
sources and certification kind on both clocks, and history class on
bar-native (`R/backtest-config.R:244–267`). `ledgr_run_info()` exposes
`config_json` (`R/run-store.R:604–634`). `ledgr_feature_contracts()`
accepts live declarations (`R/feature-inspection.R:3–19,34–50`). Neither
establishes the assumed stored feature listing. An alias, user ID or
provider-shaped params cannot establish verified status.

Reconcile what a reopened run can disclose without executing the
provider. Cover a custom lookalike and a bar-native run. Changes to
recorded evidence or public disclosure semantics require focused review
under the [inspection route](README.md#inspection-reporting-api).
Wording alone cannot resolve this gap.

### F5. Clarify authority and the evidence handoff

The header limits binding scope to Sections 2–8 while lines 306–330
and 376–387 supersede accepted obligations and call new ones accepted.
Reconcile the scope, including [roadmap lines 643–650](../ledgr_roadmap.md#indicator-coverage)
and the [v0.3.1 checks](rfc_feature_engine_stages_v0_2_3_synthesis.md#indicator-certification)
at lines 702–727. Retain integration checks for short inputs, validity,
recovery and carry when withdrawing provider mathematical guarantees.
Preserve D2's alias and fallback requirement in both construction routes
(`R/indicator-ttr.R:158–179,592–618`). The three causal refusals were
observed with explicit defaults only ([sealed cases](../../../dev/spikes/external_indicator_contract/sealed.csv),
lines 2–7). Their timing, automatic reclassification, calculation token
policy and authority edits remain Section 13 proposals.

## Coverage and limits

The reviewer read the cycle in order, traced the catalogue, segment
selection, cache, validation, identity, reuse and inspection paths, and
checked revisions 45–46, C10, certification and draft WS91–93. The
reviewer recounted 12 moved cases among 32 in Stage 4, verified the
seed-37 residual of −11 steps over 20 prices and the one-step rounded
difference, and observed the first finite MACD signal at 34 for both
reversed-period smoothings.

### Additional checks by the coordinating agent

Windows R 4.6.1, installed ledgr 0.3.0 at `24299fa7`, debug on,
TTR 0.24.4 unless stated. The following checks ran in separate processes.

- `Rscript --vanilla dev/spikes/external_indicator_contract/probe.R <scratch>`
  reproduced all three [Stage 4 CSVs](../../../dev/spikes/external_indicator_contract/probe_findings.md)
  byte for byte. The original screen and the new counterexample coexist.
- Two further sealed runs reproduced F1's pulses and fills with high and
  low one unit above and below close, respectively.
- For F3, save `ledgr_ind_ttr("SMA", "close", n = 5)` via `saveRDS()`
  under TTR 0.24.3. Read it under 0.24.4 in a fresh R process with
  the same ledgr build. `ledgr:::ledgr_feature_certify()` returned
  `custom`. On daily closes `101:120` with the same setup as the second
  F1 check, a flat strategy observed 114 at bar 16. The fresh run was
  `DONE`. Its `ledgr_run_info()` config JSON still recorded
  `features.defs[0].params.ttr_version` as `0.24.3`. This demonstrates
  a version mismatch. No numerical difference between releases is claimed.

No second runtime, timing campaign, full package suite or implementation
verification. The review does not authorize cut acceptance or upstream
submission.
